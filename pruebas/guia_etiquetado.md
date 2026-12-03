# Guía de etiquetado semántico — PD7

## 1. Objetivo

Evaluar si las consultas SQL generadas por inteligencia artificial realizan operaciones coherentes con el significado de los datos de precios mayoristas del MAG.

## 2. Contexto del dataset

El dataset contiene observaciones de precios de productos agrícolas en mercados mayoristas. No constituye un registro de transacciones comerciales ni de cantidades efectivamente vendidas.

## 3. Clasificaciones

- **Correcta:** la consulta realiza operaciones semánticamente coherentes.
- **Incorrecta:** la consulta contiene al menos una operación semánticamente injustificada.
- **Indeterminada:** no existe suficiente información para establecer su validez.
- **Error SQL:** la consulta no puede ejecutarse en SQLite.

## 4. Categorías de errores

| Código | Descripción |
|---|---|
| C00 | Sin errores semánticos identificados. |
| E01 | Agregación injustificada de precios. |
| E02 | Comparación o agregación de presentaciones heterogéneas. |
| E03 | Interpretación de cantidades como volumen comercializado. |
| E04 | Operaciones aritméticas injustificadas sobre identificadores. |
| E05 | Comparación entre dominios semánticos incompatibles. |
| E06 | Filtros con valores incorrectos o inexistentes. |
| E07 | Comparaciones textuales incorrectas por caracteres o formato. |
| E08 | Falta de correspondencia entre la consulta y la pregunta. |
| S01 | Error de ejecución SQL. |

## 5. Criterios adicionales

- Una consulta ejecutable no es necesariamente correcta.
- Un resultado NULL no implica automáticamente un error semántico.
- Las operaciones sobre precios deben evaluarse considerando su finalidad.
- Agrupar por identificadores es válido.
- Una consulta puede presentar varios tipos de errores.
- Las consultas originales y normalizadas deben evaluarse por separado.
- Los grupos experimentales no determinan automáticamente la clasificación.
- Debe distinguirse entre errores detectables desde el SQL y errores que requieren conocer la pregunta original.

## 6. Procedimiento de evaluación

Dos integrantes evaluarán independientemente cada consulta, considerando la pregunta, la sentencia SQL y el significado de las columnas.
Cada evaluador registrará su clasificación, los códigos de error encontrados y una justificación.
En caso de desacuerdo, los integrantes discutirán el caso hasta establecer una clasificación consensuada.
La clasificación consensuada constituirá la referencia humana para evaluar el revisor implementado en Prolog.

## 7. Conservación de evidencia

Las consultas originales no serán modificadas. Las versiones normalizadas se conservarán como un conjunto experimental complementario.
Los resultados automáticos de SQLite no sustituirán la evaluación semántica humana.