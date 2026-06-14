<?php
/**
 * Database Connection - PDO (InfinityFree Compatible)
 */

define('DB_HOST', 'localhost');
define('DB_NAME', 'slipper_shop');
define('DB_USER', 'root');
define('DB_PASS', '#$Hs79624116');
define('SITE_NAME', 'ÉLÉGANCE');
define('SITE_TAGLINE', 'Luxury Slippers');
define('CURRENCY', '₹');

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

try {
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8mb4",
        DB_USER, DB_PASS,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );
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
