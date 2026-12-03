import pandas as pd
from pathlib import Path

# Obtener la raiz del proyecto
raiz = Path(__file__).resolve().parent.parent

# Ubicacion del dataset original
ruta = (
    raiz / "datos" / "originales" /
    "mag_reportepreciomonitoreadomercadomayorista_2021agosto.csv"
)

# Verificar que el archivo existe
if not ruta.exists():
    raise FileNotFoundError(ruta)

# Leer el dataset
datos = pd.read_csv(
    ruta,
    sep=";",
    encoding="latin1"
)

print("INFORMACION DEL DATASET")
print("======================")

print("Total de registros:", len(datos))
print("Total de columnas:", len(datos.columns))

print("\nCOLUMNAS:")
print(datos.columns.tolist())

print("\nPRIMEROS REGISTROS:")
print(datos.head())

print("\nTIPOS DE DATOS:")
print(datos.dtypes)

print("\nVALORES NULOS:")
print(datos.isnull().sum())

print("\nREGISTROS DUPLICADOS:")
print(datos.duplicated().sum())

print("\nUNIDADES DE MEDIDA:")
print(datos["unidad_medida_presentacion"].unique())

print("\nPRESENTACIONES COMERCIALES:")
print(datos["unidad_equivalencia"].unique())

print("\nCANTIDAD DE PRODUCTOS:")
print(datos["nombre_producto"].nunique())

print("\nCANTIDAD DE MERCADOS:")
print(datos["nombre_mercado"].nunique())
