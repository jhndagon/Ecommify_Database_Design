-- Evidencia de partition pruning y comparacion con la tabla no particionada.

\set ON_ERROR_STOP on
\timing on

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT count(*)
FROM orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-01-01'
  AND order_purchase_timestamp < TIMESTAMP '2018-02-01';

EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT count(*)
FROM orders_partitioned
WHERE order_purchase_timestamp >= TIMESTAMP '2018-01-01'
  AND order_purchase_timestamp < TIMESTAMP '2018-02-01';

SELECT
    parent.relname AS partitioned_table,
    count(child.oid) AS partitions
FROM pg_inherits
JOIN pg_class parent ON parent.oid = pg_inherits.inhparent
JOIN pg_class child ON child.oid = pg_inherits.inhrelid
WHERE parent.relname = 'orders_partitioned'
GROUP BY parent.relname;
