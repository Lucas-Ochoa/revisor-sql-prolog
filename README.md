\# Revisor semántico de SQL en Prolog (PD7)



Proyecto final de Programación Declarativa (ICC505), Universidad del Azuay, 2026.



\## Integrantes

* Lucas Ochoa
* Juan Zumba
* Jonnathan Zumba



\## Requisitos y versiones

\- SWI-Prolog: 10.1.13

\- Python: x.x

\- Librerías: (ver requirements.txt)



\## Datos

\- Fuente: MAG, precios mayoristas monitoreados. Fecha de descarga: 3/12/2026 13:48 p.m.

\- Original (63 MB): https://drive.google.com/drive/folders/1mTpF6HLOtkDVSR\_whjYBY3q2HjYvbN4m?usp=sharing 

\- Muestra: datos procesados/muestra\_precios.csv



\## Instalación y ejecución

1\. ...


\## Interfaz gráfica

El proyecto dispone de una interfaz gráfica desarrollada con Python y Tkinter, utilizando PySwip para establecer la comunicación con SWI-Prolog.

\## Ejecución

Desde la raíz del repositorio, con el entorno virtual activado y las dependencias instaladas:

```bash
python interfaz/app.py
```

\## Funcionalidades

\- Revisión semántica de consultas SQL.
\- Análisis opcional de la pregunta original en español.
\- Visualización de errores, advertencias y sugerencias.
\- Aprendizaje de nuevos patrones de intención.
\- Consulta y eliminación de patrones aprendidos.
\- Persistencia del conocimiento mediante archivos Prolog.

La interfaz gráfica se encarga exclusivamente de capturar datos, solicitar operaciones y presentar resultados. El análisis léxico, sintáctico, semántico y el aprendizaje se realizan en SWI-Prolog.


\## Enlaces

\- Video: ...

\- Artículo: ...

