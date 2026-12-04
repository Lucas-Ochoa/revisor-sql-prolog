from pathlib import Path
import pandas as pd
from pyswip import Prolog

# Rutas del proyecto
raiz = Path(__file__).resolve().parent.parent

ruta_lexico = raiz / "prolog" / "analizador_lexico.pl"
ruta_consultas = raiz / "pruebas" / "consultas_generadas.csv"
ruta_resultados = raiz / "pruebas" / "resultados_lexicos.csv"

# Inicializar Prolog
prolog = Prolog()
prolog.consult(ruta_lexico.as_posix())

# Recuperar las consultas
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
        # Enviar SQL al predicado de Prolog
        soluciones = list(
            prolog.query(
                "tokenizar(%p, Tokens), "
                "length(Tokens, Cantidad), "
                "term_string(Tokens, Representacion)",
                sql,
                maxresult=1
            )
        )

        if soluciones:

            solucion = soluciones[0]

            estado = "correcto"
            cantidad = solucion["Cantidad"]
            tokens = solucion["Representacion"]
            error = ""

        else:

            estado = "fallido"
            cantidad = 0
            tokens = ""
            error = "No se reconocio toda la sentencia"

    except Exception as e:

        estado = "fallido"
        cantidad = 0
        tokens = ""
        error = str(e)

    resultados.append({
        "id": identificador,
        "sql": sql,
        "estado_lexico": estado,
        "cantidad_tokens": cantidad,
        "tokens": tokens,
        "error": error
    })

    print(f"{identificador}: {estado} ({cantidad} tokens)")


# Guardar resultados
datos = pd.DataFrame(resultados)

datos.to_csv(
    ruta_resultados,
    sep=";",
    encoding="utf-8-sig",
    index=False
)

# Resumen
correctas = (datos["estado_lexico"] == "correcto").sum()
fallidas = (datos["estado_lexico"] == "fallido").sum()
total = len(datos)

print("\nRESUMEN DEL ANALISIS LEXICO")
print(f"Total de consultas: {total}")
print(f"Reconocidas: {correctas}")
print(f"No reconocidas: {fallidas}")

if total > 0:
    print(f"Cobertura lexica: {correctas / total * 100:.2f}%")

print(f"\nResultados guardados en: {ruta_resultados}")