from pathlib import Path

import pandas as pd
import matplotlib.pyplot as plt

RAIZ = Path(__file__).resolve().parent.parent

RUTA_METRICAS = (
    RAIZ / "pruebas" / "metricas_experimentales.csv"
)

RUTA_ETIQUETAS = (
    RAIZ / "pruebas" / "consultas_etiquetadas.csv"
)

RUTA_EJECUCION = (
    RAIZ / "pruebas" / "resultados_ejecucion.csv"
)

RUTA_FIGURAS = RAIZ / "figuras"

COLORES = [
    "#64748B",
    "#94A3B8",
    "#2563EB",
    "#0F766E"
]

plt.rcParams.update({
    "font.size": 11,
    "axes.titlesize": 13,
    "axes.labelsize": 11
})


def guardar_figura(figura, nombre):

    ruta = RUTA_FIGURAS / nombre

    figura.savefig(
        ruta,
        dpi=300,
        bbox_inches="tight",
        facecolor="white"
    )

    plt.close(figura)

    print(f"Figura generada: {ruta.name}")


def grafica_distribucion(etiquetas):

    categorias = [
        "correcta",
        "incorrecta",
        "indeterminada"
    ]

    conteo = (
        etiquetas["clasificacion_final"]
        .value_counts()
        .reindex(categorias, fill_value=0)
    )

    figura, ax = plt.subplots(figsize=(6, 5))

    ax.pie(
        conteo.values,
        labels=[
            "Correctas",
            "Incorrectas",
            "Indeterminadas"
        ],
        colors=[
            "#15803D",
            "#B91C1C",
            "#D97706"
        ],
        autopct="%1.1f%%",
        startangle=90,
        wedgeprops={
            "edgecolor": "white"
        }
    )

    ax.set_title(
        "Clasificación manual de consultas SQL (n=50)"
    )

    guardar_figura(
        figura,
        "01_distribucion_consultas.png"
    )

def grafica_metricas(metricas):

    columnas = [
        "accuracy",
        "precision",
        "recall",
        "f1"
    ]

    nombres = [
        "Exactitud",
        "Precisión",
        "Sensibilidad",
        "F1"
    ]

    figura, ax = plt.subplots(figsize=(9, 5))

    ancho = 0.18

    posiciones = list(range(len(columnas)))

    for i, (_, fila) in enumerate(metricas.iterrows()):

        valores = [
            fila[columna] * 100
            for columna in columnas
        ]

        desplazamiento = (i - 1.5) * ancho

        ubicaciones = [
            x + desplazamiento
            for x in posiciones
        ]

        barras = ax.bar(
            ubicaciones,
            valores,
            width=ancho,
            label=fila["experimento"],
            color=COLORES[i]
        )

        ax.bar_label(
            barras,
            fmt="%.1f",
            fontsize=7,
            padding=2
        )

    ax.set_xticks(posiciones)

    ax.set_xticklabels(nombres)

    ax.set_ylabel("Porcentaje (%)")

    ax.set_ylim(0, 115)

    ax.set_title(
        "Comparación de métricas experimentales"
    )

    ax.legend(
        loc="upper center",
        ncol=4
    )

    ax.grid(
        axis="y",
        linestyle="--",
        alpha=0.3
    )

    ax.set_axisbelow(True)

    guardar_figura(
        figura,
        "02_metricas_experimentales.png"
    )

def grafica_matrices(metricas):

    figura, ejes = plt.subplots(
        2,
        2,
        figsize=(8, 7)
    )

    maximo = metricas[
        ["VP", "VN", "FP", "FN"]
    ].max().max()

    for ax, (_, fila) in zip(
        ejes.flat,
        metricas.iterrows()
    ):

        matriz = [
            [fila["VP"], fila["FN"]],
            [fila["FP"], fila["VN"]]
        ]

        ax.imshow(
            matriz,
            cmap="Blues",
            vmin=0,
            vmax=maximo
        )

        etiquetas = [
            ["VP", "FN"],
            ["FP", "VN"]
        ]

        for i in range(2):

            for j in range(2):

                valor = int(matriz[i][j])

                color = (
                    "white"
                    if valor > maximo / 2
                    else "black"
                )

                ax.text(
                    j,
                    i,
                    f"{etiquetas[i][j]}\n{valor}",
                    ha="center",
                    va="center",
                    color=color,
                    fontsize=13
                )

        ax.set_xticks([0, 1])

        ax.set_xticklabels([
            "Positivo",
            "Negativo"
        ])

        ax.set_yticks([0, 1])

        ax.set_yticklabels([
            "Incorrecta",
            "Correcta"
        ])

        ax.set_xlabel("Predicción")

        ax.set_ylabel("Evaluación humana")

        ax.set_title(fila["experimento"])

    figura.tight_layout()

    guardar_figura(
        figura,
        "03_matrices_confusion.png"
    )


def calcular_linea_base(etiquetas, ejecucion):

    datos = etiquetas[
        ["id", "clasificacion_final"]
    ].merge(
        ejecucion[["id", "ejecuta"]],
        on="id",
        validate="one_to_one"
    )

    datos = datos[
        datos["clasificacion_final"].isin([
            "correcta",
            "incorrecta"
        ])
    ].copy()

    ejecuta = (
        datos["ejecuta"]
        .astype(str)
        .str.lower()
        .map({
            "true": True,
            "false": False,
            "1": True,
            "0": False
        })
    )

    if ejecuta.isna().any():
        raise ValueError(
            "Valores de ejecución no reconocidos"
        )

    positivo_real = (
        datos["clasificacion_final"] == "incorrecta"
    )

    positivo_predicho = ~ejecuta

    aciertos = (
        positivo_real == positivo_predicho
    ).sum()

    return aciertos / len(datos)

def grafica_linea_base(metricas, exactitud_base):

    nombres = ["Ejecución\nSQL"] + list(
        metricas["experimento"]
    )

    valores = [exactitud_base * 100] + list(
        metricas["accuracy"] * 100
    )

    figura, ax = plt.subplots(figsize=(8, 5))

    barras = ax.bar(
        nombres,
        valores,
        color=["#9CA3AF"] + COLORES
    )

    ax.bar_label(
        barras,
        fmt="%.2f%%",
        padding=4
    )

    ax.set_ylim(0, 105)

    ax.set_ylabel("Exactitud (%)")

    ax.set_title(
        "Comparación con la validación por ejecución SQL"
    )

    ax.grid(
        axis="y",
        linestyle="--",
        alpha=0.3
    )

    ax.set_axisbelow(True)

    guardar_figura(
        figura,
        "04_comparacion_linea_base.png"
    )


def main():

    RUTA_FIGURAS.mkdir(
        parents=True,
        exist_ok=True
    )

    metricas = pd.read_csv(
        RUTA_METRICAS,
        sep=";",
        encoding="utf-8-sig"
    )

    etiquetas = pd.read_csv(
        RUTA_ETIQUETAS,
        sep=";",
        encoding="utf-8-sig"
    )

    ejecucion = pd.read_csv(
        RUTA_EJECUCION,
        sep=";",
        encoding="utf-8-sig"
    )

    metricas["experimento"] = (
        metricas["modalidad"]
        + metricas["criterio"].map({
            "estricto": "1",
            "preventivo": "2"
        })
    )

    metricas = metricas.sort_values(
        "experimento"
    )

    if list(metricas["experimento"]) != [
        "A1", "A2", "B1", "B2"
    ]:
        raise ValueError(
            "Experimentos incompletos"
        )

    exactitud_base = calcular_linea_base(
        etiquetas,
        ejecucion
    )

    grafica_distribucion(etiquetas)

    grafica_metricas(metricas)

    grafica_matrices(metricas)

    grafica_linea_base(
        metricas,
        exactitud_base
    )

    print("\nGENERACION FINALIZADA")

    print(
        f"Exactitud SQLite: "
        f"{exactitud_base * 100:.2f}%"
    )

    print(f"Carpeta: {RUTA_FIGURAS}")


if __name__ == "__main__":
    main()    