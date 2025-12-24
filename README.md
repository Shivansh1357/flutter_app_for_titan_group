# PHP API + Flutter Demo (Technical Assessment)

## Repository + Loom

- Repo: `https://github.com/Shivansh1357/flutter_app_for_titan_group`
- Loom video: `https://www.loom.com/share/f6a7c2a5da7740cab810508e412fe079`

This repo contains:

- `php-api/`: a tiny PHP REST API that returns JSON (`GET /items`)
- `flutter_app/`: a Flutter app that fetches from the API and displays the results

## Prerequisites

- PHP 8.x recommended (PHP 7.4+ should work for this demo)
- Flutter SDK (stable)

## Run the PHP API (local)

From the repo root:

```bash
php -S 127.0.0.1:8000 -t php-api/public
```

Test it:

```bash
curl -s http://127.0.0.1:8000/items | head
```

### API endpoints

- `GET /items` (list)
- `GET /items/{id}` (detail)

Examples:

```bash
curl -i http://127.0.0.1:8000/items
curl -i http://127.0.0.1:8000/items/1
```

## Run the Flutter app

From the repo root:

```bash
cd flutter_app
flutter pub get
flutter run
```

### App features included

- Loading indicator (initial load)
- Error UI + retry button (network/timeouts/server errors)
- Pull-to-refresh that keeps the list visible while refreshing
- Tap any list item to open a detail screen (loads from `GET /items/{id}`)

### API base URL notes

The app reads the API base URL from `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

- **iOS Simulator**: `http://127.0.0.1:8000` works.
- **Android Emulator**: use `http://10.0.2.2:8000` (maps to your host machine).
- **Physical device**: use `http://<your-computer-lan-ip>:8000`.

## Quick demo flow (for reviewers)

1. Start API: `php -S 127.0.0.1:8000 -t php-api/public`
2. Verify: `curl -i http://127.0.0.1:8000/items`
3. Run app:
   - iOS Simulator: `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000`
   - Android Emulator: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000`
