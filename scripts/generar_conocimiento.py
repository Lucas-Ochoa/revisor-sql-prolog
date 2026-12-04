from pathlib import Path
import sqlite3

# Rutas del proyecto
raiz = Path(__file__).resolve().parent.parent
ruta_db = raiz / "datos" / "procesados" / "precios.db"
ruta_salida = raiz / "prolog" / "valores_dataset.pl"

# Columnas a extraer de la base de datos
columnas = [
    "codigo_provincia",
    "provincia",
    "codigo_canton",
    "canton",
    "nombre_mercado",
    "categoria_producto",
    "nombre_producto",
    "unidad_medida_presentacion",
    "unidad_equivalencia"
]

# Definir las relaciones
relaciones = [
    (
        "canton_provincia",
        "canton",
        "provincia"
    ),
    (
        "mercado_canton",
        "nombre_mercado",
        "canton"
    ),
    (
        "producto_categoria",
        "nombre_producto",
        "categoria_producto"
    ),
    (
        "producto_presentacion",
        "nombre_producto",
        "unidad_equivalencia"
    )
]

# Convertir los valores de Python en términos Prolog
def valor_prolog(valor):

    if valor is None:
        return "null"

    if isinstance(valor, (int, float)):
        return str(valor)

    texto = str(valor)

    texto = texto.replace("\\", "\\\\")
    texto = texto.replace("'", "\\'")
    texto = texto.replace("\n", "\\n")
    texto = texto.replace("\r", "\\r")
    texto = texto.replace("\t", "\\t")

    return "'" + texto + "'"

# Extraer los valores distintos
def generar_valores(conexion, archivo):

    total = 0

    for columna in columnas:

        consulta = f"""
            SELECT DISTINCT {columna}
            FROM precios
            WHERE {columna} IS NOT NULL
            ORDER BY {columna}
        """

        filas = conexion.execute(consulta).fetchall()

        archivo.write(f"\n% Valores de {columna}\n")

        for fila in filas:

            valor = valor_prolog(fila[0])

            archivo.write(
                f"valor_registrado(precios, {columna}, {valor}).\n"
            )

            total += 1

        print(f"{columna}: {len(filas)} valores")

    return total

# Generar los hechos de relaciones
def generar_relaciones(conexion, archivo):

    total = 0

    for predicado, columna1, columna2 in relaciones:

        consulta = f"""
            SELECT DISTINCT {columna1}, {columna2}
            FROM precios
            WHERE {columna1} IS NOT NULL
            AND {columna2} IS NOT NULL
            ORDER BY {columna1}, {columna2}
        """

        filas = conexion.execute(consulta).fetchall()

        archivo.write(f"\n% Relacion {predicado}\n")

        for fila in filas:

            valor1 = valor_prolog(fila[0])
            valor2 = valor_prolog(fila[1])

            archivo.write(
                f"{predicado}({valor1}, {valor2}).\n"
            )

            total += 1

        print(f"{predicado}: {len(filas)} relaciones")

    return total

def main():

    if not ruta_db.exists():
        raise FileNotFoundError(
            f"No se encontro la base de datos: {ruta_db}"
        )

    ruta_salida.parent.mkdir(
        parents=True,
        exist_ok=True
    )

    conexion = sqlite3.connect(
        ruta_db.as_uri() + "?mode=ro",
        uri=True
    )

    try:

        with open(
            ruta_salida,
            "w",
            encoding="utf-8"
        ) as archivo:

            archivo.write(
                "% BASE DE CONOCIMIENTO GENERADA AUTOMATICAMENTE\n"
            )

            archivo.write(
                "% Fuente: datos/procesados/precios.db\n"
            )

            archivo.write(
                "% No modificar manualmente.\n\n"
            )

            archivo.write(":- encoding(utf8).\n")

            total_valores = generar_valores(
                conexion,
                archivo
            )

            total_relaciones = generar_relaciones(
                conexion,
                archivo
            )

        print("\nRESUMEN")
        print(f"Valores generados: {total_valores}")
        print(f"Relaciones generadas: {total_relaciones}")
        print(f"Total de hechos: {total_valores + total_relaciones}")

        print(f"\nArchivo generado: {ruta_salida}")

    finally:

        conexion.close()


if __name__ == "__main__":
    main()