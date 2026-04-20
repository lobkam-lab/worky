-- ============================================================
--  PLATEFORME MICRO-SERVICES — BASE DE DONNÉES COMPLÈTE
--  Compatible MySQL 8.0+
-- ============================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET time_zone = '+00:00';

CREATE DATABASE IF NOT EXISTS `marketplace_db`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE `marketplace_db`;

-- ============================================================
-- TABLE : PARAMÈTRES GLOBAUX
-- ============================================================
CREATE TABLE `settings` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `setting_key`  VARCHAR(100) NOT NULL UNIQUE,
  `setting_value` TEXT NOT NULL,
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO `settings` (`setting_key`, `setting_value`) VALUES
('site_name',           'MicroPro'),
('site_logo',           'assets/logo.png'),
('commission_rate',     '20'),          -- % de commission par défaut
('commission_min',      '1.00'),        -- min $ par transaction
('default_currency',    'USD'),
('default_language',    'fr'),
('maintenance_mode',    '0'),
('registration_open',   '1'),
('featured_limit',      '8'),
('max_images_service',  '5'),
('site_email',          'admin@micropro.com'),
('smtp_host',           'smtp.example.com'),
('smtp_port',           '587'),
('smtp_user',           ''),
('smtp_pass',           '');

-- ============================================================
-- TABLE : DEVISES
-- ============================================================
CREATE TABLE `currencies` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `code`        CHAR(3) NOT NULL UNIQUE,
  `name_fr`     VARCHAR(80),
  `name_en`     VARCHAR(80),
  `name_ar`     VARCHAR(80),
  `name_tr`     VARCHAR(80),
  `symbol`      VARCHAR(10) NOT NULL,
  `rate_to_usd` DECIMAL(18,6) NOT NULL DEFAULT 1.000000,
  `is_active`   TINYINT(1) DEFAULT 1,
  `position`    SMALLINT DEFAULT 0
) ENGINE=InnoDB;

INSERT INTO `currencies` (`code`,`name_fr`,`name_en`,`name_ar`,`name_tr`,`symbol`,`rate_to_usd`,`position`) VALUES
('USD','Dollar américain','US Dollar','دولار أمريكي','Amerikan Doları','$',1.000000,1),
('EUR','Euro','Euro','يورو','Euro','€',0.920000,2),
('TND','Dinar tunisien','Tunisian Dinar','دينار تونسي','Tunus Dinarı','DT',3.080000,3),
('TRY','Livre turque','Turkish Lira','ليرة تركية','Türk Lirası','₺',32.500000,4),
('KWD','Dinar koweïtien','Kuwaiti Dinar','دينار كويتي','Kuveyt Dinarı','KD',0.308000,5),
('SAR','Riyal saoudien','Saudi Riyal','ريال سعودي','Suudi Riyali','SR',3.750000,6),
('MAD','Dirham marocain','Moroccan Dirham','درهم مغربي','Fas Dirhemi','MAD',10.100000,7),
('GBP','Livre sterling','British Pound','جنيه إسترليني','İngiliz Sterlini','£',0.793000,8),
('DZD','Dinar algérien','Algerian Dinar','دينار جزائري','Cezayir Dinarı','DA',134.800000,9),
('AED','Dirham émirien','UAE Dirham','درهم إماراتي','BAE Dirhemi','AED',3.673000,10);

-- ============================================================
-- TABLE : LANGUES
-- ============================================================
CREATE TABLE `languages` (
  `id`        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `code`      VARCHAR(5) NOT NULL UNIQUE,
  `name`      VARCHAR(50) NOT NULL,
  `native`    VARCHAR(50) NOT NULL,
  `flag`      VARCHAR(10) NOT NULL,
  `rtl`       TINYINT(1) DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `position`  SMALLINT DEFAULT 0
) ENGINE=InnoDB;

INSERT INTO `languages` VALUES
(1,'fr','Français','Français','🇫🇷',0,1,1),
(2,'en','English','English','🇬🇧',0,1,2),
(3,'ar','Arabic','العربية','🇸🇦',1,1,3),
(4,'tr','Turkish','Türkçe','🇹🇷',0,1,4);

-- ============================================================
-- TABLE : CATÉGORIES DE SERVICES
-- ============================================================
CREATE TABLE `categories` (
  `id`         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `slug`       VARCHAR(80) NOT NULL UNIQUE,
  `icon`       VARCHAR(50) DEFAULT '🛠️',
  `color`      VARCHAR(20) DEFAULT '#6366f1',
  `parent_id`  INT UNSIGNED DEFAULT NULL,
  `position`   SMALLINT DEFAULT 0,
  `is_active`  TINYINT(1) DEFAULT 1,
  FOREIGN KEY (`parent_id`) REFERENCES `categories`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE `category_translations` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `category_id` INT UNSIGNED NOT NULL,
  `lang`        VARCHAR(5) NOT NULL,
  `name`        VARCHAR(120) NOT NULL,
  `description` TEXT,
  UNIQUE KEY `cat_lang` (`category_id`,`lang`),
  FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO `categories` (`id`,`slug`,`icon`,`color`,`parent_id`,`position`) VALUES
(1,'design-graphique','🎨','#f59e0b',NULL,1),
(2,'developpement-web','💻','#6366f1',NULL,2),
(3,'marketing-digital','📣','#10b981',NULL,3),
(4,'redaction-traduction','✍️','#3b82f6',NULL,4),
(5,'video-animation','🎬','#ec4899',NULL,5),
(6,'audio-musique','🎵','#8b5cf6',NULL,6),
(7,'seo-referencement','🔍','#f97316',NULL,7),
(8,'formation-coaching','🎓','#14b8a6',NULL,8),
(9,'data-ia','🤖','#64748b',NULL,9),
(10,'ecommerce','🛒','#ef4444',NULL,10),
(11,'logo-identite','🖼️','#fbbf24',1,1),
(12,'ui-ux','📱','#a78bfa',1,2),
(13,'wordpress','🔵','#818cf8',2,1),
(14,'applications-mobiles','📲','#34d399',2,2),
(15,'reseaux-sociaux','📲','#fb7185',3,1);

INSERT INTO `category_translations` (`category_id`,`lang`,`name`,`description`) VALUES
(1,'fr','Design Graphique','Logos, affiches, identité visuelle'),
(1,'en','Graphic Design','Logos, posters, visual identity'),
(1,'ar','التصميم الجرافيكي','الشعارات والملصقات والهوية المرئية'),
(1,'tr','Grafik Tasarım','Logolar, posterler, görsel kimlik'),
(2,'fr','Développement Web','Sites, applications, API'),
(2,'en','Web Development','Websites, apps, APIs'),
(2,'ar','تطوير الويب','المواقع والتطبيقات وواجهات برمجة التطبيقات'),
(2,'tr','Web Geliştirme','Web siteleri, uygulamalar, API''ler'),
(3,'fr','Marketing Digital','SEO, publicité, croissance'),
(3,'en','Digital Marketing','SEO, ads, growth hacking'),
(3,'ar','التسويق الرقمي','SEO والإعلانات والنمو'),
(3,'tr','Dijital Pazarlama','SEO, reklamlar, büyüme'),
(4,'fr','Rédaction & Traduction','Contenu, articles, traductions'),
(4,'en','Writing & Translation','Content, articles, translations'),
(4,'ar','الكتابة والترجمة','المحتوى والمقالات والترجمات'),
(4,'tr','Yazarlık & Çeviri','İçerik, makaleler, çeviriler'),
(5,'fr','Vidéo & Animation','Montage, motion design, 3D'),
(5,'en','Video & Animation','Editing, motion design, 3D'),
(5,'ar','الفيديو والرسوم','المونتاج وموشن جرافيك وثلاثي الأبعاد'),
(5,'tr','Video & Animasyon','Düzenleme, motion design, 3D'),
(6,'fr','Audio & Musique','Voix off, jingles, podcast'),
(6,'en','Audio & Music','Voiceover, jingles, podcast'),
(6,'ar','الصوت والموسيقى','الصوت والجينغل والبودكاست'),
(6,'tr','Ses & Müzik','Seslendirme, jingle, podcast'),
(7,'fr','SEO & Référencement','Optimisation moteurs de recherche'),
(7,'en','SEO & Search','Search engine optimization'),
(7,'ar','تحسين محركات البحث','تحسين محركات البحث'),
(7,'tr','SEO & Arama','Arama motoru optimizasyonu'),
(8,'fr','Formation & Coaching','Cours, mentorat, e-learning'),
(8,'en','Training & Coaching','Courses, mentoring, e-learning'),
(8,'ar','التدريب والتوجيه','الدورات والإرشاد والتعلم الإلكتروني'),
(8,'tr','Eğitim & Koçluk','Kurslar, mentorluk, e-öğrenme'),
(9,'fr','Data & Intelligence Artificielle','Analyse, ML, automatisation'),
(9,'en','Data & AI','Analysis, ML, automation'),
(9,'ar','البيانات والذكاء الاصطناعي','التحليل والتعلم الآلي والأتمتة'),
(9,'tr','Veri & Yapay Zeka','Analiz, ML, otomasyon'),
(10,'fr','E-commerce','Boutiques en ligne, dropshipping'),
(10,'en','E-commerce','Online stores, dropshipping'),
(10,'ar','التجارة الإلكترونية','المتاجر الإلكترونية والدروبشيبينج'),
(10,'tr','E-ticaret','Çevrimiçi mağazalar, dropshipping');

-- ============================================================
-- TABLE : UTILISATEURS
-- ============================================================
CREATE TABLE `users` (
  `id`               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `uuid`             CHAR(36) NOT NULL UNIQUE,
  `username`         VARCHAR(50) NOT NULL UNIQUE,
  `email`            VARCHAR(180) NOT NULL UNIQUE,
  `password_hash`    VARCHAR(255) NOT NULL,
  `role`             ENUM('admin','seller','buyer','both') DEFAULT 'buyer',
  `first_name`       VARCHAR(80),
  `last_name`        VARCHAR(80),
  `avatar`           VARCHAR(255),
  `bio`              TEXT,
  `country`          CHAR(2) DEFAULT 'TN',
  `preferred_lang`   VARCHAR(5) DEFAULT 'fr',
  `preferred_currency` CHAR(3) DEFAULT 'USD',
  `balance`          DECIMAL(14,4) DEFAULT 0.0000,
  `pending_balance`  DECIMAL(14,4) DEFAULT 0.0000,
  `total_earned`     DECIMAL(14,4) DEFAULT 0.0000,
  `total_spent`      DECIMAL(14,4) DEFAULT 0.0000,
  `rating_avg`       DECIMAL(3,2) DEFAULT 0.00,
  `reviews_count`    INT UNSIGNED DEFAULT 0,
  `orders_sold`      INT UNSIGNED DEFAULT 0,
  `orders_bought`    INT UNSIGNED DEFAULT 0,
  `is_verified`      TINYINT(1) DEFAULT 0,
  `is_pro`           TINYINT(1) DEFAULT 0,
  `is_active`        TINYINT(1) DEFAULT 1,
  `is_banned`        TINYINT(1) DEFAULT 0,
  `ban_reason`       VARCHAR(255),
  `email_verified_at` TIMESTAMP NULL,
  `last_login`       TIMESTAMP NULL,
  `created_at`       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_role` (`role`),
  INDEX `idx_country` (`country`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB;

-- Admin par défaut (mot de passe: Admin@2024)
INSERT INTO `users` (`uuid`,`username`,`email`,`password_hash`,`role`,`first_name`,`last_name`,`is_verified`,`is_active`,`email_verified_at`) VALUES
(UUID(),'admin','admin@micropro.com','$2y$12$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','admin','Super','Admin',1,1,NOW());

-- ============================================================
-- TABLE : COMPÉTENCES VENDEURS
-- ============================================================
CREATE TABLE `seller_skills` (
  `id`      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT UNSIGNED NOT NULL,
  `skill`   VARCHAR(80) NOT NULL,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : SERVICES (GIGS)
-- ============================================================
CREATE TABLE `services` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `uuid`         CHAR(36) NOT NULL UNIQUE,
  `seller_id`    INT UNSIGNED NOT NULL,
  `category_id`  INT UNSIGNED NOT NULL,
  `slug`         VARCHAR(200) NOT NULL UNIQUE,
  `status`       ENUM('draft','pending','active','paused','rejected') DEFAULT 'pending',
  `price_usd`    DECIMAL(10,2) NOT NULL DEFAULT 5.00,
  `price_basic`  DECIMAL(10,2) NOT NULL DEFAULT 5.00,
  `price_standard` DECIMAL(10,2),
  `price_premium`  DECIMAL(10,2),
  `delivery_days_basic`    SMALLINT DEFAULT 3,
  `delivery_days_standard` SMALLINT,
  `delivery_days_premium`  SMALLINT,
  `revisions_basic`    SMALLINT DEFAULT 1,
  `revisions_standard` SMALLINT,
  `revisions_premium`  SMALLINT,
  `thumbnail`     VARCHAR(255),
  `gallery`       JSON,
  `tags`          JSON,
  `views`         INT UNSIGNED DEFAULT 0,
  `favorites`     INT UNSIGNED DEFAULT 0,
  `orders_count`  INT UNSIGNED DEFAULT 0,
  `rating_avg`    DECIMAL(3,2) DEFAULT 0.00,
  `reviews_count` INT UNSIGNED DEFAULT 0,
  `is_featured`   TINYINT(1) DEFAULT 0,
  `featured_until` DATE,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`seller_id`)   REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`),
  INDEX `idx_status`   (`status`),
  INDEX `idx_featured` (`is_featured`),
  INDEX `idx_price`    (`price_usd`),
  INDEX `idx_seller`   (`seller_id`)
) ENGINE=InnoDB;

CREATE TABLE `service_translations` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `service_id`  INT UNSIGNED NOT NULL,
  `lang`        VARCHAR(5) NOT NULL,
  `title`       VARCHAR(200) NOT NULL,
  `description` TEXT,
  `basic_name`    VARCHAR(80),
  `standard_name` VARCHAR(80),
  `premium_name`  VARCHAR(80),
  `basic_desc`    TEXT,
  `standard_desc` TEXT,
  `premium_desc`  TEXT,
  UNIQUE KEY `svc_lang` (`service_id`,`lang`),
  FOREIGN KEY (`service_id`) REFERENCES `services`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : COMMANDES
-- ============================================================
CREATE TABLE `orders` (
  `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `order_ref`       VARCHAR(20) NOT NULL UNIQUE,
  `service_id`      INT UNSIGNED NOT NULL,
  `seller_id`       INT UNSIGNED NOT NULL,
  `buyer_id`        INT UNSIGNED NOT NULL,
  `package_type`    ENUM('basic','standard','premium') DEFAULT 'basic',
  `price_usd`       DECIMAL(10,2) NOT NULL,
  `price_paid`      DECIMAL(10,2) NOT NULL,
  `currency_paid`   CHAR(3) DEFAULT 'USD',
  `commission_rate` DECIMAL(5,2) NOT NULL,
  `commission_amt`  DECIMAL(10,2) NOT NULL,
  `seller_receives` DECIMAL(10,2) NOT NULL,
  `status`          ENUM('pending','paid','in_progress','delivered','revision','completed','cancelled','disputed','refunded') DEFAULT 'pending',
  `delivery_days`   SMALLINT NOT NULL DEFAULT 3,
  `deadline_at`     TIMESTAMP NULL,
  `delivered_at`    TIMESTAMP NULL,
  `completed_at`    TIMESTAMP NULL,
  `cancelled_at`    TIMESTAMP NULL,
  `cancel_reason`   VARCHAR(255),
  `revision_count`  SMALLINT DEFAULT 0,
  `requirements`    TEXT,
  `delivery_files`  JSON,
  `buyer_note`      TEXT,
  `created_at`      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at`      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`service_id`) REFERENCES `services`(`id`),
  FOREIGN KEY (`seller_id`)  REFERENCES `users`(`id`),
  FOREIGN KEY (`buyer_id`)   REFERENCES `users`(`id`),
  INDEX `idx_status`  (`status`),
  INDEX `idx_seller`  (`seller_id`),
  INDEX `idx_buyer`   (`buyer_id`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : TRANSACTIONS FINANCIÈRES
-- ============================================================
CREATE TABLE `transactions` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `tx_ref`       VARCHAR(30) NOT NULL UNIQUE,
  `order_id`     INT UNSIGNED,
  `user_id`      INT UNSIGNED NOT NULL,
  `type`         ENUM('deposit','withdrawal','commission','refund','bonus','fee') NOT NULL,
  `amount_usd`   DECIMAL(14,4) NOT NULL,
  `amount_local` DECIMAL(14,4),
  `currency`     CHAR(3) DEFAULT 'USD',
  `rate_used`    DECIMAL(18,6) DEFAULT 1.000000,
  `payment_method` ENUM('stripe','paypal','bank_transfer','crypto','manual') DEFAULT 'stripe',
  `payment_ref`  VARCHAR(255),
  `status`       ENUM('pending','completed','failed','refunded') DEFAULT 'pending',
  `note`         TEXT,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`user_id`)  REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_user`    (`user_id`),
  INDEX `idx_type`    (`type`),
  INDEX `idx_status`  (`status`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : AVIS & NOTATIONS
-- ============================================================
CREATE TABLE `reviews` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `order_id`    INT UNSIGNED NOT NULL UNIQUE,
  `service_id`  INT UNSIGNED NOT NULL,
  `reviewer_id` INT UNSIGNED NOT NULL,
  `seller_id`   INT UNSIGNED NOT NULL,
  `rating`      TINYINT UNSIGNED NOT NULL CHECK (`rating` BETWEEN 1 AND 5),
  `comment`     TEXT,
  `seller_reply` TEXT,
  `is_visible`  TINYINT(1) DEFAULT 1,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`order_id`)    REFERENCES `orders`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`service_id`)  REFERENCES `services`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`reviewer_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`seller_id`)   REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_service` (`service_id`),
  INDEX `idx_seller`  (`seller_id`)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : MESSAGERIE
-- ============================================================
CREATE TABLE `conversations` (
  `id`         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `order_id`   INT UNSIGNED,
  `user1_id`   INT UNSIGNED NOT NULL,
  `user2_id`   INT UNSIGNED NOT NULL,
  `last_msg`   TEXT,
  `last_msg_at` TIMESTAMP NULL,
  `unread_u1`  INT UNSIGNED DEFAULT 0,
  `unread_u2`  INT UNSIGNED DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`user1_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`user2_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `messages` (
  `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `conversation_id` INT UNSIGNED NOT NULL,
  `sender_id`       INT UNSIGNED NOT NULL,
  `content`         TEXT,
  `attachments`     JSON,
  `is_read`         TINYINT(1) DEFAULT 0,
  `created_at`      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`conversation_id`) REFERENCES `conversations`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`sender_id`)       REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : FAVORIS
-- ============================================================
CREATE TABLE `favorites` (
  `id`         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id`    INT UNSIGNED NOT NULL,
  `service_id` INT UNSIGNED NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `fav_unique` (`user_id`,`service_id`),
  FOREIGN KEY (`user_id`)    REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`service_id`) REFERENCES `services`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : SIGNALEMENTS
-- ============================================================
CREATE TABLE `reports` (
  `id`          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `reporter_id` INT UNSIGNED NOT NULL,
  `target_type` ENUM('service','user','review','message') NOT NULL,
  `target_id`   INT UNSIGNED NOT NULL,
  `reason`      VARCHAR(100) NOT NULL,
  `description` TEXT,
  `status`      ENUM('pending','reviewed','resolved','dismissed') DEFAULT 'pending',
  `admin_note`  TEXT,
  `created_at`  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`reporter_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_status` (`status`)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : JOURNAL ADMIN
-- ============================================================
CREATE TABLE `admin_logs` (
  `id`         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `admin_id`   INT UNSIGNED NOT NULL,
  `action`     VARCHAR(100) NOT NULL,
  `target`     VARCHAR(100),
  `target_id`  INT UNSIGNED,
  `details`    JSON,
  `ip`         VARCHAR(45),
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`admin_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_action`  (`action`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE : CODES PROMO
-- ============================================================
CREATE TABLE `promo_codes` (
  `id`           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `code`         VARCHAR(30) NOT NULL UNIQUE,
  `type`         ENUM('percent','fixed') DEFAULT 'percent',
  `value`        DECIMAL(10,2) NOT NULL,
  `min_order`    DECIMAL(10,2) DEFAULT 0,
  `max_uses`     INT UNSIGNED DEFAULT 100,
  `used_count`   INT UNSIGNED DEFAULT 0,
  `user_id`      INT UNSIGNED,             -- NULL = pour tous
  `valid_from`   DATE NOT NULL,
  `valid_until`  DATE NOT NULL,
  `is_active`    TINYINT(1) DEFAULT 1,
  `created_at`   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================================
-- VUES UTILES
-- ============================================================
CREATE OR REPLACE VIEW `v_services_full` AS
SELECT
  s.id, s.uuid, s.slug, s.status, s.price_usd,
  s.thumbnail, s.views, s.favorites, s.orders_count,
  s.rating_avg, s.reviews_count, s.is_featured, s.created_at,
  u.username AS seller_username, u.avatar AS seller_avatar,
  u.rating_avg AS seller_rating, u.orders_sold AS seller_sales,
  u.is_verified AS seller_verified, u.is_pro AS seller_pro,
  c.slug AS category_slug, c.icon AS category_icon, c.color AS category_color
FROM `services` s
JOIN `users` u ON u.id = s.seller_id
JOIN `categories` c ON c.id = s.category_id;

CREATE OR REPLACE VIEW `v_admin_stats` AS
SELECT
  (SELECT COUNT(*) FROM `users` WHERE role != 'admin') AS total_users,
  (SELECT COUNT(*) FROM `users` WHERE role IN ('seller','both')) AS total_sellers,
  (SELECT COUNT(*) FROM `services` WHERE status = 'active') AS active_services,
  (SELECT COUNT(*) FROM `orders`) AS total_orders,
  (SELECT COUNT(*) FROM `orders` WHERE status = 'completed') AS completed_orders,
  (SELECT COALESCE(SUM(commission_amt),0) FROM `transactions` WHERE type='commission' AND status='completed') AS total_commission,
  (SELECT COUNT(*) FROM `services` WHERE status = 'pending') AS pending_services,
  (SELECT COUNT(*) FROM `reports` WHERE status = 'pending') AS pending_reports;

-- ============================================================
-- TRIGGERS : AUTO CALCUL COMMISSION
-- ============================================================
DELIMITER $$

CREATE TRIGGER `trg_order_commission` BEFORE INSERT ON `orders`
FOR EACH ROW
BEGIN
  DECLARE v_rate DECIMAL(5,2);
  SELECT CAST(setting_value AS DECIMAL(5,2)) INTO v_rate
  FROM `settings` WHERE setting_key = 'commission_rate' LIMIT 1;
  SET NEW.commission_rate  = v_rate;
  SET NEW.commission_amt   = ROUND(NEW.price_usd * v_rate / 100, 2);
  SET NEW.seller_receives  = NEW.price_usd - NEW.commission_amt;
END$$

CREATE TRIGGER `trg_order_ref` BEFORE INSERT ON `orders`
FOR EACH ROW
BEGIN
  SET NEW.order_ref = CONCAT('ORD-', LPAD(FLOOR(RAND()*9999999), 7, '0'));
END$$

CREATE TRIGGER `trg_tx_ref` BEFORE INSERT ON `transactions`
FOR EACH ROW
BEGIN
  SET NEW.tx_ref = CONCAT('TX-', DATE_FORMAT(NOW(),'%Y%m%d'), '-', LPAD(FLOOR(RAND()*99999), 5, '0'));
END$$

DELIMITER ;

-- ============================================================
-- DONNÉES DE DÉMO (services exemples)
-- ============================================================
INSERT INTO `users` (`uuid`,`username`,`email`,`password_hash`,`role`,`first_name`,`last_name`,`country`,`is_verified`,`rating_avg`,`orders_sold`,`email_verified_at`) VALUES
(UUID(),'amine_dev','amine@example.com','$2y$12$hash1','seller','Amine','Trabelsi','TN',1,4.90,127,NOW()),
(UUID(),'sara_design','sara@example.com','$2y$12$hash2','both','Sara','Benali','MA',1,4.75,89,NOW()),
(UUID(),'karim_seo','karim@example.com','$2y$12$hash3','seller','Karim','Yılmaz','TR',1,4.60,45,NOW()),
(UUID(),'buyer_test','buyer@example.com','$2y$12$hash4','buyer','Ahmed','Khalil','KW',1,0.00,0,NOW());
