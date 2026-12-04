% ANALIZADOR LEXICO DE SQL

% Para lograr identificar caracteres especiales
:- encoding(utf8).
% Esta directiva evita una advertencia de prolog por tener las cl�usulas
% de token//1 distribuidas en diferentes secciones.
:- discontiguous token//1.


% Palabras reservadas de SQL
palabra_reservada(select).
palabra_reservada(from).
palabra_reservada(where).
palabra_reservada(group).
palabra_reservada(by).
palabra_reservada(order).
palabra_reservada(having).
palabra_reservada(limit).
palabra_reservada(as).
palabra_reservada(distinct).
palabra_reservada(and).
palabra_reservada(or).
palabra_reservada(not).
palabra_reservada(like).
palabra_reservada(between).
palabra_reservada(in).
palabra_reservada(is).
palabra_reservada(null).
palabra_reservada(asc).
palabra_reservada(desc).


% Funciones de SQL
funcion_sql(sum).
funcion_sql(avg).
funcion_sql(min).
funcion_sql(max).
funcion_sql(count).
funcion_sql(upper).
funcion_sql(lower).
funcion_sql(trim).
funcion_sql(length).
funcion_sql(round).
funcion_sql(abs).
% Funciones relacionadas con fechas
funcion_sql(date).
funcion_sql(strftime).
funcion_sql(julianday).
funcion_sql(coalesce).


% Operadores
operador_sql('>=').
operador_sql('<=').
operador_sql('<>').
operador_sql('!=').
operador_sql('==').

operador_sql('=').
operador_sql('>').
operador_sql('<').

operador_sql('+').
operador_sql('-').
operador_sql('*').
operador_sql('/').
operador_sql('%').


% Simbolos
simbolo_sql('(').
simbolo_sql(')').
simbolo_sql(',').
simbolo_sql(';').
simbolo_sql('.').



% PREDICADO ESENCIAL: para separar la consulta por partes. Se utiliza
% una gramatica DCG
% tokenizar(SentenciaSQL, Tokens).

tokenizar(SQL, Tokens) :-
    string_chars(SQL, Caracteres),
    phrase(tokens(Tokens), Caracteres).

% Ignorar espacios en blanco
espacios -->
    [C],
    { char_type(C, space) },
    !,
    espacios.

espacios --> [].

% Reconocer una lista de tokens
tokens([Token|Resto]) -->
    espacios,
    token(Token),
    !,
    tokens(Resto).

tokens([]) -->
    espacios.

% Reconocer los caracteres de una palabra
palabra([C|Resto]) -->
    [C],
    { char_type(C, alpha) ; C = '_' },
    resto_palabra(Resto).


resto_palabra([C|Resto]) -->
    [C],
    { char_type(C, alnum) ; C = '_' },
    !,
    resto_palabra(Resto).

resto_palabra([]) --> [].


% Clasificar la palabra reconocida
clasificar_palabra(Palabra, reservada(Palabra)) :-
    palabra_reservada(Palabra),
    !.

clasificar_palabra(Palabra, funcion(Palabra)) :-
    funcion_sql(Palabra),
    !.

clasificar_palabra(Palabra, identificador(Palabra)).


% Convertir la palabra en un token
token(Token) -->
    palabra(Caracteres),
    {
        atom_chars(Original, Caracteres),
        downcase_atom(Original, Minusculas),
        clasificar_palabra(Minusculas, Token)
    }.


% Reconocer numeros
digito(C) -->
    [C],
    { char_type(C, digit) }.


digitos([C|Resto]) -->
    digito(C),
    !,
    digitos(Resto).

digitos([]) --> [].


parte_decimal(['.', C|Resto]) -->
    ['.'],
    digito(C),
    !,
    digitos(Resto).

parte_decimal([]) --> [].


numero_sql(Numero) -->
    digito(C),
    digitos(Enteros),
    parte_decimal(Decimales),
    {
        append([C|Enteros], Decimales, Caracteres),
        number_chars(Numero, Caracteres)
    }.


token(numero(Numero)) -->
    numero_sql(Numero).


% Reconocer cadenas de texto (para los posibles campos o valores para
% filtros)

texto_sql(Texto) -->
    ['\''],
    contenido_texto(Caracteres),
    ['\''],
    { atom_chars(Texto, Caracteres) }.


% Comilla simple escapada mediante dos comillas.
contenido_texto(['\''|Resto]) -->
    ['\'', '\''],
    !,
    contenido_texto(Resto).


% Caracter normal dentro del texto.
contenido_texto([C|Resto]) -->
    [C],
    { C \= '\'' },
    !,
    contenido_texto(Resto).


% Caso base.
contenido_texto([]) --> [].

token(texto(Texto)) -->
    texto_sql(Texto).


% Reconocer los operadores

token(operador(Operador)) -->
    {
        operador_sql(Operador),
        atom_chars(Operador, Caracteres)
    },
    secuencia(Caracteres),
    !.


% Reconocer una secuencia de caracteres.
secuencia([]) --> [].

secuencia([C|Resto]) -->
    [C],
    secuencia(Resto).



% Reconocer simbolos

token(simbolo(Simbolo)) -->
    [Simbolo],
    { simbolo_sql(Simbolo) }.
