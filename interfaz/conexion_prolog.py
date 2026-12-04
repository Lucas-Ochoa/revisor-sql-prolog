from pathlib import Path
from pyswip import Prolog, Atom

RAIZ = Path(__file__).resolve().parent.parent

RUTA_PRINCIPAL = RAIZ / "prolog" / "principal.pl"


class ConexionProlog:

    def __init__(self):

        self.prolog = Prolog()

        self.prolog.consult(
            RUTA_PRINCIPAL.as_posix()
        )

    # Valores a texto
    def convertir_texto(self, valor):

        if isinstance(valor, bytes):
            return valor.decode("utf-8")

        return str(valor)

    # Analizar consultas
    def analizar(self, pregunta, sql, modalidad):

        if modalidad == "A":

            consulta = """
                evaluar_consulta(%p, Estado, R),
                resumen_resultados(
                    R,
                    resumen(Errores, Advertencias)
                ),
                findall(
                    [Nivel, Codigo, Descripcion, Sugerencia],
                    member(
                        resultado(
                            Nivel,
                            Codigo,
                            Descripcion,
                            Sugerencia
                        ),
                        R
                    ),
                    Detalles
                )
            """

            argumentos = (sql,)

        elif modalidad == "B":

            consulta = """
                evaluar_consulta(%p, %p, Estado, R),
                resumen_resultados(
                    R,
                    resumen(Errores, Advertencias)
                ),
                findall(
                    [Nivel, Codigo, Descripcion, Sugerencia],
                    member(
                        resultado(
                            Nivel,
                            Codigo,
                            Descripcion,
                            Sugerencia
                        ),
                        R
                    ),
                    Detalles
                )
            """

            argumentos = (pregunta, sql)

        else:
            raise ValueError("Modalidad desconocida")

        soluciones = list(
            self.prolog.query(
                consulta,
                *argumentos,
                maxresult=1
            )
        )

        if not soluciones:
            raise RuntimeError(
                "Prolog no devolvio una solucion"
            )

        resultado = soluciones[0]

        detalles = []

        for fila in resultado["Detalles"]:

            detalles.append({
                "nivel": self.convertir_texto(fila[0]),
                "codigo": self.convertir_texto(fila[1]),
                "descripcion": self.convertir_texto(fila[2]),
                "sugerencia": self.convertir_texto(fila[3])
            })

        return {
            "estado": self.convertir_texto(
                resultado["Estado"]
            ),
            "errores": resultado["Errores"],
            "advertencias": resultado["Advertencias"],
            "detalles": detalles
        }

    # Aprender patrones
    def aprender_patron(self, intencion, frase):

        soluciones = list(
            self.prolog.query(
                "aprender_patron(%p, %p)",
                Atom(intencion),
                frase,
                maxresult=1
            )
        )

        return bool(soluciones)

    # Recuperar patrones aprendidos
    def obtener_patrones(self):

        soluciones = list(
            self.prolog.query(
                """
                findall(
                    [Intencion, Frase],
                    (
                        patron_aprendido(Intencion, Palabras),
                        atomic_list_concat(
                            Palabras,
                            ' ',
                            Frase
                        )
                    ),
                    Patrones
                )
                """,
                maxresult=1
            )
        )

        if not soluciones:
            return []

        patrones = []

        for fila in soluciones[0]["Patrones"]:

            patrones.append({
                "intencion": self.convertir_texto(fila[0]),
                "frase": self.convertir_texto(fila[1])
            })

        return patrones

    #Olvidar patrones
    def olvidar_patron(self, intencion, frase):

        soluciones = list(
            self.prolog.query(
                "olvidar_patron(%p, %p)",
                Atom(intencion),
                frase,
                maxresult=1
            )
        )

        return bool(soluciones)

if __name__ == "__main__":

    conexion = ConexionProlog()

    resultado = conexion.analizar(
        "Cual es el promedio de los codigos de canton?",
        "SELECT AVG(codigo_canton) FROM precios;",
        "B"
    )

    print(resultado)

    print("\nPatrones aprendidos:")

    print(conexion.obtener_patrones())