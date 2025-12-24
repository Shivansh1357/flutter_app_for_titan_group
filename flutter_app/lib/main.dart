import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const TitanFlutterDemoApp());

@immutable
class Item {
  const Item({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String subtitle;
  final DateTime createdAt;

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _httpClient;

  Future<List<Item>> fetchItems() async {
    final uri = Uri.parse('$baseUrl/items');
    final resp = await _httpClient
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (resp.statusCode != 200) {
      throw Exception('Request failed: ${resp.statusCode}');
    }

    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final data = (decoded['data'] as List).cast<Map<String, dynamic>>();
    return data.map(Item.fromJson).toList(growable: false);
  }

  Future<Item> fetchItemById(int id) async {
    final uri = Uri.parse('$baseUrl/items/$id');
    final resp = await _httpClient
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (resp.statusCode != 200) {
      throw Exception('Request failed: ${resp.statusCode}');
    }

    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final data = (decoded['data'] as Map).cast<String, dynamic>();
    return Item.fromJson(data);
  }
}

class TitanFlutterDemoApp extends StatelessWidget {
  const TitanFlutterDemoApp({super.key});

  // Use: flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Titan Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: ItemsScreen(apiClient: ApiClient(baseUrl: apiBaseUrl)),
    );
  }
}

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  List<Item> _items = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load({bool showSpinner = true}) async {
    setState(() {
      _errorMessage = null;
      _isLoading = showSpinner;
      _isRefreshing = !showSpinner;
    });

    try {
      final items = await widget.apiClient.fetchItems();
      setState(() {
        _items = items;
      });
    } catch (e) {
      setState(() {
        _errorMessage = _humanizeError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = switch ((_isLoading, _errorMessage)) {
      (true, _) => const Center(child: CircularProgressIndicator()),
      (false, final String err) => _ErrorState(
          message: err,
          onRetry: () => _load(showSpinner: true),
        ),
      (false, null) => Stack(
          children: [
            RefreshIndicator(
              onRefresh: () => _load(showSpinner: false),
              child: _items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 140),
                        Center(child: Text('No items found')),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: _items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Card(
                          child: ListTile(
                            title: Text(item.title),
                            subtitle: Text(item.subtitle),
                            trailing: Text(
                              '${item.createdAt.year}-${_two(item.createdAt.month)}-${_two(item.createdAt.day)}',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ItemDetailScreen(
                                    itemId: item.id,
                                    apiClient: widget.apiClient,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
            if (_isRefreshing)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(minHeight: 2),
              ),
          ],
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : () => _load(showSpinner: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _humanizeError(Object e) {
    final msg = e.toString();
    if (msg.contains('TimeoutException')) {
      return 'Request timed out. Please try again.';
    }
    if (msg.contains('SocketException')) {
      return 'Could not reach the API. Check your API_BASE_URL and that the PHP server is running.';
    }
    if (msg.contains('Request failed:')) {
      return 'Server error ($msg). Please try again.';
    }
    return msg;
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 44),
            const SizedBox(height: 12),
            Text(
              'Could not load items',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.itemId,
    required this.apiClient,
  });

  final int itemId;
  final ApiClient apiClient;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Item? _item;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final item = await widget.apiClient.fetchItemById(widget.itemId);
      setState(() {
        _item = item;
      });
    } catch (e) {
      setState(() {
        _errorMessage = _ItemsScreenState._humanizeError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = switch ((_isLoading, _errorMessage, _item)) {
      (true, _, _) => const Center(child: CircularProgressIndicator()),
      (false, final String err, _) => _ErrorState(message: err, onRetry: _load),
      (false, null, null) => _ErrorState(
          message: 'Item not found.',
          onRetry: _load,
        ),
      (false, null, final Item item) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              item.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              item.subtitle,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _KeyValueRow(label: 'Item ID', value: '${item.id}'),
                    const SizedBox(height: 10),
                    _KeyValueRow(
                      label: 'Created',
                      value:
                          '${item.createdAt.year}-${_ItemsScreenState._two(item.createdAt.month)}-${_ItemsScreenState._two(item.createdAt.day)}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('Item #${widget.itemId}'),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
