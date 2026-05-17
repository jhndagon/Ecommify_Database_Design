# Modelo conceptual ER - Ecommify

## Objetivo del modelo

Este modelo conceptual representa el dominio transaccional de Ecommify tomando como base el dataset Brazilian E-commerce/Olist y los hallazgos del EDA. El foco es describir entidades, relaciones, cardinalidades, claves candidatas y restricciones de negocio antes de pasar al diseño lógico en PostgreSQL y al diseño preliminar de MongoDB.

## Diagrama ER conceptual

```mermaid
erDiagram
    COMPRADOR ||--o{ CLIENTE_ENVIO : "agrupa"
    CLIENTE_ENVIO ||--o{ PEDIDO : "realiza"
    PEDIDO ||--|{ ITEM_PEDIDO : "contiene"
    PRODUCTO ||--o{ ITEM_PEDIDO : "es vendido en"
    VENDEDOR ||--o{ ITEM_PEDIDO : "vende"
    CATEGORIA ||--o{ PRODUCTO : "clasifica"
    PEDIDO ||--o{ PAGO : "se paga con"
    PEDIDO ||--o{ RESENA : "recibe"
    UBICACION ||--o{ CLIENTE_ENVIO : "ubica"
    UBICACION ||--o{ VENDEDOR : "ubica"

    COMPRADOR {
        string customer_unique_id PK
    }

    CLIENTE_ENVIO {
        string customer_id PK
        string customer_unique_id FK
        int customer_zip_code_prefix FK
        string customer_city
        string customer_state
    }

    PEDIDO {
        string order_id PK
        string customer_id FK
        string order_status
        datetime order_purchase_timestamp
        datetime order_approved_at
        datetime order_delivered_carrier_date
        datetime order_delivered_customer_date
        datetime order_estimated_delivery_date
    }

    ITEM_PEDIDO {
        string order_id PK, FK
        int order_item_id PK
        string product_id FK
        string seller_id FK
        datetime shipping_limit_date
        decimal price
        decimal freight_value
    }

    PRODUCTO {
        string product_id PK
        string product_category_name FK
        int product_name_length
        int product_description_length
        int product_photos_qty
        int product_weight_g
        int product_length_cm
        int product_height_cm
        int product_width_cm
    }

    CATEGORIA {
        string product_category_name PK
        string product_category_name_english
    }

    VENDEDOR {
        string seller_id PK
        int seller_zip_code_prefix FK
        string seller_city
        string seller_state
    }

    PAGO {
        string order_id PK, FK
        int payment_sequential PK
        string payment_type
        int payment_installments
        decimal payment_value
    }

    RESENA {
        string review_id PK
        string order_id FK
        int review_score
        string review_comment_title
        string review_comment_message
        datetime review_creation_date
        datetime review_answer_timestamp
    }

    UBICACION {
        int geolocation_zip_code_prefix PK
        string geolocation_city
        string geolocation_state
        decimal geolocation_lat
        decimal geolocation_lng
    }
```

## Entidades principales

### COMPRADOR

Representa la identidad única del comprador a través de `customer_unique_id`. En el dataset, `customer_id` identifica una instancia de cliente asociada a una compra/dirección, mientras que `customer_unique_id` permite reconocer al mismo comprador en más de una orden.

- Clave primaria candidata: `customer_unique_id`.
- Restricción conceptual: un comprador puede tener una o muchas instancias de cliente/envío.
- Uso en diseño: separar identidad del comprador de dirección o contexto de pedido.

### CLIENTE_ENVIO

Representa la instancia de cliente registrada para una compra, incluyendo ciudad, estado y prefijo postal. Se modela separada de COMPRADOR porque el EDA muestra que `customer_unique_id` puede repetirse mientras `customer_id` es único.

- Clave primaria candidata: `customer_id`.
- Clave foránea conceptual: `customer_unique_id` hacia COMPRADOR.
- Clave foránea conceptual: `customer_zip_code_prefix` hacia UBICACION.
- Restricción conceptual: cada cliente/envío pertenece a un comprador; una instancia de cliente/envío puede estar asociada a varios pedidos en el modelo conceptual, aunque en Olist aparece principalmente como instancia por orden.

### PEDIDO

Representa una orden realizada por un cliente. Contiene el estado y fechas del ciclo de vida: compra, aprobación, envío, entrega y entrega estimada.

- Clave primaria candidata: `order_id`.
- Clave foránea conceptual: `customer_id` hacia CLIENTE_ENVIO.
- Restricciones conceptuales:
  - Todo pedido debe pertenecer a un cliente/envío.
  - `order_purchase_timestamp` debe existir.
  - Las fechas operativas posteriores pueden ser nulas según el estado del pedido.
  - Si existen, las fechas deberían respetar el flujo compra <= aprobación <= envío <= entrega.

### ITEM_PEDIDO

Representa cada producto vendido dentro de un pedido. Permite modelar pedidos con múltiples productos y vendedores distintos.

- Clave primaria candidata compuesta: (`order_id`, `order_item_id`).
- Claves foráneas conceptuales: `order_id`, `product_id`, `seller_id`.
- Restricciones conceptuales:
  - Todo pedido debe tener al menos un item.
  - Cada item pertenece a un único pedido.
  - Cada item referencia un único producto y un único vendedor.
  - `price` y `freight_value` deben ser valores no negativos.
  - `shipping_limit_date` debe existir para controlar compromisos logísticos.

### PRODUCTO

Representa el producto vendido. Incluye categoría, medidas físicas, peso, cantidad de fotos y longitudes descriptivas disponibles en el dataset.

- Clave primaria candidata: `product_id`.
- Clave foránea conceptual: `product_category_name` hacia CATEGORIA.
- Restricciones conceptuales:
  - Un producto puede aparecer en muchos items de pedido.
  - Las dimensiones y peso deben ser no negativos y validarse contra rangos plausibles.
  - La categoría puede estar ausente o no traducida; el modelo debe permitir control de calidad sobre categorías faltantes.

### CATEGORIA

Representa la clasificación de productos. El dataset separa el nombre original de la categoría y su traducción al inglés.

- Clave primaria candidata: `product_category_name`.
- Restricciones conceptuales:
  - Una categoría puede clasificar muchos productos.
  - Algunas categorías pueden no tener traducción; se debe preservar el valor original.
  - La traducción no debe sustituir la categoría original como identificador estable.

### VENDEDOR

Representa al vendedor que ofrece productos en la plataforma. Incluye ciudad, estado y prefijo postal.

- Clave primaria candidata: `seller_id`.
- Clave foránea conceptual: `seller_zip_code_prefix` hacia UBICACION.
- Restricciones conceptuales:
  - Un vendedor puede vender muchos items.
  - Un item de pedido debe tener un vendedor.
  - La ubicación del vendedor es relevante para análisis logístico y de costos de envío.

### PAGO

Representa uno o más pagos asociados a un pedido. El EDA muestra que un pedido puede tener varios registros de pago, ordenados por `payment_sequential`.

- Clave primaria candidata compuesta: (`order_id`, `payment_sequential`).
- Clave foránea conceptual: `order_id` hacia PEDIDO.
- Restricciones conceptuales:
  - Un pedido puede tener cero, uno o varios pagos registrados según el estado de integración.
  - `payment_value` debe ser no negativo.
  - `payment_installments` debe ser entero no negativo.
  - `payment_type` debe pertenecer a un conjunto controlado de métodos de pago.

### RESENA

Representa la evaluación realizada sobre un pedido. Incluye puntaje, título, comentario y fechas de creación/respuesta.

- Clave primaria candidata: `review_id`.
- Clave foránea conceptual: `order_id` hacia PEDIDO.
- Restricciones conceptuales:
  - Un pedido puede no tener reseña o puede tener más de una en los datos.
  - `review_score` debe estar en el rango de 1 a 5.
  - `review_comment_title` y `review_comment_message` son opcionales.
  - `review_answer_timestamp` debe ser igual o posterior a `review_creation_date` cuando ambas fechas existan.

### UBICACION

Representa una ubicación agregada por prefijo postal. En el dataset `geolocation` contiene duplicados exactos y múltiples coordenadas por prefijo; por eso, conceptualmente se modela como una ubicación deduplicada o agregada.

- Clave primaria candidata: `geolocation_zip_code_prefix`.
- Restricciones conceptuales:
  - Un prefijo postal puede estar asociado a clientes y vendedores.
  - Las coordenadas deben validarse contra rangos geográficos plausibles.
  - Ciudad y estado deben conservarse como atributos de referencia para análisis geográfico.

## Relaciones y cardinalidades

| Relación | Cardinalidad | Explicación |
| --- | --- | --- |
| COMPRADOR - CLIENTE_ENVIO | 1:N | Un comprador único puede tener varias instancias de cliente/envío. |
| CLIENTE_ENVIO - PEDIDO | 1:N | Una instancia de cliente/envío puede realizar varios pedidos conceptualmente; cada pedido pertenece a un cliente/envío. |
| PEDIDO - ITEM_PEDIDO | 1:N obligatorio | Un pedido debe contener al menos un item; cada item pertenece a un pedido. |
| PRODUCTO - ITEM_PEDIDO | 1:N | Un producto puede aparecer en muchos items; cada item referencia un producto. |
| VENDEDOR - ITEM_PEDIDO | 1:N | Un vendedor puede vender muchos items; cada item referencia un vendedor. |
| CATEGORIA - PRODUCTO | 1:N opcional desde producto | Una categoría clasifica muchos productos; algunos productos pueden no tener categoría válida. |
| PEDIDO - PAGO | 1:N opcional | Un pedido puede tener varios pagos o no tener pago registrado en datos incompletos. |
| PEDIDO - RESENA | 1:N opcional | Un pedido puede no tener reseña o puede tener varias reseñas en los datos. |
| UBICACION - CLIENTE_ENVIO | 1:N opcional | Un prefijo postal puede ubicar muchos clientes/envío. |
| UBICACION - VENDEDOR | 1:N opcional | Un prefijo postal puede ubicar muchos vendedores. |

## Claves primarias candidatas

| Entidad | Clave primaria candidata | Observación |
| --- | --- | --- |
| COMPRADOR | `customer_unique_id` | Identidad única del comprador. |
| CLIENTE_ENVIO | `customer_id` | Identifica la instancia de cliente asociada a pedido/dirección. |
| PEDIDO | `order_id` | Identificador único de orden. |
| ITEM_PEDIDO | (`order_id`, `order_item_id`) | Diferencia múltiples items dentro de un mismo pedido. |
| PRODUCTO | `product_id` | Identificador único de producto. |
| CATEGORIA | `product_category_name` | Identificador original de categoría. |
| VENDEDOR | `seller_id` | Identificador único de vendedor. |
| PAGO | (`order_id`, `payment_sequential`) | Diferencia pagos múltiples por pedido. |
| RESENA | `review_id` | Identificador de reseña; debe revisarse si se requiere unicidad estricta por pedido. |
| UBICACION | `geolocation_zip_code_prefix` | Debe usarse después de deduplicar/agregar geolocation. |

## Restricciones de negocio

1. Todo PEDIDO debe estar asociado a un CLIENTE_ENVIO.
2. Todo ITEM_PEDIDO debe pertenecer a un PEDIDO, un PRODUCTO y un VENDEDOR.
3. Un PEDIDO válido para venta debe tener al menos un ITEM_PEDIDO.
4. `price`, `freight_value` y `payment_value` no deben ser negativos.
5. `review_score` debe estar entre 1 y 5.
6. Las fechas del pedido deben respetar el flujo de negocio cuando existan: compra, aprobación, despacho y entrega.
7. Las fechas de aprobación, despacho y entrega pueden ser nulas cuando el estado de la orden lo justifique.
8. Los comentarios de reseñas son opcionales; no se debe exigir texto para aceptar una reseña.
9. `customer_unique_id` debe permitir reconocer compras repetidas de un mismo comprador.
10. La ubicación debe deduplicarse o agregarse por prefijo postal antes de usarla como referencia.
11. Las categorías sin traducción deben conservar el nombre original y marcarse para revisión.
12. Los outliers de precio, flete, pago, peso y coordenadas deben validarse con reglas de negocio; no deben eliminarse automáticamente.

## Notas para el diseño lógico

- PostgreSQL debe conservar el núcleo transaccional: pedidos, items, pagos, clientes, vendedores, productos, categorías y ubicaciones.
- `ITEM_PEDIDO` y `PAGO` requieren claves compuestas para representar correctamente múltiples registros por pedido.
- Las columnas de fecha y estado de PEDIDO son candidatas naturales para índices y particionamiento temporal.
- MongoDB puede reservarse para catálogo enriquecido, reseñas con texto flexible, atributos variables de productos o vistas denormalizadas.
