-- 000_analyze_database.sql
-- Actualiza estadisticas del optimizador despues de cargar datos y despues de crear indices.

\set ON_ERROR_STOP on
\timing on

ANALYZE buyers;
ANALYZE locations;
ANALYZE customers;
ANALYZE sellers;
ANALYZE product_categories;
ANALYZE products;
ANALYZE orders;
ANALYZE order_items;
ANALYZE payments;
ANALYZE deliveries;
ANALYZE reviews;
ANALYZE mv_sales_by_category_monthly;
ANALYZE mv_customer_segments;
ANALYZE mv_delivery_performance_by_state;
