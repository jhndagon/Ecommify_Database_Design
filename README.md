# Ecommify_Database_Design

Repositorio del entregable evaluativo de la Etapa 2: implementacion tecnica optimizada en PostgreSQL/Supabase y MongoDB Atlas para Ecommify.

## Objetivo

Consolidar el modulo transaccional en PostgreSQL y el modulo documental/analitico en MongoDB, con scripts reproducibles, evidencias cuantitativas de rendimiento y decisiones arquitectonicas justificadas.

## Entregables incluidos

- Evidencias de carga y escalabilidad: `docs/evidencias/load_tests/`.
- Notebook de pruebas reales concurrentes directas a DB: `notebooks/Pruebas_Carga_Reales_Directas_DB.ipynb`.
- Grafica consolidada de carga real: `docs/evidencias/capturas/05_pruebas_carga_reales.png`.
- Guia de evidencias: `docs/evidencias/README.md`.
- Scripts DDL PostgreSQL: `postgresql/schema/`.
- Carga CSV PostgreSQL: `postgresql/seed_data/001_load_olist_csv.sql`.
- Queries criticas con `EXPLAIN`: `postgresql/queries/`.
- Modelo MongoDB: `mongodb/schema/mongodb_collections.md`.
- Scripts MongoDB de colecciones e indices: `mongodb/scripts/`.
- Consultas y pipelines MongoDB con `.explain()`: `mongodb/queries/`.
- Generacion de read models MongoDB incluida en `notebooks/Etapa_2_MongoDB.ipynb`.
- Notebook EDA: `notebooks/Data_Exploration_Analysis.ipynb`.
- Notebook PostgreSQL Etapa 2: `notebooks/Etapa_2_PostgreSQL.ipynb`.
- Notebook MongoDB Etapa 2: `notebooks/Etapa_2_MongoDB.ipynb`.
- Notebook de metricas: `notebooks/Metricas_desde_evidencias.ipynb`.
- Resumen EDA: `docs/EDA_Resumen.md`.

## Estructura del repositorio

```text
Ecommify_Database_Design/
├── README.md
├── data/
├── docs/
│   ├── evidencias/
│   └── figures/
├── mongodb/
│   ├── queries/
│   ├── schema/
│   └── scripts/
├── postgresql/
│   ├── queries/
│   ├── schema/
│   └── seed_data/
└── notebooks/
```

## Variables de entorno

Antes de ejecutar los scripts, definir las conexiones a las bases de datos.

### Agregar variables temporalmente

```bash
export DATABASE_URL="postgresql://USUARIO:CONTRASENA@HOST:PUERTO/BASE_DE_DATOS?sslmode=require"
export MONGODB_URI="mongodb+srv://USUARIO:CONTRASENA@CLUSTER/BASE_DE_DATOS?retryWrites=true&w=majority"
export MONGODB_DATABASE="ecommify"
```

Estas variables solo quedan disponibles en la terminal actual.

### Agregar variables con archivo `.env`

Crear un archivo `.env` local en la raiz del repositorio:

```bash
DATABASE_URL="postgresql://USUARIO:CONTRASENA@HOST:PUERTO/BASE_DE_DATOS?sslmode=require"
MONGODB_DATABASE="ecommify"
MONGODB_USERNAME="USUARIO_ATLAS"
MONGODB_PASSWORD="CONTRASENA_ATLAS"
MONGODB_CLUSTER_HOST="cluster0.example.mongodb.net"
```

El notebook construye `MONGODB_URI` y codifica usuario/contrasena de forma segura. Como alternativa, se puede definir directamente:

```bash
MONGODB_URI="mongodb+srv://USUARIO:CONTRASENA_CODIFICADA@CLUSTER/BASE_DE_DATOS?retryWrites=true&w=majority"
```

Cargarlo en la terminal:

```bash
source .env
```

El archivo `.env` no debe subirse al repositorio. Ya esta ignorado por `.gitignore`.

### Usar variables desde el notebook

Los notebooks no siempre heredan las variables cargadas con `source .env` en otra terminal. Los notebooks `notebooks/Etapa_2_PostgreSQL.ipynb` y `notebooks/Etapa_2_MongoDB.ipynb` incluyen una celda inicial que carga `.env` directamente:

```python
load_env_file()
env_status()
```

Ejecutar esa celda antes de crear/poblar PostgreSQL o MongoDB desde el notebook.

El notebook ejecuta una prueba `ping` antes de crear colecciones o importar documentos. Si la autenticacion falla, detiene el flujo y muestra el error.

### Verificar variables cargadas

```bash
echo "$DATABASE_URL"
echo "$MONGODB_URI"
echo "$MONGODB_DATABASE"
```

### Usar variables

PostgreSQL/Supabase:

```bash
psql "$DATABASE_URL" -f postgresql/schema/001_create_extensions.sql
```

MongoDB Atlas:

```bash
mongosh "$MONGODB_URI" mongodb/scripts/001_create_collections.js
```

### Eliminar variables de la sesion actual

```bash
unset DATABASE_URL
unset MONGODB_URI
unset MONGODB_DATABASE
unset MONGODB_USERNAME
unset MONGODB_PASSWORD
unset MONGODB_CLUSTER_HOST
```

Si se uso un archivo `.env`, eliminarlo manualmente cuando ya no se necesite:

```bash
rm .env
```

### Corregir `MongoServerError: bad auth`

1. Cambiar la contrasena del usuario de base de datos de Atlas si fue expuesta en una terminal, notebook o log.
2. Confirmar que se esta usando un usuario de **Database Access**, no el usuario de inicio de sesion de Atlas.
3. Dar al usuario permisos de lectura/escritura sobre la base `ecommify`.
4. Actualizar `.env` con `MONGODB_USERNAME`, `MONGODB_PASSWORD` y `MONGODB_CLUSTER_HOST`.
5. Reiniciar el kernel del notebook.
6. Ejecutar las celdas desde el inicio: carga de `.env`, estado de herramientas y prueba de conexion.
7. Confirmar que `docs/evidencias/mongodb_connection_test.txt` contiene un resultado con `ok: 1`.

El error `bad auth` indica que se alcanzo el cluster, pero Atlas rechazo las credenciales. No es un problema de los JSONL.

## Setup PostgreSQL

Ejecutar desde la raiz del repositorio:

```bash
psql "$DATABASE_URL" -f postgresql/schema/001_create_extensions.sql
psql "$DATABASE_URL" -f postgresql/schema/002_create_tables.sql
psql "$DATABASE_URL" -f postgresql/schema/004_materialized_views.sql
psql "$DATABASE_URL" -f postgresql/seed_data/001_load_olist_csv.sql
psql "$DATABASE_URL" -f postgresql/queries/000_analyze_database.sql
psql "$DATABASE_URL" -f postgresql/schema/003_constraints_indexes.sql
psql "$DATABASE_URL" -f postgresql/schema/006_performance_indexes.sql
psql "$DATABASE_URL" -f postgresql/schema/005_partitioning_strategy.sql
```

Para capturar un baseline limpio:

```bash
psql "$DATABASE_URL" -f postgresql/queries/000_drop_benchmark_indexes.sql
psql "$DATABASE_URL" -f postgresql/queries/000_analyze_database.sql
psql "$DATABASE_URL" -f postgresql/queries/001_explain_baseline_without_secondary_indexes.sql
psql "$DATABASE_URL" -f postgresql/schema/003_constraints_indexes.sql
psql "$DATABASE_URL" -f postgresql/schema/006_performance_indexes.sql
psql "$DATABASE_URL" -f postgresql/schema/004_materialized_views.sql
psql "$DATABASE_URL" -f postgresql/queries/002_explain_optimized.sql
psql "$DATABASE_URL" -f postgresql/schema/005_partitioning_strategy.sql
psql "$DATABASE_URL" -f postgresql/queries/004_partition_pruning_checks.sql
```

Para una comparacion antes/despues limpia, ejecutar el baseline antes de `postgresql/schema/003_constraints_indexes.sql` y `postgresql/schema/006_performance_indexes.sql`. El notebook `notebooks/Etapa_2_PostgreSQL.ipynb` separa esas fases.

## Setup MongoDB

Generar los read models locales ejecutando la seccion 4 de
`notebooks/Etapa_2_MongoDB.ipynb`.

Crear colecciones, importar documentos y crear indices:

```bash
mongosh "$MONGODB_URI" mongodb/scripts/001_create_collections.js
mongoimport --uri "$MONGODB_URI" --collection product_catalog --file mongodb/generated/product_catalog.jsonl
mongoimport --uri "$MONGODB_URI" --collection product_reviews --file mongodb/generated/product_reviews.jsonl
mongoimport --uri "$MONGODB_URI" --collection customer_behavior_summary --file mongodb/generated/customer_behavior_summary.jsonl
mongoimport --uri "$MONGODB_URI" --collection search_documents --file mongodb/generated/search_documents.jsonl
mongosh "$MONGODB_URI" mongodb/scripts/002_create_indexes.js
```

Capturar evidencias:

```bash
mongosh "$MONGODB_URI" mongodb/queries/001_optimized_find_queries.js
mongosh "$MONGODB_URI" mongodb/queries/002_aggregation_pipelines.js
```

Para comparar rendimiento MongoDB, eliminar primero los índices secundarios,
ejecutar las consultas base, crear los índices y repetir las consultas:

```bash
mongosh "$MONGODB_URI" mongodb/scripts/000_drop_benchmark_indexes.js
mongosh "$MONGODB_URI" mongodb/queries/001_optimized_find_queries.js
mongosh "$MONGODB_URI" mongodb/queries/002_aggregation_pipelines.js
mongosh "$MONGODB_URI" mongodb/scripts/002_create_indexes.js
mongosh "$MONGODB_URI" mongodb/queries/001_optimized_find_queries.js
mongosh "$MONGODB_URI" mongodb/queries/002_aggregation_pipelines.js
mongosh "$MONGODB_URI" mongodb/queries/003_monitoring_metrics.js
```

## Validacion local

Ejecutar los notebooks de PostgreSQL y MongoDB en orden. Luego ejecutar
`notebooks/Metricas_desde_evidencias.ipynb` para revisar tablas, graficas y conclusiones.

### Pruebas reales de carga directa a base de datos

La carpeta `docs/evidencias/load_tests/` contiene los resultados observados de
las pruebas concurrentes directas contra PostgreSQL y MongoDB. Todo el codigo
para repetir la prueba esta contenido en
`notebooks/Pruebas_Carga_Reales_Directas_DB.ipynb`.

Resultados esperados:

- `docs/evidencias/load_tests/real_postgresql_load_results.csv`.
- `docs/evidencias/load_tests/real_mongodb_load_results.csv`.

El notebook `notebooks/Pruebas_Carga_Reales_Directas_DB.ipynb` genera, carga y
compara los CSV de throughput, latencia p95, errores y degradacion. Para repetir
las pruebas reales, abrirlo y ejecutarlo por secciones. Los workloads de ambos
motores son diferentes, por lo que las cifras describen su escalabilidad dentro
de esta infraestructura y no una comparacion absoluta de velocidad.

## Herramientas del sistema

El entorno virtual `.venv` solo instala dependencias de Python como `ipykernel`, `pandas` o `pymongo`. Los clientes `psql`, `mongosh` y `mongoimport` se instalan aparte como herramientas del sistema.

En macOS, `psql` puede instalarse con Homebrew:

```bash
brew install libpq
```

Despues agregar `psql` al `PATH`. En Macs Apple Silicon:

```bash
echo 'export PATH="/opt/homebrew/opt/libpq/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
psql --version
```

En Macs Intel:

```bash
echo 'export PATH="/usr/local/opt/libpq/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
psql --version
```

## Ejecutar notebooks en VS Code

El notebook de optimizacion puede abrirse desde VS Code, Jupyter o Colab. Incluye inventario de datos, creacion y poblacion de PostgreSQL, generacion/importacion de colecciones MongoDB, captura de evidencias y exportacion de tablas base a `docs/evidencias/`.

Si VS Code pide instalar `ipykernel` al abrir los notebooks de Etapa 2, crear un entorno virtual desde la raiz del repositorio e instalar el kernel.

Primero validar la version de Python disponible. Se recomienda Python 3.10 o superior:

```bash
python3 --version
python3.12 --version
python3.11 --version
```

Si ya existe un entorno `.venv` creado con una version incorrecta de Python, eliminarlo y recrearlo. La carpeta `.venv/` es local y no se debe subir al repositorio:

```bash
rm -rf .venv
python3.12 -m venv .venv
```

Si `python3.12` no esta instalado, usar `python3.11`:

```bash
rm -rf .venv
python3.11 -m venv .venv
```

Si solo esta disponible `python3`, confirmar que sea Python 3.10 o superior antes de crear el entorno:

```bash
python3 -m venv .venv
```

Activar el entorno e instalar las dependencias del notebook:

```bash
source .venv/bin/activate
python --version
python -m pip install --upgrade pip
pip install ipykernel pandas numpy matplotlib seaborn pymongo
python -m ipykernel install --user --name ecommify-db --display-name "Python (Ecommify DB)"
```

Luego abrir el notebook en VS Code, seleccionar **Select Kernel** y elegir `Python (Ecommify DB)`.

En futuras sesiones basta con activar el entorno antes de trabajar:

```bash
source .venv/bin/activate
```

## Estado actual

- Esquema PostgreSQL completo con tipos avanzados, constraints, indices y vistas materializadas.
- Estrategia de particionamiento documentada.
- Scripts de carga CSV para PostgreSQL.
- Modelo MongoDB con validadores, indices y pipelines optimizados.
- Documento tecnico y guia de evidencias para completar las metricas reales del entorno Supabase/Atlas.
