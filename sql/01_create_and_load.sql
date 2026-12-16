-- =====================================================================
-- 01_create_and_load.sql
-- Project : E-Commerce Sales & Delivery Analysis (MySQL + Power BI)
-- Dataset : Brazilian E-Commerce Public Dataset by Olist (Kaggle)
-- Purpose : Create the database and tables, then load the CSV files.
--
-- Requires: MySQL 8.0+
--   * Server:     SET GLOBAL local_infile = 1;
--   * Workbench:  Edit Connection > Advanced > Others: OPT_LOCAL_INFILE=1
--
-- Before running: replace '/path/to/olist/' in every LOAD DATA command
-- with the folder that holds the Olist CSV files. On Windows use forward
-- slashes, for example 'C:/Users/YourName/Downloads/Olist/'.
--
-- All dates are loaded as text here and converted in 02_clean_orders.sql.
-- The geolocation file is not used in this project.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS olist;
USE olist;

-- ---------------------------------------------------------------------
-- 1. Create the tables
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
  customer_id              VARCHAR(50),
  customer_unique_id       VARCHAR(50),
  customer_zip_code_prefix VARCHAR(10),
  customer_city            VARCHAR(100),
  customer_state           VARCHAR(5)
);

DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
  order_id                      VARCHAR(50),
  customer_id                   VARCHAR(50),
  order_status                  VARCHAR(30),
  order_purchase_timestamp      VARCHAR(30),
  order_approved_at             VARCHAR(30),
  order_delivered_carrier_date  VARCHAR(30),
  order_delivered_customer_date VARCHAR(30),
  order_estimated_delivery_date VARCHAR(30)
);

DROP TABLE IF EXISTS order_items;
CREATE TABLE order_items (
  order_id            VARCHAR(50),
  order_item_id       INT,
  product_id          VARCHAR(50),
  seller_id           VARCHAR(50),
  shipping_limit_date VARCHAR(30),
  price               DECIMAL(10,2),
  freight_value       DECIMAL(10,2)
);

DROP TABLE IF EXISTS order_payments;
CREATE TABLE order_payments (
  order_id             VARCHAR(50),
  payment_sequential   INT,
  payment_type         VARCHAR(30),
  payment_installments INT,
  payment_value        DECIMAL(10,2)
);

DROP TABLE IF EXISTS products;
CREATE TABLE products (
  product_id                 VARCHAR(50),
  product_category_name      VARCHAR(100),
  product_name_lenght        VARCHAR(10),   -- spelled this way in the dataset
  product_description_lenght VARCHAR(10),   -- spelled this way in the dataset
  product_photos_qty         VARCHAR(10),
  product_weight_g           VARCHAR(10),
  product_length_cm          VARCHAR(10),
  product_height_cm          VARCHAR(10),
  product_width_cm           VARCHAR(10)
);

DROP TABLE IF EXISTS sellers;
CREATE TABLE sellers (
  seller_id              VARCHAR(50),
  seller_zip_code_prefix VARCHAR(10),
  seller_city            VARCHAR(100),
  seller_state           VARCHAR(5)
);

DROP TABLE IF EXISTS order_reviews;   -- loaded for completeness, not used in the dashboard
CREATE TABLE order_reviews (
  review_id               VARCHAR(50),
  order_id                VARCHAR(50),
  review_score            INT,
  review_comment_title    TEXT,
  review_comment_message  TEXT,
  review_creation_date    VARCHAR(30),
  review_answer_timestamp VARCHAR(30)
);

DROP TABLE IF EXISTS product_category_name_translation;
CREATE TABLE product_category_name_translation (
  product_category_name         VARCHAR(100),
  product_category_name_english VARCHAR(100)
);

-- ---------------------------------------------------------------------
-- 2. Load the CSV files
-- If a LOAD leaves a hidden \r at the end of the last column (see the
-- checks at the bottom), TRUNCATE that table and reload it with
-- LINES TERMINATED BY '\r\n'.
-- ---------------------------------------------------------------------
LOAD DATA LOCAL INFILE '/path/to/olist/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/olist/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/olist/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/olist/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/olist/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/olist/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Reviews contain free text, so the escape character is switched off
LOAD DATA LOCAL INFILE '/path/to/olist/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- This file uses Windows line endings, so it needs '\r\n'
LOAD DATA LOCAL INFILE '/path/to/olist/product_category_name_translation.csv'
INTO TABLE product_category_name_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- ---------------------------------------------------------------------
-- 3. Verify the load
-- Expected row counts (approximately):
--   customers 99,441 | orders 99,441 | order_items 112,650 |
--   order_payments 103,886 | products 32,951 | sellers 3,095 |
--   product_category_name_translation 71 | order_reviews about 99,000
-- ---------------------------------------------------------------------
SELECT 'customers' AS tbl, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'product_category_name_translation', COUNT(*) FROM product_category_name_translation
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;

-- Hidden line-ending check: state codes should have length 2
SELECT customer_state, LENGTH(customer_state) FROM customers LIMIT 3;
SELECT seller_state, LENGTH(seller_state) FROM sellers LIMIT 3;

-- Should return 0 (no hidden carriage return in the translated category names)
SELECT COUNT(*) AS rows_with_hidden_char
FROM product_category_name_translation
WHERE RIGHT(product_category_name_english, 1) = CHAR(13);

-- Customers: total rows should equal distinct customer_id (no duplicates from a double load)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT customer_id)        AS distinct_customer_ids,
       COUNT(DISTINCT customer_unique_id) AS distinct_people
FROM customers;
