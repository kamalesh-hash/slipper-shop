<?php
require_once '../includes/db.php';
header('Content-Type: application/json');

$action = $_POST['action'] ?? $_GET['action'] ?? '';
$sessionId = session_id();

switch ($action) {
    case 'add':
        $productId = (int)$_POST['product_id'];
        $size = sanitize($_POST['size'] ?? '8');
        $quantity = max(1, (int)($_POST['quantity'] ?? 1));
        $check = $pdo->prepare("SELECT id, quantity FROM cart WHERE session_id = ? AND product_id = ? AND size = ?");
        $check->execute([$sessionId, $productId, $size]);
        $existing = $check->fetch();
        if ($existing) {
            $pdo->prepare("UPDATE cart SET quantity = quantity + ? WHERE id = ?")->execute([$quantity, $existing['id']]);
        } else {
            $pdo->prepare("INSERT INTO cart (session_id, product_id, size, quantity) VALUES (?, ?, ?, ?)")->execute([$sessionId, $productId, $size, $quantity]);
        }
        echo json_encode(['success' => true, 'message' => 'Added to cart!', 'cartCount' => getCartCount($pdo)]);
        break;

    case 'get':
        $stmt = $pdo->prepare("SELECT c.*, p.name, p.image, p.price, p.sale_price, p.slug FROM cart c JOIN products p ON c.product_id = p.id WHERE c.session_id = ?");
        $stmt->execute([$sessionId]);
        $items = $stmt->fetchAll();
        $subtotal = 0;
        foreach ($items as &$item) {
            $p = $item['sale_price'] ?? $item['price'];
            $item['effective_price'] = $p;
            $item['item_total'] = $p * $item['quantity'];
            $subtotal += $item['item_total'];
        }
        $shipping = $subtotal >= 2000 ? 0 : 99;
        echo json_encode(['items' => $items, 'subtotal' => $subtotal, 'shipping' => $shipping, 'total' => $subtotal + $shipping, 'cartCount' => getCartCount($pdo)]);
        break;

    case 'update':
        $cartId = (int)$_POST['cart_id'];
        $type = $_POST['type'];
        $item = $pdo->prepare("SELECT * FROM cart WHERE id = ? AND session_id = ?");
        $item->execute([$cartId, $sessionId]);
        $cartItem = $item->fetch();
        if (!$cartItem) { echo json_encode(['success' => false]); break; }
        $removed = false;
        $newQty = $cartItem['quantity'];
        if ($type === 'increase') { $newQty++; $pdo->prepare("UPDATE cart SET quantity = ? WHERE id = ?")->execute([$newQty, $cartId]); }
        elseif ($type === 'decrease') {
            $newQty--;
            if ($newQty <= 0) { $pdo->prepare("DELETE FROM cart WHERE id = ?")->execute([$cartId]); $removed = true; }
            else { $pdo->prepare("UPDATE cart SET quantity = ? WHERE id = ?")->execute([$newQty, $cartId]); }
        }
        $totals = getCartTotals($pdo, $sessionId);
        echo json_encode(['success'=>true,'removed'=>$removed,'quantity'=>$newQty,'cartCount'=>getCartCount($pdo),'subtotal'=>$totals['subtotal'],'shipping'=>$totals['shipping'],'total'=>$totals['total']]);
        break;

    case 'remove':
        $cartId = (int)$_POST['cart_id'];
        $pdo->prepare("DELETE FROM cart WHERE id = ? AND session_id = ?")->execute([$cartId, $sessionId]);
        $totals = getCartTotals($pdo, $sessionId);
        echo json_encode(['success'=>true,'cartCount'=>getCartCount($pdo),'subtotal'=>$totals['subtotal'],'shipping'=>$totals['shipping'],'total'=>$totals['total']]);
        break;

    case 'count':
        echo json_encode(['cartCount' => getCartCount($pdo)]);
        break;

    default:
        echo json_encode(['error' => 'Invalid action']);
}

function getCartTotals($pdo, $sid) {
    $stmt = $pdo->prepare("SELECT SUM(c.quantity * COALESCE(p.sale_price, p.price)) as subtotal FROM cart c JOIN products p ON c.product_id = p.id WHERE c.session_id = ?");
    $stmt->execute([$sid]);
    $r = $stmt->fetch();
    $sub = $r['subtotal'] ?? 0;
    $ship = $sub >= 2000 ? 0 : 99;
    return ['subtotal' => $sub, 'shipping' => $ship, 'total' => $sub + $ship];
}
?>
