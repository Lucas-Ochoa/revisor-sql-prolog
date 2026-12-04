% ANALIZADOR SINTACTICO DE SQL

% Reconocer caracteres especiales
:- encoding(utf8).
% Cargar el analizador léxico
:- ensure_loaded('analizador_lexico.pl').

% Predicado principal para analizar una sentencia
% analizar_sql(SentenciaSQL, Estructura).

analizar_sql(SQL, Estructura) :-
    tokenizar(SQL, Tokens),
    phrase(sentencia_sql(Estructura), Tokens).

% Reconocer una columna.
columna_sql(columna(Nombre)) -->
    [identificador(Nombre)].


% Reconocer una tabla.
tabla_sql(Tabla) -->
    [identificador(Tabla)].


% Reconocer el punto y coma ';'
fin_sentencia -->
    [simbolo(';')].

fin_sentencia --> [].

% Verificar una sentencia sql del tipo SELECT
sentencia_sql(consulta(Seleccion, Tabla, Condicion, [], [])) -->
    [reservada(select)],
    seleccion_sql(Seleccion),
    [reservada(from)],
    tabla_sql(Tabla),
    where_sql(Condicion),
    fin_sentencia.

% Expresion que representa una columna.
expresion_sql(Columna) -->
    columna_sql(Columna).


% Expresion que representa un numero.
expresion_sql(numero(Numero)) -->
    [numero(Numero)].


% Expresion que representa una cadena de texto.
expresion_sql(texto(Texto)) -->
    [texto(Texto)].


% Expresion que representa el asterisco (no multiplicacion).
expresion_sql(asterisco) -->
    [operador('*')].

% Expresion que representa una funcion.
expresion_sql(Funcion) -->
    funcion_expresion(Funcion).

% Reconocer funciones Ej: avg(precio_kilo)
funcion_expresion(funcion(Nombre, Argumentos)) -->
    [funcion(Nombre)],
    [simbolo('(')],
    argumentos_sql(Argumentos),
    [simbolo(')')].

% Argumentos, si es uno o más
argumentos_sql([Argumento|Resto]) -->
    expresion_sql(Argumento),
    resto_argumentos(Resto).

resto_argumentos([Argumento|Resto]) -->
    [simbolo(',')],
    expresion_sql(Argumento),
    resto_argumentos(Resto).

resto_argumentos([]) --> [].

% En caso de que el select tenga más de una columna
seleccion_sql([Expresion|Resto]) -->
    expresion_sql(Expresion),
    resto_seleccion(Resto).

resto_seleccion([Expresion|Resto]) -->
    [simbolo(',')],
    expresion_sql(Expresion),
    resto_seleccion(Resto).

resto_seleccion([]) --> [].



% Relacion entre operadores y su significado (operador_sql).
operador_comparacion('=', igual).
operador_comparacion('==', igual).
operador_comparacion('!=', diferente).
operador_comparacion('<>', diferente).
operador_comparacion('>', mayor).
operador_comparacion('<', menor).
operador_comparacion('>=', mayor_igual).
operador_comparacion('<=', menor_igual).


% Reconocer un operador de comparacion
comparador_sql(Operacion) -->
    [operador(Simbolo)],
    { operador_comparacion(Simbolo, Operacion) }.

comparador_sql(like) -->
    [reservada(like)].

% Reconocer una operacion de comparacion
condicion_simple(comparacion(Operacion, Izquierda, Derecha)) -->
    expresion_sql(Izquierda),
    comparador_sql(Operacion),
    expresion_sql(Derecha).

% Reconocer múltiples condiciones mediante AND
condicion_sql(Condicion) -->
    condicion_simple(Primera),
    resto_condicion(Primera, Condicion).

resto_condicion(Acumulada, Condicion) -->
    [reservada(and)],
    condicion_simple(Siguiente),
    resto_condicion(
        y(Acumulada, Siguiente),
        Condicion
    ).

resto_condicion(Condicion, Condicion) --> [].

% Hacer que la condicione con WHERE sea opcional
where_sql(Condicion) -->
    [reservada(where)],
    condicion_sql(Condicion).

where_sql(sin_condicion) --> [].

