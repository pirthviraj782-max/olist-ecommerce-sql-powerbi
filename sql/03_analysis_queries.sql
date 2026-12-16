-- =====================================================================
-- 03_analysis_queries.sql
-- Purpose : Answer the business questions with SQL.
-- Uses    : orders_clean (from 02_clean_orders.sql) and the raw tables.
-- Note    : Amounts are in Brazilian reais (R$). Revenue = item price,
--           delivered orders only.
-- =====================================================================

USE olist;

-- ---------------------------------------------------------------------
-- Q1. How do revenue and orders change over time?
-- (joins, GROUP BY, date formatting)
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(DISTINCT o.order_id)                       AS orders,
       ROUND(SUM(oi.price), 2)                          AS revenue
FROM orders_clean o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- Sanity check: total item revenue across ALL orders (delivered revenue is a bit lower)
SELECT SUM(price) AS total_item_revenue FROM order_items;

-- ---------------------------------------------------------------------
-- Q2. Which product categories generate the most revenue?
-- (multi-table join, COALESCE, LIMIT)
-- ---------------------------------------------------------------------
SELECT COALESCE(t.product_category_name_english, p.product_category_name) AS category,
       COUNT(DISTINCT oi.order_id) AS orders,
       ROUND(SUM(oi.price), 2)     AS revenue
FROM order_items oi
JOIN orders_clean o ON o.order_id = oi.order_id
JOIN products p     ON p.product_id = oi.product_id
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q3. Where and how often are deliveries late?
-- (DATEDIFF, a boolean average for the late share)
-- late_pct = % of delivered orders that arrived after the estimated date.
-- The dashboard shows only states with 100+ orders; to do the same here,
-- add the line below between GROUP BY and ORDER BY:
--     HAVING COUNT(*) >= 100
-- ---------------------------------------------------------------------
SELECT c.customer_state,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) AS avg_delivery_days,
       ROUND(100 * AVG(o.order_delivered_customer_date > o.order_estimated_delivery_date), 1) AS late_pct
FROM orders_clean o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_pct DESC;

-- ---------------------------------------------------------------------
-- Q4. How many customers come back to buy again?
-- (CTE and a window function; needs MySQL 8.0+)
-- customer_id is created per order, so a person is identified by
-- customer_unique_id.
-- ---------------------------------------------------------------------
WITH cust_orders AS (
  SELECT c.customer_unique_id,
         COUNT(DISTINCT o.order_id) AS orders
  FROM orders_clean o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT CASE WHEN orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*) AS customers,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM cust_orders
GROUP BY customer_type;
