<?php
/**
 * Database Connection - PDO (SQLite)
 */

define('SITE_NAME', 'ÉLÉGANCE');
define('SITE_TAGLINE', 'Luxury Slippers');
define('CURRENCY', '₹');

$dbPath = getenv('SQLITE_PATH') ?: (__DIR__ . '/../database/store.db');
$dbDir = dirname($dbPath);

if (!is_dir($dbDir)) {
    mkdir($dbDir, 0755, true);
}

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

try {
    $pdo = new PDO(
        'sqlite:' . $dbPath,
        null,
        null,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );

    require_once __DIR__ . '/init_db.php';
    initDatabase($pdo);
} catch (PDOException $e) {
    die('<div style="font-family:sans-serif;text-align:center;padding:50px;">
        <h2>Database Connection Error</h2>
        <p>' . htmlspecialchars($e->getMessage()) . '</p></div>');
}

function getCartCount($pdo) {
    $stmt = $pdo->prepare("SELECT SUM(quantity) as total FROM cart WHERE session_id = ?");
    $stmt->execute([session_id()]);
    $r = $stmt->fetch();
    return $r['total'] ?? 0;
}

function setFlash($type, $message) {
    $_SESSION['flash'] = ['type' => $type, 'message' => $message];
}

function getFlash() {
    if (isset($_SESSION['flash'])) {
        $f = $_SESSION['flash'];
        unset($_SESSION['flash']);
        return $f;
    }
    return null;
}

function isLoggedIn() {
    return isset($_SESSION['user_id']);
}

function isAdmin() {
    return isset($_SESSION['user_role']) && $_SESSION['user_role'] === 'admin';
}

function sanitize($input) {
    return htmlspecialchars(trim($input), ENT_QUOTES, 'UTF-8');
}

function formatPrice($price) {
    return CURRENCY . number_format($price, 2);
}
?>
