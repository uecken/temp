-- ============================================================================
-- RFID在庫管理システム テーブル作成SQL
-- ============================================================================
-- バージョン: v2.0
-- 作成日: 2025-01-XX
-- 文字セット: utf8mb4
-- 照合順序: utf8mb4_unicode_ci
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- 1. 商品マスタテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `products` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT '商品ID（主キー）',
    `sku` VARCHAR(32) NOT NULL COMMENT 'SKUコード（一意）',
    `jan_code` VARCHAR(32) DEFAULT NULL COMMENT 'JANコード',
    `name` VARCHAR(128) NOT NULL COMMENT '商品名',
    `description` VARCHAR(256) DEFAULT NULL COMMENT '商品説明',
    `price` DECIMAL(10, 2) DEFAULT NULL COMMENT '単価',
    `category` VARCHAR(32) DEFAULT NULL COMMENT 'カテゴリ',
    `supplier` VARCHAR(64) DEFAULT NULL COMMENT '仕入先',
    `min_stock` INT DEFAULT NULL COMMENT '最低在庫数',
    `max_stock` INT DEFAULT NULL COMMENT '最大在庫数',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '有効フラグ',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時',
    `updated_at` DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新日時',
    PRIMARY KEY (`id`),
    UNIQUE KEY `idx_sku_unique` (`sku`),
    KEY `idx_jan_code` (`jan_code`),
    KEY `idx_category` (`category`),
    KEY `idx_is_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='商品マスタテーブル';

-- ----------------------------------------------------------------------------
-- 2. 倉庫マスタテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `warehouses` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT '倉庫ID（主キー）',
    `name` VARCHAR(64) NOT NULL COMMENT '倉庫名',
    `address` VARCHAR(128) DEFAULT NULL COMMENT '住所',
    `phone` VARCHAR(32) DEFAULT NULL COMMENT '電話番号',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '有効フラグ',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時',
    PRIMARY KEY (`id`),
    KEY `idx_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='倉庫マスタテーブル';

-- ----------------------------------------------------------------------------
-- 3. ロケーションマスタテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `locations` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'ロケーションID（主キー）',
    `warehouse_id` INT NOT NULL COMMENT '倉庫ID（外部キー）',
    `code` VARCHAR(32) NOT NULL COMMENT 'ロケーションコード（一意）',
    `description` VARCHAR(128) DEFAULT NULL COMMENT '説明',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '有効フラグ',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時',
    PRIMARY KEY (`id`),
    UNIQUE KEY `idx_code_unique` (`code`),
    KEY `idx_warehouse_id` (`warehouse_id`),
    CONSTRAINT `fk_locations_warehouse` FOREIGN KEY (`warehouse_id`) 
        REFERENCES `warehouses` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ロケーションマスタテーブル';

-- ----------------------------------------------------------------------------
-- 4. RFIDタグマスタテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `rfid_tags` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'タグID（主キー）',
    `product_id` INT NOT NULL COMMENT '商品ID（外部キー）',
    `epc_id` VARCHAR(96) NOT NULL COMMENT 'EPC ID（一意）',
    `tag_type` VARCHAR(32) DEFAULT NULL COMMENT 'タグタイプ',
    `tag_date` DATETIME DEFAULT NULL COMMENT 'タグ発行日',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '有効フラグ',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時',
    `last_scan_at` DATETIME DEFAULT NULL COMMENT '最終スキャン日時',
    PRIMARY KEY (`id`),
    UNIQUE KEY `idx_epc_unique` (`epc_id`),
    KEY `idx_product_id` (`product_id`),
    KEY `idx_last_scan_at` (`last_scan_at`),
    KEY `idx_is_active` (`is_active`),
    CONSTRAINT `fk_rfid_tags_product` FOREIGN KEY (`product_id`) 
        REFERENCES `products` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='RFIDタグマスタテーブル';

-- ----------------------------------------------------------------------------
-- 5. 在庫明細テーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `inventory_items` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT '在庫ID（主キー）',
    `product_id` INT NOT NULL COMMENT '商品ID（外部キー）',
    `location_id` INT NOT NULL COMMENT 'ロケーションID（外部キー）',
    `rfid_tag_id` INT DEFAULT NULL COMMENT 'RFIDタグID（外部キー、一意）',
    `quantity` INT NOT NULL DEFAULT 0 COMMENT '在庫数量',
    `lot_number` VARCHAR(32) DEFAULT NULL COMMENT 'ロット番号',
    `expiry_date` DATE DEFAULT NULL COMMENT '有効期限',
    `received_at` DATETIME DEFAULT NULL COMMENT '入荷日時',
    `last_updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '最終更新日時',
    PRIMARY KEY (`id`),
    UNIQUE KEY `idx_rfid_tag_unique` (`rfid_tag_id`),
    KEY `idx_product_id` (`product_id`),
    KEY `idx_location_id` (`location_id`),
    KEY `idx_lot_number` (`lot_number`),
    KEY `idx_expiry_date` (`expiry_date`),
    CONSTRAINT `fk_inventory_items_product` FOREIGN KEY (`product_id`) 
        REFERENCES `products` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_inventory_items_location` FOREIGN KEY (`location_id`) 
        REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_inventory_items_rfid_tag` FOREIGN KEY (`rfid_tag_id`) 
        REFERENCES `rfid_tags` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='在庫明細テーブル';

-- ----------------------------------------------------------------------------
-- 6. ユーザーマスタテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'ユーザーID（主キー）',
    `username` VARCHAR(64) NOT NULL COMMENT 'ユーザー名（一意）',
    `email` VARCHAR(128) DEFAULT NULL COMMENT 'メールアドレス',
    `full_name` VARCHAR(64) DEFAULT NULL COMMENT '氏名',
    `role` VARCHAR(16) NOT NULL DEFAULT 'OPERATOR' COMMENT '権限（ADMIN/OPERATOR/VIEWER）',
    `device_name` VARCHAR(64) DEFAULT NULL COMMENT 'デフォルト端末名',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '有効フラグ',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登録日時',
    `last_login_at` DATETIME DEFAULT NULL COMMENT '最終ログイン日時',
    PRIMARY KEY (`id`),
    UNIQUE KEY `idx_username_unique` (`username`),
    KEY `idx_email` (`email`),
    KEY `idx_role` (`role`),
    KEY `idx_is_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='ユーザーマスタテーブル';

-- ----------------------------------------------------------------------------
-- 7. 入出庫トランザクションテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `inventory_transactions` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'トランザクションID（主キー）',
    `inventory_item_id` INT NOT NULL COMMENT '在庫ID（外部キー）',
    `user_id` INT NOT NULL COMMENT 'ユーザーID（外部キー）',
    `transaction_type` VARCHAR(16) NOT NULL COMMENT '取引種別（IN/OUT/MOVE/ADJUST）',
    `quantity_change` INT NOT NULL COMMENT '数量変動（+/-）',
    `quantity_after` INT NOT NULL COMMENT '変動後の数量',
    `notes` VARCHAR(128) DEFAULT NULL COMMENT '備考',
    `transaction_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '取引日時',
    PRIMARY KEY (`id`),
    KEY `idx_inventory_item_id` (`inventory_item_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_transaction_type` (`transaction_type`),
    KEY `idx_transaction_at` (`transaction_at`),
    CONSTRAINT `fk_transactions_inventory_item` FOREIGN KEY (`inventory_item_id`) 
        REFERENCES `inventory_items` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_transactions_user` FOREIGN KEY (`user_id`) 
        REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='入出庫トランザクションテーブル';

-- ----------------------------------------------------------------------------
-- 8. スキャンログテーブル
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `scan_logs` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'ログID（主キー）',
    `rfid_tag_id` INT NOT NULL COMMENT 'RFIDタグID（外部キー）',
    `location_id` INT DEFAULT NULL COMMENT 'スキャン場所ID（外部キー）',
    `user_id` INT DEFAULT NULL COMMENT 'ユーザーID（外部キー）',
    `device_name` VARCHAR(64) DEFAULT NULL COMMENT '端末名',
    `rssi` FLOAT DEFAULT NULL COMMENT '受信信号強度（dBm）',
    `scan_type` VARCHAR(32) DEFAULT NULL COMMENT 'スキャン種別',
    `scanned_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'スキャン日時',
    PRIMARY KEY (`id`),
    KEY `idx_rfid_tag_id` (`rfid_tag_id`),
    KEY `idx_location_id` (`location_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_device_name` (`device_name`),
    KEY `idx_scanned_at` (`scanned_at`),
    CONSTRAINT `fk_scan_logs_rfid_tag` FOREIGN KEY (`rfid_tag_id`) 
        REFERENCES `rfid_tags` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_scan_logs_location` FOREIGN KEY (`location_id`) 
        REFERENCES `locations` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_scan_logs_user` FOREIGN KEY (`user_id`) 
        REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='スキャンログテーブル';

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 初期データの投入（オプション）
-- ============================================================================

-- サンプル管理者ユーザー（パスワードは適宜変更してください）
-- INSERT INTO `users` (`username`, `full_name`, `role`) VALUES 
-- ('admin', 'システム管理者', 'ADMIN');

-- サンプル倉庫
-- INSERT INTO `warehouses` (`name`, `address`) VALUES 
-- ('本社倉庫', '東京都千代田区1-1-1');

-- サンプルロケーション
-- INSERT INTO `locations` (`warehouse_id`, `code`, `description`) VALUES 
-- (1, 'A-01-01', 'エリアA セクション01 棚01');

-- ============================================================================
-- ビュー作成例
-- ============================================================================

-- 在庫一覧ビュー
CREATE OR REPLACE VIEW `v_inventory_summary` AS
SELECT 
    i.id,
    p.sku,
    p.name as product_name,
    w.name as warehouse_name,
    l.code as location_code,
    t.epc_id,
    i.quantity,
    i.lot_number,
    i.expiry_date,
    i.last_updated_at
FROM inventory_items i
INNER JOIN products p ON i.product_id = p.id
INNER JOIN locations l ON i.location_id = l.id
INNER JOIN warehouses w ON l.warehouse_id = w.id
LEFT JOIN rfid_tags t ON i.rfid_tag_id = t.id
WHERE p.is_active = 1 AND w.is_active = 1 AND l.is_active = 1;

-- ============================================================================
-- ストアドプロシージャ例（在庫不足商品の検索）
-- ============================================================================

DELIMITER //

CREATE PROCEDURE `sp_get_low_stock_items`()
BEGIN
    SELECT 
        p.id,
        p.sku,
        p.name,
        p.min_stock,
        COALESCE(SUM(i.quantity), 0) as current_stock
    FROM products p
    LEFT JOIN inventory_items i ON p.id = i.product_id
    WHERE p.is_active = 1
    GROUP BY p.id
    HAVING current_stock < p.min_stock
    ORDER BY current_stock ASC;
END //

DELIMITER ;

-- ============================================================================
-- トリガー例（在庫更新時の自動更新）
-- ============================================================================

DELIMITER //

CREATE TRIGGER `trg_update_rfid_tag_last_scan`
AFTER INSERT ON `scan_logs`
FOR EACH ROW
BEGIN
    UPDATE rfid_tags 
    SET last_scan_at = NEW.scanned_at 
    WHERE id = NEW.rfid_tag_id;
END //

DELIMITER ;

