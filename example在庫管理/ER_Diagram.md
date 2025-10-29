# RFID在庫管理システム ER図（一般的な構成）

## システム概要

本システムは、RFIDタグを使用した一般的な在庫管理システムです。商品マスタ、倉庫・ロケーション、入出庫管理、ユーザー管理などの機能を包含した包括的な設計となっています。

---

## ER図

```mermaid
erDiagram
    products ||--o{ rfid_tags : "1対多（商品に対して複数タグ可）"
    products ||--o{ inventory_items : "1対多"
    warehouses ||--o{ locations : "1対多"
    locations ||--o{ inventory_items : "1対多"
    rfid_tags ||--o{ inventory_items : "1対1"
    rfid_tags ||--o{ scan_logs : "1対多"
    inventory_items ||--o{ inventory_transactions : "1対多"
    users ||--o{ inventory_transactions : "1対多"
    
    products {
        INT id PK "商品ID（主キー）"
        VARCHAR_32 sku "SKUコード（一意）"
        VARCHAR_32 jan_code "JANコード"
        VARCHAR_128 name "商品名"
        VARCHAR_256 description "商品説明"
        DECIMAL price "単価"
        VARCHAR_32 category "カテゴリ"
        VARCHAR_64 supplier "仕入先"
        INT min_stock "最低在庫数"
        INT max_stock "最大在庫数"
        BOOLEAN is_active "有効フラグ"
        DATETIME created_at "登録日時"
        DATETIME updated_at "更新日時"
    }
    
    warehouses {
        INT id PK "倉庫ID（主キー）"
        VARCHAR_64 name "倉庫名"
        VARCHAR_128 address "住所"
        VARCHAR_32 phone "電話番号"
        BOOLEAN is_active "有効フラグ"
        DATETIME created_at "登録日時"
    }
    
    locations {
        INT id PK "ロケーションID（主キー）"
        INT warehouse_id FK "倉庫ID"
        VARCHAR_32 code "ロケーションコード（例：A-01-02）"
        VARCHAR_128 description "説明"
        BOOLEAN is_active "有効フラグ"
        DATETIME created_at "登録日時"
    }
    
    rfid_tags {
        INT id PK "タグID（主キー）"
        INT product_id FK "商品ID"
        VARCHAR_96 epc_id UK "EPC ID（一意制約）"
        VARCHAR_32 tag_type "タグタイプ"
        DATETIME tag_date "タグ発行日"
        BOOLEAN is_active "有効フラグ"
        DATETIME created_at "登録日時"
        DATETIME last_scan_at "最終スキャン日時"
    }
    
    inventory_items {
        INT id PK "在庫ID（主キー）"
        INT product_id FK "商品ID"
        INT location_id FK "ロケーションID"
        INT rfid_tag_id FK "RFIDタグID（一意）"
        INT quantity "在庫数量"
        VARCHAR_32 lot_number "ロット番号"
        DATE expiry_date "有効期限"
        DATETIME received_at "入荷日時"
        DATETIME last_updated_at "最終更新日時"
    }
    
    inventory_transactions {
        INT id PK "トランザクションID（主キー）"
        INT inventory_item_id FK "在庫ID"
        INT user_id FK "ユーザーID"
        VARCHAR_16 transaction_type "取引種別（IN/OUT/MOVE/ADJUST）"
        INT quantity_change "数量変動（+/-）"
        INT quantity_after "変動後の数量"
        VARCHAR_128 notes "備考"
        DATETIME transaction_at "取引日時"
    }
    
    scan_logs {
        INT id PK "ログID（主キー）"
        INT rfid_tag_id FK "RFIDタグID"
        INT location_id FK "スキャン場所ID"
        INT user_id FK "ユーザーID"
        VARCHAR_64 device_name "端末名"
        FLOAT rssi "受信信号強度（dBm）"
        VARCHAR_32 scan_type "スキャン種別"
        DATETIME scanned_at "スキャン日時"
    }
    
    users {
        INT id PK "ユーザーID（主キー）"
        VARCHAR_64 username "ユーザー名（一意）"
        VARCHAR_128 email "メールアドレス"
        VARCHAR_64 full_name "氏名"
        VARCHAR_16 role "権限（ADMIN/OPERATOR/VIEWER）"
        VARCHAR_64 device_name "デフォルト端末名"
        BOOLEAN is_active "有効フラグ"
        DATETIME created_at "登録日時"
        DATETIME last_login_at "最終ログイン日時"
    }
```

---

## テーブル詳細

### 1. products（商品マスタテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | 商品ID（主キー、AUTO_INCREMENT） | PRIMARY |
| sku | VARCHAR(32) | NO | UK | SKUコード（一意） | UNIQUE |
| jan_code | VARCHAR(32) | YES | - | JANコード | INDEX |
| name | VARCHAR(128) | NO | - | 商品名 | - |
| description | VARCHAR(256) | YES | - | 商品説明 | - |
| price | DECIMAL(10,2) | YES | - | 単価 | - |
| category | VARCHAR(32) | YES | - | カテゴリ | INDEX |
| supplier | VARCHAR(64) | YES | - | 仕入先 | - |
| min_stock | INT | YES | - | 最低在庫数 | - |
| max_stock | INT | YES | - | 最大在庫数 | - |
| is_active | BOOLEAN | NO | - | 有効フラグ | INDEX |
| created_at | DATETIME | NO | - | 登録日時 | - |
| updated_at | DATETIME | YES | - | 更新日時 | - |

**目的:**
- 商品の基本情報を管理
- SKU、JANコードなど商品識別情報を保持
- 在庫の上限・下限を設定

---

### 2. warehouses（倉庫マスタテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | 倉庫ID（主キー、AUTO_INCREMENT） | PRIMARY |
| name | VARCHAR(64) | NO | - | 倉庫名 | INDEX |
| address | VARCHAR(128) | YES | - | 住所 | - |
| phone | VARCHAR(32) | YES | - | 電話番号 | - |
| is_active | BOOLEAN | NO | - | 有効フラグ | - |
| created_at | DATETIME | NO | - | 登録日時 | - |

**目的:**
- 倉庫の基本情報を管理
- 複数倉庫に対応

---

### 3. locations（ロケーションマスタテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | ロケーションID（主キー、AUTO_INCREMENT） | PRIMARY |
| warehouse_id | INT | NO | FK | 倉庫ID（外部キー） | INDEX |
| code | VARCHAR(32) | NO | UK | ロケーションコード（例：A-01-02） | UNIQUE |
| description | VARCHAR(128) | YES | - | 説明 | - |
| is_active | BOOLEAN | NO | - | 有効フラグ | - |
| created_at | DATETIME | NO | - | 登録日時 | - |

**目的:**
- 倉庫内の具体的な保管場所を管理
- 棚番号、エリア番号などをコード化

---

### 4. rfid_tags（RFIDタグマスタテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | タグID（主キー、AUTO_INCREMENT） | PRIMARY |
| product_id | INT | NO | FK | 商品ID（外部キー） | INDEX |
| epc_id | VARCHAR(96) | NO | UK | EPC ID（一意制約） | UNIQUE |
| tag_type | VARCHAR(32) | YES | - | タグタイプ | - |
| tag_date | DATETIME | YES | - | タグ発行日 | - |
| is_active | BOOLEAN | NO | - | 有効フラグ | INDEX |
| created_at | DATETIME | NO | - | 登録日時 | - |
| last_scan_at | DATETIME | YES | - | 最終スキャン日時 | INDEX |

**目的:**
- RFIDタグの基本情報を管理
- 商品とRFIDタグの関連付け
- EPC IDの一意性保証

---

### 5. inventory_items（在庫明細テーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | 在庫ID（主キー、AUTO_INCREMENT） | PRIMARY |
| product_id | INT | NO | FK | 商品ID（外部キー） | INDEX |
| location_id | INT | NO | FK | ロケーションID（外部キー） | INDEX |
| rfid_tag_id | INT | YES | FK | RFIDタグID（外部キー、一意） | UNIQUE |
| quantity | INT | NO | - | 在庫数量 | - |
| lot_number | VARCHAR(32) | YES | - | ロット番号 | INDEX |
| expiry_date | DATE | YES | - | 有効期限 | INDEX |
| received_at | DATETIME | YES | - | 入荷日時 | - |
| last_updated_at | DATETIME | NO | - | 最終更新日時 | INDEX |

**目的:**
- 実際の在庫明細を管理
- 商品、ロケーション、RFIDタグを紐付け
- ロット管理、有効期限管理に対応

---

### 6. inventory_transactions（入出庫トランザクションテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | トランザクションID（主キー、AUTO_INCREMENT） | PRIMARY |
| inventory_item_id | INT | NO | FK | 在庫ID（外部キー） | INDEX |
| user_id | INT | NO | FK | ユーザーID（外部キー） | INDEX |
| transaction_type | VARCHAR(16) | NO | - | 取引種別（IN/OUT/MOVE/ADJUST） | INDEX |
| quantity_change | INT | NO | - | 数量変動（+/-） | - |
| quantity_after | INT | NO | - | 変動後の数量 | - |
| notes | VARCHAR(128) | YES | - | 備考 | - |
| transaction_at | DATETIME | NO | - | 取引日時 | INDEX |

**目的:**
- すべての在庫変動を記録
- 入荷、出荷、移動、調整を管理
- 監査証跡として利用

---

### 7. scan_logs（スキャンログテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | ログID（主キー、AUTO_INCREMENT） | PRIMARY |
| rfid_tag_id | INT | NO | FK | RFIDタグID（外部キー） | INDEX |
| location_id | INT | YES | FK | スキャン場所ID（外部キー） | INDEX |
| user_id | INT | YES | FK | ユーザーID（外部キー） | INDEX |
| device_name | VARCHAR(64) | YES | - | 端末名 | INDEX |
| rssi | FLOAT | YES | - | 受信信号強度（dBm） | - |
| scan_type | VARCHAR(32) | YES | - | スキャン種別 | - |
| scanned_at | DATETIME | NO | - | スキャン日時 | INDEX |

**目的:**
- すべてのRFIDスキャン履歴を記録
- 位置情報、信号強度、端末情報を保持
- トレーサビリティの実現

---

### 8. users（ユーザーマスタテーブル）

| フィールド名 | データ型 | NULL | キー | 説明 | インデックス |
|-------------|---------|------|------|------|------------|
| id | INT | NO | PK | ユーザーID（主キー、AUTO_INCREMENT） | PRIMARY |
| username | VARCHAR(64) | NO | UK | ユーザー名（一意） | UNIQUE |
| email | VARCHAR(128) | YES | - | メールアドレス | INDEX |
| full_name | VARCHAR(64) | YES | - | 氏名 | - |
| role | VARCHAR(16) | NO | - | 権限（ADMIN/OPERATOR/VIEWER） | INDEX |
| device_name | VARCHAR(64) | YES | - | デフォルト端末名 | - |
| is_active | BOOLEAN | NO | - | 有効フラグ | INDEX |
| created_at | DATETIME | NO | - | 登録日時 | - |
| last_login_at | DATETIME | YES | - | 最終ログイン日時 | - |

**目的:**
- システムユーザーを管理
- 権限管理（管理者/オペレーター/閲覧者）
- 操作の責任者を記録

---

## リレーションシップ

### products ↔ rfid_tags
- **関係:** 1対多（One-to-Many）
- **説明:** 1つの商品に対して複数のRFIDタグを紐付け可能（同一商品の複数ロットなど）
- **結合キー:** `rfid_tags.product_id` → `products.id`

### products ↔ inventory_items
- **関係:** 1対多（One-to-Many）
- **説明:** 1つの商品が複数の在庫明細に存在可能（異なるロケーション、ロット）
- **結合キー:** `inventory_items.product_id` → `products.id`

### warehouses ↔ locations
- **関係:** 1対多（One-to-Many）
- **説明:** 1つの倉庫に複数のロケーションが存在
- **結合キー:** `locations.warehouse_id` → `warehouses.id`

### locations ↔ inventory_items
- **関係:** 1対多（One-to-Many）
- **説明:** 1つのロケーションに複数の在庫が存在可能
- **結合キー:** `inventory_items.location_id` → `locations.id`

### rfid_tags ↔ inventory_items
- **関係:** 1対1（One-to-One）
- **説明:** 1つのRFIDタグは1つの在庫明細に紐付け（UNIQUE制約）
- **結合キー:** `inventory_items.rfid_tag_id` → `rfid_tags.id`

### rfid_tags ↔ scan_logs
- **関係:** 1対多（One-to-Many）
- **説明:** 1つのRFIDタグは複数回スキャンされる
- **結合キー:** `scan_logs.rfid_tag_id` → `rfid_tags.id`

### inventory_items ↔ inventory_transactions
- **関係:** 1対多（One-to-Many）
- **説明:** 1つの在庫明細に対して複数の入出庫トランザクションが記録される
- **結合キー:** `inventory_transactions.inventory_item_id` → `inventory_items.id`

### users ↔ inventory_transactions
- **関係:** 1対多（One-to-Many）
- **説明:** 1人のユーザーが複数の入出庫操作を実行
- **結合キー:** `inventory_transactions.user_id` → `users.id`

### users ↔ scan_logs
- **関係:** 1対多（One-to-Many）
- **説明:** 1人のユーザーが複数のスキャンを実行
- **結合キー:** `scan_logs.user_id` → `users.id`

---

## 主なクエリパターン

### 1. 在庫一覧取得（商品・ロケーション情報付き）
```sql
SELECT 
    i.id,
    p.sku,
    p.name as product_name,
    w.name as warehouse_name,
    l.code as location_code,
    t.epc_id,
    i.quantity,
    i.lot_number,
    i.expiry_date
FROM inventory_items i
INNER JOIN products p ON i.product_id = p.id
INNER JOIN locations l ON i.location_id = l.id
INNER JOIN warehouses w ON l.warehouse_id = w.id
LEFT JOIN rfid_tags t ON i.rfid_tag_id = t.id
WHERE p.is_active = 1
ORDER BY w.name, l.code, p.sku;
```

### 2. 入出庫履歴取得
```sql
SELECT 
    t.transaction_at,
    p.sku,
    p.name as product_name,
    t.transaction_type,
    t.quantity_change,
    t.quantity_after,
    u.username,
    t.notes
FROM inventory_transactions t
INNER JOIN inventory_items i ON t.inventory_item_id = i.id
INNER JOIN products p ON i.product_id = p.id
INNER JOIN users u ON t.user_id = u.id
ORDER BY t.transaction_at DESC
LIMIT 100;
```

### 3. RFIDスキャン履歴取得
```sql
SELECT 
    s.scanned_at,
    t.epc_id,
    p.sku,
    p.name as product_name,
    l.code as location_code,
    s.device_name,
    s.rssi,
    u.username
FROM scan_logs s
INNER JOIN rfid_tags t ON s.rfid_tag_id = t.id
INNER JOIN products p ON t.product_id = p.id
LEFT JOIN locations l ON s.location_id = l.id
LEFT JOIN users u ON s.user_id = u.id
ORDER BY s.scanned_at DESC
LIMIT 100;
```

### 4. 在庫不足商品の検索
```sql
SELECT 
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
```

### 5. 期限切れ商品の検索
```sql
SELECT 
    p.sku,
    p.name,
    i.lot_number,
    i.expiry_date,
    i.quantity,
    l.code as location_code
FROM inventory_items i
INNER JOIN products p ON i.product_id = p.id
INNER JOIN locations l ON i.location_id = l.id
WHERE i.expiry_date < CURDATE()
ORDER BY i.expiry_date ASC;
```

### 6. 特定のRFIDタグの在庫情報
```sql
SELECT 
    t.epc_id,
    p.sku,
    p.name as product_name,
    w.name as warehouse_name,
    l.code as location_code,
    i.quantity,
    i.lot_number
FROM rfid_tags t
INNER JOIN products p ON t.product_id = p.id
LEFT JOIN inventory_items i ON t.id = i.rfid_tag_id
LEFT JOIN locations l ON i.location_id = l.id
LEFT JOIN warehouses w ON l.warehouse_id = w.id
WHERE t.epc_id = ?;
```

---

## データ整合性ルール

1. **外部キー制約**
   - すべての外部キーは対応する親テーブルのレコードを参照
   - 削除時は適切なCASCADE設定が必要

2. **一意制約**
   - `products.sku`: SKUコードは一意
   - `rfid_tags.epc_id`: EPC IDは一意
   - `locations.code`: ロケーションコードは一意
   - `inventory_items.rfid_tag_id`: RFIDタグは1つの在庫明細にのみ紐付け

3. **チェック制約**
   - `inventory_transactions.transaction_type`: IN/OUT/MOVE/ADJUSTのいずれか
   - `users.role`: ADMIN/OPERATOR/VIEWERのいずれか
   - `inventory_items.quantity`: 0以上

4. **文字エンコーディング**
   - すべてのテーブルで`utf8mb4`文字セットを使用（日本語対応）

---

## 運用フロー例

### 入荷処理
1. 商品マスタから商品を確認（存在しない場合は登録）
2. RFIDタグをスキャンして`rfid_tags`に登録
3. `inventory_items`に在庫明細を登録
4. `inventory_transactions`にINトランザクションを記録
5. `scan_logs`にスキャンログを記録

### 出荷処理
1. RFIDタグをスキャンして在庫を特定
2. `inventory_transactions`にOUTトランザクションを記録
3. `inventory_items`の数量を更新
4. `scan_logs`にスキャンログを記録

### 棚卸処理
1. ロケーションごとにRFIDスキャンを実施
2. スキャン結果を`scan_logs`に記録
3. 在庫の整合性チェック
4. 差異がある場合は`inventory_transactions`にADJUSTトランザクションを記録

---

## 拡張性の考慮

### 将来的な拡張案

1. **梱包・パレット管理**
   ```sql
   packages (
       id PK,
       package_type,
       parent_package_id FK,
       ...
   )
   ```

2. **発注管理**
   ```sql
   purchase_orders (
       id PK,
       supplier_id FK,
       order_date,
       status,
       ...
   )
   ```

3. **配送管理**
   ```sql
   shipments (
       id PK,
       inventory_item_id FK,
       destination,
       shipment_date,
       status,
       ...
   )
   ```

4. **通知・アラート機能**
   ```sql
   alerts (
       id PK,
       alert_type,
       product_id FK,
       message,
       created_at,
       ...
   )
   ```

---

## 作成日

2025-01-XX

## バージョン

v2.0（一般的な在庫管理システム構成）

