-- 002_explain_optimized.sql
-- Captura planes "despues" con indices secundarios y especializados aplicados.

\set ON_ERROR_STOP on
\timing on

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    sales_month,
    category_name,
    orders_count,
    total_revenue
FROM mv_delivered_sales_by_category_monthly
WHERE sales_month >= DATE '2018-01-01'
  AND sales_month < DATE '2018-09-01'
ORDER BY total_revenue DESC
LIMIT 20;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    customer_state,
    seller_state,
    sum(items_count) AS items_count,
    sum(delivery_days_sum) / sum(items_count) AS avg_delivery_days,
    sum(freight_value_sum) / sum(items_count) AS avg_freight_value
FROM mv_delivery_performance_by_state_monthly
WHERE sales_month >= DATE '2018-01-01'
  AND sales_month < DATE '2018-09-01'
GROUP BY customer_state, seller_state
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
