# Ecommify_Database_Design

Repositorio para organizar el entregable evaluativo de la Etapa 2: diseño conceptual y logico de la base de datos del proyecto Ecommify.

## Objetivo

Consolidar la documentacion y el codigo preliminar del modulo transaccional de Ecommify en PostgreSQL, junto con el diseno preliminar del modulo NoSQL en MongoDB. La estructura tambien reserva espacio para el analisis exploratorio de datos requerido antes de definir decisiones de modelado.

Este repositorio solo contiene la estructura base. Los resultados, decisiones tecnicas, modelos, scripts y analisis se deben completar en los archivos correspondientes cuando el equipo tenga la evidencia y validacion necesarias.

## Entregables esperados

- Documento tecnico de diseno en `docs/`.
- Presentacion ejecutiva en `docs/`.
- Scripts DDL de PostgreSQL en `postgresql/schema/`.
- Datos de ejemplo o carga semilla en `postgresql/seed_data/`.
- Consultas de validacion, analisis o demostracion en `postgresql/queries/`.
- Esquemas preliminares de colecciones MongoDB en `mongodb/schema/`.
- Notebook de analisis exploratorio en `notebooks/`.

## Estructura

```text
Ecommify_Database_Design/
├── README.md
├── docs/
│   └── Guia_actividades_U2.pdf
├── postgresql/
│   ├── schema/
│   ├── seed_data/
│   └── queries/
├── mongodb/
│   └── schema/
└── notebooks/
```

## Como ejecutar scripts

Cuando existan scripts SQL, se podran ejecutar desde la raiz del repositorio con `psql`:

```bash
psql "$DATABASE_URL" -f postgresql/schema/<script>.sql
psql "$DATABASE_URL" -f postgresql/seed_data/<script>.sql
psql "$DATABASE_URL" -f postgresql/queries/<script>.sql
```

Para MongoDB, cuando existan esquemas o scripts de inicializacion:

```bash
mongosh "$MONGODB_URI" < mongodb/schema/<script>.js
```

Para notebooks:

```bash
jupyter notebook notebooks/
```

## Estado actual

- Estructura inicial creada para la Etapa 2.
- Guia de actividades ubicada en `docs/Guia_actividades_U2.pdf`.
- Aun no se han creado resultados, modelos, scripts definitivos, datos semilla ni analisis.
