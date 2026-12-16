-- =====================================================================
-- 02_clean_orders.sql
-- Purpose : Convert the text dates in `orders` to real DATETIME values
--           and run basic data-quality checks.
-- Output  : orders_clean (used by every query that follows)
-- =====================================================================

USE olist;

-- ---------------------------------------------------------------------
-- 1. Check the raw orders table
-- ---------------------------------------------------------------------
-- Timestamps should all be 19 characters long ('YYYY-MM-DD HH:MM:SS').
-- Empty strings are missing values (for example, undelivered orders).
-- A length of 20 would mean a hidden \r: reload `orders` with '\r\n'.
SELECT LENGTH(order_estimated_delivery_date) AS len, COUNT(*) AS rows_found
FROM orders
GROUP BY len;

-- ---------------------------------------------------------------------
-- 2. Build the cleaned table
-- NULLIF turns empty text into a proper NULL, and STR_TO_DATE converts
-- the text into a real date and time.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS orders_clean;
CREATE TABLE orders_clean AS
SELECT order_id,
       customer_id,
       order_status,
       STR_TO_DATE(NULLIF(order_purchase_timestamp,''),      '%Y-%m-%d %H:%i:%s') AS order_purchase_timestamp,
       STR_TO_DATE(NULLIF(order_approved_at,''),             '%Y-%m-%d %H:%i:%s') AS order_approved_at,
       STR_TO_DATE(NULLIF(order_delivered_carrier_date,''),  '%Y-%m-%d %H:%i:%s') AS order_delivered_carrier_date,
       STR_TO_DATE(NULLIF(order_delivered_customer_date,''), '%Y-%m-%d %H:%i:%s') AS order_delivered_customer_date,
       STR_TO_DATE(NULLIF(order_estimated_delivery_date,''), '%Y-%m-%d %H:%i:%s') AS order_estimated_delivery_date
FROM orders;

-- ---------------------------------------------------------------------
-- 3. Check the result
-- ---------------------------------------------------------------------
-- total_orders and has_purchase_date should both be about 99,441.
-- has_delivery_date is lower (about 96,000) because cancelled or
-- undelivered orders have no delivery date.
SELECT COUNT(*)                            AS total_orders,
       COUNT(order_purchase_timestamp)     AS has_purchase_date,
       COUNT(order_delivered_customer_date) AS has_delivery_date
FROM orders_clean;

-- 'delivered' should be by far the largest status
SELECT order_status, COUNT(*) AS orders
FROM orders_clean
GROUP BY order_status
ORDER BY COUNT(*) DESC;

-- Date range: late 2016 to 2018
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders_clean;

-- Should return 0
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_order_ids
FROM orders_clean;
