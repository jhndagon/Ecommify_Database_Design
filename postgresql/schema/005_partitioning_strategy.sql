-- 005_partitioning_strategy.sql
-- Implementacion declarativa real para consultas temporales de pedidos.
-- Mantiene orders como fuente transaccional y crea una proyeccion particionada
-- reproducible para demostrar partition pruning sin romper las FK existentes.

CREATE TABLE IF NOT EXISTS orders_partitioned (
    order_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    order_status TEXT NOT NULL,
    order_purchase_timestamp TIMESTAMP NOT NULL,
    order_approved_at TIMESTAMP,
    order_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (order_id, order_purchase_timestamp),
    CONSTRAINT fk_orders_partitioned_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT chk_orders_partitioned_status
        CHECK (order_status IN (
            'created', 'approved', 'invoiced', 'processing',
            'shipped', 'delivered', 'unavailable', 'canceled'
        ))
) PARTITION BY RANGE (order_purchase_timestamp);

DO $$
DECLARE
    partition_start DATE := DATE '2016-01-01';
    partition_end DATE;
    partition_name TEXT;
BEGIN
    WHILE partition_start < DATE '2019-01-01' LOOP
        partition_end := (partition_start + INTERVAL '1 month')::date;
        partition_name := format(
            'orders_partitioned_%s',
            to_char(partition_start, 'YYYY_MM')
        );

        EXECUTE format(
            'CREATE TABLE IF NOT EXISTS %I PARTITION OF orders_partitioned
             FOR VALUES FROM (%L) TO (%L)',
            partition_name,
            partition_start,
            partition_end
        );

        partition_start := partition_end;
    END LOOP;
END
$$;

CREATE TABLE IF NOT EXISTS orders_partitioned_default
    PARTITION OF orders_partitioned DEFAULT;

CREATE INDEX IF NOT EXISTS idx_orders_partitioned_status_purchase
    ON orders_partitioned (order_status, order_purchase_timestamp);

CREATE INDEX IF NOT EXISTS idx_orders_partitioned_customer_purchase
    ON orders_partitioned (customer_id, order_purchase_timestamp DESC);

INSERT INTO orders_partitioned (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_metadata,
    created_at
)
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_metadata,
    created_at
FROM orders
ON CONFLICT (order_id, order_purchase_timestamp) DO UPDATE
SET
    customer_id = EXCLUDED.customer_id,
    order_status = EXCLUDED.order_status,
    order_approved_at = EXCLUDED.order_approved_at,
    order_metadata = EXCLUDED.order_metadata;

ANALYZE orders_partitioned;

DO $$
DECLARE
    source_count BIGINT;
    partitioned_count BIGINT;
BEGIN
    SELECT count(*) INTO source_count FROM orders;
    SELECT count(*) INTO partitioned_count FROM orders_partitioned;

    IF source_count <> partitioned_count THEN
        RAISE EXCEPTION
            'Partition migration mismatch: orders=%, orders_partitioned=%',
            source_count,
            partitioned_count;
    END IF;
END
$$;

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT count(*)
FROM orders_partitioned
WHERE order_purchase_timestamp >= TIMESTAMP '2018-01-01'
  AND order_purchase_timestamp < TIMESTAMP '2018-02-01';
