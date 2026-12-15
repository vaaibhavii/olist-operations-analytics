-- 04_joins_delivery_vs_reviews.sql
-- Day 2: JOIN + your first real business finding.
-- Business question: do late deliveries cause bad reviews? Where are deliveries late?
--
-- HOW TO USE: in pgAdmin's Query Tool, select ONE query at a time (from SELECT to ;)
-- and click ▶. Read the comment above each query first.

------------------------------------------------------------------------------
-- PART A. Yesterday's Q4 and Q5 in one query each (check your answers)
------------------------------------------------------------------------------

-- Q4: share of real people who ordered more than once.
-- The inner query (in brackets) counts orders per person.
-- The outer query counts how many of those people have more than 1 order.
SELECT
    COUNT(*) FILTER (WHERE orders > 1)                        AS repeat_customers,
    COUNT(*)                                                  AS all_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE orders > 1) / COUNT(*), 2) AS repeat_pct
FROM (
    SELECT customer_unique_id, COUNT(*) AS orders
    FROM customers
    GROUP BY customer_unique_id
) AS per_person;

-- Q5: average review score.
SELECT ROUND(AVG(review_score), 2) AS avg_review FROM order_reviews;


------------------------------------------------------------------------------
-- PART B. Learn JOIN
------------------------------------------------------------------------------
-- A JOIN glues two tables together using a column they share,
-- exactly like VLOOKUP in Excel.
-- orders has customer_id. customers has customer_id AND the customer's state.
-- So we can join them to see which state each order came from.

-- B1. Each order with its customer's city and state.
--     "o" and "c" are short nicknames for the two tables.
SELECT o.order_id, o.order_status, c.customer_city, c.customer_state
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
LIMIT 10;

-- B2. Which states place the most orders? (JOIN + GROUP BY together)
SELECT c.customer_state, COUNT(*) AS orders
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY orders DESC
LIMIT 10;


------------------------------------------------------------------------------
-- PART C. The business analysis: deliveries vs reviews
------------------------------------------------------------------------------

-- C1. How long does delivery take on average? (delivered orders only)
--     Subtracting two dates (::date turns a timestamp into a date) gives days.
SELECT
    ROUND(AVG(order_delivered_customer_date::date - order_purchase_timestamp::date), 1) AS avg_days_to_deliver
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- C2. What share of delivered orders arrived LATE (after the promised date)?
SELECT
    COUNT(*) AS delivered_orders,
    COUNT(*) FILTER (WHERE order_delivered_customer_date::date > order_estimated_delivery_date::date) AS late_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_delivered_customer_date::date > order_estimated_delivery_date::date)
          / COUNT(*), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- C3. THE KEY QUESTION: do late orders get worse reviews?
--     JOIN orders with order_reviews, then compare on-time vs late.
--     CASE WHEN ... THEN ... ELSE ... END is SQL's version of Excel's IF().
SELECT
    CASE WHEN o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date
         THEN 'Late' ELSE 'On time' END                        AS delivery,
    COUNT(*)                                                    AS reviews,
    ROUND(AVG(r.review_score), 2)                               AS avg_review,
    ROUND(100.0 * COUNT(*) FILTER (WHERE r.review_score <= 2) / COUNT(*), 1) AS pct_bad_reviews_1_or_2_stars
FROM orders AS o
JOIN order_reviews AS r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;

-- C4. HOW late matters? Reviews by size of delay.
SELECT
    CASE
        WHEN o.order_delivered_customer_date::date <= o.order_estimated_delivery_date::date THEN '0. On time'
        WHEN o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date <= 3 THEN '1. 1-3 days late'
        WHEN o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date <= 7 THEN '2. 4-7 days late'
        ELSE '3. 8+ days late'
    END                                   AS delay_bucket,
    COUNT(*)                              AS reviews,
    ROUND(AVG(r.review_score), 2)         AS avg_review
FROM orders AS o
JOIN order_reviews AS r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delay_bucket
ORDER BY delay_bucket;

-- C5. WHERE are deliveries late? Late rate by customer state (states with 500+ orders).
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date)
          / COUNT(*), 1) AS late_pct
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 500
ORDER BY late_pct DESC;
