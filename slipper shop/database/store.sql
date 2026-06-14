-- =============================================
-- Slipper Shop Database Schema
-- Compatible with InfinityFree MySQL
-- =============================================

CREATE DATABASE IF NOT EXISTS `slipper_shop`;
USE `slipper_shop`;

-- =============================================
-- Users Table
-- =============================================
CREATE TABLE IF NOT EXISTS `users` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `full_name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(150) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `phone` VARCHAR(20) DEFAULT NULL,
    `address` TEXT DEFAULT NULL,
    `role` ENUM('customer', 'admin') DEFAULT 'customer',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Categories Table
-- =============================================
CREATE TABLE IF NOT EXISTS `categories` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `slug` VARCHAR(100) NOT NULL UNIQUE,
    `description` TEXT DEFAULT NULL,
    `image` VARCHAR(255) DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Products Table
-- =============================================
CREATE TABLE IF NOT EXISTS `products` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `category_id` INT NOT NULL,
    `name` VARCHAR(200) NOT NULL,
    `slug` VARCHAR(200) NOT NULL UNIQUE,
    `description` TEXT DEFAULT NULL,
    `price` DECIMAL(10,2) NOT NULL,
    `sale_price` DECIMAL(10,2) DEFAULT NULL,
    `image` VARCHAR(255) DEFAULT NULL,
    `image_gallery` TEXT DEFAULT NULL,
    `sizes` VARCHAR(255) DEFAULT '6,7,8,9,10,11',
    `stock` INT DEFAULT 100,
    `featured` TINYINT(1) DEFAULT 0,
    `bestseller` TINYINT(1) DEFAULT 0,
    `status` ENUM('active', 'inactive') DEFAULT 'active',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Cart Table (Session-based)
-- =============================================
CREATE TABLE IF NOT EXISTS `cart` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `session_id` VARCHAR(255) NOT NULL,
    `product_id` INT NOT NULL,
    `size` VARCHAR(10) NOT NULL DEFAULT '8',
    `quantity` INT NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Orders Table
-- =============================================
CREATE TABLE IF NOT EXISTS `orders` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `user_id` INT DEFAULT NULL,
    `session_id` VARCHAR(255) DEFAULT NULL,
    `full_name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(150) NOT NULL,
    `phone` VARCHAR(20) NOT NULL,
    `address` TEXT NOT NULL,
    `city` VARCHAR(100) NOT NULL,
    `state` VARCHAR(100) NOT NULL,
    `pincode` VARCHAR(10) NOT NULL,
    `payment_method` ENUM('cod') DEFAULT 'cod',
    `subtotal` DECIMAL(10,2) NOT NULL,
    `shipping` DECIMAL(10,2) DEFAULT 0.00,
    `total` DECIMAL(10,2) NOT NULL,
    `status` ENUM('pending', 'confirmed', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Order Items Table
-- =============================================
CREATE TABLE IF NOT EXISTS `order_items` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `order_id` INT NOT NULL,
    `product_id` INT NOT NULL,
    `product_name` VARCHAR(200) NOT NULL,
    `size` VARCHAR(10) NOT NULL,
    `quantity` INT NOT NULL,
    `price` DECIMAL(10,2) NOT NULL,
    `total` DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Insert Admin User (password: admin123)
-- =============================================
INSERT INTO `users` (`full_name`, `email`, `password`, `role`) VALUES
('Admin', 'admin@slippershop.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin');

-- =============================================
-- Insert Categories
-- =============================================
INSERT INTO `categories` (`name`, `slug`, `description`, `image`) VALUES
('Men', 'men', 'Premium slippers designed for the modern gentleman. Crafted with superior materials for ultimate comfort.', 'images/categories/men.jpg'),
('Women', 'women', 'Elegant and stylish slippers for women. Where luxury meets everyday comfort.', 'images/categories/women.jpg'),
('Kids', 'kids', 'Fun and comfortable slippers for little ones. Soft, durable, and adorable.', 'images/categories/kids.jpg'),
('Unisex', 'unisex', 'Versatile designs that transcend boundaries. Premium comfort for everyone.', 'images/categories/unisex.jpg'),
('Luxury', 'luxury', 'Handcrafted premium slippers made from the finest materials. Pure indulgence.', 'images/categories/luxury.jpg');

-- =============================================
-- Insert Sample Products
-- =============================================
INSERT INTO `products` (`category_id`, `name`, `slug`, `description`, `price`, `sale_price`, `image`, `sizes`, `stock`, `featured`, `bestseller`) VALUES
-- Men's Slippers
(1, 'Velvet Lounge Slides', 'velvet-lounge-slides', 'Indulge in pure luxury with our Velvet Lounge Slides. Crafted from premium Italian velvet with a memory foam insole that cradles your feet. The non-slip rubber sole ensures stability on any surface. Perfect for the discerning gentleman who values comfort without compromising style.', 2499.00, 1999.00, 'images/products/velvet-lounge-slides.jpg', '6,7,8,9,10,11', 50, 1, 1),
(1, 'Classic Leather Mules', 'classic-leather-mules', 'Timeless elegance meets modern comfort. These genuine leather mules feature hand-stitched detailing and a cushioned footbed. The rich patina develops beautifully over time, making each pair uniquely yours.', 3299.00, NULL, 'images/products/classic-leather-mules.jpg', '6,7,8,9,10,11', 35, 1, 0),
(1, 'Suede Comfort Sliders', 'suede-comfort-sliders', 'Buttery soft suede meets ergonomic design. These sliders feature an anatomically shaped footbed and adjustable strap for a personalized fit. Available in earthy tones that pair effortlessly with any loungewear.', 1899.00, 1499.00, 'images/products/suede-comfort-sliders.jpg', '6,7,8,9,10,11', 60, 0, 1),
(1, 'Bamboo Fiber House Shoes', 'bamboo-fiber-house-shoes', 'Eco-conscious luxury at its finest. Made from sustainable bamboo fiber, these house shoes offer natural temperature regulation and antibacterial properties. Incredibly lightweight yet supremely comfortable.', 1699.00, NULL, 'images/products/bamboo-fiber-house-shoes.jpg', '7,8,9,10,11', 45, 0, 0),

-- Women's Slippers
(2, 'Rose Gold Satin Slides', 'rose-gold-satin-slides', 'Drape your feet in elegance with our Rose Gold Satin Slides. The lustrous satin upper catches the light beautifully, while the plush faux-fur lining keeps you cozy. A delicate gold buckle adds the perfect finishing touch.', 2199.00, 1799.00, 'images/products/rose-gold-satin-slides.jpg', '4,5,6,7,8', 40, 1, 1),
(2, 'Pearl Embellished Flats', 'pearl-embellished-flats', 'Make every step a statement with hand-sewn freshwater pearl embellishments. These ballet-inspired flats combine the comfort of slippers with the elegance of evening wear. The cushioned insole ensures all-day comfort.', 3499.00, NULL, 'images/products/pearl-embellished-flats.jpg', '4,5,6,7,8', 25, 1, 0),
(2, 'Cashmere Cloud Slippers', 'cashmere-cloud-slippers', 'Pure cashmere meets cloud-like comfort. These ultra-soft slippers are lined with genuine cashmere and feature a memory foam insole. The wraparound design keeps feet warm and secure. Luxury redefined.', 4299.00, 3599.00, 'images/products/cashmere-cloud-slippers.jpg', '4,5,6,7,8', 20, 0, 1),
(2, 'Floral Embroidered Mules', 'floral-embroidered-mules', 'Artisanal beauty in every stitch. These mules feature intricate floral embroidery on a rich velvet base. The padded footbed and low heel make them perfect for both indoor comfort and stepping out in style.', 2799.00, NULL, 'images/products/floral-embroidered-mules.jpg', '4,5,6,7,8,9', 30, 0, 0),

-- Kids' Slippers
(3, 'Rainbow Unicorn Slides', 'rainbow-unicorn-slides', 'Magical comfort for little dreamers! These adorable unicorn-themed slides feature a colorful rainbow design with a sparkly horn. The non-slip sole and easy slip-on design make them perfect for active little ones.', 999.00, 799.00, 'images/products/rainbow-unicorn-slides.jpg', '1,2,3,4,5', 80, 1, 1),
(3, 'Teddy Bear Cozy Boots', 'teddy-bear-cozy-boots', 'Warm hugs for tiny feet. These boot-style slippers feature an adorable teddy bear design with ultra-soft plush lining. The reinforced sole provides support for growing feet while keeping them toasty warm.', 1299.00, NULL, 'images/products/teddy-bear-cozy-boots.jpg', '1,2,3,4,5', 55, 0, 1),

-- Unisex Slippers
(4, 'Minimalist Cork Slides', 'minimalist-cork-slides', 'Scandinavian-inspired simplicity meets sustainable design. These cork-soled slides feature a clean, gender-neutral aesthetic with superior arch support. The natural cork footbed molds to your feet over time for a custom fit.', 1999.00, 1599.00, 'images/products/minimalist-cork-slides.jpg', '5,6,7,8,9,10,11', 70, 1, 1),
(4, 'Japanese Zen House Shoes', 'japanese-zen-house-shoes', 'Inspired by traditional Japanese craftsmanship, these house shoes feature a woven cotton upper and natural jute sole. The open-back design allows your feet to breathe while the cushioned insole provides gentle support.', 1499.00, NULL, 'images/products/japanese-zen-house-shoes.jpg', '5,6,7,8,9,10', 50, 0, 0),

-- Luxury Collection
(5, 'Italian Calfskin Loafers', 'italian-calfskin-loafers', 'The pinnacle of luxury footwear. Hand-crafted in Italy from the finest calfskin leather, these loafer-style slippers feature Goodyear welt construction and a silk-lined interior. Each pair comes in a premium gift box.', 8999.00, 7499.00, 'images/products/italian-calfskin-loafers.jpg', '6,7,8,9,10,11', 15, 1, 1),
(5, 'Sheepskin Shearling Slides', 'sheepskin-shearling-slides', 'Wrapped in genuine Australian sheepskin with natural shearling lining. These slides offer unmatched warmth and comfort. The temperature-regulating properties of natural sheepskin keep feet comfortable in any season.', 6499.00, NULL, 'images/products/sheepskin-shearling-slides.jpg', '5,6,7,8,9,10,11', 20, 1, 0),
(5, 'Silk Brocade Palace Slippers', 'silk-brocade-palace-slippers', 'Fit for royalty. These exquisite slippers are crafted from hand-woven silk brocade with gold thread accents. The leather sole and padded insole provide comfort befitting their majestic appearance. A true collector piece.', 12999.00, 9999.00, 'images/products/silk-brocade-palace-slippers.jpg', '6,7,8,9,10', 10, 0, 1);
