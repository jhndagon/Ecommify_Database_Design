# Evidencia de pruebas reales de carga y escalabilidad

Estas evidencias complementan las mediciones antes/después de PostgreSQL y
MongoDB. Cubren concurrencia, throughput, latencia p95, errores, degradación y
punto de quiebre mediante ejecución directa contra ambos motores.

## Metodología

- Niveles de concurrencia: 5, 10, 15 y 20 usuarios.
- Operaciones por usuario: 10.
- PostgreSQL: workload mixto de cuatro consultas analíticas.
- MongoDB: consulta de catálogo por categoría, precio y rating.
- Medición: apertura del cliente, conexión, red y ejecución de consulta.
- Herramientas: `psql`, `mongosh` y concurrencia con hilos desde el notebook.

Los workloads son diferentes. Por tanto, las métricas permiten evaluar la
escalabilidad de cada infraestructura, pero no declarar un ganador absoluto por
throughput o latencia.

## Resultados observados

PostgreSQL completó todas las operaciones hasta 15 usuarios. A 20 usuarios
registró 25% de errores `EMAXCONNSESSION`, correspondientes al límite de 15
clientes del pool de Supabase en modo sesión.

MongoDB completó las 500 operaciones sin errores. Su latencia p95 pasó de
1814,532 ms con 5 usuarios a 2928,824 ms con 20 usuarios, una degradación de
61,4%. No se observó un punto de quiebre, aunque sí saturación progresiva.

## Archivos

- `real_postgresql_load_results.csv`: métricas reales de PostgreSQL.
- `real_mongodb_load_results.csv`: métricas reales de MongoDB.
- `../../notebooks/Pruebas_Carga_Reales_Directas_DB.ipynb`: código,
  ejecución, tablas y gráficas de la prueba.

## Limitaciones

Cada operación inicia un proceso `psql` o `mongosh`, por lo que el tiempo
observado incluye el costo de arranque y conexión. Una evaluación de capacidad
de producción debe repetir el experimento con conexiones persistentes, varias
repeticiones por nivel y workloads funcionalmente equivalentes.
