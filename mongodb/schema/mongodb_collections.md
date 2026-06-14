# Diseño preliminar MongoDB - Ecommify

## Propósito

MongoDB se usa como complemento del núcleo transaccional en PostgreSQL. No reemplaza pedidos, pagos, inventario ni relaciones críticas. Su rol es almacenar documentos flexibles, vistas denormalizadas y estructuras orientadas a lectura para catálogo, reseñas enriquecidas, comportamiento del cliente y búsqueda.

El EDA del dataset Olist sugiere estos usos porque:

- El catálogo puede requerir atributos variables por categoría.
- Las reseñas tienen texto opcional y metadatos potencialmente heterogéneos.
- Los resúmenes de comportamiento son lecturas agregadas derivadas de órdenes.
- La búsqueda necesita documentos denormalizados con texto, categoría, vendedor, señales de ranking y términos normalizados.

## Decisiones de modelado

| Colección | Patrón principal | Embebido | Referenciado | Justificación |
| --- | --- | --- | --- | --- |
| `product_catalog` | Documento agregado por producto | Categoría, dimensiones, atributos flexibles, imágenes, métricas resumidas | `product_id`, `seller_ids` hacia PostgreSQL | Catálogo de lectura frecuente y atributos variables. |
| `product_reviews` | Bucket/documentos por producto o reseña enriquecida | Texto, score, etiquetas, señales NLP, datos mínimos del pedido | `review_id`, `order_id`, `product_id`, `customer_unique_id` | Reviews tienen texto opcional, metadatos flexibles y búsquedas por contenido. |
| `customer_behavior_summary` | Snapshot agregado por comprador | Métricas RFM, categorías favoritas, estados frecuentes, últimas compras resumidas | `customer_unique_id` hacia PostgreSQL | Vista denormalizada para personalización sin consultar muchas tablas. |
| `search_documents` | Documento optimizado para búsqueda | Texto normalizado, tokens, categoría, atributos, métricas, señales | `product_id`, `seller_ids` hacia PostgreSQL | Reduce joins y prepara búsqueda textual/ranking. |

## Colección `product_catalog`

### Propósito

Almacenar una vista enriquecida del producto para consultas de catálogo. PostgreSQL conserva la identidad, categoría base y relaciones transaccionales; MongoDB permite extender atributos sin migraciones frecuentes.

### Estructura de documento

```json
{
  "_id": "product_1e9e8ef04dbcff4541ed26657ea517e5",
  "product_id": "1e9e8ef04dbcff4541ed26657ea517e5",
  "category": {
    "name": "perfumaria",
    "name_english": "perfumery"
  },
  "dimensions": {
    "weight_g": 225,
    "length_cm": 16,
    "height_cm": 10,
    "width_cm": 14
  },
  "content_profile": {
    "name_length": 40,
    "description_length": 287,
    "photos_qty": 1,
    "image_urls": []
  },
  "attributes": {
    "brand": null,
    "color": null,
    "material": null,
    "specifications": {}
  },
  "seller_ids": [
    "3442f8959a84dea7ee197c632cb2df15"
  ],
  "catalog_metrics": {
    "order_items_count": 0,
    "avg_price": null,
    "min_price": null,
    "max_price": null,
    "avg_review_score": null
  },
  "quality_flags": {
    "missing_category": false,
    "missing_dimensions": false,
    "outlier_weight_candidate": false
  },
  "source": {
    "system": "olist",
    "last_synced_at": "2026-05-17T00:00:00Z"
  }
}
```

### Embebidos vs referencias

- Embebidos: categoría descriptiva, dimensiones, perfil de contenido, atributos flexibles y métricas de catálogo.
- Referencias: `product_id` y `seller_ids` apuntan al modelo PostgreSQL.
- No se embeben pedidos ni pagos porque son transaccionales y deben vivir en PostgreSQL.

### Índices sugeridos

```javascript
db.product_catalog.createIndex({ product_id: 1 }, { unique: true });
db.product_catalog.createIndex({ "category.name": 1 });
db.product_catalog.createIndex({ seller_ids: 1 });
db.product_catalog.createIndex({ attributes: "wildcard" });
```

## Colección `product_reviews`

### Propósito

Guardar reseñas con texto, etiquetas, señales de moderación o enriquecimiento posterior. PostgreSQL puede conservar el dato normalizado mínimo; MongoDB facilita contenido textual y metadatos variables.

### Estructura de documento

```json
{
  "_id": "review_7bc2406110b926393aa56f80a40eba40",
  "review_id": "7bc2406110b926393aa56f80a40eba40",
  "order_id": "e481f51cbdc54678b7cc49136f2d6af7",
  "product_id": "87285b34884572647811a353c7ac498a",
  "customer_unique_id": "7c396fd4830fd04220f754e42b4e5bff",
  "score": 4,
  "content": {
    "title": null,
    "message": "Produto entregue dentro do prazo.",
    "language": "pt",
    "has_text": true
  },
  "timeline": {
    "created_at": "2017-10-10T00:00:00Z",
    "answered_at": "2017-10-11T03:43:48Z"
  },
  "tags": [
    "delivery",
    "positive"
  ],
  "sentiment": {
    "label": "positive",
    "score": 0.82,
    "model_version": "manual-placeholder"
  },
  "moderation": {
    "status": "approved",
    "flags": []
  },
  "source": {
    "system": "olist",
    "last_synced_at": "2026-05-17T00:00:00Z"
  }
}
```

### Embebidos vs referencias

- Embebidos: contenido textual, etiquetas, sentimiento, moderación y fechas de review.
- Referencias: `review_id`, `order_id`, `product_id`, `customer_unique_id`.
- No se embeben pagos ni detalle completo del pedido; solo se referencian para trazabilidad.

### Índices sugeridos

```javascript
db.product_reviews.createIndex({ review_id: 1, order_id: 1, product_id: 1 }, { unique: true });
db.product_reviews.createIndex({ product_id: 1, score: -1 });
db.product_reviews.createIndex({ customer_unique_id: 1 });
db.product_reviews.createIndex({ "content.message": "text", "content.title": "text" });
db.product_reviews.createIndex({ tags: 1 });
```

## Colección `customer_behavior_summary`

### Propósito

Representar una vista agregada por comprador para personalización, segmentación y analítica ligera. Este documento se deriva de PostgreSQL y debe refrescarse por lotes o eventos.

### Estructura de documento

```json
{
  "_id": "customer_7c396fd4830fd04220f754e42b4e5bff",
  "customer_unique_id": "7c396fd4830fd04220f754e42b4e5bff",
  "profile": {
    "known_customer_ids": [
      "9ef432eb6251297304e76186b10a928d"
    ],
    "states_used": [
      "SP"
    ],
    "cities_used": [
      "sao paulo"
    ]
  },
  "rfm": {
    "orders_count": 1,
    "first_purchase_at": "2017-10-02T10:56:33Z",
    "last_purchase_at": "2017-10-02T10:56:33Z",
    "lifetime_value": 38.71,
    "avg_order_value": 38.71
  },
  "preferences": {
    "top_categories": [
      {
        "category_name": "housewares",
        "items_count": 1,
        "total_value": 29.99
      }
    ],
    "preferred_payment_types": [
      {
        "payment_type": "credit_card",
        "usage_count": 1
      }
    ]
  },
  "logistics": {
    "avg_delivery_days": 8.4,
    "late_deliveries_count": 0,
    "seller_states_seen": [
      "SP"
    ]
  },
  "segments": [
    "standard",
    "single_purchase"
  ],
  "source": {
    "derived_from": [
      "customers",
      "orders",
      "order_items",
      "payments",
      "deliveries"
    ],
    "last_refreshed_at": "2026-05-17T00:00:00Z"
  }
}
```

### Embebidos vs referencias

- Embebidos: métricas RFM, preferencias, segmentos, logística resumida.
- Referencias: `customer_unique_id` y `known_customer_ids`.
- No se embebe historial completo de pedidos para evitar documentos crecientes sin límite.

### Índices sugeridos

```javascript
db.customer_behavior_summary.createIndex({ customer_unique_id: 1 }, { unique: true });
db.customer_behavior_summary.createIndex({ segments: 1 });
db.customer_behavior_summary.createIndex({ "rfm.last_purchase_at": -1 });
db.customer_behavior_summary.createIndex({ "preferences.top_categories.category_name": 1 });
```

## Colección `search_documents`

### Propósito

Documento denormalizado para búsqueda de catálogo. Reúne campos de producto, categoría, vendedor, texto normalizado y señales de ranking para evitar joins en cada búsqueda.

### Estructura de documento

```json
{
  "_id": "search_product_1e9e8ef04dbcff4541ed26657ea517e5",
  "entity_type": "product",
  "entity_id": "1e9e8ef04dbcff4541ed26657ea517e5",
  "title": "perfumaria produto 1e9e8ef",
  "description": "Produto da categoria perfumaria com descrição disponível no catálogo.",
  "category": {
    "name": "perfumaria",
    "name_english": "perfumery"
  },
  "seller_ids": [
    "3442f8959a84dea7ee197c632cb2df15"
  ],
  "search_text": "perfumaria perfumery produto catalogo fragrancia",
  "tokens": [
    "perfumaria",
    "perfumery",
    "produto",
    "catalogo"
  ],
  "filters": {
    "state_available": [
      "SP"
    ],
    "price_bucket": "0-50",
    "has_images": true,
    "has_reviews": false
  },
  "ranking_signals": {
    "orders_count": 0,
    "avg_review_score": null,
    "avg_price": null,
    "photos_qty": 1,
    "text_quality_score": 0.65
  },
  "source": {
    "product_id": "1e9e8ef04dbcff4541ed26657ea517e5",
    "last_indexed_at": "2026-05-17T00:00:00Z"
  }
}
```

### Embebidos vs referencias

- Embebidos: texto de búsqueda, tokens, filtros y señales de ranking.
- Referencias: `entity_id`, `product_id`, `seller_ids`.
- Esta colección es redundante por diseño: se reconstruye desde PostgreSQL y `product_catalog`.

### Índices sugeridos

```javascript
db.search_documents.createIndex({ entity_type: 1, entity_id: 1 }, { unique: true });
db.search_documents.createIndex({ search_text: "text", title: "text", description: "text" });
db.search_documents.createIndex({ "category.name": 1 });
db.search_documents.createIndex({ "filters.state_available": 1 });
db.search_documents.createIndex({ "ranking_signals.orders_count": -1 });
```

## Patrones usados

### Extended Reference

`product_catalog` y `search_documents` guardan datos descriptivos de categoría o vendedor para lectura rápida, pero mantienen `product_id`, `seller_ids` y otras claves como referencias al sistema transaccional.

`product_reviews` mantiene `review_id`, `order_id` y `product_id` porque las reseñas del dataset pertenecen a la orden y pueden relacionarse con mas de un producto.

### Attribute Pattern

`product_catalog.attributes` permite especificaciones distintas por categoría sin agregar columnas nuevas por cada tipo de producto.

### Computed Pattern

`customer_behavior_summary` y `ranking_signals` guardan métricas derivadas de pedidos, pagos, reseñas y logística. Estas métricas deben recalcularse desde PostgreSQL.

### Bucket / Summary Pattern

`customer_behavior_summary` resume comportamiento por comprador para evitar recorrer todo el historial transaccional en cada consulta de personalización.

### Search Optimization / Denormalized Read Model

`search_documents` está optimizada para lectura y búsqueda. Puede duplicar datos porque no es fuente de verdad.

## Por qué estos datos van a MongoDB y no a PostgreSQL

1. El catálogo enriquecido puede tener atributos variables por categoría; MongoDB evita columnas excesivamente nulas o un modelo EAV prematuro.
2. Las reseñas combinan texto opcional, etiquetas, moderación y señales NLP que cambian con el tiempo.
3. Los resúmenes de comportamiento son documentos derivados, útiles para lectura rápida y personalización.
4. Los documentos de búsqueda requieren denormalización y señales de ranking que no deberían contaminar el modelo transaccional 3FN.
5. PostgreSQL sigue siendo la fuente de verdad para pedidos, pagos, items, clientes, vendedores y consistencia referencial.

## Sincronización sugerida

- Carga batch inicial desde PostgreSQL hacia MongoDB después de poblar el modelo relacional.
- Refresco incremental por eventos para cambios de catálogo, nuevas reseñas y nuevas órdenes.
- Reindexación programada de `search_documents` cuando cambien categorías, métricas de ranking o atributos del producto.
- Validaciones periódicas comparando conteos por `product_id`, `review_id` y `customer_unique_id` contra PostgreSQL.

## Diseño teórico de sharding y replica set

- Replica set de tres nodos: un primario para escrituras y dos secundarios para
  alta disponibilidad y lecturas analíticas controladas.
- `product_reviews`: shard key hashed sobre `product_id` para distribuir el
  volumen y evitar concentrar escrituras secuenciales.
- `search_documents`: shard key compuesta por `entity_type` y `entity_id`
  hashed, manteniendo separación lógica y distribución uniforme.
- `customer_behavior_summary`: `customer_unique_id` hashed para consultas
  puntuales y balanceo homogéneo.
- La simulación de tres shards se conserva en
  `docs/evidencias/capturas/06_sharding_simulacion.png`.

### Read y Write Concern

| Operación | Lectura | Escritura | Criterio |
|---|---|---|---|
| Pedidos y pagos | `primary`, `readConcern: majority` | `writeConcern: majority`, journal | Consistencia y durabilidad |
| Catálogo y búsqueda | `secondaryPreferred`, `local` | `majority` | Escalar lecturas tolerando retraso corto |
| Reseñas | `primary`, `majority` | `majority`, journal | Lectura posterior a escritura y failover |
| Analítica derivada | `secondaryPreferred`, `available/local` | `w: 1` idempotente | Disponibilidad en datos reconstruibles |

## Scripts ejecutables

- La sección 4 de `notebooks/Etapa_2_MongoDB.ipynb` genera los archivos JSONL desde los CSV locales.
- `mongodb/scripts/001_create_collections.js` crea colecciones con JSON Schema.
- `mongodb/scripts/002_create_indexes.js` aplica indices compuestos, parciales, texto y wildcard.
- `mongodb/queries/001_optimized_find_queries.js` captura `.explain("executionStats")` para consultas find.
- `mongodb/queries/002_aggregation_pipelines.js` captura `.explain("executionStats")` para pipelines analiticos.
