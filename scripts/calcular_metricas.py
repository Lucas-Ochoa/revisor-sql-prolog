from pathlib import Path
import pandas as pd

RAIZ = Path(__file__).resolve().parent.parent

RUTA_RESULTADOS = (
    RAIZ / "pruebas" / "resultados_revisor.csv"
)

RUTA_METRICAS = (
    RAIZ / "pruebas" / "metricas_experimentales.csv"
)

RUTA_DETALLE = (
    RAIZ / "pruebas" / "detalle_clasificacion.csv"
)

# Divisiones para cero
def division_segura(numerador, denominador):

    if denominador == 0:
        return None

    return numerador / denominador

# Clasificacion automatica
def es_positivo(estado, criterio):

    if criterio == "estricto":

        return estado == "incorrecta"

    elif criterio == "preventivo":

        return estado in [
            "incorrecta",
            "advertencia"
        ]

    else:

        raise ValueError("Criterio desconocido")

def clasificar_resultado(manual, automatico, criterio):

    # Excluir casos sin clasificacion humana definitiva
    if manual not in ["correcta", "incorrecta"]:

        return "excluida_manual"

    # Excluir consultas que el revisor no pudo procesar
    if automatico not in [
        "correcta",
        "incorrecta",
        "advertencia"
    ]:

        return "excluida_revisor"

    positivo_real = manual == "incorrecta"

    positivo_predicho = es_positivo(
        automatico,
        criterio
    )

    if positivo_real and positivo_predicho:
        return "VP"

    elif not positivo_real and not positivo_predicho:
        return "VN"

    elif not positivo_real and positivo_predicho:
        return "FP"

    else:
        return "FN"

# Cálculo de métricas    
def calcular_metricas(tabla):

    conteo = tabla["resultado"].value_counts()

    vp = int(conteo.get("VP", 0))
    vn = int(conteo.get("VN", 0))
    fp = int(conteo.get("FP", 0))
    fn = int(conteo.get("FN", 0))

    excluidas_manual = int(
        conteo.get("excluida_manual", 0)
    )

    excluidas_revisor = int(
        conteo.get("excluida_revisor", 0)
    )

    total = vp + vn + fp + fn

    accuracy = division_segura(vp + vn, total)

    precision = division_segura(vp, vp + fp)

    recall = division_segura(vp, vp + fn)

    f1 = division_segura(
        2 * vp,
        2 * vp + fp + fn
    )

    fpr = division_segura(fp, fp + vn)

    especificidad = division_segura(vn, vn + fp)

    return {
        "total_consultas": len(tabla),
        "total_evaluadas": total,
        "excluidas_manual": excluidas_manual,
        "excluidas_revisor": excluidas_revisor,
        "VP": vp,
        "VN": vn,
        "FP": fp,
        "FN": fn,
        "accuracy": accuracy,
        "precision": precision,
        "recall": recall,
        "f1": f1,
        "fpr": fpr,
        "especificidad": especificidad
    }

# Realizar los cuatro experimentos
def main():

    datos = pd.read_csv(
        RUTA_RESULTADOS,
        sep=";",
        encoding="utf-8-sig",
        keep_default_na=False
    )

    columnas_requeridas = {
        "id",
        "modalidad",
        "clasificacion_manual",
        "estado_revisor"
    }

    faltantes = columnas_requeridas - set(datos.columns)

    if faltantes:
        raise ValueError(
            f"Faltan columnas: {faltantes}"
        )

    if len(datos) != 100:
        raise ValueError(
            "Se esperaban 100 evaluaciones"
        )

    if datos.duplicated(["id", "modalidad"]).any():
        raise ValueError(
            "Existen evaluaciones duplicadas"
        )

    ids_esperados = {
        f"P{i:02d}" for i in range(1, 51)
    }

    for modalidad in ["A", "B"]:

        ids = set(
            datos.loc[
                datos["modalidad"] == modalidad,
                "id"
            ]
        )

        if ids != ids_esperados:
            raise ValueError(
                f"Consultas incompletas en modalidad {modalidad}"
            )

    metricas = []
    detalles = []

    for modalidad in ["A", "B"]:

        for criterio in ["estricto", "preventivo"]:

            tabla = datos[
                datos["modalidad"] == modalidad
            ].copy()

            tabla["criterio"] = criterio

            tabla["resultado"] = tabla.apply(
                lambda fila: clasificar_resultado(
                    fila["clasificacion_manual"],
                    fila["estado_revisor"],
                    criterio
                ),
                axis=1
            )

            resultado = calcular_metricas(tabla)

            metricas.append({
                "modalidad": modalidad,
                "criterio": criterio,
                **resultado
            })

            detalles.append(tabla)

    tabla_metricas = pd.DataFrame(metricas)

    tabla_detalles = pd.concat(
        detalles,
        ignore_index=True
    )

    tabla_metricas.to_csv(
        RUTA_METRICAS,
        sep=";",
        encoding="utf-8-sig",
        index=False
    )

    tabla_detalles.to_csv(
        RUTA_DETALLE,
        sep=";",
        encoding="utf-8-sig",
        index=False
    )

    print("\nMATRICES DE CONFUSION\n")

    print(
        tabla_metricas[
            [
                "modalidad",
                "criterio",
                "total_evaluadas",
                "VP",
                "VN",
                "FP",
                "FN"
            ]
        ].to_string(index=False)
    )

    print("\nMETRICAS EXPERIMENTALES\n")

    columnas_metricas = [
        "accuracy",
        "precision",
        "recall",
        "f1",
        "fpr",
        "especificidad"
    ]

    tabla_impresion = tabla_metricas[
        ["modalidad", "criterio"] + columnas_metricas
    ].copy()

    for columna in columnas_metricas:

        tabla_impresion[columna] = (
            tabla_impresion[columna].apply(
                lambda valor:
                    f"{valor * 100:.2f}%"
                    if pd.notna(valor)
                    else "N/D"
            )
        )

    print(tabla_impresion.to_string(index=False))

    print("\nCONSULTAS EXCLUIDAS\n")

    print(
        tabla_metricas[
            [
                "modalidad",
                "criterio",
                "excluidas_manual",
                "excluidas_revisor"
            ]
        ].to_string(index=False)
    )

    print(f"\nMetricas guardadas en: {RUTA_METRICAS}")

    print(f"Detalles guardados en: {RUTA_DETALLE}")


if __name__ == "__main__":
    main()

