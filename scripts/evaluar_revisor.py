from pathlib import Path
import pandas as pd
from pyswip import Prolog

# Directorio raiz del proyecto
RAIZ = Path(__file__).resolve().parent.parent

# Archivos de entrada
RUTA_PRINCIPAL = RAIZ / "prolog" / "principal.pl"

RUTA_CONSULTAS = (
    RAIZ / "pruebas" / "consultas_etiquetadas.csv"
)

# Archivo de salida
RUTA_RESULTADOS = (
    RAIZ / "pruebas" / "resultados_revisor.csv"
)

# Inicializar Prolog
def inicializar_prolog():

    prolog = Prolog()

    prolog.consult(RUTA_PRINCIPAL.as_posix())

    # Desactivar temporalmente el conocimiento aprendido
    list(prolog.query(
        "retractall(patron_aprendido(_,_))"
    ))

    list(prolog.query(
        "retractall(excepcion_aprendida(_,_,_,_))"
    ))

    return prolog

# Convertir los resultados a texto
def convertir_texto(valor):

    if isinstance(valor, bytes):
        return valor.decode("utf-8")

    return str(valor)

# Crear la función que evalúa una consulta
def evaluar(prolog, pregunta, sql, modalidad):

    try:

        if modalidad == "A":

            soluciones = list(prolog.query(
                """
                evaluar_consulta(%p, Estado, R),
                resumen_resultados(
                    R,
                    resumen(Errores, Advertencias)
                ),
                term_string(R, Detalle)
                """,
                sql,
                maxresult=1
            ))

        elif modalidad == "B":

            soluciones = list(prolog.query(
                """
                evaluar_consulta(%p, %p, Estado, R),
                resumen_resultados(
                    R,
                    resumen(Errores, Advertencias)
                ),
                term_string(R, Detalle)
                """,
                pregunta,
                sql,
                maxresult=1
            ))

        else:
            raise ValueError("Modalidad no reconocida")

        if not soluciones:

            return {
                "estado_revisor": "fallo_interno",
                "errores": None,
                "advertencias": None,
                "detalle": "",
                "error_prolog": "No se obtuvo una solucion"
            }

        resultado = soluciones[0]

        return {
            "estado_revisor": convertir_texto(
                resultado["Estado"]
            ),
            "errores": resultado["Errores"],
            "advertencias": resultado["Advertencias"],
            "detalle": convertir_texto(
                resultado["Detalle"]
            ),
            "error_prolog": ""
        }

    except Exception as error:

        return {
            "estado_revisor": "fallo_interno",
            "errores": None,
            "advertencias": None,
            "detalle": "",
            "error_prolog": str(error)
        }

# Recorrer las 50 consultas
def main():

    consultas = pd.read_csv(
        RUTA_CONSULTAS,
        sep=";",
        encoding="utf-8-sig",
        keep_default_na=False
    )

    # Verificar las columnas necesarias
    columnas_requeridas = {
        "id",
        "pregunta",
        "sql",
        "clasificacion_final",
        "tipo_error"
    }

    faltantes = columnas_requeridas - set(consultas.columns)

    if faltantes:
        raise ValueError(
            f"Faltan columnas: {faltantes}"
        )

    if len(consultas) != 50:
        raise ValueError("Se esperaban 50 consultas")

    if not consultas["id"].is_unique:
        raise ValueError("Existen identificadores duplicados")

    if consultas["clasificacion_final"].str.strip().eq("").any():
        raise ValueError(
            "Existen consultas sin clasificacion manual"
        )

    prolog = inicializar_prolog()

    resultados = []

    for _, fila in consultas.iterrows():

        for modalidad in ["A", "B"]:

            resultado = evaluar(
                prolog,
                fila["pregunta"],
                fila["sql"],
                modalidad
            )

            resultados.append({
                "id": fila["id"],
                "modalidad": modalidad,
                "pregunta": fila["pregunta"],
                "sql": fila["sql"],
                "clasificacion_manual":
                    fila["clasificacion_final"],
                "tipo_error_manual":
                    fila["tipo_error"],
                **resultado
            })

            print(
                f'{fila["id"]} | '
                f'Modalidad {modalidad} | '
                f'{resultado["estado_revisor"]}'
            )

    tabla_resultados = pd.DataFrame(resultados)

    assert len(tabla_resultados) == 100

    tabla_resultados.to_csv(
        RUTA_RESULTADOS,
        sep=";",
        encoding="utf-8-sig",
        index=False
    )

    print("\nEVALUACION FINALIZADA")

    print(f"Consultas originales: {len(consultas)}")
    print(f"Evaluaciones realizadas: {len(tabla_resultados)}")

    print("\nResultados por modalidad:")

    print(pd.crosstab(
        tabla_resultados["estado_revisor"],
        tabla_resultados["modalidad"]
    ))

    print(f"\nArchivo generado: {RUTA_RESULTADOS}")


if __name__ == "__main__":
    main()    

    