-- =============================================
-- Slipper Shop Database Schema (SQLite)
-- =============================================

PRAGMA foreign_keys = ON;

-- =============================================
-- Users Table
-- =============================================
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    phone TEXT DEFAULT NULL,
    address TEXT DEFAULT NULL,
    role TEXT DEFAULT 'customer' CHECK(role IN ('customer', 'admin')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- Categories Table
-- =============================================
CREATE TABLE IF NOT EXISTS categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT DEFAULT NULL,
    image TEXT DEFAULT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- Products Table
-- =============================================
CREATE TABLE IF NOT EXISTS products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT DEFAULT NULL,
    price REAL NOT NULL,
    sale_price REAL DEFAULT NULL,
    image TEXT DEFAULT NULL,
    image_gallery TEXT DEFAULT NULL,
    sizes TEXT DEFAULT '6,7,8,9,10,11',
    stock INTEGER DEFAULT 100,
    featured INTEGER DEFAULT 0,
    bestseller INTEGER DEFAULT 0,
    status TEXT DEFAULT 'active' CHECK(status IN ('active', 'inactive')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- =============================================
-- Cart Table (Session-based)
-- =============================================
CREATE TABLE IF NOT EXISTS cart (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id TEXT NOT NULL,
    product_id INTEGER NOT NULL,
    size TEXT NOT NULL DEFAULT '8',
    quantity INTEGER NOT NULL DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- =============================================
-- Orders Table
-- =============================================
CREATE TABLE IF NOT EXISTS orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER DEFAULT NULL,
    session_id TEXT DEFAULT NULL,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    address TEXT NOT NULL,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    pincode TEXT NOT NULL,
    payment_method TEXT DEFAULT 'cod' CHECK(payment_method IN ('cod')),
    subtotal REAL NOT NULL,
    shipping REAL DEFAULT 0.00,
    total REAL NOT NULL,
    status TEXT DEFAULT 'pending' CHECK(status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- =============================================
-- Order Items Table
-- =============================================
CREATE TABLE IF NOT EXISTS order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    product_name TEXT NOT NULL,
    size TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    price REAL NOT NULL,
    total REAL NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- =============================================
-- Seed data (only when tables are empty)
-- =============================================
INSERT INTO users (full_name, email, password, role)
SELECT 'Admin', 'admin@slippershop.com', '$2y$10$EnTWN7W0nSieMvW9Iuu6XOBioigtyUGD.qr8XvibEGz9/Nl5UXvkm', 'admin'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'admin@slippershop.com');

INSERT INTO categories (name, slug, description, image)
SELECT 'Men', 'men', 'Premium slippers designed for the modern gentleman. Crafted with superior materials for ultimate comfort.', 'images/categories/men.jpg'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE slug = 'men');

INSERT INTO categories (name, slug, description, image)
SELECT 'Women', 'women', 'Elegant and stylish slippers for women. Where luxury meets everyday comfort.', 'images/categories/women.jpg'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE slug = 'women');

INSERT INTO categories (name, slug, description, image)
SELECT 'Kids', 'kids', 'Fun and comfortable slippers for little ones. Soft, durable, and adorable.', 'images/categories/kids.jpg'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE slug = 'kids');

INSERT INTO categories (name, slug, description, image)
SELECT 'Unisex', 'unisex', 'Versatile designs that transcend boundaries. Premium comfort for everyone.', 'images/categories/unisex.jpg'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE slug = 'unisex');

INSERT INTO categories (name, slug, description, image)
SELECT 'Luxury', 'luxury', 'Handcrafted premium slippers made from the finest materials. Pure indulgence.', 'images/categories/luxury.jpg'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE slug = 'luxury');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 1, 'Velvet Lounge Slides', 'velvet-lounge-slides', 'Indulge in pure luxury with our Velvet Lounge Slides. Crafted from premium Italian velvet with a memory foam insole that cradles your feet. The non-slip rubber sole ensures stability on any surface. Perfect for the discerning gentleman who values comfort without compromising style.', 2499.00, 1999.00, 'images/products/velvet-lounge-slides.jpg', '6,7,8,9,10,11', 50, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'velvet-lounge-slides');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 1, 'Classic Leather Mules', 'classic-leather-mules', 'Timeless elegance meets modern comfort. These genuine leather mules feature hand-stitched detailing and a cushioned footbed. The rich patina develops beautifully over time, making each pair uniquely yours.', 3299.00, NULL, 'images/products/classic-leather-mules.jpg', '6,7,8,9,10,11', 35, 1, 0
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'classic-leather-mules');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 1, 'Suede Comfort Sliders', 'suede-comfort-sliders', 'Buttery soft suede meets ergonomic design. These sliders feature an anatomically shaped footbed and adjustable strap for a personalized fit. Available in earthy tones that pair effortlessly with any loungewear.', 1899.00, 1499.00, 'images/products/suede-comfort-sliders.jpg', '6,7,8,9,10,11', 60, 0, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'suede-comfort-sliders');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 1, 'Bamboo Fiber House Shoes', 'bamboo-fiber-house-shoes', 'Eco-conscious luxury at its finest. Made from sustainable bamboo fiber, these house shoes offer natural temperature regulation and antibacterial properties. Incredibly lightweight yet supremely comfortable.', 1699.00, NULL, 'images/products/bamboo-fiber-house-shoes.jpg', '7,8,9,10,11', 45, 0, 0
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'bamboo-fiber-house-shoes');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 2, 'Rose Gold Satin Slides', 'rose-gold-satin-slides', 'Drape your feet in elegance with our Rose Gold Satin Slides. The lustrous satin upper catches the light beautifully, while the plush faux-fur lining keeps you cozy. A delicate gold buckle adds the perfect finishing touch.', 2199.00, 1799.00, 'images/products/rose-gold-satin-slides.jpg', '4,5,6,7,8', 40, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'rose-gold-satin-slides');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 2, 'Pearl Embellished Flats', 'pearl-embellished-flats', 'Make every step a statement with hand-sewn freshwater pearl embellishments. These ballet-inspired flats combine the comfort of slippers with the elegance of evening wear. The cushioned insole ensures all-day comfort.', 3499.00, NULL, 'images/products/pearl-embellished-flats.jpg', '4,5,6,7,8', 25, 1, 0
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'pearl-embellished-flats');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 2, 'Cashmere Cloud Slippers', 'cashmere-cloud-slippers', 'Pure cashmere meets cloud-like comfort. These ultra-soft slippers are lined with genuine cashmere and feature a memory foam insole. The wraparound design keeps feet warm and secure. Luxury redefined.', 4299.00, 3599.00, 'images/products/cashmere-cloud-slippers.jpg', '4,5,6,7,8', 20, 0, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'cashmere-cloud-slippers');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 2, 'Floral Embroidered Mules', 'floral-embroidered-mules', 'Artisanal beauty in every stitch. These mules feature intricate floral embroidery on a rich velvet base. The padded footbed and low heel make them perfect for both indoor comfort and stepping out in style.', 2799.00, NULL, 'images/products/floral-embroidered-mules.jpg', '4,5,6,7,8,9', 30, 0, 0
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'floral-embroidered-mules');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 3, 'Rainbow Unicorn Slides', 'rainbow-unicorn-slides', 'Magical comfort for little dreamers! These adorable unicorn-themed slides feature a colorful rainbow design with a sparkly horn. The non-slip sole and easy slip-on design make them perfect for active little ones.', 999.00, 799.00, 'images/products/rainbow-unicorn-slides.jpg', '1,2,3,4,5', 80, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'rainbow-unicorn-slides');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 3, 'Teddy Bear Cozy Boots', 'teddy-bear-cozy-boots', 'Warm hugs for tiny feet. These boot-style slippers feature an adorable teddy bear design with ultra-soft plush lining. The reinforced sole provides support for growing feet while keeping them toasty warm.', 1299.00, NULL, 'images/products/teddy-bear-cozy-boots.jpg', '1,2,3,4,5', 55, 0, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'teddy-bear-cozy-boots');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 4, 'Minimalist Cork Slides', 'minimalist-cork-slides', 'Scandinavian-inspired simplicity meets sustainable design. These cork-soled slides feature a clean, gender-neutral aesthetic with superior arch support. The natural cork footbed molds to your feet over time for a custom fit.', 1999.00, 1599.00, 'images/products/minimalist-cork-slides.jpg', '5,6,7,8,9,10,11', 70, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'minimalist-cork-slides');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 4, 'Japanese Zen House Shoes', 'japanese-zen-house-shoes', 'Inspired by traditional Japanese craftsmanship, these house shoes feature a woven cotton upper and natural jute sole. The open-back design allows your feet to breathe while the cushioned insole provides gentle support.', 1499.00, NULL, 'images/products/japanese-zen-house-shoes.jpg', '5,6,7,8,9,10', 50, 0, 0
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'japanese-zen-house-shoes');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 5, 'Italian Calfskin Loafers', 'italian-calfskin-loafers', 'The pinnacle of luxury footwear. Hand-crafted in Italy from the finest calfskin leather, these loafer-style slippers feature Goodyear welt construction and a silk-lined interior. Each pair comes in a premium gift box.', 8999.00, 7499.00, 'images/products/italian-calfskin-loafers.jpg', '6,7,8,9,10,11', 15, 1, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'italian-calfskin-loafers');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 5, 'Sheepskin Shearling Slides', 'sheepskin-shearling-slides', 'Wrapped in genuine Australian sheepskin with natural shearling lining. These slides offer unmatched warmth and comfort. The temperature-regulating properties of natural sheepskin keep feet comfortable in any season.', 6499.00, NULL, 'images/products/sheepskin-shearling-slides.jpg', '5,6,7,8,9,10,11', 20, 1, 0
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'sheepskin-shearling-slides');

INSERT INTO products (category_id, name, slug, description, price, sale_price, image, sizes, stock, featured, bestseller)
SELECT 5, 'Silk Brocade Palace Slippers', 'silk-brocade-palace-slippers', 'Fit for royalty. These exquisite slippers are crafted from hand-woven silk brocade with gold thread accents. The leather sole and padded insole provide comfort befitting their majestic appearance. A true collector piece.', 12999.00, 9999.00, 'images/products/silk-brocade-palace-slippers.jpg', '6,7,8,9,10', 10, 0, 1
WHERE NOT EXISTS (SELECT 1 FROM products WHERE slug = 'silk-brocade-palace-slippers');
