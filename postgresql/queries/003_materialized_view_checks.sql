-- 003_materialized_view_checks.sql
-- Validaciones de vistas materializadas usadas como proyecciones analiticas.

\set ON_ERROR_STOP on
\timing on

REFRESH MATERIALIZED VIEW mv_sales_by_category_monthly;
REFRESH MATERIALIZED VIEW mv_customer_segments;
REFRESH MATERIALIZED VIEW mv_delivery_performance_by_state;
REFRESH MATERIALIZED VIEW mv_delivered_sales_by_category_monthly;
REFRESH MATERIALIZED VIEW mv_delivery_performance_by_state_monthly;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    sales_month,
    category_name,
    orders_count,
    total_revenue
FROM mv_sales_by_category_monthly
WHERE sales_month >= DATE '2018-01-01'
  AND sales_month < DATE '2018-09-01'
ORDER BY total_revenue DESC
LIMIT 20;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    segment,
    count(*) AS customers_count,
    avg(lifetime_value) AS avg_lifetime_value
FROM mv_customer_segments
GROUP BY segment
ORDER BY customers_count DESC;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT
    customer_state,
    seller_state,
    items_count,
    avg_delivery_days,
    avg_freight_value
FROM mv_delivery_performance_by_state
ORDER BY items_count DESC
LIMIT 25;
