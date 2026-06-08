-- 002_create_tables.sql
-- Diseño lógico normalizado mínimo en 3FN para el módulo transaccional.
-- Las claves foráneas e índices secundarios se agregan en 003_constraints_indexes.sql
-- para facilitar cargas iniciales del dataset Olist.

CREATE TABLE IF NOT EXISTS buyers (
    customer_unique_id TEXT PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE buyers IS
'Identidad única del comprador. Se separa de customers porque customer_id representa una instancia de compra/dirección y customer_unique_id agrupa compras repetidas.';

CREATE TABLE IF NOT EXISTS locations (
    zip_code_prefix INTEGER PRIMARY KEY,
    city TEXT NOT NULL,
    state CHAR(2) NOT NULL,
    coordinates geography(Point, 4326),
    source_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE locations IS
'Ubicación deduplicada/agregada por prefijo postal. source_metadata conserva trazabilidad de agregación de geolocation sin desnormalizar clientes o vendedores.';
COMMENT ON COLUMN locations.coordinates IS
'Punto geográfico PostGIS para análisis de distancia; se deriva de lat/lng agregadas por zip_code_prefix.';
COMMENT ON COLUMN locations.source_metadata IS
'JSONB técnico para registrar método de agregación, cantidad de puntos originales o advertencias de calidad geográfica.';

CREATE TABLE IF NOT EXISTS customers (
    customer_id TEXT PRIMARY KEY,
    customer_unique_id TEXT NOT NULL,
    zip_code_prefix INTEGER,
    city TEXT NOT NULL,
    state CHAR(2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE customers IS
'Instancia de cliente/envío asociada a pedidos. Mantiene customer_id como clave operativa y customer_unique_id como referencia al comprador.';

CREATE TABLE IF NOT EXISTS sellers (
    seller_id TEXT PRIMARY KEY,
    zip_code_prefix INTEGER,
    city TEXT NOT NULL,
    state CHAR(2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE sellers IS
'Vendedores del marketplace; su ubicación soporta análisis logístico y cálculo de distancia vendedor-cliente.';

CREATE TABLE IF NOT EXISTS product_categories (
    product_category_name TEXT PRIMARY KEY,
    product_category_name_english TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE product_categories IS
'Catálogo controlado de categorías. El nombre original se conserva como clave estable; la traducción es atributo descriptivo opcional.';

CREATE TABLE IF NOT EXISTS products (
    product_id TEXT PRIMARY KEY,
    product_category_name TEXT,
    product_name_length INTEGER,
    product_description_length INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER,
    product_attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
    product_image_urls TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE products IS
'Productos vendidos en Ecommify. El núcleo medible permanece en columnas normales; JSONB y arrays quedan para atributos extensibles del catálogo.';
COMMENT ON COLUMN products.product_attributes IS
'JSONB justificado para especificaciones variables por categoría, sin forzar columnas nulas o tablas EAV prematuras.';
COMMENT ON COLUMN products.product_image_urls IS
'Array de URLs de imágenes cuando Ecommify gestione catálogo propio; en Olist solo existe cantidad de fotos.';

CREATE TABLE IF NOT EXISTS orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL,
    order_status TEXT NOT NULL,
    order_purchase_timestamp TIMESTAMP NOT NULL,
    order_approved_at TIMESTAMP,
    order_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE orders IS
'Cabecera transaccional del pedido. Las fechas de entrega se separan en deliveries para mantener responsabilidades claras y permitir reglas logísticas.';
COMMENT ON COLUMN orders.order_metadata IS
'JSONB reservado para trazas operativas no estructuradas sin afectar el modelo relacional principal.';

CREATE TABLE IF NOT EXISTS order_items (
    order_id TEXT NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id TEXT NOT NULL,
    seller_id TEXT NOT NULL,
    shipping_limit_date TIMESTAMP NOT NULL,
    price NUMERIC(12, 2) NOT NULL,
    freight_value NUMERIC(12, 2) NOT NULL,
    item_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (order_id, order_item_id)
);

COMMENT ON TABLE order_items IS
'Detalle de productos vendidos por pedido. La clave compuesta refleja el grano real de Olist: múltiples items por order_id.';

CREATE TABLE IF NOT EXISTS payments (
    order_id TEXT NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type TEXT NOT NULL,
    payment_installments INTEGER NOT NULL,
    payment_value NUMERIC(12, 2) NOT NULL,
    payment_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (order_id, payment_sequential)
);

COMMENT ON TABLE payments IS
'Pagos asociados a pedidos. payment_sequential permite representar pagos parciales o combinados para una misma orden.';

CREATE TABLE IF NOT EXISTS deliveries (
    order_id TEXT PRIMARY KEY,
    delivered_carrier_at TIMESTAMP,
    delivered_customer_at TIMESTAMP,
    estimated_delivery_at TIMESTAMP,
    carrier_delivery_window TSRANGE,
    estimated_delivery_window TSRANGE,
    delivery_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE deliveries IS
'Información logística del pedido. Se separa de orders porque sus fechas pueden ser nulas o variar según estado operativo.';
COMMENT ON COLUMN deliveries.carrier_delivery_window IS
'TSRANGE opcional para representar ventana real entre despacho al carrier y entrega al cliente.';
COMMENT ON COLUMN deliveries.estimated_delivery_window IS
'TSRANGE opcional para representar promesa/ventana estimada de entrega cuando el negocio la defina.';

CREATE TABLE IF NOT EXISTS reviews (
    review_id TEXT NOT NULL,
    order_id TEXT NOT NULL,
    review_score INTEGER NOT NULL,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP NOT NULL,
    review_answer_timestamp TIMESTAMP,
    review_tags TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    review_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (review_id, order_id)
);

COMMENT ON TABLE reviews IS
'Reseñas de pedidos. Los comentarios son opcionales según el EDA y review_tags permite clasificaciones futuras sin desnormalizar el texto.';
COMMENT ON COLUMN reviews.review_tags IS
'Array para etiquetas derivadas de moderación, sentimiento o atención al cliente.';
