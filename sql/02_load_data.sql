-- 02_load_data.sql  (Mac version)
-- Loads the 9 CSV files into the tables.
--
-- HOW TO RUN (in SQL Shell (psql), after connecting to the olist database):
--   \cd
--   \cd olist
--   \i sql/02_load_data.sql
--
-- The first two lines move psql into your olist folder (inside your home folder),
-- so the file paths below ("data/...") point to the right place.
--
-- Order matters: parent tables (customers, sellers, products, orders) load
-- before the tables that point to them.

-- The data has Portuguese letters (ã, ç, é). This makes sure they're read correctly.
\encoding UTF8

\copy customers            FROM 'data/olist_customers_dataset.csv'           WITH (FORMAT csv, HEADER true)
\copy sellers              FROM 'data/olist_sellers_dataset.csv'             WITH (FORMAT csv, HEADER true)
\copy products             FROM 'data/olist_products_dataset.csv'            WITH (FORMAT csv, HEADER true)
\copy category_translation FROM 'data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true)
\copy orders               FROM 'data/olist_orders_dataset.csv'              WITH (FORMAT csv, HEADER true)
\copy order_items          FROM 'data/olist_order_items_dataset.csv'         WITH (FORMAT csv, HEADER true)
\copy order_payments       FROM 'data/olist_order_payments_dataset.csv'      WITH (FORMAT csv, HEADER true)
\copy order_reviews        FROM 'data/olist_order_reviews_dataset.csv'       WITH (FORMAT csv, HEADER true)
\copy geolocation          FROM 'data/olist_geolocation_dataset.csv'         WITH (FORMAT csv, HEADER true)
