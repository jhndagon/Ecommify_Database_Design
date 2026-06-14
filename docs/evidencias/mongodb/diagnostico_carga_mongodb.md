# Resultado de optimizacion MongoDB

## Resultado

- Se generaron e importaron 263,552 documentos en cuatro colecciones.
- Los archivos JSONL ocupan 201.42 MiB.
- Los cuatro registros de importacion reportan cero documentos fallidos.
- La carga original fue secuencial y estuvo limitada principalmente por transferencia hacia Atlas.

## Rendimiento

El baseline se capturo despues de eliminar todos los indices secundarios. Las cuatro consultas
`find` usaron `COLLSCAN`; la medicion optimizada uso `IXSCAN` y redujo los documentos examinados
al mismo orden que los documentos retornados.

El pipeline de resenas por categoria fue el mayor cuello de botella. El indice sobre la fecha y
el score de la resena, junto con el indice unico de `product_id` para el `$lookup`, redujo
drasticamente el trabajo acumulado. Los valores exactos se conservan en
`resumen_metricas_mongodb.csv`.

## Monitoreo

`monitoring_metrics.txt` conserva `dbStats`, `$indexStats`, contadores de operaciones, red y
conexiones disponibles en el tier actual.
