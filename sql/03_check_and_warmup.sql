-- 03_check_and_warmup.sql
-- Part A: check the load worked. Part B: your first 3 business questions.

-- ============ PART A: row counts ============
-- Expected (from the public dataset):
--   customers 99,441 | sellers 3,095 | products 32,951 | category_translation 71
--   orders 99,441 | order_items 112,650 | order_payments 103,886
--   order_reviews 99,224 | geolocation 1,000,163
-- If a number is very different, tell me which table and the error you saw.

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation;

-- ============ PART B: warm-up business questions ============

-- Q1. What period does the data cover?
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- Q2. How many orders are in each status? (delivered, shipped, canceled...)
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Q3. Orders vs. people: how many distinct customers actually exist?
-- Compare the two numbers. Why are they different? (Hint: read the comments
-- in 01_create_tables.sql about customer_id vs customer_unique_id.)
SELECT COUNT(DISTINCT customer_id)        AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_people
FROM customers;

-- YOUR TURN (write these yourself, then send me your query + result):
-- Q4. What share of real people bought more than once?
-- Q5. What is the average review score for delivered orders?
