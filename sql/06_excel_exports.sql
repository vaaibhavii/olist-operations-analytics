-- 06_excel_exports.sql
-- Day 5: data for the Excel part of the project.
-- Run each query in pgAdmin, then save its result with the download icon.

------------------------------------------------------------------------------
-- E1. Order-level table for Excel pivot tables (one row per delivered order).
--     Save as: orders_for_excel.csv   (~96,000 rows)
------------------------------------------------------------------------------
WITH order_revenue AS (
    SELECT order_id, SUM(price) AS revenue
    FROM order_items
    GROUP BY order_id
),
order_scores AS (
    SELECT order_id, ROUND(AVG(review_score)) AS review_score
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_state,
    date_trunc('month', o.order_purchase_timestamp)::date                     AS order_month,
    CASE WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
         THEN 'Late' ELSE 'On time' END                                        AS delivery_status,
    (o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date) AS days_vs_promise,
    s.review_score,
    ROUND(rv.revenue, 2)                                                       AS order_revenue
FROM orders AS o
JOIN customers AS c      ON c.customer_id = o.customer_id
JOIN order_revenue AS rv ON rv.order_id = o.order_id
LEFT JOIN order_scores AS s ON s.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;

------------------------------------------------------------------------------
-- E2. Inputs for the what-if model, using the most recent 6 full months (Mar-Aug 2018).
--     Write the two numbers down; you'll type them into Excel.
------------------------------------------------------------------------------
WITH order_revenue AS (
    SELECT order_id, SUM(price) AS revenue
    FROM order_items
    GROUP BY order_id
)
SELECT
    ROUND(COUNT(*) / 6.0, 0)        AS avg_delivered_orders_per_month,
    ROUND(AVG(rv.revenue), 2)       AS avg_order_value_brl
FROM orders AS o
JOIN order_revenue AS rv ON rv.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2018-03-01'
  AND o.order_purchase_timestamp <  '2018-09-01';
