% ANALIZADOR SINTACTICO DE SQL

% Reconocer caracteres especiales
:- encoding(utf8).
% Cargar el analizador léxico
:- ensure_loaded('analizador_lexico.pl').

:- discontiguous expresion_basica//1.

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

% Reconocer una sentencia completa (SELECT).
sentencia_sql(Consulta) -->
    consulta_sql(Consulta),
    fin_sentencia.

% Reconocer el cuerpo de una consulta.
consulta_sql(
    consulta(
        Seleccion,
        Tabla,
        Condicion,
        Agrupacion,
        Ordenamiento
    )) -->
    [reservada(select)],
    seleccion_sql(Seleccion),
    from_sql(Tabla),
    where_sql(Condicion),
    group_by_sql(Agrupacion),
    order_by_sql(Ordenamiento).

% Hacer a FROM opcional
from_sql(Tabla) -->
    [reservada(from)],
    tabla_sql(Tabla).

from_sql(sin_tabla) --> [].

% Reconocer una subconsulta
expresion_basica(subconsulta(Consulta)) -->
    [simbolo('(')],
    consulta_sql(Consulta),
    [simbolo(')')].

% Expresion que representa una columna.
expresion_basica(Columna) -->
    columna_sql(Columna).


% Expresion que representa un numero.
expresion_basica(numero(Numero)) -->
    [numero(Numero)].


% Expresion que representa una cadena de texto.
expresion_basica(texto(Texto)) -->
    [texto(Texto)].


% Expresion que representa el asterisco (no multiplicacion).
expresion_basica(asterisco) -->
    [operador('*')].

% Expresion que representa una funcion.
expresion_basica(Funcion) -->
    funcion_expresion(Funcion).

% Reconocer funciones Ej: avg(precio_kilo)
funcion_expresion(funcion(Nombre, Argumentos)) -->
    [funcion(Nombre)],
    [simbolo('(')],
    argumentos_sql(Argumentos),
    [simbolo(')')].

% Reconocer sumas y restas
operador_aditivo(suma) -->
    [operador('+')].

operador_aditivo(resta) -->
    [operador('-')].


expresion_sql(Expresion) -->
    termino_sql(Primero),
    resto_expresion(Primero, Expresion).


resto_expresion(Acumulada, Expresion) -->
    operador_aditivo(Operacion),
    termino_sql(Siguiente),
    resto_expresion(
        operacion(Operacion, Acumulada, Siguiente),
        Expresion
    ).

resto_expresion(Expresion, Expresion) --> [].

% Reconocer multiplicaciones y divisiones
operador_multiplicativo(multiplicacion) -->
    [operador('*')].

operador_multiplicativo(division) -->
    [operador('/')].

termino_sql(Expresion) -->
    expresion_basica(Primera),
    resto_termino(Primera, Expresion).

resto_termino(Acumulada, Expresion) -->
    operador_multiplicativo(Operacion),
    expresion_basica(Siguiente),
    resto_termino(
        operacion(Operacion, Acumulada, Siguiente),
        Expresion
    ).

resto_termino(Expresion, Expresion) --> [].

% Reconocer expresiones entre parentesis
expresion_basica(Expresion) -->
    [simbolo('(')],
    expresion_sql(Expresion),
    [simbolo(')')].

% Reconocer signos negativos
expresion_basica(negativo(Expresion)) -->
    [operador('-')],
    expresion_basica(Expresion).


% Argumentos, si es uno o más, además de la funcion DISTINCT
argumentos_sql([distinto(Expresion)]) -->
    [reservada(distinct)],
    expresion_sql(Expresion).

argumentos_sql([Argumento|Resto]) -->
    expresion_sql(Argumento),
    resto_argumentos(Resto).

resto_argumentos([Argumento|Resto]) -->
    [simbolo(',')],
    expresion_sql(Argumento),
    resto_argumentos(Resto).

resto_argumentos([]) --> [].

% En caso de que el select tenga más de una columna
seleccion_sql([Elemento|Resto]) -->
    elemento_seleccion(Elemento),
    resto_seleccion(Resto).

resto_seleccion([Elemento|Resto]) -->
    [simbolo(',')],
    elemento_seleccion(Elemento),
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

% Reconocer múltiples condiciones mediante AND u OR

% Condiciones mediante OR.
condicion_sql(Condicion) -->
    condicion_and(Primera),
    resto_or(Primera, Condicion).

resto_or(Acumulada, Condicion) -->
    [reservada(or)],
    condicion_and(Siguiente),
    resto_or(
        o(Acumulada, Siguiente),
        Condicion
    ).

resto_or(Condicion, Condicion) --> [].

% Condiciones mediante AND.
condicion_and(Condicion) -->
    condicion_simple(Primera),
    resto_and(Primera, Condicion).

resto_and(Acumulada, Condicion) -->
    [reservada(and)],
    condicion_simple(Siguiente),
    resto_and(
        y(Acumulada, Siguiente),
        Condicion
    ).

resto_and(Condicion, Condicion) --> [].


% Hacer que la condicione con WHERE sea opcional
where_sql(Condicion) -->
    [reservada(where)],
    condicion_sql(Condicion).

where_sql(sin_condicion) --> [].


% Añadir alias a alguna columna del select
% Reconocer un elemento de la seleccion.
elemento_seleccion(Elemento) -->
    expresion_sql(Expresion),
    alias_sql(Expresion, Elemento).

% Reconocer un alias explicito.
alias_sql(Expresion, alias(Expresion, Nombre)) -->
    [reservada(as)],
    [identificador(Nombre)].

% Caso sin alias.
alias_sql(Expresion, Expresion) --> [].


% Caso de que la consulta necesite agrupacion

% Reconocer la clausula GROUP BY.
group_by_sql(Agrupacion) -->
    [reservada(group)],
    [reservada(by)],
    lista_agrupacion(Agrupacion).

group_by_sql([]) --> [].

% Reconocer las expresiones de agrupacion.
lista_agrupacion([Expresion|Resto]) -->
    expresion_sql(Expresion),
    resto_agrupacion(Resto).

resto_agrupacion([Expresion|Resto]) -->
    [simbolo(',')],
    expresion_sql(Expresion),
    resto_agrupacion(Resto).

resto_agrupacion([]) --> [].

% En caso de que la consulta tenga un ordenamiento
direccion_orden(asc) -->
    [reservada(asc)].

direccion_orden(desc) -->
    [reservada(desc)].

direccion_orden(asc) --> [].

% Reconocer un elemento de ordenamiento
elemento_orden(orden(Expresion, Direccion)) -->
    expresion_sql(Expresion),
    direccion_orden(Direccion).

% En caso de que exista mas de una clausula para ordenar
lista_orden([Elemento|Resto]) -->
    elemento_orden(Elemento),
    resto_orden(Resto).

resto_orden([Elemento|Resto]) -->
    [simbolo(',')],
    elemento_orden(Elemento),
    resto_orden(Resto).

resto_orden([]) --> [].

% Clausula principal
order_by_sql(Ordenamiento) -->
    [reservada(order)],
    [reservada(by)],
    lista_orden(Ordenamiento).

order_by_sql([]) --> [].




