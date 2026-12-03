import pandas as pd
import sqlite3
import json
from pathlib import Path

# 1. Definir las rutas
raiz = Path(__file__).resolve().parent.parent

ruta_db = (raiz / "datos" / "procesados" / "precios.db")
ruta_consultas = (raiz / "pruebas" / "consultas_generadas.csv")
ruta_resultados = (raiz / "pruebas" / "resultados_ejecucion.csv")


# 2. Recuperar las consultas
consultas = pd.read_csv(
    ruta_consultas,
    sep=";",
    encoding="utf-8-sig"
)


# 3. Funcion para ejecutar una sentencia
def ejecutar_consulta(conexion, sql):

    try:

        cursor = conexion.execute(sql)
        filas = cursor.fetchall()

        tiene_datos = any(
            any(valor is not None for valor in fila)
            for fila in filas
        )

        return {
            "ejecuta": True,
            "filas_resultado": len(filas),
            "tiene_datos": tiene_datos,
            "resultado": json.dumps(
                filas,
                ensure_ascii=False
            ),
            "error_sql": ""
        }

    except sqlite3.Error as error:

        return {
            "ejecuta": False,
            "filas_resultado": 0,
            "tiene_datos": False,
            "resultado": "",
            "error_sql": str(error)
        }


# 4. Abrir la base de datos en modo lectura
if not ruta_db.exists():
    raise FileNotFoundError(ruta_db)

conexion = sqlite3.connect(
    ruta_db.as_uri() + "?mode=ro",
    uri=True
)

resultados = []

# 5. Ejecutar ambas versiones de cada consulta
try:

    for _, fila in consultas.iterrows():
        for version in ["original", "normalizado"]:
            sql = fila[f"sql_{version}"]

            resultado = ejecutar_consulta(
                conexion,
                sql
            )

            resultados.append({
                "id": fila["id"],
                "pregunta": fila["pregunta"],
                "grupo": fila["grupo"],
                "version": version,
                "sql": sql,
                **resultado
            })

            print(
                fila["id"],
                version,
                "OK" if resultado["ejecuta"] else "ERROR"
            )
finally:
    conexion.close()


# 6. Guardar los resultados
tabla = pd.DataFrame(resultados)

assert len(tabla) == 100

tabla.to_csv(
    ruta_resultados,
    sep=";",
    encoding="utf-8-sig",
    index=False
)


# 7. Mostrar el resumen
print("\nRESUMEN DE EJECUCION")
print("====================")

for version in ["original", "normalizado"]:

    registros = tabla[tabla["version"] == version]
    ejecutadas = registros[registros["ejecuta"]]
    con_datos = ejecutadas[ejecutadas["tiene_datos"]]

    print("\nVersion:", version)
    print("Total:", len(registros))
    print("Ejecutadas:", len(ejecutadas))
    print("Con datos:", len(con_datos))
    print("Sin datos:", len(ejecutadas) - len(con_datos))
    print("Errores SQL:", len(registros) - len(ejecutadas))

print("\nResultados guardados correctamente.")
