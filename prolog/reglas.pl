:- encoding(utf8).

:- ensure_loaded('conocimiento.pl').

% --------------------------------------------------------------------------------------

% Para E01: Suma de precios que requiere justificacion.
advertencia_semantica(Tabla, sum, Columna, e01) :-
    columna_precio(Tabla, Columna).

% Para E02: Posible agregacion de presentaciones heterogeneas.
advertencia_semantica(Tabla, Operacion, Columna, e02) :-
    operacion_presentacion(Operacion),
    tipo_semantico(Tabla, Columna, precio_presentacion).

% Para E03: Suma de pesos que podria interpretarse incorrectamente como
% volumen vendido.
advertencia_semantica(Tabla, sum, Columna, e03) :-
    tipo_semantico(Tabla, Columna, peso_presentacion).

% Para E04: Operaciones aritméticas injustificadas sobre
% identificadores. error_semantico(Tabla, Operacion, Columna, Codigo).
error_semantico(Tabla, Operacion, Columna, e04) :-
    aritmetica(Operacion),
    tipo_semantico(Tabla, Columna, identificador).

% Para E05: Comparaciones incompatibles
% error_comparacion(Tabla, Operacion, Columna1, Columna2, Codigo).
error_comparacion(Tabla, Operacion, Columna1, Columna2, e05) :-
    comparacion(Operacion),
    dominio_columna(Tabla, Columna1, Dominio1),
    dominio_columna(Tabla, Columna2, Dominio2),
    dominios_incompatibles(Dominio1, Dominio2).

% --------------------------------------------------------------------------------------

% Para que el usuario vea el error y el codigo del mismo
% descripcion_error(Codigo, Descripcion, Sugerencia).

descripcion_error(
    e01,
    'La suma de precios requiere una justificacion.',
    'Considere AVG si desea calcular el precio promedio.'
).

descripcion_error(
    e02,
    'Las presentaciones pueden tener diferentes pesos.',
    'Verifique las presentaciones o considere precio_kilo.'
).

descripcion_error(
    e03,
    'La cantidad registrada no representa volumen vendido.',
    'Interprete cantidad como peso de la presentacion.'
).

descripcion_error(
    e04,
    'Los identificadores no representan magnitudes cuantitativas.',
    'Utilice los identificadores para filtrar, contar o agrupar.'
).

descripcion_error(
    e05,
    'Se comparan columnas de dominios incompatibles.',
    'Compare columnas con significados compatibles.'
).


% Predicado para recuperar errores y advertencias
% revisar_operacion(Tabla, Operacion, Columna, Resultado).

revisar_operacion(Tabla, Operacion, Columna, resultado(error, Codigo, Descripcion, Sugerencia)):-
    error_semantico(Tabla, Operacion, Columna, Codigo),
    descripcion_error(Codigo, Descripcion, Sugerencia).

revisar_operacion(Tabla, Operacion, Columna, resultado(advertencia, Codigo, Descripcion, Sugerencia)):-
    advertencia_semantica(Tabla, Operacion, Columna, Codigo),
    descripcion_error(Codigo, Descripcion, Sugerencia).

% Para devolver todas las errores y no solo el primero
revisar_operacion_completa(Tabla, Operacion, Columna, Resultados) :-
    findall(
        Resultado,
        revisar_operacion(Tabla, Operacion, Columna, Resultado),
        Resultados
    ).

% Predicado para revisar una comparacion entre dos columnas.
revisar_comparacion(Tabla, Operacion, C1, C2,
    resultado(error, Codigo, Descripcion, Sugerencia)) :-
    error_comparacion(Tabla, Operacion, C1, C2, Codigo),
    descripcion_error(Codigo, Descripcion, Sugerencia).


% Recuperar todos los resultados de una comparacion.
revisar_comparacion_completa(Tabla, Operacion, C1, C2, Resultados) :-
    findall(
        Resultado,
        revisar_comparacion(Tabla, Operacion, C1, C2, Resultado),
        Resultados
    ).
