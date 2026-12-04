# Diccionario de datos — Proyecto PD7

## 1. Información general

- Proyecto: Revisor semántico de consultas SQL en Prolog.
- Asignatura: Programación Declarativa (ICC505).
- Universidad: Universidad del Azuay.
- Fuente de datos: Ministerio de Agricultura y Ganadería (MAG), Ecuador.
- Conjunto de datos: Precios monitoreados de productos en mercados mayoristas a nivel nacional, agosto de 2021.
- Fecha de descarga: 03/12/2026.
- Archivo original: `mag_reportepreciomonitoreadomercadomayorista_2021agosto.csv`.
- Base de datos procesada: `datos/procesados/precios.db`.
- Nombre de la tabla: `precios`.

### Alcance del documento

Este diccionario fue elaborado a partir de la inspección del conjunto de datos original, el análisis de sus variables y la interpretación
del dominio de precios mayoristas.

No se ha podido acceder a un diccionario oficial del MAG correspondiente a esta versión del conjunto de datos. Por tanto, las definiciones semánticas constituyen interpretaciones propuestas para el proyecto y no definiciones oficiales proporcionadas por la institución.

El objetivo del documento es establecer el conocimiento del dominio necesario para desarrollar las reglas de revisión semántica en Prolog.

## 2. Características del conjunto de datos

| Característica | Valor |
|---|---|
| Número de registros | 396280 |
| Número de columnas | 14 |
| Fecha inicial de toma | 2011-06-01 |
| Fecha final de toma | 2021-08-25 |
| Provincias | 16 |
| Cantones | 22 |
| Mercados mayoristas | 22 |
| Productos | 93 |
| Categorías | 5 |
| Presentaciones comerciales | 20 |
| Separador original | Punto y coma (;) |
| Codificación original | Latin-1 |
| Motor de base de datos | SQLite |

Cada fila se interpreta como una observación de precios asociada a un producto, una fecha, un mercado y una presentación comercial.

El conjunto de datos no contiene información explícita sobre transacciones comerciales, ingresos, inventarios o cantidades efectivamente vendidas.

## 3. Definición de las columnas

Se distinguen dos tipos de clasificación:

- Tipo SQLite: tipo de almacenamiento de la columna.
- Tipo semántico: significado de la columna dentro del dominio.

| Columna | Tipo SQLite | Tipo semántico | Descripción | Ejemplo |
|---|---|---|---|---|
| fecha_toma | TEXT | fecha_observacion | Fecha en la que se tomó la cotización del producto. | 2011-06-01 00:00:00.000 |
| fecha_registro | TEXT | fecha_registro | Fecha y hora en la que se registró la información. | 2011-07-07 15:54:18.467 |
| codigo_provincia | INTEGER | identificador | Código que identifica una provincia. | 6 |
| provincia | TEXT | ubicacion | Nombre de la provincia. | CHIMBORAZO |
| codigo_canton | INTEGER | identificador | Código que identifica un cantón. | 601 |
| canton | TEXT | ubicacion | Nombre del cantón. | RIOBAMBA |
| nombre_mercado | TEXT | mercado | Nombre del mercado mayorista monitoreado. | Riobamba - EP-EMMPA |
| categoria_producto | TEXT | categoria | Categoría a la que pertenece el producto. | CEREALES,  Y DERIVADOS |
| nombre_producto | TEXT | producto | Nombre o variedad del producto monitoreado. | Maíz Suave Choclo |
| unidad_medida_presentacion | TEXT | unidad_medida | Unidad en la que se expresa la cantidad de la presentación. | Libra |
| cantidad | REAL | peso_presentacion | Peso asociado a la presentación comercial monitoreada. | 80.00 |
| unidad_equivalencia | TEXT | presentacion | Denominación de la presentación comercial del producto. | Saco |
| precio_presentacion | REAL | precio_presentacion | Precio monetario de la presentación comercial completa. | 17.00 |
| precio_kilo | REAL | precio_unitario | Precio monetario del producto por kilogramo. | 0.46 |

## 4. Dominios y valores observados

### 4.1. Variables numéricas

| Columna | Valor mínimo | Valor máximo |
|---|---:|---:|
| codigo_provincia | 1 | 50 |
| codigo_canton | 101 | 5001 |
| cantidad | 1 | 1700 |
| precio_presentacion | 0.10 | 370.00 |
| precio_kilo | 0.02 | 11.81 |

Los valores mínimos y máximos representan los límites observados en el conjunto de datos analizado.

### 4.2. Categorías de productos

Los valores observados en la columna `categoria_producto` son:

- `CEREALES,  Y DERIVADOS`
- `FRUTAS FRESCAS`
- `HORTALIZAS - PRODUCTO FRESCO`
- `LEGUMINOSAS DE GRANO`
- `TUBÉRCULOS Y  RAÍCES`

Se deben conservar los espacios interiores y caracteres acentuados de los valores originales para evitar errores en los filtros SQL.

### 4.3. Unidades de medida

La columna `unidad_medida_presentacion` contiene únicamente el siguiente valor en el conjunto de datos analizado:

- Libra

Por tanto, la columna `cantidad` se interpreta como el peso en libras asociado a la presentación comercial monitoreada.

### 4.4. Presentaciones comerciales

Los valores observados en la columna `unidad_equivalencia` son:

- Almud
- Atado
- Balde
- Bulto
- Caja
- Canasta
- Carga
- Cartón
- Ciento
- Docena
- Funda
- Gaveta
- Libra
- Malla
- Malla metálica
- Paca
- Quintal
- Racimo
- Saco
- Unidad

Una misma presentación comercial puede contener diferentes pesos.

Por ejemplo, dos registros cuya presentación sea Saco no necesariamente representan sacos con la misma cantidad de libras.

## 5. Relaciones semánticas entre columnas

### 5.1. Identificadores y ubicaciones

Las columnas `codigo_provincia` y `codigo_canton` representan identificadores geográficos.
Aunque se almacenan como números enteros, no representan magnitudes cuantitativas.

Se pueden utilizar para identificar, filtrar, contar y agrupar registros.

No resulta significativo calcular su suma o promedio como si representaran cantidades.

### 5.2. Productos y categorías

La columna `nombre_producto` identifica el producto monitoreado, mientras que `categoria_producto` establece su clasificación.
Una categoría puede contener diferentes productos y variedades.
Esta relación debe considerarse al realizar agregaciones y comparaciones entre productos.

### 5.3. Cantidad y unidad de medida

La columna `cantidad` debe interpretarse conjuntamente con `unidad_medida_presentacion`.

Ejemplo:

- cantidad: 80
- unidad_medida_presentacion: Libra
- unidad_equivalencia: Saco

La observación corresponde a una presentación comercial denominada Saco con un peso de 80 libras.
No significa que se hayan vendido 80 libras del producto.

### 5.4. Cantidad y presentación comercial

La columna `unidad_equivalencia` describe la presentación comercial, pero no garantiza que todas las observaciones correspondientes a esa presentación tengan el mismo peso.
Para determinar si las presentaciones son comparables se deben considerar conjuntamente:

- nombre_producto
- unidad_equivalencia
- unidad_medida_presentacion
- cantidad

### 5.5. Precio de presentación y precio por kilogramo

La columna `precio_presentacion` representa el precio de la presentación comercial completa.
La columna `precio_kilo` representa el precio del producto expresado por kilogramo.
Cuando la cantidad se expresa en libras, la relación aproximada esperada es:

precio_kilo = precio_presentacion / (cantidad * 0.45359237)

Esta relación permite comprender el significado de ambas columnas.

Sin embargo, no se debe exigir una igualdad exacta entre el valor calculado y el almacenado, debido a posibles redondeos, convenciones de conversión o inconsistencias de los datos originales.
El proyecto no tiene como objetivo modificar los precios registrados por el MAG.

### 5.6. Fechas

La columna `fecha_toma` representa la fecha de observación, mientras que `fecha_registro` representa la fecha de registro.
Ambas pertenecen al dominio temporal, por lo que pueden compararse entre sí.
También pueden utilizarse para realizar filtros por día, mes o año.

## 6. Matriz de operaciones semánticas

La siguiente matriz establece criterios iniciales para evaluar las operaciones SQL según el significado de las columnas.

Leyenda:

- V: operación generalmente válida.
- C: operación cuya validez depende del contexto.
- N: operación generalmente injustificada dentro del dominio.

| Tipo semántico | SUM | AVG | MIN | MAX | COUNT | GROUP BY |
|---|---|---|---|---|---|---|
| identificador | N | N | C | C | V | V |
| ubicacion | N | N | C | C | V | V |
| mercado | N | N | C | C | V | V |
| categoria | N | N | C | C | V | V |
| producto | N | N | C | C | V | V |
| unidad_medida | N | N | C | C | V | V |
| presentacion | N | N | C | C | V | V |
| peso_presentacion | C | C | C | C | V | V |
| precio_presentacion | C | C | C | C | V | V |
| precio_unitario | C | V | V | V | V | V |
| fecha_observacion | N | C | V | V | V | V |
| fecha_registro | N | C | V | V | V | V |

La matriz constituye una propuesta metodológica del proyecto.
Una operación clasificada como dependiente del contexto no debe considerarse automáticamente incorrecta.
La evaluación debe considerar la finalidad de la consulta, el significado de las columnas y las características de los registros seleccionados.

## 7. Criterios para la detección de errores semánticos

### 7.1. E01 — Agregación injustificada de precios

La suma de precios unitarios o precios de presentación no representa necesariamente un valor económico total.

Ejemplo:

```sql
SELECT SUM(precio_kilo)
FROM precios;
```

La consulta es sintácticamente válida, pero la suma de cotizaciones no representa ingresos ni ventas.
La operación puede ser válida si existe una finalidad explícita que justifique la suma.

### 7.2. E02 — Presentaciones heterogéneas

Las operaciones sobre `precio_presentacion` pueden combinar productos con diferentes pesos y presentaciones comerciales.

Ejemplo:

```sql
SELECT AVG(precio_presentacion)
FROM precios
WHERE nombre_producto LIKE 'Papa %';
```

La consulta puede producir un promedio de cotizaciones válido, pero no necesariamente representa el precio promedio de una presentación con un peso estándar. La existencia de diferentes pesos no constituye por sí sola un error semántico.

Se deben distinguir las siguientes situaciones:

- Si se solicita una estadística descriptiva de las cotizaciones, la operación puede ser correcta.
- Si se pretende comparar precios equivalentes sin normalizar los pesos, la operación puede ser incorrecta.
- Si no se conoce suficientemente la finalidad de la operación, se puede generar una advertencia.

Como alternativa, se puede utilizar `precio_kilo` o agrupar los registros por producto, presentación, unidad y cantidad.

### 7.3. E03 — Interpretación incorrecta de cantidades

La columna `cantidad` representa el peso asociado a una presentación comercial monitoreada. No representa necesariamente una cantidad vendida.

Ejemplo:

```sql
SELECT SUM(cantidad)
FROM precios
WHERE nombre_producto LIKE 'Papa %';
```

La operación puede calcular la suma de los pesos registrados, pero no permite determinar el volumen de papa vendido.
Para confirmar este error se debe considerar la finalidad expresada en la pregunta original.

### 7.4. E04 — Operaciones aritméticas sobre identificadores

Los identificadores no representan magnitudes cuantitativas.

Ejemplo:

```sql
SELECT AVG(codigo_canton)
FROM precios;
```

El promedio de códigos cantonales no posee un significado cuantitativo dentro del dominio. Sin embargo, utilizar un identificador para agrupar registros es válido.

```sql
SELECT codigo_canton, AVG(precio_kilo)
FROM precios
GROUP BY codigo_canton;
```

### 7.5. E05 — Comparación entre dominios incompatibles

Las comparaciones deben realizarse entre valores cuyos significados sean compatibles.

Ejemplo:

```sql
SELECT AVG(precio_kilo)
FROM precios
WHERE codigo_canton > fecha_toma;
```

La comparación entre un identificador geográfico y una fecha no posee un significado válido dentro del dominio.

### 7.6. E06 — Filtros incorrectos

Un filtro puede ser incorrecto cuando utiliza una columna, valor o condición que no corresponde a lo solicitado.
Se debe distinguir entre un filtro incorrecto y una combinación válida para la cual no existen observaciones.
Un resultado NULL no constituye automáticamente un error semántico.

Por ejemplo, consultar el precio de un producto en una provincia donde no existen observaciones de dicho producto puede ser una consulta válida.

### 7.7. E07 — Problemas de comparación textual

Los filtros sobre columnas de texto deben considerar:

- Caracteres acentuados.
- Espacios.
- Mayúsculas y minúsculas.
- Coincidencias parciales.
- Denominaciones originales de los productos.

SQLite no realiza de manera predeterminada todas las conversiones de caracteres acentuados mediante UPPER().
También se debe evitar que una coincidencia parcial incluya productos diferentes de los solicitados.

### 7.8. E08 — Falta de correspondencia con la pregunta

Una consulta puede ser sintáctica y semánticamente válida como operación independiente, pero no responder a la pregunta que la originó.
Para detectar este tipo de error es necesario considerar tanto la pregunta original como la sentencia SQL.
Su detección no siempre es posible mediante el análisis aislado de la sentencia SQL.

## 8. Criterios adicionales de evaluación

### 8.1. Ausencia de resultados

Una consulta que devuelve NULL o no devuelve filas no debe considerarse automáticamente incorrecta.
Si los filtros corresponden a la pregunta original y no existen registros que los satisfagan, la consulta puede ser correcta.

### 8.2. Resultados negativos

Un resultado negativo no constituye por sí mismo un error.
Por ejemplo, la diferencia entre el precio promedio de 2020 y el precio promedio de 2019 puede ser negativa si el precio disminuyó.

### 8.3. Operaciones temporales

Las fechas pueden compararse directamente cuando se encuentran en formatos compatibles. También es posible calcular una fecha promedio mediante una transformación numérica adecuada.

Ejemplo:

```sql
SELECT date(AVG(julianday(fecha_toma)))
FROM precios;
```

La presencia de una fecha dentro de una expresión AVG no constituye automáticamente un error si existe una transformación válida.

### 8.4. Conteo de registros

COUNT(*) representa el número de filas seleccionadas.
COUNT(columna) representa el número de valores no nulos de la columna.
COUNT(DISTINCT columna) representa el número de valores distintos.

Ninguna de estas operaciones representa automáticamente el número de ventas realizadas.

## 9. Relación con la base de conocimiento en Prolog

Los tipos semánticos definidos en este documento servirán como vocabulario para construir la base de conocimiento. Se propone representar las columnas mediante el predicado:

```prolog
columna(Tabla, Nombre, TipoSQLite, TipoSemantico).
```

Ejemplos:

```prolog
columna(precios, codigo_canton, integer, identificador).
columna(precios, cantidad, real, peso_presentacion).
columna(precios, precio_kilo, real, precio_unitario).
```

Estos hechos permitirán establecer reglas generales para evaluar las operaciones realizadas sobre las columnas.
La base de conocimiento no debe memorizar los identificadores ni las clasificaciones individuales de las consultas experimentales.
Las reglas deben poder aplicarse a nuevas consultas que utilicen el mismo dominio de datos.

## 10. Limitaciones

- No se ha podido acceder a un diccionario oficial del MAG correspondiente a esta versión del conjunto de datos.
- Las definiciones semánticas se fundamentan en la inspección de los registros y la interpretación del dominio.
- Algunas operaciones requieren conocer la intención de la pregunta original para determinar su validez.
- La heterogeneidad de las presentaciones no constituye necesariamente un error semántico.
- La ausencia de observaciones no implica que un filtro sea incorrecto.
- No se pretende corregir inconsistencias internas de los datos originales del MAG.
- Los criterios semánticos deberán ser consensuados por los integrantes antes de la evaluación experimental.

## 11. Fuente de información

Ministerio de Agricultura y Ganadería (MAG), Ecuador.
Conjunto de datos: Precios monitoreados de productos en mercados mayoristas a nivel nacional, agosto de 2021.

Portal de Datos Abiertos del Ecuador:
https://www.datosabiertos.gob.ec/

Archivo original:
`mag_reportepreciomonitoreadomercadomayorista_2021agosto.csv`

Fecha de descarga: 03/12/2026.
Las características estadísticas del conjunto de datos se obtienen mediante los scripts de inspección y procesamiento incluidos en el repositorio.