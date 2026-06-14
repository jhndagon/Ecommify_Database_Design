# Evidencias de la Etapa 2

Esta carpeta conserva resultados reproducibles del proceso de optimizacion.

## PostgreSQL

- `postgresql/resumen_metricas_postgresql.csv`: comparacion antes y despues.
- `postgresql/postgresql_execution_time_comparison.html`: tiempos comparativos.
- `postgresql/postgresql_improvement_pct.html`: porcentaje de mejora.
- Los archivos `postgresql_*.txt` contienen salidas originales de conexion, carga y planes.

## MongoDB

- `mongodb/resumen_carga_mongodb.csv`: documentos generados e importados.
- `mongodb/resumen_metricas_mongodb.csv`: comparacion completa antes y despues.
- `mongodb/mongodb_generated_documents.html`: grafica de documentos por coleccion.
- `mongodb/diagnostico_carga_mongodb.md`: diagnostico y estado de la medicion.
- Los archivos `mongodb_*.txt` contienen salidas originales de importacion y consultas.

## Capturas

Guardar en `capturas/` las pantallas de conexiones, tablas, colecciones, indices, planes,
tablas comparativas y graficas que se usaran en el video. Los notebooks de PostgreSQL,
MongoDB y metricas contienen el procedimiento utilizado para obtener estas evidencias.
