# Revisor semántico de SQL en Prolog (PD7)

Proyecto final de Programación Declarativa (ICC505), Universidad del Azuay, 2026.

## Integrantes

- Lucas Ochoa
- Juan Zumba
- Jonnathan Zumba

## 1. Descripción del proyecto

El proyecto consiste en el desarrollo de un revisor semántico de consultas SQL generadas mediante inteligencia artificial, utilizando programación declarativa en SWI-Prolog.

Una consulta SQL puede ser sintácticamente correcta y ejecutarse sin errores, pero realizar operaciones que carecen de sentido dentro del dominio de los datos. Por ejemplo, calcular el promedio de identificadores o sumar precios unitarios sin una justificación adecuada.

El sistema analiza las consultas SQL mediante gramáticas DCG, representa su estructura mediante términos de Prolog y aplica reglas semánticas basadas en el conocimiento del dominio.

Adicionalmente, permite analizar la intención de una pregunta en español e incorporar nuevos conocimientos mediante aprendizaje dinámico y persistente.

## 2. Objetivos

### Objetivo general

Desarrollar y evaluar un sistema declarativo capaz de identificar posibles inconsistencias semánticas en consultas SQL generadas mediante inteligencia artificial, aplicado a datos de precios de mercados mayoristas del Ecuador.

### Objetivos específicos

- Construir una base de conocimiento que represente el significado de los atributos del dataset.
- Implementar analizadores léxico y sintáctico mediante gramáticas DCG.
- Detectar inconsistencias mediante reglas semánticas.
- Analizar la correspondencia entre preguntas en español y consultas SQL.
- Incorporar mecanismos de aprendizaje dinámico y persistente.
- Evaluar experimentalmente el rendimiento del revisor.

## 3. Tecnologías utilizadas

| Tecnología | Versión | Propósito |
|---|---|---|
| SWI-Prolog | 10.1.13 | Núcleo declarativo del sistema |
| Python | Verificar versión instalada | Procesamiento, interfaz y evaluación |
| PySwip | Ver requirements.txt | Comunicación entre Python y Prolog |
| Pandas | Ver requirements.txt | Procesamiento de datos |
| Matplotlib | Ver requirements.txt | Generación de gráficas |
| SQLite | Incluido en Python | Almacenamiento y ejecución de consultas |
| Tkinter | Incluido en la instalación utilizada de Python | Interfaz gráfica |
| Git y GitHub | — | Control de versiones y colaboración |

## 4. Dataset

### Fuente de los datos

- Institución: Ministerio de Agricultura y Ganadería del Ecuador (MAG).
- Dataset: Base de Datos MAG Precio Monitoreado Mercado Mayorista 2021 Agosto.
- Fecha de descarga: 03/12/2026, 13:48.
- Portal de origen: https://www.datosabiertos.gob.ec/
- Formato original: CSV.
- Tamaño aproximado: 63 MB.

[Descargar dataset original desde Google Drive](https://drive.google.com/drive/folders/1mTpF6HLOtkDVSR_whjYBY3q2HjYvbN4m?usp=sharing)

### Características

| Característica | Cantidad |
|---|---:|
| Registros | 396 280 |
| Atributos | 14 |
| Productos | 93 |
| Mercados mayoristas | 22 |
| Provincias | 16 |
| Cantones | 22 |
| Categorías de productos | 5 |
| Tipos de presentación | 20 |

El dataset contiene registros comprendidos entre el 1 de junio de 2011 y el 25 de agosto de 2021.

### Procesamiento de los datos

Se utiliza la totalidad de los registros originales. No se realiza una reducción mediante muestreo.

El procesamiento incluye:

- Conversión de la codificación original a UTF-8.
- Eliminación de espacios innecesarios en los extremos de los valores textuales.
- Normalización del formato de las fechas.
- Validación de los atributos numéricos.
- Comprobación de valores nulos y registros duplicados.
- Generación de un archivo CSV procesado.
- Creación de una base de datos SQLite.

El significado de los atributos y los criterios semánticos se encuentran documentados en el [diccionario de datos](datos/diccionario_datos.md).

## 5. Arquitectura del sistema

El sistema está organizado en los siguientes componentes:

1. Entrada de una consulta SQL y, opcionalmente, una pregunta en español.
2. Análisis léxico mediante gramáticas DCG.
3. Análisis sintáctico y construcción de una representación estructurada.
4. Revisión semántica de operaciones, expresiones y condiciones.
5. Validación mediante el conocimiento del dominio.
6. Análisis opcional de la intención de la pregunta.
7. Clasificación de resultados y generación de sugerencias.
8. Incorporación y recuperación de conocimientos aprendidos.

La generación de consultas SQL mediante inteligencia artificial se realiza externamente. El revisor no necesita conectarse a un modelo de lenguaje para funcionar.

Python se utiliza como herramienta de apoyo para la interfaz gráfica, el procesamiento del dataset y la evaluación experimental.

El análisis léxico, sintáctico, semántico y el aprendizaje se realizan en SWI-Prolog.

## 6. Estructura del repositorio

    revisor-sql-prolog/
    ├── articulo/
    ├── datos/
    │   ├── originales/
    │   ├── procesados/
    │   └── diccionario_datos.md
    ├── figuras/
    ├── interfaz/
    │   ├── app.py
    │   └── conexion_prolog.py
    ├── prolog/
    │   ├── principal.pl
    │   ├── conocimiento.pl
    │   ├── valores_dataset.pl
    │   ├── analizador_lexico.pl
    │   ├── gramatica.pl
    │   ├── analizador_semantico.pl
    │   ├── reglas.pl
    │   ├── contexto.pl
    │   ├── reglas_filtros.pl
    │   ├── analizador_intencion.pl
    │   ├── reglas_intencion.pl
    │   ├── aprendizaje.pl
    │   └── conocimiento_aprendido.pl
    ├── prompts/
    ├── pruebas/
    ├── scripts/
    ├── .gitignore
    ├── requirements.txt
    └── README.md

| Directorio | Contenido |
|---|---|
| articulo | Artículo científico y documentación académica |
| datos | Dataset original, procesado y diccionario de datos |
| figuras | Gráficas experimentales |
| interfaz | Interfaz gráfica y conexión con Prolog |
| prolog | Núcleo declarativo del sistema |
| prompts | Instrucciones utilizadas para generar consultas mediante IA |
| pruebas | Consultas, etiquetas manuales y resultados experimentales |
| scripts | Procesamiento, evaluación y generación de resultados |

## 7. Instalación y configuración

### Requisitos previos

- Git.
- Python.
- SWI-Prolog.
- Acceso a una terminal.

Las instrucciones siguientes corresponden a Windows utilizando PowerShell.

### 7.1. Clonar el repositorio

```powershell
git clone https://github.com/Lucas-Ochoa/revisor-sql-prolog.git
cd revisor-sql-prolog
```

### 7.2. Crear el entorno virtual

```powershell
python -m venv .venv
```

### 7.3. Activar el entorno virtual

```powershell
.\.venv\Scripts\Activate.ps1
```

Si PowerShell restringe la ejecución del script de activación:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
```

Posteriormente, ejecutar nuevamente el comando de activación.

### 7.4. Instalar las dependencias

```powershell
python -m pip install -r requirements.txt
```

### 7.5. Verificar el entorno

```powershell
python --version
swipl --version
python scripts/verificar_entorno.py
```

## 8. Preparación del dataset

Descargar el archivo original desde el enlace proporcionado en la sección de datos y colocarlo en:

    datos/originales/mag_reportepreciomonitoreadomercadomayorista_2021agosto.csv

Ejecutar:

```powershell
python scripts/procesar_dataset.py
```

Se generan los siguientes archivos:

    datos/procesados/
    ├── precios_limpios.csv
    ├── precios.db
    └── reporte_procesamiento.txt

Para generar los hechos de Prolog a partir del dataset:

```powershell
python scripts/generar_conocimiento.py
```

Este procedimiento genera el archivo:

    prolog/valores_dataset.pl

Los archivos CSV de gran tamaño y la base de datos SQLite se excluyen del repositorio mediante `.gitignore`. Pueden recuperarse o regenerarse siguiendo las instrucciones anteriores.

## 9. Ejecución del sistema

### 9.1. Ejecución mediante interfaz gráfica

Desde la raíz del repositorio y con el entorno virtual activado:

```powershell
python interfaz/app.py
```

La interfaz gráfica se encuentra desarrollada con Python y Tkinter, utilizando PySwip para establecer la comunicación con SWI-Prolog.


## 10. Funcionalidades

- Análisis léxico de consultas SQL.
- Análisis sintáctico mediante gramáticas DCG.
- Representación estructurada de consultas.
- Revisión de operaciones de agregación.
- Detección de operaciones aritméticas sobre identificadores.
- Identificación de comparaciones entre dominios incompatibles.
- Validación de filtros mediante valores del dataset.
- Análisis contextual de presentaciones y agrupaciones.
- Análisis opcional de preguntas en español.
- Detección de posibles diferencias entre la pregunta y la consulta SQL.
- Visualización de errores, advertencias y sugerencias.
- Aprendizaje de nuevos patrones de intención.
- Consulta y eliminación de patrones aprendidos.
- Persistencia del conocimiento mediante archivos Prolog.

### Estados de clasificación

| Estado | Descripción |
|---|---|
| correcta | No se detectaron inconsistencias mediante las reglas disponibles |
| advertencia | Se detectó una posible inconsistencia que requiere revisión |
| incorrecta | Se detectó al menos un error semántico |
| no_soportada | La consulta no pertenece al subconjunto SQL reconocido |

El estado correcta no garantiza la ausencia de todos los errores semánticos posibles.

## 11. Categorías de inconsistencias

| Código | Descripción |
|---|---|
| E01 | Agregación de precios potencialmente injustificada |
| E02 | Operaciones sobre precios de presentaciones potencialmente heterogéneas |
| E03 | Interpretación incorrecta del peso de las presentaciones como volumen vendido |
| E04 | Operaciones aritméticas sobre identificadores |
| E05 | Comparaciones entre dominios incompatibles |
| E06 | Valores o relaciones de filtros no registrados en el dataset |
| E07 | Posibles inconsistencias en la representación textual de valores |
| E08 | Falta de correspondencia entre la pregunta y la operación SQL |

Dependiendo del contexto, las reglas pueden producir errores o advertencias.

## 12. Programación declarativa

El núcleo del proyecto utiliza los siguientes elementos:

| Elemento | Predicados representativos |
|---|---|
| Base de conocimiento | `columna/4`, `dominio/2` |
| Reglas semánticas | `error_semantico/4`, `advertencia_semantica/4` |
| Recursividad sobre listas | `revisar_expresiones/3` |
| Recursividad relacional | `depende_de/2` |
| Unificación | `tipo_semantico/3` |
| Backtracking | `tipo_semantico/3` |
| Multidireccionalidad | `tipo_semantico/3` |
| Gramáticas DCG | `tokens//1`, `consulta_sql//1` |
| Negación por fallo | `\+/1` |
| Recolección de soluciones | `findall/3` |
| Predicados de orden superior | `maplist/3` |
| Aprendizaje dinámico | `assertz/1`, `retract/1` |
| Persistencia | `guardar_conocimiento/0`, `cargar_conocimiento/0` |

## 13. Aprendizaje dinámico y persistente

El sistema permite incorporar nuevos patrones lingüísticos asociados a las intenciones reconocidas.

Por ejemplo, para enseñar que la expresión «valor medio» corresponde a la intención promedio:

```prolog
aprender_patron(promedio, "valor medio").
```

Consultar la intención:

```prolog
interpretar_pregunta("valor medio", Intenciones).
```

Resultado esperado:

```prolog
Intenciones = [promedio].
```

Consultar los patrones aprendidos:

```prolog
obtener_patrones_aprendidos(Patrones).
```

Eliminar un patrón:

```prolog
olvidar_patron(promedio, "valor medio").
```

El conocimiento se almacena en:

    prolog/conocimiento_aprendido.pl

Los hechos aprendidos se recuperan al iniciar nuevamente el sistema.

El mecanismo de aprendizaje corresponde a la modificación explícita de una base de conocimiento mediante retroalimentación del usuario, no al entrenamiento de un modelo estadístico.

## 14. Evaluación experimental

Se construyó un conjunto experimental de 50 preguntas en español y sus correspondientes consultas SQL generadas mediante inteligencia artificial.

Las consultas fueron revisadas manualmente para establecer una clasificación de referencia.

| Clasificación manual | Consultas |
|---|---:|
| Correctas | 26 |
| Incorrectas | 19 |
| Indeterminadas | 5 |
| Total | 50 |

Las cinco consultas indeterminadas se excluyen del cálculo de las métricas binarias.

### Modalidades de evaluación

- Modalidad A: análisis exclusivamente de la consulta SQL.
- Modalidad B: análisis de la pregunta original y la consulta SQL.

### Criterios de evaluación

- Estricto: considera detecciones positivas únicamente los errores.
- Preventivo: considera detecciones positivas tanto los errores como las advertencias.

La combinación de modalidades y criterios genera cuatro condiciones experimentales:

| Código | Modalidad | Criterio |
|---|---|---|
| A1 | Solo SQL | Estricto |
| A2 | Solo SQL | Preventivo |
| B1 | Pregunta y SQL | Estricto |
| B2 | Pregunta y SQL | Preventivo |

Como línea base se utiliza la validación mediante la ejecución de consultas en SQLite.

Durante la evaluación automática se desactiva temporalmente el conocimiento aprendido para garantizar que las condiciones experimentales sean reproducibles.

## 15. Reproducción de los experimentos

### Preparar las consultas

```powershell
python scripts/preparar_consultas.py
```

### Ejecutar las consultas en SQLite

```powershell
python scripts/ejecutar_consultas.py
```

### Evaluar el revisor semántico

```powershell
python scripts/evaluar_revisor.py
```

### Calcular las métricas

```powershell
python scripts/calcular_metricas.py
```

### Generar las gráficas

```powershell
python scripts/generar_figuras.py
```

El archivo `pruebas/consultas_etiquetadas.csv` contiene las clasificaciones manuales y debe conservarse para reproducir la evaluación.

### Archivos experimentales

| Archivo | Contenido |
|---|---|
| consultas_generadas.csv | Consultas originales y normalizadas |
| consultas_etiquetadas.csv | Clasificación manual de referencia |
| resultados_ejecucion.csv | Resultados de ejecución en SQLite |
| resultados_revisor.csv | Resultados automáticos de Prolog |
| metricas_experimentales.csv | Métricas de evaluación |
| detalle_clasificacion.csv | Clasificación individual de cada consulta |

## 16. Resultados experimentales

Los resultados actualizados pueden consultarse en:

- [Métricas experimentales](pruebas/metricas_experimentales.csv).
- [Detalle de clasificación](pruebas/detalle_clasificacion.csv).
- [Resultados del revisor](pruebas/resultados_revisor.csv).

Las métricas utilizadas son:

- Exactitud (accuracy).
- Precisión (precision).
- Sensibilidad (recall).
- F1-score.
- Tasa de falsos positivos.
- Especificidad.

### Distribución de las consultas

![Distribución de consultas](figuras/01_distribucion_consultas.png)

### Comparación de métricas experimentales

![Métricas experimentales](figuras/02_metricas_experimentales.png)

### Matrices de confusión

![Matrices de confusión](figuras/03_matrices_confusion.png)

### Comparación con la línea base

![Comparación con la línea base](figuras/04_comparacion_linea_base.png)

## 17. Limitaciones

- El revisor reconoce un subconjunto del lenguaje SQL.
- Las reglas semánticas están especializadas en el dominio de precios mayoristas.
- El análisis de intención se basa en patrones lingüísticos.
- Algunas operaciones válidas pueden generar advertencias preventivas.
- El sistema no garantiza la detección de todos los errores semánticos posibles.
- El conjunto experimental tiene un tamaño limitado.
- Las consultas experimentales también fueron utilizadas durante el desarrollo del sistema.
- La evaluación mide la detección de inconsistencias por consulta, no necesariamente de todos los errores individuales.
- El impacto del aprendizaje persistente no se incluye en las métricas experimentales principales.

## 18. Documentación y referencias

La documentación académica, las evidencias declarativas y las referencias bibliográficas se encuentran en el artículo presentado.

La investigación se fundamenta en trabajos relacionados con Text-to-SQL, errores semánticos de SQL, programación lógica, gramáticas DCG y representación del conocimiento.

## 19. Uso de inteligencia artificial

Se utilizaron herramientas de inteligencia artificial como apoyo durante la generación de consultas SQL, la comprensión de conceptos, la revisión del código y la identificación de posibles errores.

El detalle de la asistencia recibida se documenta en el anexo correspondiente del artículo científico.

## 20. Enlaces del proyecto

- Repositorio: https://github.com/Lucas-Ochoa/revisor-sql-prolog
- Dataset original: https://drive.google.com/drive/folders/1mTpF6HLOtkDVSR_whjYBY3q2HjYvbN4m?usp=sharing
- Carpeta de Google Drive: https://drive.google.com/drive/folders/1OHQIHbgxZampXG59kh2YKNYmiAE4iqrD
- Video de demostración: https://drive.google.com/file/d/1BADnRIgwxjPf_0D89mPwwgRm-MQ9ZII3/view?usp=sharing
