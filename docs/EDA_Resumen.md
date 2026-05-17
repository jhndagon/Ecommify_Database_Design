# EDA Resumen - Brazilian E-commerce / Olist

## Alcance

Este resumen explora los CSV ubicados en `data/` sin modificar los archivos originales. El objetivo es identificar estructura, calidad, relaciones y patrones utiles para el diseno de PostgreSQL y MongoDB en Ecommify.

## Estructura de cada tabla

| table                | rows    | columns | duplicate_rows | memory_mb | columns_list                                                             |
| -------------------- | ------- | ------- | -------------- | --------- | ------------------------------------------------------------------------ |
| customers            | 99441   | 5       | 0              | 26.59     | customer_id, customer_unique_id, customer_zip_code_prefix, customer_c... |
| geolocation          | 1000163 | 5       | 261831         | 130.26    | geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geoloc... |
| order_items          | 112650  | 7       | 0              | 35.99     | order_id, order_item_id, product_id, seller_id, shipping_limit_date, ... |
| order_payments       | 103886  | 5       | 0              | 16.23     | order_id, payment_sequential, payment_type, payment_installments, pay... |
| order_reviews        | 99224   | 7       | 0              | 39.12     | review_id, order_id, review_score, review_comment_title, review_comme... |
| orders               | 99441   | 8       | 0              | 52.94     | order_id, customer_id, order_status, order_purchase_timestamp, order_... |
| products             | 32951   | 9       | 0              | 6.3       | product_id, product_category_name, product_name_lenght, product_descr... |
| sellers              | 3095    | 4       | 0              | 0.59      | seller_id, seller_zip_code_prefix, seller_city, seller_state             |
| category_translation | 71      | 2       | 0              | 0.01      | product_category_name, product_category_name_english                     |

## Nulos

| table         | column                        | missing | pct   |
| ------------- | ----------------------------- | ------- | ----- |
| order_reviews | review_comment_title          | 87656   | 88.34 |
| order_reviews | review_comment_message        | 58247   | 58.7  |
| orders        | order_delivered_customer_date | 2965    | 2.98  |
| orders        | order_delivered_carrier_date  | 1783    | 1.79  |
| orders        | order_approved_at             | 160     | 0.16  |
| products      | product_category_name         | 610     | 1.85  |
| products      | product_name_lenght           | 610     | 1.85  |
| products      | product_description_lenght    | 610     | 1.85  |
| products      | product_photos_qty            | 610     | 1.85  |
| products      | product_weight_g              | 2       | 0.01  |
| products      | product_length_cm             | 2       | 0.01  |
| products      | product_height_cm             | 2       | 0.01  |
| products      | product_width_cm              | 2       | 0.01  |

## Duplicados

| table                | duplicate_rows |
| -------------------- | -------------- |
| geolocation          | 261831         |
| customers            | 0              |
| order_items          | 0              |
| order_payments       | 0              |
| order_reviews        | 0              |
| orders               | 0              |
| products             | 0              |
| sellers              | 0              |
| category_translation | 0              |

## Outliers

| table          | column                     | outliers_iqr | pct   | min      | q1      | median  | q3      | max      | lower_fence | upper_fence |
| -------------- | -------------------------- | ------------ | ----- | -------- | ------- | ------- | ------- | -------- | ----------- | ----------- |
| geolocation    | geolocation_lat            | 168240       | 16.82 | -36.605  | -23.604 | -22.919 | -19.98  | 45.066   | -29.039     | -14.544     |
| geolocation    | geolocation_lng            | 42348        | 4.23  | -101.467 | -48.573 | -46.638 | -43.768 | 121.105  | -55.781     | -36.56      |
| order_reviews  | review_score               | 14575        | 14.69 | 1.0      | 4.0     | 5.0     | 5.0     | 5.0      | 2.5         | 6.5         |
| order_items    | order_item_id              | 13984        | 12.41 | 1.0      | 1.0     | 1.0     | 1.0     | 21.0     | 1.0         | 1.0         |
| order_items    | freight_value              | 12134        | 10.77 | 0.0      | 13.08   | 16.26   | 21.15   | 409.68   | 0.975       | 33.255      |
| order_items    | price                      | 8427         | 7.48  | 0.85     | 39.9    | 74.99   | 134.9   | 6735.0   | -102.6      | 277.4       |
| order_payments | payment_value              | 7981         | 7.68  | 0.0      | 56.79   | 100.0   | 171.838 | 13664.08 | -115.781    | 344.409     |
| order_payments | payment_installments       | 6313         | 6.08  | 0.0      | 1.0     | 1.0     | 4.0     | 24.0     | -3.5        | 8.5         |
| products       | product_weight_g           | 4551         | 13.81 | 0.0      | 300.0   | 700.0   | 1900.0  | 40425.0  | -2100.0     | 4300.0      |
| order_payments | payment_sequential         | 4526         | 4.36  | 1.0      | 1.0     | 1.0     | 1.0     | 29.0     | 1.0         | 1.0         |
| products       | product_description_lenght | 2078         | 6.43  | 4.0      | 339.0   | 595.0   | 972.0   | 3992.0   | -610.5      | 1921.5      |
| products       | product_height_cm          | 1892         | 5.74  | 2.0      | 8.0     | 13.0    | 21.0    | 105.0    | -11.5       | 40.5        |
| products       | product_length_cm          | 1380         | 4.19  | 7.0      | 18.0    | 25.0    | 38.0    | 105.0    | -12.0       | 68.0        |
| products       | product_width_cm           | 912          | 2.77  | 6.0      | 15.0    | 20.0    | 30.0    | 118.0    | -7.5        | 52.5        |
| products       | product_photos_qty         | 849          | 2.63  | 1.0      | 1.0     | 1.0     | 3.0     | 20.0     | -2.0        | 6.0         |
| products       | product_name_lenght        | 290          | 0.9   | 5.0      | 42.0    | 51.0    | 57.0    | 76.0     | 19.5        | 79.5        |

### Interpretacion de outliers

- `price`, `freight_value` y `payment_value` tienen colas largas esperables en e-commerce; se deben validar reglas de negocio antes de aplicar constraints estrictos.
- `product_weight_g` y dimensiones fisicas requieren checks de rango plausibles, especialmente para evitar errores de carga.
- `geolocation_lat/lng` aparece como outlier por IQR porque la distribucion geografica no es normal; validar contra limites geograficos reales es mas apropiado que eliminar por IQR.
- `review_score` no debe tratarse como error aunque aparezca como outlier: es una escala ordinal con concentracion alta en 5.

## Relaciones entre tablas

| relationship                                                             | left_distinct | right_distinct | left_without_match | match_rate_pct |
| ------------------------------------------------------------------------ | ------------- | -------------- | ------------------ | -------------- |
| orders.customer_id -> customers.customer_id                              | 99441         | 99441          | 0                  | 100.0          |
| order_items.order_id -> orders.order_id                                  | 98666         | 99441          | 0                  | 100.0          |
| order_payments.order_id -> orders.order_id                               | 99440         | 99441          | 0                  | 100.0          |
| order_reviews.order_id -> orders.order_id                                | 98673         | 99441          | 0                  | 100.0          |
| order_items.product_id -> products.product_id                            | 32951         | 32951          | 0                  | 100.0          |
| order_items.seller_id -> sellers.seller_id                               | 3095          | 3095           | 0                  | 100.0          |
| products.product_category_name -> category_translation.product_catego... | 73            | 71             | 2                  | 97.26          |

## Cardinalidades observadas

| relationship             | grain                                                                    | observed                                          | design_note                                                              |
| ------------------------ | ------------------------------------------------------------------------ | ------------------------------------------------- | ------------------------------------------------------------------------ |
| customers -> orders      | un customer_id puede tener 1 orden; customer_unique_id puede agrupar ... | 96,096 customer_unique_id para 99,441 customer_id | Separar comprador unico de instancia de cliente/envio.                   |
| orders -> order_items    | 1:N                                                                      | 21 items maximos por orden                        | PK compuesta recomendada: (order_id, order_item_id).                     |
| orders -> order_payments | 1:N                                                                      | 29 pagos maximos por orden                        | payment_sequential ayuda a ordenar pagos parciales.                      |
| orders -> order_reviews  | 1:N en datos, usualmente 0/1 esperado por pedido                         | 3 reviews maximas por orden                       | Validar si multiples reviews son historicas o duplicadas logicas.        |
| products -> order_items  | 1:N                                                                      | 32,951 productos vendidos                         | Producto como entidad transaccional; atributos flexibles pueden ir a ... |
| sellers -> order_items   | 1:N                                                                      | 3,095 vendedores con items                        | Indice por seller_id para consultas logisticas y ventas.                 |

## Llaves candidatas

| table     | candidate_key      | rows  | distinct | duplicates |
| --------- | ------------------ | ----- | -------- | ---------- |
| customers | customer_id        | 99441 | 99441    | 0          |
| customers | customer_unique_id | 99441 | 96096    | 3345       |
| orders    | order_id           | 99441 | 99441    | 0          |
| products  | product_id         | 32951 | 32951    | 0          |
| sellers   | seller_id          | 3095  | 3095     | 0          |

## Columnas de alta cardinalidad

| table          | column                        | unique_values | missing |
| -------------- | ----------------------------- | ------------- | ------- |
| geolocation    | geolocation_lng               | 717615        | 0       |
| geolocation    | geolocation_lat               | 717363        | 0       |
| customers      | customer_id                   | 99441         | 0       |
| orders         | customer_id                   | 99441         | 0       |
| orders         | order_id                      | 99441         | 0       |
| order_payments | order_id                      | 99440         | 0       |
| orders         | order_purchase_timestamp      | 98875         | 0       |
| order_reviews  | order_id                      | 98673         | 0       |
| order_items    | order_id                      | 98666         | 0       |
| order_reviews  | review_id                     | 98410         | 0       |
| order_reviews  | review_answer_timestamp       | 98248         | 0       |
| customers      | customer_unique_id            | 96096         | 0       |
| orders         | order_delivered_customer_date | 95664         | 2965    |
| order_items    | shipping_limit_date           | 93318         | 0       |
| orders         | order_approved_at             | 90733         | 160     |
| orders         | order_delivered_carrier_date  | 81018         | 1783    |
| order_reviews  | review_comment_message        | 36159         | 58247   |
| order_items    | product_id                    | 32951         | 0       |
| products       | product_id                    | 32951         | 0       |
| order_payments | payment_value                 | 29077         | 0       |
| geolocation    | geolocation_zip_code_prefix   | 19015         | 0       |
| customers      | customer_zip_code_prefix      | 14994         | 0       |
| geolocation    | geolocation_city              | 8011          | 0       |
| order_items    | freight_value                 | 6999          | 0       |
| order_items    | price                         | 5968          | 0       |

## Patrones temporales de ordenes

- Rango de compras: `2016-09-04 21:15:19` a `2018-10-17 17:30:18`.
- Ordenes con fecha de compra valida: 99,441.
- Entregas posteriores a fecha estimada: 8.11% de las ordenes con fechas suficientes.
- Dias de entrega, en mediana: 10.22; p95: 29.28.
- Figuras relacionadas: `orders_by_month.png`, `orders_by_weekday.png`, `orders_by_hour.png`, `delivery_days_distribution.png`.

## Distribuciones relevantes

- Precio, flete, valor de pago, dias de entrega y peso de producto se graficaron con recorte p1-p99 para evitar que valores extremos oculten la forma principal.
- Figuras relacionadas: `price_distribution.png`, `freight_value_distribution.png`, `payment_value_distribution.png`, `product_weight_distribution.png`.

## Analisis geografico con clientes y vendedores

Cobertura de coordenadas por zip prefix:

| entity    | rows  | with_coordinates | coverage_pct |
| --------- | ----- | ---------------- | ------------ |
| customers | 99441 | 99163            | 99.72        |
| sellers   | 3095  | 3088             | 99.77        |

Top estados de clientes:

| state | customers |
| ----- | --------- |
| SP    | 41746     |
| RJ    | 12852     |
| MG    | 11635     |
| RS    | 5466      |
| PR    | 5045      |
| SC    | 3637      |
| BA    | 3380      |
| DF    | 2140      |
| ES    | 2033      |
| GO    | 2020      |
| PE    | 1652      |
| CE    | 1336      |
| PA    | 975       |
| MT    | 907       |
| MA    | 747       |

Top estados de vendedores:

| state | sellers |
| ----- | ------- |
| SP    | 1849    |
| PR    | 349     |
| MG    | 244     |
| SC    | 190     |
| RJ    | 171     |
| RS    | 129     |
| GO    | 40      |
| DF    | 30      |
| ES    | 23      |
| BA    | 19      |
| CE    | 13      |
| PE    | 9       |
| PB    | 6       |
| RN    | 5       |
| MS    | 5       |

- Items con vendedor y cliente en el mismo estado: 36.18%.
- Resumen de distancia aproximada vendedor-cliente en kilometros:

| metric | value    |
| ------ | -------- |
| count  | 112096.0 |
| mean   | 596.96   |
| std    | 589.98   |
| min    | 0.0      |
| 25%    | 184.07   |
| 50%    | 431.64   |
| 75%    | 792.28   |
| 90%    | 1450.72  |
| 95%    | 2090.03  |
| max    | 8677.91  |

## Calidad de datos y acciones recomendadas

| issue                      | evidence                                                 | recommendation                                                           |
| -------------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------ |
| geolocation duplicado      | 261,831 duplicados exactos                               | Crear tabla geografica deduplicada/agregada por zip_code_prefix antes... |
| reviews con texto opcional | review_comment_message nulo en 58.70%                    | Permitir NULL en PostgreSQL y considerar documento flexible en MongoD... |
| categorias sin traduccion  | 2 categorias con nombre no mapeado                       | Mantener categoria original y crear tabla de traducciones con control... |
| fechas de entrega nulas    | orders tiene nulos en fechas de aprobacion/envio/entrega | No imponer NOT NULL en fechas operativas que dependen del estado de l... |
| coordenadas extremas       | lat/lng aparecen como outliers IQR                       | Validar rangos geograficos de Brasil antes de calcular metricas logis... |

## Hallazgos utiles

- El dataset contiene 9 archivos CSV y cubre ordenes entre 2016-09-04 y 2018-10-17.
- La tabla geolocation concentra 1,000,163 filas y 261,831 duplicados exactos; conviene agregar por zip prefix antes de usarla como referencia.
- customer_id es unico por fila, pero customer_unique_id se repite en 3,345 filas; hay que separar cliente operacional de comprador unico.
- Los comentarios de reviews son opcionales: review_comment_message tiene 58.70% de nulos.
- La tasa aproximada de entregas posteriores a la fecha estimada es 8.11% entre ordenes con fechas suficientes.
- Solo 36.18% de items tienen vendedor y cliente en el mismo estado; la dimension geografica es importante para logistica y costos.
- Los outliers de precio, flete, pago y peso parecen mezclar valores extremos plausibles con candidatos a validacion; no deben eliminarse automaticamente.

## Implicaciones para PostgreSQL

- Normalizar orders, customers, sellers, products, order_items, payments y reviews con llaves foraneas.
- Usar order_items con clave compuesta (order_id, order_item_id).
- Crear tablas de referencia para categorias, estados, ciudades y zip prefixes; deduplicar geolocation antes de cargar.
- Permitir NULL en fechas operativas que dependen del estado de la orden y en textos opcionales de reviews.
- Indexar order_purchase_timestamp, order_status, customer_id, seller_id, product_id, payment_type, category y campos geograficos.
- Evaluar particionamiento temporal de orders y materialized views para ventas por mes/categoria/estado.

## Implicaciones para MongoDB

- Usar documentos para catalogo enriquecido de productos con atributos variables, imagenes y especificaciones.
- Considerar reviews como documentos flexibles para texto libre, analisis de sentimiento y metadatos opcionales.
- Mantener pedidos, pagos e inventario en PostgreSQL por consistencia transaccional.
- Usar MongoDB para vistas denormalizadas de catalogo, busqueda o snapshots analiticos semi-estructurados.

## Matriz de decision PostgreSQL vs MongoDB

| domain                | postgresql                                                       | mongodb                                                             | reason                                                                   |
| --------------------- | ---------------------------------------------------------------- | ------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| Pedidos, pagos, items | Fuente de verdad transaccional con ACID, FK e indices temporales | Solo vistas denormalizadas si se requiere lectura rapida            | Consistencia y trazabilidad de pagos/inventario.                         |
| Catalogo de productos | Identidad, categoria base y campos usados en joins               | Atributos variables, imagenes, especificaciones y busqueda flexible | El catalogo puede crecer con estructura heterogenea.                     |
| Reviews               | Puntaje, orden asociada y metadatos basicos                      | Texto, enriquecimiento NLP y metadatos opcionales                   | Alto porcentaje de textos nulos y contenido semi-estructurado.           |
| Geografia             | Dimensiones normalizadas por estado/ciudad/zip prefix            | GeoJSON o caches para experiencias de busqueda cercanas             | Consultas logisticas necesitan indices geograficos o referencias limp... |
| Analitica             | Vistas/materialized views por fecha, categoria, estado           | Snapshots denormalizados si dashboards demandan baja latencia       | Separar OLTP de lecturas agregadas.                                      |

## Graficos generados

- `docs/figures/delivery_days_distribution.png`
- `docs/figures/freight_value_distribution.png`
- `docs/figures/missing_values_by_column.png`
- `docs/figures/orders_by_hour.png`
- `docs/figures/orders_by_month.png`
- `docs/figures/orders_by_weekday.png`
- `docs/figures/payment_type_distribution.png`
- `docs/figures/payment_value_distribution.png`
- `docs/figures/price_distribution.png`
- `docs/figures/product_weight_distribution.png`
- `docs/figures/review_score_distribution.png`
- `docs/figures/seller_customer_distance_bins.png`
- `docs/figures/top_categories_by_revenue.png`
- `docs/figures/top_customer_states.png`
- `docs/figures/top_seller_states.png`

## Limitaciones

- El EDA no modifica ni limpia los CSV originales.
- Los outliers son candidatos estadisticos, no errores confirmados.
- Las distancias usan coordenadas aproximadas por zip prefix, no rutas reales.
- El notebook no descarga datos ni consulta fuentes externas.
