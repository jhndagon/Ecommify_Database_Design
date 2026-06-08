-- 003_constraints_indexes.sql
-- Claves foráneas, constraints de negocio e índices para el modelo lógico.

ALTER TABLE customers
    ADD CONSTRAINT fk_customers_buyer
    FOREIGN KEY (customer_unique_id)
    REFERENCES buyers (customer_unique_id);

ALTER TABLE customers
    ADD CONSTRAINT fk_customers_location
    FOREIGN KEY (zip_code_prefix)
    REFERENCES locations (zip_code_prefix);

ALTER TABLE sellers
    ADD CONSTRAINT fk_sellers_location
    FOREIGN KEY (zip_code_prefix)
    REFERENCES locations (zip_code_prefix);

ALTER TABLE products
    ADD CONSTRAINT fk_products_category
    FOREIGN KEY (product_category_name)
    REFERENCES product_categories (product_category_name);

ALTER TABLE orders
    ADD CONSTRAINT fk_orders_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id);

ALTER TABLE order_items
    ADD CONSTRAINT fk_order_items_order
    FOREIGN KEY (order_id)
    REFERENCES orders (order_id)
    ON DELETE CASCADE;

ALTER TABLE order_items
    ADD CONSTRAINT fk_order_items_product
    FOREIGN KEY (product_id)
    REFERENCES products (product_id);

ALTER TABLE order_items
    ADD CONSTRAINT fk_order_items_seller
    FOREIGN KEY (seller_id)
    REFERENCES sellers (seller_id);

ALTER TABLE payments
    ADD CONSTRAINT fk_payments_order
    FOREIGN KEY (order_id)
    REFERENCES orders (order_id)
    ON DELETE CASCADE;

ALTER TABLE deliveries
    ADD CONSTRAINT fk_deliveries_order
    FOREIGN KEY (order_id)
    REFERENCES orders (order_id)
    ON DELETE CASCADE;

ALTER TABLE reviews
    ADD CONSTRAINT fk_reviews_order
    FOREIGN KEY (order_id)
    REFERENCES orders (order_id)
    ON DELETE CASCADE;

-- Constraints de dominio. Se mantienen moderados porque el EDA muestra outliers
-- plausibles que deben validarse, no eliminarse automáticamente.

ALTER TABLE locations
    ADD CONSTRAINT chk_locations_state_format
    CHECK (state ~ '^[A-Z]{2}$');

ALTER TABLE locations
    ADD CONSTRAINT chk_locations_zip_positive
    CHECK (zip_code_prefix > 0);

ALTER TABLE customers
    ADD CONSTRAINT chk_customers_state_format
    CHECK (state ~ '^[A-Z]{2}$');

ALTER TABLE sellers
    ADD CONSTRAINT chk_sellers_state_format
    CHECK (state ~ '^[A-Z]{2}$');

ALTER TABLE products
    ADD CONSTRAINT chk_products_measures_non_negative
    CHECK (
        COALESCE(product_name_length, 0) >= 0
        AND COALESCE(product_description_length, 0) >= 0
        AND COALESCE(product_photos_qty, 0) >= 0
        AND COALESCE(product_weight_g, 0) >= 0
        AND COALESCE(product_length_cm, 0) >= 0
        AND COALESCE(product_height_cm, 0) >= 0
        AND COALESCE(product_width_cm, 0) >= 0
    );

ALTER TABLE orders
    ADD CONSTRAINT chk_orders_status
    CHECK (order_status IN (
        'created',
        'approved',
        'invoiced',
        'processing',
        'shipped',
        'delivered',
        'unavailable',
        'canceled'
    ));

ALTER TABLE orders
    ADD CONSTRAINT chk_orders_approved_after_purchase
    CHECK (
        order_approved_at IS NULL
        OR order_approved_at >= order_purchase_timestamp
    );

ALTER TABLE order_items
    ADD CONSTRAINT chk_order_items_positive_sequence
    CHECK (order_item_id > 0);

ALTER TABLE order_items
    ADD CONSTRAINT chk_order_items_amounts_non_negative
    CHECK (price >= 0 AND freight_value >= 0);

ALTER TABLE payments
    ADD CONSTRAINT chk_payments_positive_sequence
    CHECK (payment_sequential > 0);

ALTER TABLE payments
    ADD CONSTRAINT chk_payments_installments_non_negative
    CHECK (payment_installments >= 0);

ALTER TABLE payments
    ADD CONSTRAINT chk_payments_value_non_negative
    CHECK (payment_value >= 0);

ALTER TABLE payments
    ADD CONSTRAINT chk_payments_type
    CHECK (payment_type IN (
        'credit_card',
        'boleto',
        'voucher',
        'debit_card',
        'not_defined'
    ));

ALTER TABLE deliveries
    ADD CONSTRAINT chk_deliveries_customer_after_carrier
    CHECK (
        delivered_carrier_at IS NULL
        OR delivered_customer_at IS NULL
        OR delivered_customer_at >= delivered_carrier_at
    );

ALTER TABLE deliveries
    ADD CONSTRAINT chk_deliveries_window_order
    CHECK (
        carrier_delivery_window IS NULL
        OR isempty(carrier_delivery_window) = FALSE
    );

ALTER TABLE reviews
    ADD CONSTRAINT chk_reviews_score_range
    CHECK (review_score BETWEEN 1 AND 5);

ALTER TABLE reviews
    ADD CONSTRAINT chk_reviews_answer_after_creation
    CHECK (
        review_answer_timestamp IS NULL
        OR review_answer_timestamp >= review_creation_date
    );

-- Índices de relación y consulta frecuente.

CREATE INDEX IF NOT EXISTS idx_customers_unique_id
    ON customers (customer_unique_id);

CREATE INDEX IF NOT EXISTS idx_customers_location
    ON customers (zip_code_prefix, state);

CREATE INDEX IF NOT EXISTS idx_sellers_location
    ON sellers (zip_code_prefix, state);

CREATE INDEX IF NOT EXISTS idx_products_category
    ON products (product_category_name);

CREATE INDEX IF NOT EXISTS idx_orders_customer
    ON orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_status_purchase
    ON orders (order_status, order_purchase_timestamp);

CREATE INDEX IF NOT EXISTS idx_order_items_product
    ON order_items (product_id);

CREATE INDEX IF NOT EXISTS idx_order_items_seller
    ON order_items (seller_id);

CREATE INDEX IF NOT EXISTS idx_order_items_shipping_limit
    ON order_items (shipping_limit_date);

CREATE INDEX IF NOT EXISTS idx_payments_type
    ON payments (payment_type);

CREATE INDEX IF NOT EXISTS idx_deliveries_estimated_at
    ON deliveries (estimated_delivery_at);

CREATE INDEX IF NOT EXISTS idx_reviews_order
    ON reviews (order_id);

CREATE INDEX IF NOT EXISTS idx_reviews_review_id
    ON reviews (review_id);

CREATE INDEX IF NOT EXISTS idx_reviews_score
    ON reviews (review_score);

-- Índices para tipos avanzados.

CREATE INDEX IF NOT EXISTS idx_locations_coordinates_gist
    ON locations
    USING GIST (coordinates);

CREATE INDEX IF NOT EXISTS idx_products_attributes_gin
    ON products
    USING GIN (product_attributes);

CREATE INDEX IF NOT EXISTS idx_products_image_urls_gin
    ON products
    USING GIN (product_image_urls);

CREATE INDEX IF NOT EXISTS idx_reviews_tags_gin
    ON reviews
    USING GIN (review_tags);

CREATE INDEX IF NOT EXISTS idx_deliveries_carrier_window_gist
    ON deliveries
    USING GIST (carrier_delivery_window);

CREATE INDEX IF NOT EXISTS idx_deliveries_estimated_window_gist
    ON deliveries
    USING GIST (estimated_delivery_window);

-- Búsqueda tolerante a errores con pg_trgm.
CREATE INDEX IF NOT EXISTS idx_categories_name_trgm
    ON product_categories
    USING GIN (product_category_name gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_categories_name_en_trgm
    ON product_categories
    USING GIN (product_category_name_english gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_locations_city_trgm
    ON locations
    USING GIN (city gin_trgm_ops);
