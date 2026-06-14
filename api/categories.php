<?php
require_once '../includes/db.php';
header('Content-Type: application/json');

$action = $_GET['action'] ?? '';

switch ($action) {
    case 'all':
        $stmt = $pdo->query("SELECT c.*, (SELECT COUNT(*) FROM products WHERE category_id = c.id) as product_count FROM categories c ORDER BY name");
        echo json_encode($stmt->fetchAll());
        break;

    case 'list':
        $stmt = $pdo->query("SELECT * FROM categories ORDER BY name");
        echo json_encode($stmt->fetchAll());
        break;

    default:
        echo json_encode(['error' => 'Invalid action']);
}
?>
