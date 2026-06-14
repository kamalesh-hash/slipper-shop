<?php
require_once '../includes/db.php';
header('Content-Type: application/json');
$action = $_POST['action'] ?? $_GET['action'] ?? '';

switch ($action) {
    case 'place':
        $sid = session_id();
        $stmt = $pdo->prepare("SELECT c.*, p.name, p.price, p.sale_price FROM cart c JOIN products p ON c.product_id = p.id WHERE c.session_id = ?");
        $stmt->execute([$sid]);
        $items = $stmt->fetchAll();
        if (empty($items)) { echo json_encode(['success'=>false,'message'=>'Cart is empty']); break; }
        $subtotal = 0;
        foreach ($items as $i) { $subtotal += ($i['sale_price'] ?? $i['price']) * $i['quantity']; }
        $shipping = $subtotal >= 2000 ? 0 : 99;
        $total = $subtotal + $shipping;
        $ord = $pdo->prepare("INSERT INTO orders (user_id,session_id,full_name,email,phone,address,city,state,pincode,payment_method,subtotal,shipping,total) VALUES (?,?,?,?,?,?,?,?,?,'cod',?,?,?)");
        $ord->execute([$_SESSION['user_id']??null,$sid,sanitize($_POST['full_name']),sanitize($_POST['email']),sanitize($_POST['phone']),sanitize($_POST['address']),sanitize($_POST['city']),sanitize($_POST['state']),sanitize($_POST['pincode']),$subtotal,$shipping,$total]);
        $orderId = $pdo->lastInsertId();
        foreach ($items as $i) {
            $p = $i['sale_price'] ?? $i['price'];
            $pdo->prepare("INSERT INTO order_items (order_id,product_id,product_name,size,quantity,price,total) VALUES (?,?,?,?,?,?,?)")->execute([$orderId,$i['product_id'],$i['name'],$i['size'],$i['quantity'],$p,$p*$i['quantity']]);
        }
        $pdo->prepare("DELETE FROM cart WHERE session_id = ?")->execute([$sid]);
        echo json_encode(['success'=>true,'orderId'=>$orderId,'message'=>"Order #$orderId placed!"]);
        break;
    case 'list':
        if (!isAdmin()) { echo json_encode(['error'=>'Unauthorized']); break; }
        $orders = $pdo->query("SELECT * FROM orders ORDER BY created_at DESC")->fetchAll();
        echo json_encode($orders);
        break;
    case 'detail':
        if (!isAdmin()) { echo json_encode(['error'=>'Unauthorized']); break; }
        $o = $pdo->prepare("SELECT * FROM orders WHERE id = ?"); $o->execute([(int)$_GET['id']]);
        $order = $o->fetch();
        $it = $pdo->prepare("SELECT * FROM order_items WHERE order_id = ?"); $it->execute([(int)$_GET['id']]);
        $order['items'] = $it->fetchAll();
        echo json_encode($order);
        break;
    case 'update_status':
        if (!isAdmin()) { echo json_encode(['error'=>'Unauthorized']); break; }
        $pdo->prepare("UPDATE orders SET status=? WHERE id=?")->execute([sanitize($_POST['status']),(int)$_POST['order_id']]);
        echo json_encode(['success'=>true]);
        break;
    default:
        echo json_encode(['error'=>'Invalid action']);
}
?>
