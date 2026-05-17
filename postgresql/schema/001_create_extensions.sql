-- 001_create_extensions.sql
-- Extensiones PostgreSQL usadas por el diseño lógico de Ecommify.
-- Ejecutar antes de crear tablas, índices geográficos o funciones auxiliares.

CREATE EXTENSION IF NOT EXISTS pgcrypto;
-- pgcrypto habilita gen_random_uuid() para identificadores técnicos internos
-- cuando una entidad futura no venga con clave natural confiable del origen.

CREATE EXTENSION IF NOT EXISTS pg_trgm;
-- pg_trgm habilita índices GIN trigram para búsqueda tolerante a errores
-- sobre nombres/categorías de productos y ciudades.

CREATE EXTENSION IF NOT EXISTS postgis;
-- PostGIS permite modelar coordenadas como geography(Point, 4326) e indexarlas
-- para consultas logísticas cliente-vendedor por cercanía/distancia.

