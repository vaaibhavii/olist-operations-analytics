-- 05_sellers_categories_retention.sql
-- Day 3: CTEs + window functions, and findings 2, 3 and 4.
-- Run ONE query at a time in pgAdmin (select from WITH/SELECT to ; then click ▶).
--
-- NEW TOOL 1: CTE ("WITH ... AS (...)")
--   A CTE is a temporary named table you build first, then query.
--   It's like doing a calculation on a helper sheet in Excel, then using that sheet.
--
-- NEW TOOL 2: window function ("... OVER (PARTITION BY ... ORDER BY ...)")
--   It calculates something per group WITHOUT collapsing the rows.
--   Example: number each person's orders 1, 2, 3 in date order.

------------------------------------------------------------------------------
-- D1. Rate vs volume: which states have the most late orders IN TOTAL?
------------------------------------------------------------------------------
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    COUNT(*) FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date) AS late_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date)
          / COUNT(*), 1) AS late_pct
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_orders DESC
LIMIT 10;

------------------------------------------------------------------------------
-- D2. Whose fault is lateness: the SELLER or the DELIVERY COMPANY?
--     Each order has a deadline for the seller to hand the parcel to the courier
--     (shipping_limit_date). If the seller missed it, the seller caused the delay.
------------------------------------------------------------------------------
WITH order_ship AS (                       -- helper table: one row per order
    SELECT
        o.order_id,
        o.order_delivered_carrier_date,    -- when the seller handed it to the courier
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        MIN(i.shipping_limit_date) AS shipping_limit   -- seller's hand-over deadline
    FROM orders AS o
    JOIN order_items AS i ON i.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_delivered_carrier_date IS NOT NULL
    GROUP BY o.order_id, o.order_delivered_carrier_date,
             o.order_delivered_customer_date, o.order_estimated_delivery_date
)
SELECT
    CASE WHEN order_delivered_carrier_date > shipping_limit
         THEN 'Seller handed over late' ELSE 'Seller handed over on time' END AS seller_handover,
    COUNT(*) AS orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date::date > order_estimated_delivery_date::date)
          / COUNT(*), 1) AS customer_late_pct
FROM order_ship
GROUP BY seller_handover;

------------------------------------------------------------------------------
-- D3. Seller scorecard: the 15 worst sellers (with 50+ orders) by late rate.
------------------------------------------------------------------------------
WITH seller_orders AS (                    -- one row per seller per order
    SELECT DISTINCT
        i.seller_id,
        o.order_id,
        (o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date) AS is_late
    FROM order_items AS i
    JOIN orders AS o ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
),
order_scores AS (                          -- one review score per order
    SELECT order_id, AVG(review_score) AS score
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    s.seller_id,
    COUNT(*)                                  AS orders,
    ROUND(100.0 * AVG(s.is_late::int), 1)     AS late_pct,
    ROUND(AVG(r.score), 2)                    AS avg_review
FROM seller_orders AS s
LEFT JOIN order_scores AS r ON r.order_id = s.order_id
GROUP BY s.seller_id
HAVING COUNT(*) >= 50
ORDER BY late_pct DESC
LIMIT 15;

------------------------------------------------------------------------------
-- D4. Top 15 product categories by revenue, with their review scores.
--     LEFT JOIN keeps products even if their category has no English name.
--     COALESCE picks the first value that isn't empty.
------------------------------------------------------------------------------
WITH order_scores AS (
    SELECT order_id, AVG(review_score) AS score
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(DISTINCT i.order_id)   AS orders,
    ROUND(SUM(i.price), 0)       AS revenue_brl,
    ROUND(AVG(r.score), 2)       AS avg_review
FROM order_items AS i
JOIN orders AS o           ON o.order_id = i.order_id
JOIN products AS p         ON p.product_id = i.product_id
LEFT JOIN category_translation AS t ON t.product_category_name = p.product_category_name
LEFT JOIN order_scores AS r ON r.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY revenue_brl DESC
LIMIT 15;

------------------------------------------------------------------------------
-- D5. THE RETENTION TEST: do people whose FIRST order was late come back less?
--     ROW_NUMBER() numbers each person's orders 1, 2, 3... by date.
--     COUNT(*) OVER (...) counts each person's total orders, on every row.
------------------------------------------------------------------------------
WITH person_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_status,
        (o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date) AS is_late,
        ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS order_number,
        COUNT(*)     OVER (PARTITION BY c.customer_unique_id)                                   AS total_orders
    FROM orders AS o
    JOIN customers AS c ON c.customer_id = o.customer_id
)
SELECT
    CASE WHEN is_late THEN 'First order late' ELSE 'First order on time' END AS first_order,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE total_orders > 1) / COUNT(*), 2) AS came_back_pct
FROM person_orders
WHERE order_number = 1
  AND order_status = 'delivered'
  AND is_late IS NOT NULL
GROUP BY first_order;

-- D5b. Same test, but by the STAR RATING the person gave their first order.
WITH order_scores AS (
    SELECT order_id, ROUND(AVG(review_score)) AS score
    FROM order_reviews
    GROUP BY order_id
),
person_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS order_number,
        COUNT(*)     OVER (PARTITION BY c.customer_unique_id)                                   AS total_orders
    FROM orders AS o
    JOIN customers AS c ON c.customer_id = o.customer_id
)
SELECT
    r.score AS first_order_stars,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE p.total_orders > 1) / COUNT(*), 2) AS came_back_pct
FROM person_orders AS p
JOIN order_scores AS r ON r.order_id = p.order_id
WHERE p.order_number = 1
GROUP BY r.score
ORDER BY r.score;

------------------------------------------------------------------------------
-- D6. Monthly trend for the dashboard: orders, revenue, late %.
--     Only full months with enough data (Jan 2017 - Aug 2018).
--     date_trunc('month', ...) turns any date into the 1st of its month.
------------------------------------------------------------------------------
WITH order_revenue AS (
    SELECT order_id, SUM(price) AS revenue
    FROM order_items
    GROUP BY order_id
)
SELECT
    date_trunc('month', o.order_purchase_timestamp)::date AS month,
    COUNT(*)                         AS delivered_orders,
    ROUND(SUM(rv.revenue), 0)        AS revenue_brl,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date)
          / COUNT(*), 1)             AS late_pct
FROM orders AS o
JOIN order_revenue AS rv ON rv.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY month
ORDER BY month;
