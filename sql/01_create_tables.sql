-- 01_create_tables.sql
-- Creates the 9 tables of the Olist e-commerce dataset in PostgreSQL.
-- Run this once, inside the database "olist" (see Day 1 steps).
--
-- How the tables connect (read this before running):
--   customers  1 ── many  orders          (customer_id)
--   orders     1 ── many  order_items     (order_id)
--   orders     1 ── many  order_payments  (order_id)
--   orders     1 ── many  order_reviews   (order_id)
--   products   1 ── many  order_items     (product_id)
--   sellers    1 ── many  order_items     (seller_id)
--   products  many ── 1   category_translation (product_category_name)
--   geolocation is a lookup by zip code prefix (no unique key).

DROP TABLE IF EXISTS order_reviews, order_payments, order_items, orders,
    customers, sellers, products, geolocation, category_translation CASCADE;

CREATE TABLE customers (
    customer_id              TEXT PRIMARY KEY,  -- one id PER ORDER
    customer_unique_id       TEXT,              -- one id PER PERSON (use this for repeat buyers!)
    customer_zip_code_prefix TEXT,
    customer_city            TEXT,
    customer_state           TEXT
);

CREATE TABLE sellers (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city            TEXT,
    seller_state           TEXT
);

CREATE TABLE products (
    product_id                 TEXT PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INTEGER,  -- misspelled in the source file; kept as-is
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          INTEGER,
    product_height_cm          INTEGER,
    product_width_cm           INTEGER
);

CREATE TABLE category_translation (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

CREATE TABLE orders (
    order_id                      TEXT PRIMARY KEY,
    customer_id                   TEXT REFERENCES customers(customer_id),
    order_status                  TEXT,
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
    order_id            TEXT REFERENCES orders(order_id),
    order_item_id       INTEGER,          -- 1, 2, 3... item number within the order
    product_id          TEXT REFERENCES products(product_id),
    seller_id           TEXT REFERENCES sellers(seller_id),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             TEXT REFERENCES orders(order_id),
    payment_sequential   INTEGER,
    payment_type         TEXT,
    payment_installments INTEGER,
    payment_value        NUMERIC(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

-- review_id is NOT unique in the raw data, so this table has no primary key.
CREATE TABLE order_reviews (
    review_id               TEXT,
    order_id                TEXT REFERENCES orders(order_id),
    review_score            INTEGER,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat             DOUBLE PRECISION,
    geolocation_lng             DOUBLE PRECISION,
    geolocation_city            TEXT,
    geolocation_state           TEXT
);
