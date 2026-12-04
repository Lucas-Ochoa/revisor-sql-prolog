from pathlib import Path
import pandas as pd
from pyswip import Prolog

# Rutas del proyecto
raiz = Path(__file__).resolve().parent.parent

ruta_gramatica = raiz / "prolog" / "gramatica.pl"
ruta_consultas = raiz / "pruebas" / "consultas_generadas.csv"
ruta_resultados = raiz / "pruebas" / "resultados_sintacticos.csv"

# Inicializar Prolog
prolog = Prolog()
prolog.consult(ruta_gramatica.as_posix())

# Recuperar las consultas normalizadas
consultas = pd.read_csv(
    ruta_consultas,
    sep=";",
    encoding="utf-8-sig"
)

resultados = []

for _, fila in consultas.iterrows():

    identificador = fila["id"]
    sql = fila["sql_normalizado"]

    try:

        soluciones = list(
            prolog.query(
                "analizar_sql(%p, Estructura), "
                "term_string(Estructura, Representacion)",
                sql,
                maxresult=1
            )
        )

        if soluciones:

            estado = "correcto"
            estructura = soluciones[0]["Representacion"]

            if isinstance(estructura, bytes):
                estructura = estructura.decode("utf-8")

            error = ""

        else:

            estado = "fallido"
            estructura = ""
            error = "Sentencia no reconocida por la gramatica"

    except Exception as e:

        estado = "fallido"
        estructura = ""
        error = str(e)

    resultados.append({
        "id": identificador,
        "sql": sql,
        "estado_sintactico": estado,
        "estructura": estructura,
        "error": error
    })

    print(f"{identificador}: {estado}")


# Guardar los resultados
datos = pd.DataFrame(resultados)

datos.to_csv(
    ruta_resultados,
    sep=";",
    encoding="utf-8-sig",
    index=False
)

# Resumen
correctas = (
    datos["estado_sintactico"] == "correcto"
).sum()

fallidas = (
    datos["estado_sintactico"] == "fallido"
).sum()

total = len(datos)

print("\nRESUMEN DEL ANALISIS SINTACTICO")
print(f"Total de consultas: {total}")
print(f"Reconocidas: {correctas}")
print(f"No reconocidas: {fallidas}")

if total > 0:
    print(f"Cobertura sintactica: {correctas / total * 100:.2f}%")

print(f"\nResultados guardados en: {ruta_resultados}")