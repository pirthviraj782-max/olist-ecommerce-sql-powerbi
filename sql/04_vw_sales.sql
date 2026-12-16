-- =====================================================================
-- 04_vw_sales.sql
-- Purpose : Build the flat view that feeds the Power BI dashboard
--           (one row per delivered order item), then validate it.
-- =====================================================================

USE olist;

-- ---------------------------------------------------------------------
-- 1. Create the view
-- is_late is 1 when the order arrived after the estimated date, else 0
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_sales;
CREATE VIEW vw_sales AS
SELECT o.order_id,
       DATE(o.order_purchase_timestamp) AS order_date,
       c.customer_unique_id,
       c.customer_state,
       COALESCE(t.product_category_name_english, p.product_category_name) AS category,
       oi.price,
       oi.freight_value,
       DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS delivery_days,
       (o.order_delivered_customer_date > o.order_estimated_delivery_date)   AS is_late
FROM orders_clean o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered';

-- ---------------------------------------------------------------------
-- 2. Validate the view
-- The row count is about 110,000 (item rows of delivered orders only).
-- The two results below must match exactly.
-- ---------------------------------------------------------------------
SELECT COUNT(*) FROM vw_sales;

SELECT COUNT(*) AS delivered_items,
       ROUND(SUM(oi.price), 2) AS delivered_revenue
FROM order_items oi
JOIN orders_clean o ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

SELECT COUNT(*) AS view_rows,
       ROUND(SUM(price), 2) AS view_revenue
FROM vw_sales;

-- ---------------------------------------------------------------------
-- 3. Export for Power BI
-- In MySQL Workbench set "Limit to 1000 rows" to "Don't Limit", run the
-- query below, then use the Export button on the results grid to save
-- the result as vw_sales.csv. Power BI imports that CSV.
-- ---------------------------------------------------------------------
SELECT * FROM vw_sales;
