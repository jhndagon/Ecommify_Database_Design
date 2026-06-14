-- 001_load_olist_csv.sql
-- Carga reproducible del dataset Olist usando psql desde la raiz del repositorio.
-- Requiere que el esquema 001-006 exista en la base destino.

\set ON_ERROR_STOP on

BEGIN;

CREATE TEMP TABLE stg_customers (
    customer_id TEXT,
    customer_unique_id TEXT,
    customer_zip_code_prefix INTEGER,
    customer_city TEXT,
    customer_state TEXT
);

CREATE TEMP TABLE stg_sellers (
    seller_id TEXT,
    seller_zip_code_prefix INTEGER,
    seller_city TEXT,
    seller_state TEXT
);

CREATE TEMP TABLE stg_geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat DOUBLE PRECISION,
    geolocation_lng DOUBLE PRECISION,
    geolocation_city TEXT,
    geolocation_state TEXT
);

CREATE TEMP TABLE stg_categories (
    product_category_name TEXT,
    product_category_name_english TEXT
);

CREATE TEMP TABLE stg_products (
    product_id TEXT,
    product_category_name TEXT,
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

CREATE TEMP TABLE stg_orders (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TEMP TABLE stg_order_items (
    order_id TEXT,
    order_item_id INTEGER,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12, 2),
    freight_value NUMERIC(12, 2)
);

CREATE TEMP TABLE stg_payments (
    order_id TEXT,
    payment_sequential INTEGER,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value NUMERIC(12, 2)
);

CREATE TEMP TABLE stg_reviews (
    review_id TEXT,
    order_id TEXT,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

\copy stg_customers FROM '../data/olist_customers_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_sellers FROM '../data/olist_sellers_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_geolocation FROM '../data/olist_geolocation_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_categories FROM '../data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_products FROM '../data/olist_products_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_orders FROM '../data/olist_orders_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_order_items FROM '../data/olist_order_items_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_payments FROM '../data/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy stg_reviews FROM '../data/olist_order_reviews_dataset.csv' WITH (FORMAT csv, HEADER true, NULL '')

INSERT INTO buyers (customer_unique_id)
SELECT DISTINCT customer_unique_id
FROM stg_customers
WHERE customer_unique_id IS NOT NULL
ON CONFLICT (customer_unique_id) DO NOTHING;

WITH geo_points AS (
    SELECT
        geolocation_zip_code_prefix AS zip_code_prefix,
        lower(trim(geolocation_city)) AS city,
        upper(trim(geolocation_state)) AS state,
        geolocation_lat AS lat,
        geolocation_lng AS lng
    FROM stg_geolocation
    WHERE geolocation_zip_code_prefix IS NOT NULL
      AND geolocation_lat BETWEEN -90 AND 90
      AND geolocation_lng BETWEEN -180 AND 180
),
geo_agg AS (
    SELECT
        zip_code_prefix,
        avg(lat) AS avg_lat,
        avg(lng) AS avg_lng,
        count(*) AS source_rows
    FROM geo_points
    GROUP BY zip_code_prefix
),
geo_ranked AS (
    SELECT
        zip_code_prefix,
        city,
        state,
        row_number() OVER (
            PARTITION BY zip_code_prefix
            ORDER BY count(*) DESC, city, state
        ) AS rn
    FROM geo_points
    GROUP BY zip_code_prefix, city, state
)
INSERT INTO locations (
    zip_code_prefix,
    city,
    state,
    coordinates,
    source_metadata
)
SELECT
    ga.zip_code_prefix,
    gr.city,
    gr.state,
    ST_SetSRID(ST_MakePoint(ga.avg_lng, ga.avg_lat), 4326)::geography,
    jsonb_build_object(
        'source', 'olist_geolocation',
        'source_rows', ga.source_rows,
        'aggregation', 'avg_lat_lng_mode_city_state'
    )
FROM geo_agg ga
JOIN geo_ranked gr
  ON gr.zip_code_prefix = ga.zip_code_prefix
 AND gr.rn = 1
ON CONFLICT (zip_code_prefix) DO UPDATE
SET
    city = EXCLUDED.city,
    state = EXCLUDED.state,
    coordinates = EXCLUDED.coordinates,
    source_metadata = EXCLUDED.source_metadata;

INSERT INTO locations (zip_code_prefix, city, state, source_metadata)
SELECT DISTINCT
    customer_zip_code_prefix,
    lower(trim(customer_city)),
    upper(trim(customer_state)),
    jsonb_build_object('source', 'olist_customers_without_geolocation')
FROM stg_customers
WHERE customer_zip_code_prefix IS NOT NULL
ON CONFLICT (zip_code_prefix) DO NOTHING;

INSERT INTO locations (zip_code_prefix, city, state, source_metadata)
SELECT DISTINCT
    seller_zip_code_prefix,
    lower(trim(seller_city)),
    upper(trim(seller_state)),
    jsonb_build_object('source', 'olist_sellers_without_geolocation')
FROM stg_sellers
WHERE seller_zip_code_prefix IS NOT NULL
ON CONFLICT (zip_code_prefix) DO NOTHING;

INSERT INTO product_categories (
    product_category_name,
    product_category_name_english
)
SELECT product_category_name, product_category_name_english
FROM stg_categories
WHERE product_category_name IS NOT NULL
ON CONFLICT (product_category_name) DO UPDATE
SET product_category_name_english = EXCLUDED.product_category_name_english;

INSERT INTO product_categories (product_category_name)
SELECT DISTINCT product_category_name
FROM stg_products
WHERE product_category_name IS NOT NULL
ON CONFLICT (product_category_name) DO NOTHING;

INSERT INTO customers (
    customer_id,
    customer_unique_id,
    zip_code_prefix,
    city,
    state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    lower(trim(customer_city)),
    upper(trim(customer_state))
FROM stg_customers
ON CONFLICT (customer_id) DO UPDATE
SET
    customer_unique_id = EXCLUDED.customer_unique_id,
    zip_code_prefix = EXCLUDED.zip_code_prefix,
    city = EXCLUDED.city,
    state = EXCLUDED.state;

INSERT INTO sellers (
    seller_id,
    zip_code_prefix,
    city,
    state
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    lower(trim(seller_city)),
    upper(trim(seller_state))
FROM stg_sellers
ON CONFLICT (seller_id) DO UPDATE
SET
    zip_code_prefix = EXCLUDED.zip_code_prefix,
    city = EXCLUDED.city,
    state = EXCLUDED.state;

INSERT INTO products (
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    product_attributes
)
SELECT
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    jsonb_build_object('source_dataset', 'olist_products')
FROM stg_products
ON CONFLICT (product_id) DO UPDATE
SET
    product_category_name = EXCLUDED.product_category_name,
    product_name_length = EXCLUDED.product_name_length,
    product_description_length = EXCLUDED.product_description_length,
    product_photos_qty = EXCLUDED.product_photos_qty,
    product_weight_g = EXCLUDED.product_weight_g,
    product_length_cm = EXCLUDED.product_length_cm,
    product_height_cm = EXCLUDED.product_height_cm,
    product_width_cm = EXCLUDED.product_width_cm,
    product_attributes = EXCLUDED.product_attributes;

INSERT INTO orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at
)
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at
FROM stg_orders
ON CONFLICT (order_id) DO UPDATE
SET
    customer_id = EXCLUDED.customer_id,
    order_status = EXCLUDED.order_status,
    order_purchase_timestamp = EXCLUDED.order_purchase_timestamp,
    order_approved_at = EXCLUDED.order_approved_at;

INSERT INTO order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM stg_order_items
ON CONFLICT (order_id, order_item_id) DO UPDATE
SET
    product_id = EXCLUDED.product_id,
    seller_id = EXCLUDED.seller_id,
    shipping_limit_date = EXCLUDED.shipping_limit_date,
    price = EXCLUDED.price,
    freight_value = EXCLUDED.freight_value;

INSERT INTO payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM stg_payments
ON CONFLICT (order_id, payment_sequential) DO UPDATE
SET
    payment_type = EXCLUDED.payment_type,
    payment_installments = EXCLUDED.payment_installments,
    payment_value = EXCLUDED.payment_value;

INSERT INTO deliveries (
    order_id,
    delivered_carrier_at,
    delivered_customer_at,
    estimated_delivery_at,
    carrier_delivery_window,
    estimated_delivery_window
)
SELECT
    order_id,
    CASE
        WHEN order_delivered_carrier_date IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date < order_delivered_carrier_date
        THEN NULL
        ELSE order_delivered_carrier_date
    END,
    CASE
        WHEN order_delivered_carrier_date IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date < order_delivered_carrier_date
        THEN NULL
        ELSE order_delivered_customer_date
    END,
    order_estimated_delivery_date,
    CASE
        WHEN order_delivered_carrier_date IS NOT NULL
         AND order_delivered_customer_date IS NOT NULL
         AND order_delivered_customer_date >= order_delivered_carrier_date
        THEN tsrange(order_delivered_carrier_date, order_delivered_customer_date, '[]')
        ELSE NULL
    END,
    CASE
        WHEN order_purchase_timestamp IS NOT NULL
         AND order_estimated_delivery_date IS NOT NULL
         AND order_estimated_delivery_date >= order_purchase_timestamp
        THEN tsrange(order_purchase_timestamp, order_estimated_delivery_date, '[]')
        ELSE NULL
    END
FROM stg_orders
ON CONFLICT (order_id) DO UPDATE
SET
    delivered_carrier_at = EXCLUDED.delivered_carrier_at,
    delivered_customer_at = EXCLUDED.delivered_customer_at,
    estimated_delivery_at = EXCLUDED.estimated_delivery_at,
    carrier_delivery_window = EXCLUDED.carrier_delivery_window,
    estimated_delivery_window = EXCLUDED.estimated_delivery_window;

INSERT INTO reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM stg_reviews
ON CONFLICT (review_id, order_id) DO UPDATE
SET
    review_score = EXCLUDED.review_score,
    review_comment_title = EXCLUDED.review_comment_title,
    review_comment_message = EXCLUDED.review_comment_message,
    review_creation_date = EXCLUDED.review_creation_date,
    review_answer_timestamp = EXCLUDED.review_answer_timestamp;

REFRESH MATERIALIZED VIEW mv_sales_by_category_monthly;
REFRESH MATERIALIZED VIEW mv_customer_segments;
REFRESH MATERIALIZED VIEW mv_delivery_performance_by_state;

COMMIT;
