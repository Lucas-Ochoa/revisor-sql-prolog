% ANALISIS CONTEXTUAL DE CONSULTAS SQL

:- encoding(utf8).
:- ensure_loaded('conocimiento.pl').
:- ensure_loaded('reglas.pl').

% Restriccion de una columna mediante igualdad.
restriccion_igualdad(
    comparacion(igual, columna(Columna), texto(Valor)),
    Columna,
    Valor
).

restriccion_igualdad(
    comparacion(igual, columna(Columna), numero(Valor)),
    Columna,
    Valor
).

% Buscar una restriccion en el lado izquierdo de AND.
restriccion_igualdad(
    y(Izquierda, _),
    Columna,
    Valor
) :-
    restriccion_igualdad(
        Izquierda,
        Columna,
        Valor
    ).


% Buscar una restriccion en el lado derecho de AND.
restriccion_igualdad(
    y(_, Derecha),
    Columna,
    Valor
) :-
    restriccion_igualdad(
        Derecha,
        Columna,
        Valor
    ).


% Una restriccion es garantizada por OR cuando
% aparece con el mismo valor en ambos lados.
restriccion_igualdad(
    o(Izquierda, Derecha),
    Columna,
    Valor
) :-
    restriccion_igualdad(
        Izquierda,
        Columna,
        Valor
    ),
    restriccion_igualdad(
        Derecha,
        Columna,
        Valor
    ).


% Recuperar las restricciones garantizadas.
obtener_restricciones(Condicion, Restricciones) :-
    findall(
        restriccion(Columna, Valor),
        restriccion_igualdad(
            Condicion,
            Columna,
            Valor
        ),
        Lista
    ),
    sort(Lista, Restricciones).

% Comprobar que una columna tiene un único valor restringido.
columna_restringida(Condicion, Columna) :-
    findall(
        Valor,
        restriccion_igualdad(
            Condicion,
            Columna,
            Valor
        ),
        Valores
    ),
    sort(Valores, [_]).


% Verificar todas las caracteristicas.
% Caso base.
caracteristicas_restringidas(_, []).

% Caso recursivo.
caracteristicas_restringidas(Condicion,[Columna|Resto]) :-
    columna_restringida(
        Condicion,
        Columna
    ),
    caracteristicas_restringidas(
        Condicion,
        Resto
    ).

presentacion_homogenea(Condicion) :-
    findall(
        Columna,
        caracteristica_presentacion(Columna),
        Columnas
    ),
    caracteristicas_restringidas(
        Condicion,
        Columnas
    ).


% Reconocer columnas agrupadas
columna_agrupada(Agrupacion, Columna) :-
    memberchk(
        columna(Columna),
        Agrupacion
    ).

% Combinar filtros y agrupaciones
caracteristica_controlada(
    Condicion,
    _,
    Columna
) :-
    columna_restringida(
        Condicion,
        Columna
    ),
    !.

caracteristica_controlada(
    _,
    Agrupacion,
    Columna
) :-
    columna_agrupada(
        Agrupacion,
        Columna
    ).


% Recorrer todas las características
% Caso base.
caracteristicas_controladas(_, _, []).


% Caso recursivo.
caracteristicas_controladas(
    Condicion,
    Agrupacion,
    [Columna|Resto]
) :-
    caracteristica_controlada(
        Condicion,
        Agrupacion,
        Columna
    ),
    caracteristicas_controladas(
        Condicion,
        Agrupacion,
        Resto
    ).

presentacion_homogenea(
    Condicion,
    Agrupacion
) :-
    findall(
        Columna,
        caracteristica_presentacion(Columna),
        Columnas
    ),
    caracteristicas_controladas(
        Condicion,
        Agrupacion,
        Columnas
    ).

% Añadir una excepción contextual.
% E02 puede justificarse cuando las
% presentaciones son homogeneas.

advertencia_justificada(
    precios,
    e02,
    Condicion,
    Agrupacion
) :-
    presentacion_homogenea(
        Condicion,
        Agrupacion
    ).

% Filtrar los resultados.
% Caso base.
filtrar_resultados_contexto(
    _,
    _,
    _,
    [],
    []
).


% Omitir una advertencia justificada.
filtrar_resultados_contexto(
    Tabla,
    Condicion,
    Agrupacion,
    [resultado(advertencia, Codigo, _, _)|Resto],
    Resultados
) :-
    advertencia_justificada(
        Tabla,
        Codigo,
        Condicion,
        Agrupacion
    ),
    !,
    filtrar_resultados_contexto(
        Tabla,
        Condicion,
        Agrupacion,
        Resto,
        Resultados
    ).


% Conservar los demas resultados.
filtrar_resultados_contexto(
    Tabla,
    Condicion,
    Agrupacion,
    [Resultado|Resto],
    [Resultado|Resultados]
) :-
    filtrar_resultados_contexto(
        Tabla,
        Condicion,
        Agrupacion,
        Resto,
        Resultados
    ).


revisar_operacion_contextual(
    Tabla,
    Operacion,
    Columna,
    Condicion,
    Agrupacion,
    Resultados
) :-
    revisar_operacion_completa(
        Tabla,
        Operacion,
        Columna,
        ResultadosIniciales
    ),
    filtrar_resultados_contexto(
        Tabla,
        Condicion,
        Agrupacion,
        ResultadosIniciales,
        Resultados
    ).


% Recuperar una restriccion unica
valor_restringido(Condicion, Columna, Valor) :-
    findall(
        V,
        restriccion_igualdad(
            Condicion,
            Columna,
            V
        ),
        Valores
    ),

    sort(Valores, [Valor]).
