<?php
require_once '../includes/db.php';
header('Content-Type: application/json');
if (!isAdmin()) { echo json_encode(['error'=>'Unauthorized']); exit; }

$action = $_POST['action'] ?? $_GET['action'] ?? '';

switch ($action) {
    case 'stats':
        echo json_encode([
            'products' => $pdo->query("SELECT COUNT(*) FROM products")->fetchColumn(),
            'orders' => $pdo->query("SELECT COUNT(*) FROM orders")->fetchColumn(),
            'users' => $pdo->query("SELECT COUNT(*) FROM users WHERE role='customer'")->fetchColumn(),
            'revenue' => $pdo->query("SELECT COALESCE(SUM(total),0) FROM orders WHERE status!='cancelled'")->fetchColumn()
        ]);
        break;
    case 'save_product':
        $id = (int)($_POST['id'] ?? 0);
        $name = sanitize($_POST['name']);
        $slug = strtolower(preg_replace('/[^a-zA-Z0-9]+/', '-', $name));
        $d = [
            (int)$_POST['category_id'], $name, $slug, sanitize($_POST['description']),
            (float)$_POST['price'], $_POST['sale_price']!==''?(float)$_POST['sale_price']:null,
            sanitize($_POST['image']), sanitize($_POST['sizes']), (int)$_POST['stock'],
            isset($_POST['featured'])?1:0, isset($_POST['bestseller'])?1:0, $_POST['status']
        ];
        if ($id > 0) {
            $d[] = $id;
            $pdo->prepare("UPDATE products SET category_id=?,name=?,slug=?,description=?,price=?,sale_price=?,image=?,sizes=?,stock=?,featured=?,bestseller=?,status=? WHERE id=?")->execute($d);
        } else {
            $pdo->prepare("INSERT INTO products (category_id,name,slug,description,price,sale_price,image,sizes,stock,featured,bestseller,status) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)")->execute($d);
        }
        echo json_encode(['success'=>true,'message'=>$id?'Product updated':'Product created']);
        break;
    case 'delete_product':
        $pdo->prepare("DELETE FROM products WHERE id=?")->execute([(int)$_POST['id']]);
        echo json_encode(['success'=>true]);
        break;
    case 'get_product':
        $s=$pdo->prepare("SELECT * FROM products WHERE id=?"); $s->execute([(int)$_GET['id']]);
        echo json_encode($s->fetch());
        break;
    case 'save_category':
        $id=(int)($_POST['id']??0); $name=sanitize($_POST['name']);
        $slug=strtolower(preg_replace('/[^a-zA-Z0-9]+/','-',$name));
        $desc=sanitize($_POST['description']??''); $img=sanitize($_POST['image']??'');
        if ($id>0) { $pdo->prepare("UPDATE categories SET name=?,slug=?,description=?,image=? WHERE id=?")->execute([$name,$slug,$desc,$img,$id]); }
        else { $pdo->prepare("INSERT INTO categories (name,slug,description,image) VALUES (?,?,?,?)")->execute([$name,$slug,$desc,$img]); }
        echo json_encode(['success'=>true]);
        break;
    case 'delete_category':
        $pdo->prepare("DELETE FROM categories WHERE id=?")->execute([(int)$_POST['id']]);
        echo json_encode(['success'=>true]);
        break;
    case 'users':
        echo json_encode($pdo->query("SELECT id,full_name,email,phone,role,created_at FROM users ORDER BY created_at DESC")->fetchAll());
        break;
    default:
        echo json_encode(['error'=>'Invalid action']);
}
?>
