-- 001_explain_baseline_without_secondary_indexes.sql
-- Captura planes "antes" dentro de una transaccion que se revierte.
-- Ejecutar despues de cargar datos, idealmente antes de aplicar 006_performance_indexes.sql.

\set ON_ERROR_STOP on
\timing on

BEGIN;

DROP INDEX IF EXISTS idx_orders_delivered_purchase_customer;
DROP INDEX IF EXISTS idx_orders_purchase_brin;
DROP INDEX IF EXISTS idx_order_items_order_covering;
DROP INDEX IF EXISTS idx_order_items_product_seller_covering;
DROP INDEX IF EXISTS idx_payments_order_type_covering;
DROP INDEX IF EXISTS idx_reviews_text_partial;
DROP INDEX IF EXISTS idx_deliveries_customer_date_brin;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    date_trunc('month', o.order_purchase_timestamp)::date AS sales_month,
    COALESCE(pc.product_category_name_english, pc.product_category_name, 'uncategorized') AS category_name,
    count(DISTINCT o.order_id) AS orders_count,
    sum(oi.price + oi.freight_value) AS total_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_categories pc ON pc.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= TIMESTAMP '2018-01-01'
  AND o.order_purchase_timestamp < TIMESTAMP '2018-09-01'
GROUP BY
    date_trunc('month', o.order_purchase_timestamp)::date,
    COALESCE(pc.product_category_name_english, pc.product_category_name, 'uncategorized')
ORDER BY total_revenue DESC
LIMIT 20;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    c.state AS customer_state,
    s.state AS seller_state,
    count(*) AS items_count,
    avg(EXTRACT(EPOCH FROM (d.delivered_customer_at - o.order_purchase_timestamp)) / 86400.0) AS avg_delivery_days,
    avg(oi.freight_value) AS avg_freight_value
FROM orders o
JOIN deliveries d ON d.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN sellers s ON s.seller_id = oi.seller_id
WHERE o.order_status = 'delivered'
  AND d.delivered_customer_at IS NOT NULL
  AND o.order_purchase_timestamp >= TIMESTAMP '2018-01-01'
  AND o.order_purchase_timestamp < TIMESTAMP '2018-09-01'
GROUP BY c.state, s.state
ORDER BY items_count DESC
LIMIT 25;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    c.customer_unique_id,
    count(DISTINCT o.order_id) AS orders_count,
    sum(oi.price + oi.freight_value) AS lifetime_value,
    max(o.order_purchase_timestamp) AS last_purchase_at
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE c.customer_unique_id = '8d50f5eadf50201ccdcedfb9e2ac8455'
GROUP BY c.customer_unique_id;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    product_category_name,
    product_category_name_english,
    similarity(product_category_name, 'telefonia') AS score
FROM product_categories
WHERE product_category_name % 'telefonia'
ORDER BY score DESC
LIMIT 10;

ROLLBACK;
