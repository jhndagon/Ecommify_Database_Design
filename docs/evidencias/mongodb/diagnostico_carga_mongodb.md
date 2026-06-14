# Diagnostico de carga MongoDB

## Resultado

- Se generaron e importaron 263,552 documentos en cuatro colecciones.
- Los archivos JSONL ocupan 201.42 MiB.
- Los cuatro registros de importacion reportan cero documentos fallidos.
- La carga original fue secuencial y estuvo limitada principalmente por transferencia hacia Atlas.

## Rendimiento

El baseline se capturo sin indices secundarios y muestra `COLLSCAN`. La consulta de catalogo
examino 32.951 documentos en 43 ms; la de resenas examino 102.230 en 138 ms; la de busqueda
examino 32.951 en 39 ms; y la de clientes examino 95.420 en 99 ms.

El pipeline de resenas por categoria fue el mayor cuello de botella: registro 1.061.363 ms y
1.909.807.009 documentos examinados acumulados por el `$lookup` sin indice.

## Incidencia corregida

La primera creacion de indices fallo porque `createIndexes` fue interpretado con una estructura
incompatible por el shell. El script ahora usa `runCommand` con `createIndexes` e `indexes`.

## Paso pendiente de ejecucion

Se deben volver a crear las colecciones y cargar los datos si fueron eliminados, ejecutar el
script de indices corregido y capturar nuevamente las consultas. Solo esa ejecucion puede llenar
las columnas posteriores a indices; se mantienen vacias para no presentar resultados inventados.

## Validacion de PostgreSQL

Las salidas PostgreSQL conservadas mas recientes muestran `Actual Rows: 0`. Por esa razon, los
tiempos historicos del CSV comparativo no se pueden contrastar con esas salidas. Para producir
evidencia final defendible se debe poblar PostgreSQL nuevamente y repetir baseline e indices
sin ejecutar la limpieza hasta exportar las metricas y capturas.
