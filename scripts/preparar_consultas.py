import re
import pandas as pd
from pathlib import Path

# 1. Definir las rutas
raiz = Path(__file__).resolve().parent.parent
pruebas = raiz / "pruebas"

ruta_preguntas = pruebas / "originales" / "Preguntas.txt"

ruta_sql_original = (
    pruebas / "originales" / "Sentencias SQL.txt"
)

ruta_sql_normalizado = (
    pruebas / "normalizadas" /
    "Sentencias_SQL_filtros_corregidos.txt"
)


# 2. Recuperar las preguntas
def recuperar_preguntas(ruta):
    contenido = ruta.read_text(encoding="utf-8-sig")
    preguntas = []
    grupo = 0

    for linea in contenido.splitlines():

        coincidencia_grupo = re.match(r"^Grupo\s+(\d+)", linea)

        if coincidencia_grupo:
            grupo = int(coincidencia_grupo.group(1))

        coincidencia = re.match(r"^(P\d{2})\s+(.+)$", linea)

        if coincidencia:
            preguntas.append({
                "id": coincidencia.group(1),
                "pregunta": coincidencia.group(2).strip(),
                "grupo": grupo
            })

    return pd.DataFrame(preguntas)


# 3. Recuperar las sentencias SQL
def recuperar_sentencias(ruta):

    contenido = ruta.read_text(encoding="utf-8-sig")
    patron = r"^--\s*(P\d{2})\s*\n(.*?)(?=^--\s*P\d{2}\b|\Z)"

    coincidencias = re.findall(
        patron,
        contenido,
        flags=re.MULTILINE | re.DOTALL
    )

    sentencias = []

    for identificador, sql in coincidencias:

        sentencias.append({
            "id": identificador,
            "sql": sql.strip()
        })

    return pd.DataFrame(sentencias)


# 4. Recuperar los tres documentos

preguntas = recuperar_preguntas(ruta_preguntas)
originales = recuperar_sentencias(ruta_sql_original)
normalizadas = recuperar_sentencias(ruta_sql_normalizado)


# 5. Validar los identificadores
ids_esperados = {f"P{i:02d}" for i in range(1, 51)}

for tabla in [preguntas, originales, normalizadas]:
    assert len(tabla) == 50, "Cantidad incorrecta"
    assert tabla["id"].is_unique, "ID duplicado"
    assert set(tabla["id"]) == ids_esperados, "IDs incorrectos"

# 6. Renombrar las columnas SQL
originales = originales.rename(columns={"sql": "sql_original"})

normalizadas = normalizadas.rename(columns={"sql": "sql_normalizado"})

# 7. Relacionar preguntas y sentencias
consultas = preguntas.merge(
    originales,
    on="id",
    validate="one_to_one"
)

consultas = consultas.merge(
    normalizadas,
    on="id",
    validate="one_to_one"
)


# 8. Identificar las consultas modificadas
consultas["filtro_modificado"] = (
    consultas["sql_original"] !=
    consultas["sql_normalizado"]
)


# 9. Generar los archivos CSV

preguntas.to_csv(
    pruebas / "preguntas.csv",
    sep=";",
    encoding="utf-8-sig",
    index=False
)

consultas.to_csv(
    pruebas / "consultas_generadas.csv",
    sep=";",
    encoding="utf-8-sig",
    index=False
)


# 10. Mostrar los resultados

print("PREPARACION DE CONSULTAS")
print("========================")

print("Preguntas:", len(preguntas))
print("Sentencias originales:", len(originales))
print("Sentencias normalizadas:", len(normalizadas))

print(
    "Sentencias modificadas:",
    consultas["filtro_modificado"].sum()
)

print("\nPreguntas por grupo:")
print(preguntas.groupby("grupo").size())

print("\nArchivos generados correctamente.")
