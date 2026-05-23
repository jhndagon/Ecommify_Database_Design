# Modelo conceptual ER - Ecommify

## Objetivo del modelo

Este modelo conceptual representa el dominio transaccional de Ecommify tomando como base el dataset Brazilian E-commerce/Olist y los hallazgos del EDA. El foco es describir entidades, relaciones, cardinalidades, claves candidatas y restricciones de negocio antes de pasar al diseño lógico en PostgreSQL y al diseño preliminar de MongoDB.

## Diagrama ER conceptual

```mermaid
flowchart LR
    COMPRADOR[COMPRADOR]:::entidad
    CLIENTE_ENVIO[CLIENTE_ENVIO]:::entidad
    PEDIDO[PEDIDO]:::entidad
    ITEM_PEDIDO[ITEM_PEDIDO]:::entidad
    PRODUCTO[PRODUCTO]:::entidad
    CATEGORIA[CATEGORIA]:::entidad
    VENDEDOR[VENDEDOR]:::entidad
    PAGO[PAGO]:::entidad
    RESENA[RESENA]:::entidad
    UBICACION[UBICACION]:::entidad

    R_AGRUPA{agrupa}:::relacion
    R_REALIZA{realiza}:::relacion
    R_CONTIENE{contiene}:::relacion
    R_CORRESPONDE{corresponde a}:::relacion
    R_VENDE{vende}:::relacion
    R_CLASIFICA{clasifica}:::relacion
    R_SE_PAGA{se paga con}:::relacion
    R_RECIBE{recibe}:::relacion
    R_UBICA_CLIENTE{ubica}:::relacion
    R_UBICA_VENDEDOR{ubica}:::relacion

    COMPRADOR -- "1" --> R_AGRUPA
    R_AGRUPA -- "N" --> CLIENTE_ENVIO
    CLIENTE_ENVIO -- "1" --> R_REALIZA
    R_REALIZA -- "N" --> PEDIDO
    PEDIDO -- "1" --> R_CONTIENE
    R_CONTIENE -- "N obligatorio" --> ITEM_PEDIDO
    ITEM_PEDIDO -- "N" --> R_CORRESPONDE
    R_CORRESPONDE -- "1" --> PRODUCTO
    VENDEDOR -- "1" --> R_VENDE
    R_VENDE -- "N" --> ITEM_PEDIDO
    CATEGORIA -- "1" --> R_CLASIFICA
    R_CLASIFICA -- "N opcional" --> PRODUCTO
    PEDIDO -- "1" --> R_SE_PAGA
    R_SE_PAGA -- "0..N" --> PAGO
    PEDIDO -- "1" --> R_RECIBE
    R_RECIBE -- "0..N" --> RESENA
    UBICACION -- "1" --> R_UBICA_CLIENTE
    R_UBICA_CLIENTE -- "N opcional" --> CLIENTE_ENVIO
    UBICACION -- "1" --> R_UBICA_VENDEDOR
    R_UBICA_VENDEDOR -- "N opcional" --> VENDEDOR

    A_COMPRADOR_ID([customer_unique_id]):::clave
    A_CLIENTE_ID([customer_id]):::clave
    A_CLIENTE_DIR([ciudad, estado, prefijo postal]):::atributo
    A_PEDIDO_ID([order_id]):::clave
    A_PEDIDO_CICLO([estado y fechas del ciclo de vida]):::atributo
    A_ITEM_ID([order_id + order_item_id]):::clave
    A_ITEM_VALORES([precio, flete y limite de envio]):::atributo
    A_PRODUCTO_ID([product_id]):::clave
    A_PRODUCTO_DESC([categoria, dimensiones, peso y descripcion]):::atributo
    A_CATEGORIA_ID([product_category_name]):::clave
    A_CATEGORIA_TRAD([traduccion al ingles]):::atributo
    A_VENDEDOR_ID([seller_id]):::clave
    A_VENDEDOR_DIR([ciudad, estado, prefijo postal]):::atributo
    A_PAGO_ID([order_id + payment_sequential]):::clave
    A_PAGO_DATOS([metodo, cuotas y valor]):::atributo
    A_RESENA_ID([review_id]):::clave
    A_RESENA_DATOS([puntaje, comentario y fechas]):::atributo
    A_UBICACION_ID([geolocation_zip_code_prefix]):::clave
    A_UBICACION_DATOS([ciudad, estado y coordenadas]):::atributo

    A_COMPRADOR_ID --- COMPRADOR
    A_CLIENTE_ID --- CLIENTE_ENVIO
    A_CLIENTE_DIR --- CLIENTE_ENVIO
    A_PEDIDO_ID --- PEDIDO
    A_PEDIDO_CICLO --- PEDIDO
    A_ITEM_ID --- ITEM_PEDIDO
    A_ITEM_VALORES --- ITEM_PEDIDO
    A_PRODUCTO_ID --- PRODUCTO
    A_PRODUCTO_DESC --- PRODUCTO
    A_CATEGORIA_ID --- CATEGORIA
    A_CATEGORIA_TRAD --- CATEGORIA
    A_VENDEDOR_ID --- VENDEDOR
    A_VENDEDOR_DIR --- VENDEDOR
    A_PAGO_ID --- PAGO
    A_PAGO_DATOS --- PAGO
    A_RESENA_ID --- RESENA
    A_RESENA_DATOS --- RESENA
    A_UBICACION_ID --- UBICACION
    A_UBICACION_DATOS --- UBICACION

    classDef entidad fill:#ffffff,stroke:#1f2937,stroke-width:1.8px,color:#111827;
    classDef relacion fill:#fff7ed,stroke:#c2410c,stroke-width:1.5px,color:#7c2d12;
    classDef atributo fill:#eef6ff,stroke:#2563eb,stroke-width:1px,color:#1e3a8a;
    classDef clave fill:#ecfdf5,stroke:#047857,stroke-width:1.2px,color:#064e3b;
```

El diagrama anterior usa una vista conceptual: las entidades aparecen como rectangulos, las relaciones como rombos y los atributos como nodos asociados. Se omiten tipos de datos, PK/FK fisicas e implementaciones para evitar que el modelo se lea como un esquema relacional.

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
