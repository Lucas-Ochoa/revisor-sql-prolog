import pandas as pd
from pathlib import Path

raiz = Path(__file__).resolve().parent.parent
ruta_resultados = (raiz / "pruebas" / "resultados_ejecucion.csv")
ruta_etiquetado = (raiz / "pruebas" / "consultas_etiquetadas.csv")

# Evitar sobrescribir evaluaciones existentes
if ruta_etiquetado.exists():
    raise FileExistsError(
        "El archivo de etiquetado ya existe. "
        "No se sobrescribiran las evaluaciones."
    )

# Recuperar los resultados
datos = pd.read_csv(
    ruta_resultados,
    sep=";",
    encoding="utf-8-sig"
)

columnas = [
    "id",
    "version",
    "grupo",
    "pregunta",
    "sql",
    "ejecuta",
    "tiene_datos",
    "resultado",
    "error_sql"
]

etiquetas = datos[columnas].copy()

# Agregar los campos de evaluacion humana
etiquetas["evaluador1"] = ""
etiquetas["errores_evaluador1"] = ""
etiquetas["justificacion_evaluador1"] = ""

etiquetas["evaluador2"] = ""
etiquetas["errores_evaluador2"] = ""
etiquetas["justificacion_evaluador2"] = ""

etiquetas["clasificacion_final"] = ""
etiquetas["tipo_error"] = ""
etiquetas["justificacion_final"] = ""

# Guardar la plantilla
etiquetas.to_csv(
    ruta_etiquetado,
    sep=";",
    encoding="utf-8-sig",
    index=False
)

print("Plantilla de etiquetado generada.")
print("Registros:", len(etiquetas))
