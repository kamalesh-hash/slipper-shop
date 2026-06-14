<?php
/**
 * Router for PHP built-in server (local dev + Railway)
 */

$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$path = __DIR__ . $uri;

if ($uri === '/' || $uri === '') {
    readfile(__DIR__ . '/index.html');
    return true;
}

if (is_file($path)) {
    return false;
}

http_response_code(404);
echo '404 Not Found';
