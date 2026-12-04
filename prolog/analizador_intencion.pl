% ANALIZADOR DE INTENCIONES EN ESPANOL

:- encoding(utf8).

:- ensure_loaded('aprendizaje.pl').

% Equivalencias para normalizar vocales.
equivalencia_caracter('á', a).
equivalencia_caracter('é', e).
equivalencia_caracter('í', i).
equivalencia_caracter('ó', o).
equivalencia_caracter('ú', u).
equivalencia_caracter('ü', u).

% Normalizar caracteres
normalizar_caracter(Caracter, Normalizado) :-
    equivalencia_caracter(Caracter, Normalizado),
    !.

normalizar_caracter(Caracter, Caracter) :-
    char_type(Caracter, alnum),
    !.

normalizar_caracter(_, ' ').

% Normalizar la pregunta completa
normalizar_pregunta(Pregunta, Palabras) :-
    string_lower(Pregunta, Minusculas),
    string_chars(Minusculas, Caracteres),
    maplist(
        normalizar_caracter,
        Caracteres,
        Normalizados
    ),
    string_chars(Texto, Normalizados),
    split_string(
        Texto,
        " ",
        " ",
        Lista
    ),
    maplist(
        atom_string,
        Palabras,
        Lista
    ).

% Operaciones estadisticas

% PROMEDIO
patron_intencion(promedio, [promedio]).
patron_intencion(promedio, [promedios]).
patron_intencion(promedio, [media]).
patron_intencion(promedio, [media, aritmetica]).


% MAXIMO
patron_intencion(maximo, [maximo]).
patron_intencion(maximo, [maxima]).
patron_intencion(maximo, [mas, alto]).
patron_intencion(maximo, [mas, alta]).
patron_intencion(maximo, [mayor, precio]).
patron_intencion(maximo, [precio, mayor]).


% MINIMO
patron_intencion(minimo, [minimo]).
patron_intencion(minimo, [minima]).
patron_intencion(minimo, [mas, bajo]).
patron_intencion(minimo, [mas, baja]).
patron_intencion(minimo, [menor, precio]).
patron_intencion(minimo, [precio, menor]).

% CONTEO
patron_intencion(conteo, [cuantos]).
patron_intencion(conteo, [cuantas]).
patron_intencion(conteo, [numero, de]).
patron_intencion(conteo, [cantidad, de, registros]).
patron_intencion(conteo, [cantidad, de, mercados]).
patron_intencion(conteo, [cantidad, de, productos]).
patron_intencion(conteo, [contar]).


% SUMA
patron_intencion(suma, [suma]).
patron_intencion(suma, [suman]).
patron_intencion(suma, [sumar]).
patron_intencion(suma, [sumatoria]).
patron_intencion(suma, [acumulado]).
patron_intencion(suma, [acumulada]).
patron_intencion(suma, [total, de, precios]).

% VOLUMEN VENDIDO
patron_intencion(volumen_vendido, [vendieron]).
patron_intencion(volumen_vendido, [vendido]).
patron_intencion(volumen_vendido, [vendida]).
patron_intencion(volumen_vendido, [vendidos]).
patron_intencion(volumen_vendido, [vendidas]).
patron_intencion(volumen_vendido, [volumen, de, ventas]).
patron_intencion(volumen_vendido, [cantidad, comercializada]).
patron_intencion(volumen_vendido, [cantidad, vendida]).
patron_intencion(volumen_vendido, [comercializaron]).


% PESO DE PRESENTACIONES
patron_intencion(peso_presentaciones, [peso, de, las, presentaciones]).
patron_intencion(peso_presentaciones, [pesos, de, las, presentaciones]).
patron_intencion(peso_presentaciones, [peso, registrado]).
patron_intencion(peso_presentaciones, [pesos, registrados]).
patron_intencion(peso_presentaciones, [peso, de, cada, presentacion]).


% COSTO HIPOTETICO DE COMPRA
patron_intencion(costo_compra, [costaria, comprar]).
patron_intencion(costo_compra, [costo, de, comprar]).
patron_intencion(costo_compra, [cuanto, costaria]).
patron_intencion(costo_compra, [cuanto, gastaria]).


% IDENTIFICADORES
patron_intencion(identificadores, [identificador]).
patron_intencion(identificadores, [identificadores]).
patron_intencion(identificadores, [codigo]).
patron_intencion(identificadores, [codigos]).


% DIFERENCIAS
patron_intencion(diferencia, [diferencia]).
patron_intencion(diferencia, [diferencias]).
patron_intencion(diferencia, [variacion]).
patron_intencion(diferencia, [cuanto, cambio]).

% Reconocer patrones mediante recursividad

% Caso base: se reconocio todo el patron.
es_prefijo([], _).

% Caso recursivo: coinciden las primeras palabras.
es_prefijo(
    [Palabra|RestoPatron],
    [Palabra|RestoTexto]
) :-
    es_prefijo(
        RestoPatron,
        RestoTexto
    ).


% Buscar patron en cualquier posicion
% El patron aparece al inicio de la lista.
contiene_patron(Patron, Palabras) :-
    es_prefijo(Patron, Palabras).

% Buscar el patron en las palabras restantes.
contiene_patron(Patron, [_|Resto]) :-
    contiene_patron(Patron, Resto).


% Identificar las intenciones de una pregunta
% Patrones originales.
patron_disponible(Intencion, Patron) :-
    patron_intencion(Intencion, Patron).

% Patrones adquiridos mediante aprendizaje.
patron_disponible(Intencion, Patron) :-
    patron_aprendido(Intencion, Patron).

% Individual
intencion_detectada(Palabras, Intencion) :-
    patron_disponible(Intencion, Patron),

    contiene_patron(
        Patron,
        Palabras
    ).

% Todas
analizar_intencion(Pregunta, Intenciones) :-
    normalizar_pregunta(
        Pregunta,
        Palabras
    ),
    findall(
        Intencion,
        intencion_detectada(
            Palabras,
            Intencion
        ),
        Lista
    ),
    sort(Lista, Intenciones).

% Desconocidas
interpretar_pregunta(Pregunta, Intenciones) :-
    analizar_intencion(
        Pregunta,
        Detectadas
    ),
    asignar_intenciones(
        Detectadas,
        Intenciones
    ).

asignar_intenciones([], [desconocida]).

asignar_intenciones(
    [Intencion|Resto],
    [Intencion|Resto]
).
