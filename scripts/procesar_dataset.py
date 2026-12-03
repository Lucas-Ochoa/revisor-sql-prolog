
import pandas as pd
import sqlite3
from pathlib import Path

# 1. Definir las rutas

raiz = Path(__file__).resolve().parent.parent

ruta_original = (
    raiz / "datos" / "originales" /
    "mag_reportepreciomonitoreadomercadomayorista_2021agosto.csv"
)

ruta_procesados = raiz / "datos" / "procesados"

ruta_csv = ruta_procesados / "precios_limpios.csv"
ruta_db = ruta_procesados / "precios.db"
ruta_reporte = ruta_procesados / "reporte_procesamiento.txt"

ruta_procesados.mkdir(parents=True, exist_ok=True)

# 2. Leer el dataset original

datos = pd.read_csv(
    ruta_original,
    sep=";",
    encoding="latin1",
    dtype={
        "codigo_provincia": "Int64",
        "codigo_canton": "Int64"
    }
)

total_original = len(datos)

# 3. Limpiar los campos de texto

for columna in datos.select_dtypes(
    include=["object", "string"]
).columns:
    datos[columna] = datos[columna].str.strip()

# 4. Validar y normalizar las fechas

for columna in ["fecha_toma", "fecha_registro"]:
    fechas = pd.to_datetime(
        datos[columna],
        format="%Y-%m-%d %H:%M:%S.%f",
        errors="raise"
    )

    datos[columna] = fechas.dt.strftime(
        "%Y-%m-%d %H:%M:%S.%f"
    ).str[:-3]

# 5. Validar los campos numericos

columnas_numericas = [
    "cantidad",
    "precio_presentacion",
    "precio_kilo"
]

for columna in columnas_numericas:
    datos[columna] = pd.to_numeric(
        datos[columna],
        errors="raise"
    ).astype("float64")

# 6. Analizar los datos procesados

total_procesado = len(datos)
total_nulos = datos.isnull().sum().sum()
total_duplicados = datos.duplicated().sum()

assert total_original == total_procesado

# 7. Generar el CSV procesado

datos.to_csv(
    ruta_csv,
    sep=";",
    encoding="utf-8",
    index=False
)

# 8. Generar la base de datos SQLite

with sqlite3.connect(ruta_db) as conexion:

    datos.to_sql(
        "precios",
        conexion,
        if_exists="replace",
        index=False,
        dtype={
            "codigo_provincia": "INTEGER",
            "codigo_canton": "INTEGER",
            "cantidad": "REAL",
            "precio_presentacion": "REAL",
            "precio_kilo": "REAL"
        }
    )

    total_sqlite = conexion.execute(
        "SELECT COUNT(*) FROM precios"
    ).fetchone()[0]

    assert total_sqlite == total_original

# 9. Generar el reporte de procesamiento

reporte = f"""
REPORTE DE PROCESAMIENTO - PD7
=============================

Registros originales: {total_original}
Registros procesados: {total_procesado}
Registros SQLite: {total_sqlite}
Registros eliminados: {total_original - total_procesado}
Columnas: {len(datos.columns)}
Valores nulos: {total_nulos}
Duplicados detectados: {total_duplicados}

CARACTERISTICAS DEL DATASET
--------------------------
Productos: {datos["nombre_producto"].nunique()}
Mercados: {datos["nombre_mercado"].nunique()}
Provincias: {datos["provincia"].nunique()}
Cantones: {datos["canton"].nunique()}
Categorias: {datos["categoria_producto"].nunique()}
Presentaciones: {datos["unidad_equivalencia"].nunique()}

PERIODO DE OBSERVACION
----------------------
Fecha inicial: {datos["fecha_toma"].min()}
Fecha final: {datos["fecha_toma"].max()}

TIPOS DE DATOS
--------------
{datos.dtypes}

VALORES NULOS POR COLUMNA
------------------------
{datos.isnull().sum()}
"""

ruta_reporte.write_text(reporte, encoding="utf-8")

print(reporte)
print("Procesamiento finalizado correctamente.")
