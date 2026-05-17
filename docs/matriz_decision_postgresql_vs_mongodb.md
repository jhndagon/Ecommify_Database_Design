# Matriz de decisión PostgreSQL vs MongoDB - Ecommify

## Objetivo

Definir qué entidades o tipos de datos del proyecto Ecommify deben residir en PostgreSQL, MongoDB o en ambos motores, considerando volumen, estructura, frecuencia de consulta, consistencia, transaccionalidad ACID, flexibilidad documental y uso para dashboards o búsqueda.

La recomendación se basa en el EDA del dataset Olist y en el diseño conceptual/lógico del módulo transaccional.

## Matriz de decisión

| Entidad o dato | Volumen esperado | Estructura | Frecuencia de consulta | Consistencia | ACID | Flexibilidad documental | Dashboard o búsqueda | Motor recomendado | Justificación técnica |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pedidos | Alto | Relacional, con estado y fechas | Muy alta en operación y analítica | Muy alta | Sí | Baja/media para metadatos | Dashboard por fecha/estado | PostgreSQL | Es la entidad transaccional central. Requiere FK con cliente, items, pagos y entregas; necesita consistencia fuerte e índices por fecha/estado. |
| Pagos | Alto | Relacional, dependiente de pedido | Alta | Muy alta | Sí | Baja | Dashboard financiero | PostgreSQL | Requiere trazabilidad, no duplicidad, control de montos y consistencia con pedidos. Puede tener varios pagos por pedido mediante clave compuesta. |
| Clientes | Alto | Relacional con identidad y ubicación | Alta | Alta | Sí | Media para perfil derivado | Personalización y segmentación | PostgreSQL + MongoDB derivado | PostgreSQL conserva `customer_id` y `customer_unique_id`; MongoDB puede almacenar resumen de comportamiento por comprador. |
| Vendedores | Medio | Relacional con ubicación | Media/alta | Alta | Sí | Baja/media | Dashboard logístico y ventas | PostgreSQL | Vendedor participa en items de pedido y análisis logístico. Debe mantener integridad con ventas y ubicación. |
| Productos | Medio/alto | Mixta: identidad estable y atributos variables | Alta | Alta para identidad, media para atributos | Sí para núcleo | Alta para catálogo enriquecido | Búsqueda y catálogo | PostgreSQL + MongoDB | PostgreSQL conserva `product_id`, categoría y medidas base; MongoDB modela atributos variables, imágenes y contenido de catálogo. |
| Inventario | Alto si se gestiona en tiempo real | Relacional/eventual según operación | Muy alta | Muy alta | Sí | Baja | Dashboard operativo | PostgreSQL | Aunque Olist no trae inventario explícito, en Ecommify debe ser transaccional para evitar sobreventa y mantener consistencia con pedidos. |
| Reviews | Medio/alto | Semi-estructurada: score, texto, tags, moderación | Media | Media/alta para score, media para texto | Parcial | Alta | Búsqueda textual y análisis de sentimiento | PostgreSQL + MongoDB | PostgreSQL guarda score y relación con pedido; MongoDB guarda texto, tags, moderación, sentimiento y metadatos flexibles. |
| Catálogo | Alto en lectura | Documental/denormalizada | Muy alta | Media | No necesariamente | Muy alta | Búsqueda y experiencia de usuario | MongoDB con referencia a PostgreSQL | El catálogo necesita atributos heterogéneos y documentos optimizados para lectura; la fuente de identidad sigue en PostgreSQL. |
| Geolocalización | Alto por registros originales; medio tras deduplicar | Relacional espacial y opcionalmente documental | Media/alta para logística | Alta para referencia | Sí para referencia | Media | Dashboard logístico y búsqueda por cercanía | PostgreSQL/PostGIS + MongoDB opcional | PostgreSQL con PostGIS permite distancia e índices espaciales. MongoDB puede guardar GeoJSON o cachés de búsqueda cercanos si la experiencia lo requiere. |
| Analítica | Alta por agregaciones | Derivada y desnormalizada | Alta en dashboard | Media; depende de refresco | No para snapshots | Alta | Dashboard | PostgreSQL materialized views + MongoDB snapshots | PostgreSQL genera agregados confiables desde la fuente; MongoDB puede servir snapshots o documentos de lectura rápida. |

## Recomendación por motor

### PostgreSQL como fuente de verdad

PostgreSQL debe almacenar el núcleo transaccional:

- Pedidos.
- Items de pedido.
- Pagos.
- Clientes.
- Compradores.
- Vendedores.
- Productos base.
- Categorías.
- Entregas.
- Ubicaciones normalizadas.
- Inventario, cuando el proyecto lo incorpore.

Razón: estas entidades requieren integridad referencial, constraints, claves primarias, claves foráneas, transacciones ACID y consultas consistentes.

### MongoDB como modelo documental y de lectura

MongoDB debe almacenar documentos derivados u orientados a experiencia:

- `product_catalog`.
- `product_reviews`.
- `customer_behavior_summary`.
- `search_documents`.

Razón: estos datos tienen estructura flexible, se benefician de documentos embebidos, pueden ser reconstruidos desde PostgreSQL y no deben bloquear la operación transaccional si se actualizan con consistencia eventual.

## Criterios aplicados

### Volumen

Pedidos, pagos, items y geolocalización crecen rápido. Por eso, el modelo transaccional debe tener índices, particionamiento temporal y vistas materializadas. MongoDB se usa para lecturas ya preparadas, no para reemplazar las tablas normalizadas.

### Estructura

Los datos con estructura estable y relaciones claras van a PostgreSQL. Los datos con atributos variables, texto enriquecido, tags, señales de ranking o snapshots derivados van a MongoDB.

### Frecuencia de consulta

Consultas operativas frecuentes, como estado del pedido o pagos, deben ir a PostgreSQL. Consultas de catálogo y búsqueda pueden ir a MongoDB porque suelen ser lecturas denormalizadas y toleran refresco eventual.

### Consistencia y ACID

Pedidos, pagos e inventario necesitan consistencia fuerte. Reviews enriquecidas, resúmenes de cliente y documentos de búsqueda pueden tolerar consistencia eventual porque no determinan el cierre financiero ni el estado real de una orden.

### Dashboard y búsqueda

Dashboards financieros y operativos deben derivarse desde PostgreSQL o vistas materializadas. Búsqueda textual, catálogo enriquecido y personalización pueden usar MongoDB para responder rápido sin joins complejos.

## Análisis CAP aplicado

El teorema CAP plantea que, ante una partición de red, un sistema distribuido debe priorizar consistencia o disponibilidad. En la arquitectura híbrida de Ecommify, la decisión depende del tipo de dato.

### Núcleo transaccional: prioridad CP

PostgreSQL debe priorizar consistencia sobre disponibilidad para:

- Creación y cambio de estado de pedidos.
- Registro de pagos.
- Control futuro de inventario.
- Relación entre pedidos, clientes, vendedores y productos.

Si hay una partición o falla de comunicación, es preferible rechazar o pausar operaciones críticas antes que aceptar pagos duplicados, pedidos inconsistentes o inventario incorrecto.

### Modelos de lectura: prioridad AP eventual

MongoDB puede priorizar disponibilidad y tolerancia a particiones para:

- Catálogo enriquecido.
- Búsqueda.
- Resúmenes de comportamiento.
- Reviews enriquecidas y etiquetas.
- Snapshots analíticos.

Estos documentos pueden estar temporalmente desactualizados sin comprometer la integridad financiera o transaccional. El sistema debe marcar `last_synced_at` o `last_refreshed_at` para controlar frescura.

### Consistencia entre motores

La sincronización PostgreSQL -> MongoDB debe tratarse como derivada:

1. PostgreSQL confirma la transacción.
2. Un proceso batch, job o evento publica cambios.
3. MongoDB actualiza documentos de catálogo, búsqueda o resumen.
4. Validaciones periódicas comparan conteos y claves contra PostgreSQL.

MongoDB no debe ser fuente de verdad para confirmar pagos, modificar estados de pedido ni descontar inventario.

## Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
| --- | --- | --- |
| Duplicidad entre PostgreSQL y MongoDB | Datos divergentes | Definir PostgreSQL como fuente de verdad y usar `last_synced_at`. |
| Búsqueda con catálogo desactualizado | Usuario ve datos antiguos | Reindexación incremental y jobs de reconciliación. |
| Reviews enriquecidas no sincronizadas | Analítica incompleta | Procesos idempotentes por `review_id`. |
| Snapshots de cliente obsoletos | Segmentación temporalmente incorrecta | Refresco programado y versionado de resumen. |
| Inventario en motor documental | Sobreventa o inconsistencia | Mantener inventario en PostgreSQL con transacciones. |

## Decisión final

Ecommify debe usar una arquitectura híbrida:

- PostgreSQL para el sistema transaccional normalizado y consistente.
- MongoDB para documentos flexibles, búsqueda, catálogo enriquecido y modelos derivados.

Esta separación mantiene integridad ACID donde importa y permite flexibilidad documental donde el modelo relacional sería rígido o costoso para lectura.

