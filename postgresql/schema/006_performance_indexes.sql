-- 006_performance_indexes.sql
-- Indices enfocados en las consultas criticas de la Etapa 2.
-- Ejecutar despues de 003_constraints_indexes.sql y antes de capturar EXPLAIN final.

CREATE INDEX IF NOT EXISTS idx_customers_unique_id
    ON customers (customer_unique_id);

CREATE INDEX IF NOT EXISTS idx_orders_status_purchase
    ON orders (order_status, order_purchase_timestamp);

CREATE INDEX IF NOT EXISTS idx_categories_name_trgm
    ON product_categories
    USING GIN (product_category_name gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_orders_delivered_purchase_customer
    ON orders (order_purchase_timestamp, customer_id)
    WHERE order_status = 'delivered';

CREATE INDEX IF NOT EXISTS idx_orders_purchase_brin
    ON orders
    USING BRIN (order_purchase_timestamp);

CREATE INDEX IF NOT EXISTS idx_order_items_order_covering
    ON order_items (order_id, product_id, seller_id)
    INCLUDE (price, freight_value);

CREATE INDEX IF NOT EXISTS idx_order_items_product_seller_covering
    ON order_items (product_id, seller_id)
    INCLUDE (price, freight_value);

CREATE INDEX IF NOT EXISTS idx_payments_order_type_covering
    ON payments (order_id, payment_type)
    INCLUDE (payment_value, payment_installments);

CREATE INDEX IF NOT EXISTS idx_reviews_text_partial
    ON reviews (review_score, review_creation_date)
    WHERE review_comment_message IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_deliveries_customer_date_brin
    ON deliveries
    USING BRIN (delivered_customer_at)
    WHERE delivered_customer_at IS NOT NULL;

ANALYZE customers;
ANALYZE orders;
ANALYZE order_items;
ANALYZE product_categories;
