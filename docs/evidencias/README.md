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

La carpeta `capturas/` contiene gráficas de tiempos, porcentajes de mejora,
efficiency ratios, monitoreo y simulación teórica de sharding. Las capturas de
la interfaz de Supabase, Atlas Performance Advisor y slow query log se
completarán durante la preparación del video.
