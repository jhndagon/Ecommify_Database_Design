-- 005_partitioning_strategy.sql
-- Estrategia de particionamiento propuesta para crecimiento del módulo.
-- El esquema mínimo crea orders como tabla normal para simplificar carga inicial.
-- Si el volumen crece, migrar orders/order_items/payments/deliveries/reviews
-- a particiones por fecha de compra, usando orders como raíz temporal.

CREATE TABLE IF NOT EXISTS partitioning_strategy (
    strategy_name TEXT PRIMARY KEY,
    applies_to TEXT[] NOT NULL,
    partition_key TEXT NOT NULL,
    partition_type TEXT NOT NULL,
    retention_policy TEXT,
    notes TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE partitioning_strategy IS
'Documenta la estrategia de particionamiento recomendada sin alterar la tabla orders inicial.';

INSERT INTO partitioning_strategy (
    strategy_name,
    applies_to,
    partition_key,
    partition_type,
    retention_policy,
    notes
)
VALUES (
    'orders_monthly_by_purchase_timestamp',
    ARRAY['orders', 'order_items', 'payments', 'deliveries', 'reviews'],
    'orders.order_purchase_timestamp',
    'RANGE monthly',
    'Mantener particiones hot de meses recientes y particiones cold históricas; ajustar según SLA de consultas.',
    'Usar particionamiento mensual cuando el volumen de pedidos haga costosos los escaneos por fecha. Las tablas hijas deben conservar PK/FK locales y los índices principales por customer_id, status y product/seller joins.'
)
ON CONFLICT (strategy_name) DO UPDATE
SET
    applies_to = EXCLUDED.applies_to,
    partition_key = EXCLUDED.partition_key,
    partition_type = EXCLUDED.partition_type,
    retention_policy = EXCLUDED.retention_policy,
    notes = EXCLUDED.notes;

-- Plantilla no ejecutada automáticamente para una futura tabla particionada.
-- Se deja como referencia para la entrega técnica:
--
-- CREATE TABLE orders_partitioned (
--     LIKE orders INCLUDING DEFAULTS INCLUDING CONSTRAINTS
-- ) PARTITION BY RANGE (order_purchase_timestamp);
--
-- CREATE TABLE orders_2018_01 PARTITION OF orders_partitioned
--     FOR VALUES FROM ('2018-01-01') TO ('2018-02-01');
--
-- Para producción, crear particiones mediante job mensual antes de recibir datos
-- del nuevo mes y mover datos históricos con INSERT INTO ... SELECT validado.

