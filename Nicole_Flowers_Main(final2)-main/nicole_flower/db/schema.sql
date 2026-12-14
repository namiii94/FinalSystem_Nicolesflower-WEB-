-- Nicole's Flowers & Greens - Database Schema (updated)

CREATE DATABASE IF NOT EXISTS nicole_flower CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE nicole_flower;

-- Users table (customers & owner)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(30),
    address TEXT,
    password VARCHAR(255) NOT NULL,
    role ENUM('customer','owner') DEFAULT 'customer',
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Bouquets / Products table (deleted_at = soft delete)
CREATE TABLE IF NOT EXISTS bouquets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    image VARCHAR(255) DEFAULT 'default-bouquet.jpg',
    category VARCHAR(50) DEFAULT 'bouquet',
    stock INT DEFAULT 0,
    featured TINYINT(1) DEFAULT 0,
    is_new TINYINT(1) DEFAULT 0,
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Orders table (payment_proof = uploaded screenshot filename)
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_number VARCHAR(20) NOT NULL UNIQUE,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    customization DECIMAL(10,2) NOT NULL DEFAULT 0,
    total DECIMAL(10,2) NOT NULL,
    downpayment DECIMAL(10,2) NOT NULL DEFAULT 0,
    payment_status ENUM('pending','paid') DEFAULT 'pending',
    fulfillment_status ENUM('pending','arranging','ready','complete') DEFAULT 'pending',
    status ENUM('pending','processing','completed','cancelled') DEFAULT 'pending',
    payment_method VARCHAR(50) DEFAULT 'cash',
    reference_number VARCHAR(100),
    payment_proof VARCHAR(255) DEFAULT NULL,
    pickup_date DATE,
    pickup_time VARCHAR(50),
    recipient_name VARCHAR(100),
    gift_note TEXT,
    florist_note TEXT,
    shipping_address TEXT,
    phone VARCHAR(30),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Order items table
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    bouquet_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (bouquet_id) REFERENCES bouquets(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Messages / Inbox table. Each row is one message in a customer thread.
CREATE TABLE IF NOT EXISTS messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    order_id INT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    sender ENUM('customer','owner') DEFAULT 'customer',
    subject VARCHAR(200),
    message TEXT NOT NULL,
    is_read TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Settings table (shop settings)
CREATE TABLE IF NOT EXISTS settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    `key` VARCHAR(100) NOT NULL UNIQUE,
    `value` TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Default owner account (password: admin123)
-- Please change the password after the first login.
INSERT INTO users (full_name, email, password, role, status) VALUES
('Nicole', 'nicolesflowersgreens@gmail.com', '$2y$10$K4jAd93IIYIqcKo/DqhRled0S1skL/Pw/Vcay/AWHV8NIGlwdK9iW', 'owner', 'active');

-- Bouquets (current catalog). Images live in assets/images/.
INSERT INTO bouquets (name, description, price, image, category, stock, featured, is_new, status) VALUES
('Lilac Rose Ribbon', 'Dreamy lilac roses, fresh greens & delicate pastel ribbons', 1180.00, 'lilac-rose-ribbon.jpg', 'bouquet', 10, 0, 0, 'active'),
('Blue Rose Navy', 'Dusty blue roses, lush greens & a royal navy bow.', 550.00, 'blue-rose-navy.jpg', 'bouquet', 5, 0, 0, 'active'),
('Sunflower Noir', 'Radiant golden sunflower, delicate fillers & sleek black wrapping', 500.00, 'sunflower-noir.jpg', 'bouquet', 10, 0, 1, 'active'),
('Sunset Rose Noir', 'Passionate red roses, golden sunflowers & elegant dark accents', 2500.00, 'sunset-rose-noir.jpg', 'bouquet', 8, 1, 0, 'active'),
('Red Rose & Statice', 'Deep red roses, delicate white fillers & lush green foliage.', 600.00, 'red-rose-statice.jpg', 'bouquet', 10, 0, 0, 'active'),
('Lily Sunflower Rustic', 'Golden sunflower, elegant white lily & rustic burlap details.', 2000.00, 'lily-sunflower-rustic.jpg', 'bouquet', 8, 0, 0, 'active'),
('Coral Carnation Peach', 'Soft coral carnations, rich greenery & warm peach wrapping', 950.00, 'coral-carnation-peach.jpg', 'bouquet', 10, 0, 1, 'active'),
('White Tulips', 'Pure white tulips, soft greenery & graceful white wrapping.', 300.00, 'white-tulips.jpg', 'bouquet', 5, 0, 0, 'active'),
('Orange Rose Peach Wrap', 'Warm orange roses, soft peach tones & elegant cream wrapping.', 350.00, 'orange-rose-peach-wrap.jpg', 'bouquet', 11, 0, 0, 'active'),
('Red Rose Burlap', 'Classic red roses, delicate fillers & rustic burlap accents.', 1500.00, 'red-rose-burlap.jpg', 'bouquet', 10, 1, 0, 'active'),
('Four Sunflower Noir', 'Golden sunflowers, deep dark centers & dramatic black wrapping.', 1600.00, 'four-sunflower-noir.jpg', 'bouquet', 8, 0, 1, 'active'),
('Pink Rose Red Bow', 'Blush pink roses, fresh greenery & a vibrant red bow.', 450.00, 'pink-rose-red-bow.jpg', 'bouquet', 10, 0, 0, 'active'),
('Fuchsia Rose & Lily', 'Garden rose, ranunculus, sweet pea & jasmine', 1000.00, 'Fuchsia Rose & Lily.jpg', 'signature', 9, 0, 1, 'active'),
('Pink & Blue Rose Burlap', 'Dreamy pink, blue & lavender roses with rustic burlap touches.', 700.00, 'Pink & Blue Rose Burlap.jpg', 'signature', 10, 0, 1, 'active'),
('Red Rose Crimson Bow', 'Romantic red roses, creamy blush accents & a bold crimson bow.', 400.00, 'Red Rose Crimson Bow.jpg', 'signature', 10, 0, 1, 'active'),
('Blush Rose Mauve', 'Soft blush roses, mauve wraps & delicate trailing greens.', 800.00, 'Blush Rose Mauve.jpg', 'signature', 10, 0, 1, 'active');

-- Default shop settings
INSERT INTO settings (`key`, `value`) VALUES
('shop_name', 'Nicole''s Flowers & Greens'),
('shop_phone', '09277937342'),
('shop_email', 'nicolesflowersgreens@gmail.com'),
('shop_address', 'F. Alix Street Brgy 9, Nasugbu, Philippines'),
('shop_open', '10 am – 6 pm'),
('downpayment_percent', '50'),
('payment_gcash', '09277937342'),
('payment_maya', '0912-345-6789'),
('payment_maribank', '09277937342'),
('payment_bank', 'Add account'),
('payment_cash', 'Pay at the shop');
