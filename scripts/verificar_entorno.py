import sys
import pandas as pd
import sqlite3
import tkinter
from pyswip import Prolog
from importlib.metadata import version

print("VERIFICACION DEL ENTORNO")
print("========================")

print("Python:", sys.version)
print("Ejecutable:", sys.executable)
print("Pandas:", pd.__version__)
print("SQLite:", sqlite3.sqlite_version)
print("Tkinter:", tkinter.TkVersion)
print("PySwip:", version("pyswip"))

# Crear una instancia de Prolog
prolog = Prolog()

# Consultar la version de SWI-Prolog
resultado = list(
    prolog.query("current_prolog_flag(version, V)")
)

print("SWI-Prolog:", resultado)

# Verificar la comunicacion con Prolog
resultado = list(
    prolog.query("X is 5 + 3")
)

print("Resultado de Prolog:", resultado)

assert resultado == [{"X": 8}]

print("========================")
print("Entorno verificado correctamente.")
