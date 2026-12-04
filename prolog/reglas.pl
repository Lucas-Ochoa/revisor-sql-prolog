:- ensure_loaded('conocimiento.pl').

% Para E04: Operaciones aritméticas injustificadas sobre

% identificadores. error_semantico(Tabla, Operacion, Columna, Codigo).
error_semantico(Tabla, Operacion, Columna, e04) :-
    aritmetica(Operacion),
    tipo_semantico(Tabla, Columna, identificador).
