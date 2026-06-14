<?php
require_once '../includes/db.php';
header('Content-Type: application/json');

$action = $_GET['action'] ?? '';

switch ($action) {
    case 'featured':
        $stmt = $pdo->query("SELECT p.*, c.name as category_name FROM products p JOIN categories c ON p.category_id = c.id WHERE p.featured = 1 AND p.status = 'active' LIMIT 4");
        echo json_encode($stmt->fetchAll());
        break;

    case 'bestsellers':
        $stmt = $pdo->query("SELECT p.*, c.name as category_name FROM products p JOIN categories c ON p.category_id = c.id WHERE p.bestseller = 1 AND p.status = 'active' LIMIT 8");
        echo json_encode($stmt->fetchAll());
        break;

    case 'all':
        $where = ["p.status = 'active'"];
        $params = [];
        if (!empty($_GET['category'])) { $where[] = "c.slug = ?"; $params[] = $_GET['category']; }
        if (isset($_GET['min_price']) && $_GET['min_price'] !== '') { $where[] = "COALESCE(p.sale_price, p.price) >= ?"; $params[] = (float)$_GET['min_price']; }
        if (isset($_GET['max_price']) && $_GET['max_price'] !== '') { $where[] = "COALESCE(p.sale_price, p.price) <= ?"; $params[] = (float)$_GET['max_price']; }
        $sort = $_GET['sort'] ?? 'newest';
        $orderBy = match($sort) { 'price_low'=>'COALESCE(p.sale_price,p.price) ASC', 'price_high'=>'COALESCE(p.sale_price,p.price) DESC', 'name'=>'p.name ASC', default=>'p.created_at DESC' };
        $sql = "SELECT p.*, c.name as category_name FROM products p JOIN categories c ON p.category_id = c.id WHERE " . implode(' AND ', $where) . " ORDER BY $orderBy";
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        echo json_encode($stmt->fetchAll());
        break;

    case 'single':
        $slug = $_GET['slug'] ?? '';
        $stmt = $pdo->prepare("SELECT p.*, c.name as category_name, c.slug as cat_slug FROM products p JOIN categories c ON p.category_id = c.id WHERE p.slug = ? AND p.status = 'active'");
        $stmt->execute([$slug]);
        $product = $stmt->fetch();
        if ($product) {
            $rel = $pdo->prepare("SELECT p.*, c.name as category_name FROM products p JOIN categories c ON p.category_id = c.id WHERE p.category_id = ? AND p.id != ? AND p.status = 'active' LIMIT 4");
            $rel->execute([$product['category_id'], $product['id']]);
            $product['related'] = $rel->fetchAll();
        }
        echo json_encode($product ?: ['error' => 'Not found']);
        break;

    case 'search':
        $q = sanitize($_GET['q'] ?? '');
        if (strlen($q) < 2) { echo json_encode([]); break; }
        $stmt = $pdo->prepare("SELECT name, slug, price, sale_price, image FROM products WHERE status = 'active' AND (name LIKE ? OR description LIKE ?) LIMIT 8");
        $s = "%{$q}%";
        $stmt->execute([$s, $s]);
        echo json_encode($stmt->fetchAll());
        break;

    default:
        echo json_encode(['error' => 'Invalid action']);
}
?>
