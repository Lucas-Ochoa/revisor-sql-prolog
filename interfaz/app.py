import tkinter as tk
from tkinter import ttk, messagebox
from tkinter.scrolledtext import ScrolledText
from conexion_prolog import ConexionProlog

class Aplicacion:

    def __init__(self, ventana):
        self.ventana = ventana
        self.ventana.title(
            "PD7 - Revisor semantico SQL"
        )
        self.ventana.geometry("1000x780")
        self.ventana.minsize(800, 650)
        self.conexion = ConexionProlog()
        self.modalidad = tk.StringVar(value="B")
        self.crear_interfaz()

    def crear_interfaz(self):

        encabezado = ttk.Label(
            self.ventana,
            text="Revisor semántico de consultas SQL",
            font=("Segoe UI", 20, "bold")
        )

        encabezado.pack(pady=(15, 5))

        subtitulo = ttk.Label(
            self.ventana,
            text="Programación Declarativa - PD7"
        )

        subtitulo.pack(pady=(0, 15))

        self.pestanas = ttk.Notebook(
            self.ventana
        )

        self.pestanas.pack(
            fill="both",
            expand=True,
            padx=15,
            pady=10
        )

        self.pestana_revision = ttk.Frame(
            self.pestanas,
            padding=15
        )

        self.pestana_aprendizaje = ttk.Frame(
            self.pestanas,
            padding=15
        )

        self.pestanas.add(
            self.pestana_revision,
            text="Revisión SQL"
        )

        self.pestanas.add(
            self.pestana_aprendizaje,
            text="Aprendizaje"
        )

        self.crear_revision()

        self.crear_aprendizaje()

    # Pestaña de revisión
    def crear_revision(self):

        contenedor = self.pestana_revision

        marco_modalidad = ttk.LabelFrame(
            contenedor,
            text="Modalidad de análisis",
            padding=10
        )

        marco_modalidad.pack(fill="x", pady=5)

        ttk.Radiobutton(
            marco_modalidad,
            text="Únicamente SQL",
            variable=self.modalidad,
            value="A",
            command=self.cambiar_modalidad
        ).pack(side="left", padx=10)

        ttk.Radiobutton(
            marco_modalidad,
            text="Pregunta + SQL",
            variable=self.modalidad,
            value="B",
            command=self.cambiar_modalidad
        ).pack(side="left", padx=10)

        ttk.Label(
            contenedor,
            text="Pregunta en español:"
        ).pack(anchor="w", pady=(10, 5))

        self.txt_pregunta = ScrolledText(
            contenedor,
            height=3,
            font=("Segoe UI", 11),
            wrap="word"
        )

        self.txt_pregunta.pack(fill="x")

        ttk.Label(
            contenedor,
            text="Consulta SQL:"
        ).pack(anchor="w", pady=(10, 5))

        self.txt_sql = ScrolledText(
            contenedor,
            height=6,
            font=("Consolas", 11),
            wrap="word"
        )

        self.txt_sql.pack(fill="x")

        marco_botones = ttk.Frame(contenedor)

        marco_botones.pack(fill="x", pady=12)

        ttk.Button(
            marco_botones,
            text="Analizar consulta",
            command=self.analizar
        ).pack(side="left", padx=(0, 10))

        ttk.Button(
            marco_botones,
            text="Limpiar",
            command=self.limpiar
        ).pack(side="left")

        self.lbl_estado = ttk.Label(
            contenedor,
            text="Esperando consulta...",
            font=("Segoe UI", 14, "bold")
        )

        self.lbl_estado.pack(anchor="w", pady=5)

        self.lbl_resumen = ttk.Label(
            contenedor,
            text="Errores: 0 | Advertencias: 0"
        )

        self.lbl_resumen.pack(anchor="w", pady=5)

        self.txt_resultados = ScrolledText(
            contenedor,
            height=10,
            font=("Segoe UI", 11),
            wrap="word",
            state="disabled"
        )

        self.txt_resultados.pack(
            fill="both",
            expand=True,
            pady=5
        )

        self.txt_resultados.tag_configure(
            "error",
            foreground="#B91C1C"
        )

        self.txt_resultados.tag_configure(
            "advertencia",
            foreground="#A16207"
        )

        self.txt_resultados.tag_configure(
            "correcta",
            foreground="#15803D"
        )

    # Cambiar de modalidad
    def cambiar_modalidad(self):

        if self.modalidad.get() == "A":

            self.txt_pregunta.configure(
                state="disabled"
            )

        else:

            self.txt_pregunta.configure(
                state="normal"
            )

    # Analizar la consulta
    def analizar(self):

        pregunta = self.txt_pregunta.get(
            "1.0", "end"
        ).strip()

        sql = self.txt_sql.get(
            "1.0", "end"
        ).strip()

        modalidad = self.modalidad.get()

        if not sql:

            messagebox.showwarning(
                "Datos incompletos",
                "Ingrese una consulta SQL."
            )

            return

        if modalidad == "B" and not pregunta:

            messagebox.showwarning(
                "Datos incompletos",
                "Ingrese la pregunta original."
            )

            return

        try:

            resultado = self.conexion.analizar(
                pregunta,
                sql,
                modalidad
            )

            self.mostrar_resultados(resultado)

        except Exception as error:

            self.lbl_estado.configure(
                text="Fallo interno",
                foreground="#B91C1C"
            )

            self.lbl_resumen.configure(text="")

            self.txt_resultados.configure(
                state="normal"
            )

            self.txt_resultados.delete("1.0", "end")

            self.txt_resultados.configure(
                state="disabled"
            )

            messagebox.showerror(
                "Error de ejecución",
                str(error)
            )

    # Mostrar los resultados
    def mostrar_resultados(self, resultado):

        estado = resultado["estado"]

        estados = {
            "correcta": (
                "Sin inconsistencias detectadas",
                "#15803D"
            ),
            "advertencia": (
                "Advertencia semántica",
                "#A16207"
            ),
            "incorrecta": (
                "Error semántico",
                "#B91C1C"
            ),
            "no_soportada": (
                "Consulta no soportada",
                "#475569"
            )
        }

        mensaje, color = estados.get(
            estado,
            ("Estado desconocido", "#475569")
        )

        self.lbl_estado.configure(
            text=mensaje,
            foreground=color
        )

        self.lbl_resumen.configure(
            text=(
                f'Errores: {resultado["errores"]} | '
                f'Advertencias: {resultado["advertencias"]}'
            )
        )

        self.txt_resultados.configure(
            state="normal"
        )

        self.txt_resultados.delete(
            "1.0", "end"
        )

        if estado == "no_soportada":
            self.txt_resultados.insert(
                "end",
                "La consulta contiene estructuras que "
                "la gramática implementada no reconoce."
            )

        elif not resultado["detalles"]:

            self.txt_resultados.insert(
                "end",
                "No se encontraron inconsistencias "
                "mediante las reglas disponibles.",
                "correcta"
            )

        else:

            for detalle in resultado["detalles"]:
                nivel = detalle["nivel"]

                codigo = detalle["codigo"].upper()

                descripcion = detalle["descripcion"]

                sugerencia = detalle["sugerencia"]

                self.txt_resultados.insert(
                    "end",
                    f"{nivel.upper()} - {codigo}\n",
                    nivel
                )

                self.txt_resultados.insert(
                    "end",
                    f"{descripcion}\n"
                )

                self.txt_resultados.insert(
                    "end",
                    f"Sugerencia: {sugerencia}\n\n"
                )

        self.txt_resultados.configure(
            state="disabled"
        )
        
    # Limpiar los campos
    def limpiar(self):

        self.txt_pregunta.configure(
            state="normal"
        )

        self.txt_pregunta.delete("1.0", "end")

        self.txt_sql.delete("1.0", "end")

        self.txt_resultados.configure(
            state="normal"
        )

        self.txt_resultados.delete("1.0", "end")

        self.txt_resultados.configure(
            state="disabled"
        )

        self.lbl_estado.configure(
            text="Esperando consulta...",
            foreground="#475569"
        )

        self.lbl_resumen.configure(
            text="Errores: 0 | Advertencias: 0"
        )

        self.cambiar_modalidad()

    def crear_aprendizaje(self):

        contenedor = self.pestana_aprendizaje

        ttk.Label(
            contenedor,
            text="Aprendizaje de patrones de intención",
            font=("Segoe UI", 15, "bold")
        ).pack(anchor="w", pady=10)

        ttk.Label(
            contenedor,
            text="Ingrese una expresión nueva:"
        ).pack(anchor="w", pady=5)

        self.txt_patron = ttk.Entry(
            contenedor,
            font=("Segoe UI", 11)
        )

        self.txt_patron.pack(fill="x", pady=5)

        ttk.Label(
            contenedor,
            text="Intención asociada:"
        ).pack(anchor="w", pady=5)

        self.cmb_intencion = ttk.Combobox(
            contenedor,
            state="readonly",
            values=[
                "promedio",
                "maximo",
                "minimo",
                "conteo",
                "suma",
                "volumen_vendido",
                "peso_presentaciones",
                "costo_compra",
                "identificadores",
                "diferencia"
            ]
        )

        self.cmb_intencion.set("promedio")

        self.cmb_intencion.pack(fill="x", pady=5)

        ttk.Button(
            contenedor,
            text="Aprender patrón",
            command=self.aprender
        ).pack(anchor="w", pady=10)

        ttk.Separator(
            contenedor
        ).pack(fill="x", pady=10)

        ttk.Label(
            contenedor,
            text="Patrones aprendidos",
            font=("Segoe UI", 13, "bold")
        ).pack(anchor="w", pady=5)

        self.tabla_patrones = ttk.Treeview(
            contenedor,
            columns=("intencion", "frase"),
            show="headings",
            selectmode="browse"
        )

        self.tabla_patrones.heading(
            "intencion",
            text="Intención"
        )

        self.tabla_patrones.heading(
            "frase",
            text="Expresión aprendida"
        )

        self.tabla_patrones.column(
            "intencion",
            width=180
        )

        self.tabla_patrones.column(
            "frase",
            width=400
        )

        self.tabla_patrones.pack(
            fill="both",
            expand=True,
            pady=10
        )

        ttk.Button(
            contenedor,
            text="Olvidar patrón seleccionado",
            command=self.olvidar
        ).pack(anchor="w", pady=5)

        self.actualizar_patrones()

    
    def aprender(self):

        frase = self.txt_patron.get().strip()

        intencion = self.cmb_intencion.get()

        if not frase:

            messagebox.showwarning(
                "Datos incompletos",
                "Ingrese una expresión."
            )

            return

        try:

            aprendido = self.conexion.aprender_patron(
                intencion,
                frase
            )

            if aprendido:

                messagebox.showinfo(
                    "Aprendizaje",
                    "Patrón registrado correctamente."
                )

                self.txt_patron.delete(0, "end")

                self.actualizar_patrones()

            else:

                messagebox.showwarning(
                    "Aprendizaje",
                    "No se pudo registrar el patrón."
                )

        except Exception as error:

            messagebox.showerror(
                "Error",
                str(error)
            )


    def actualizar_patrones(self):

        for elemento in self.tabla_patrones.get_children():

            self.tabla_patrones.delete(elemento)

        patrones = self.conexion.obtener_patrones()

        for patron in patrones:

            self.tabla_patrones.insert(
                "",
                "end",
                values=(
                    patron["intencion"],
                    patron["frase"]
                )
            )


    def olvidar(self):

        seleccion = self.tabla_patrones.selection()

        if not seleccion:

            messagebox.showwarning(
                "Selección",
                "Seleccione un patrón de la tabla."
            )

            return

        valores = self.tabla_patrones.item(
            seleccion[0],
            "values"
        )

        intencion = valores[0]

        frase = valores[1]

        confirmar = messagebox.askyesno(
            "Confirmación",
            f"¿Desea olvidar el patrón '{frase}'?"
        )

        if not confirmar:
            return

        try:

            olvidado = self.conexion.olvidar_patron(
                intencion,
                frase
            )

            if olvidado:

                self.actualizar_patrones()

                messagebox.showinfo(
                    "Aprendizaje",
                    "Patrón eliminado correctamente."
                )

            else:

                messagebox.showwarning(
                    "Aprendizaje",
                    "No se pudo olvidar el patrón."
                )

        except Exception as error:

            messagebox.showerror(
                "Error",
                str(error)
            )


if __name__ == "__main__":

    ventana = tk.Tk()

    try:

        aplicacion = Aplicacion(ventana)

    except Exception as error:

        messagebox.showerror(
            "Error de inicialización",
            str(error)
        )

        ventana.destroy()

    else:

        ventana.mainloop()            