-- Elimina indices secundarios usados por las consultas del benchmark.
-- Conserva PK, unique constraints y los indices necesarios para integridad.

\set ON_ERROR_STOP on

DROP INDEX IF EXISTS idx_customers_unique_id;
DROP INDEX IF EXISTS idx_orders_status_purchase;
DROP INDEX IF EXISTS idx_categories_name_trgm;
DROP INDEX IF EXISTS idx_orders_delivered_purchase_customer;
DROP INDEX IF EXISTS idx_orders_purchase_brin;
DROP INDEX IF EXISTS idx_order_items_order_covering;
DROP INDEX IF EXISTS idx_order_items_product_seller_covering;
DROP INDEX IF EXISTS idx_payments_order_type_covering;
DROP INDEX IF EXISTS idx_reviews_text_partial;
DROP INDEX IF EXISTS idx_deliveries_customer_date_brin;

ANALYZE customers;
ANALYZE orders;
ANALYZE order_items;
ANALYZE product_categories;
