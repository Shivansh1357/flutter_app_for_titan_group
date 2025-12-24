<?php

declare(strict_types=1);

require_once __DIR__ . '/../src/ItemsRepository.php';

function sendCorsHeaders(): void
{
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
}

/**
 * @param mixed $payload
 */
function jsonResponse($payload, int $statusCode = 200): void
{
    http_response_code($statusCode);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($payload, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
}

sendCorsHeaders();

// Handle CORS preflight.
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
$uri = $_SERVER['REQUEST_URI'] ?? '/';
$path = parse_url($uri, PHP_URL_PATH) ?: '/';

if ($method === 'GET' && $path === '/items') {
    $repo = new ItemsRepository();
    jsonResponse(['data' => $repo->list()], 200);
    exit;
}

if ($method === 'GET' && preg_match('#^/items/(\d+)$#', $path, $m) === 1) {
    $id = (int) $m[1];
    $repo = new ItemsRepository();
    $item = $repo->getById($id);

    if ($item === null) {
        jsonResponse(
            [
                'error' => [
                    'message' => 'Not Found',
                    'path' => $path,
                    'method' => $method,
                ],
            ],
            404
        );
        exit;
    }

    jsonResponse(['data' => $item], 200);
    exit;
}

jsonResponse(
    [
        'error' => [
            'message' => 'Not Found',
            'path' => $path,
            'method' => $method,
        ],
    ],
    404
);



