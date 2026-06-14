-- 004_materialized_views.sql
-- Vistas materializadas para consultas analíticas frecuentes.
-- No reemplazan el modelo transaccional; son proyecciones OLAP ligeras.

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_sales_by_category_monthly AS
SELECT
    date_trunc('month', o.order_purchase_timestamp)::date AS sales_month,
    COALESCE(pc.product_category_name_english, pc.product_category_name, 'uncategorized') AS category_name,
    COUNT(DISTINCT o.order_id) AS orders_count,
    COUNT(*) AS items_count,
    SUM(oi.price) AS gross_item_revenue,
    SUM(oi.freight_value) AS freight_revenue,
    SUM(oi.price + oi.freight_value) AS total_revenue,
    AVG(oi.price) AS avg_item_price
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_categories pc ON pc.product_category_name = p.product_category_name
GROUP BY
    date_trunc('month', o.order_purchase_timestamp)::date,
    COALESCE(pc.product_category_name_english, pc.product_category_name, 'uncategorized');

COMMENT ON MATERIALIZED VIEW mv_sales_by_category_monthly IS
'Agregado mensual de ventas por categoría para dashboards. Debe refrescarse después de cargas batch.';

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_sales_by_category_monthly
    ON mv_sales_by_category_monthly (sales_month, category_name);

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_customer_segments AS
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS orders_count,
        MIN(o.order_purchase_timestamp) AS first_purchase_at,
        MAX(o.order_purchase_timestamp) AS last_purchase_at,
        SUM(oi.price + oi.freight_value) AS lifetime_value
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    customer_unique_id,
    orders_count,
    first_purchase_at,
    last_purchase_at,
    lifetime_value,
    CASE
        WHEN orders_count >= 3 THEN 'repeat'
        WHEN lifetime_value >= 500 THEN 'high_value'
        ELSE 'standard'
    END AS segment
FROM customer_orders;

COMMENT ON MATERIALIZED VIEW mv_customer_segments IS
'Segmentación básica de compradores usando frecuencia y valor histórico. La regla es inicial y debe validarse con negocio.';

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_customer_segments
    ON mv_customer_segments (customer_unique_id);

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_delivery_performance_by_state AS
SELECT
    c.state AS customer_state,
    s.state AS seller_state,
    COUNT(*) AS items_count,
    AVG(EXTRACT(EPOCH FROM (d.delivered_customer_at - o.order_purchase_timestamp)) / 86400.0) AS avg_delivery_days,
    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY EXTRACT(EPOCH FROM (d.delivered_customer_at - o.order_purchase_timestamp)) / 86400.0
    ) AS median_delivery_days,
    AVG(oi.freight_value) AS avg_freight_value
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN deliveries d ON d.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN sellers s ON s.seller_id = oi.seller_id
WHERE d.delivered_customer_at IS NOT NULL
GROUP BY c.state, s.state;

COMMENT ON MATERIALIZED VIEW mv_delivery_performance_by_state IS
'Rendimiento logístico por estado cliente-vendedor para analizar flete y tiempos de entrega.';

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_delivery_performance_by_state
    ON mv_delivery_performance_by_state (customer_state, seller_state);

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_delivered_sales_by_category_monthly AS
SELECT
    date_trunc('month', o.order_purchase_timestamp)::date AS sales_month,
    COALESCE(
        pc.product_category_name_english,
        pc.product_category_name,
        'uncategorized'
    ) AS category_name,
    count(DISTINCT o.order_id) AS orders_count,
    sum(oi.price + oi.freight_value) AS total_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_categories pc
       ON pc.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY
    date_trunc('month', o.order_purchase_timestamp)::date,
    COALESCE(
        pc.product_category_name_english,
        pc.product_category_name,
        'uncategorized'
    );

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_delivered_sales_category_month
    ON mv_delivered_sales_by_category_monthly (sales_month, category_name);

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_delivery_performance_by_state_monthly AS
SELECT
    date_trunc('month', o.order_purchase_timestamp)::date AS sales_month,
    c.state AS customer_state,
    s.state AS seller_state,
    count(*) AS items_count,
    sum(
        EXTRACT(EPOCH FROM (
            d.delivered_customer_at - o.order_purchase_timestamp
        )) / 86400.0
    ) AS delivery_days_sum,
    sum(oi.freight_value) AS freight_value_sum
FROM orders o
JOIN deliveries d ON d.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN sellers s ON s.seller_id = oi.seller_id
WHERE o.order_status = 'delivered'
  AND d.delivered_customer_at IS NOT NULL
GROUP BY
    date_trunc('month', o.order_purchase_timestamp)::date,
    c.state,
    s.state;

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_delivery_state_monthly
    ON mv_delivery_performance_by_state_monthly (
        sales_month,
        customer_state,
        seller_state
    );

-- Ejemplo de refresco:
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_sales_by_category_monthly;
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_customer_segments;
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_delivery_performance_by_state;
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_delivered_sales_by_category_monthly;
-- REFRESH MATERIALIZED VIEW CONCURRENTLY mv_delivery_performance_by_state_monthly;
