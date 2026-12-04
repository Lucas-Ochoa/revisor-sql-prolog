% ANALIZADOR SEMANTICO DE SQL

:- encoding(utf8).

:- discontiguous revisar_expresion/3.
:- discontiguous revisar_condicion/3.
:- ensure_loaded('gramatica.pl').
:- ensure_loaded('reglas.pl').
:- ensure_loaded('contexto.pl').
:- ensure_loaded('reglas_filtros.pl').
:- ensure_loaded('reglas_intencion.pl').

% Predicado principal
% revisar_sql(SQL, Resultados).
revisar_sql(SQL, Resultados) :-
    analizar_sql(SQL, Estructura),
    revisar_consulta(Estructura, Resultados).

% Revisar SQL considerando la pregunta original.

revisar_sql(Pregunta,SQL,Resultados) :-
    analizar_sql(
        SQL,
        Estructura
    ),
    revisar_consulta(
        Estructura,
        ResultadosIniciales
    ),
    interpretar_pregunta(
        Pregunta,
        Intenciones
    ),
    obtener_operaciones(
        Estructura,
        Operaciones
    ),
    ajustar_resultados_intencion(
        Intenciones,
        ResultadosIniciales,
        ResultadosAjustados
    ),
    revisar_correspondencia(
        Intenciones,
        Operaciones,
        ResultadosCorrespondencia
    ),
    append(
        ResultadosAjustados,
        ResultadosCorrespondencia,
        Lista
    ),
    aplicar_excepciones(
        Pregunta,
        Estructura,
        Lista,
        ResultadosAprendizaje
    ),
    sort(
        ResultadosAprendizaje,
        Resultados
    ).

% Revisar todos los componentes de una consulta.
revisar_consulta(
    consulta(
        Seleccion,
        Tabla,
        Condicion,
        Agrupacion,
        Ordenamiento
    ),
    Resultados
) :-
    Contexto = contexto(
        Tabla,
        Condicion,
        Agrupacion
    ),
    ContextoWhere = contexto(
        Tabla,
        Condicion,
        []
    ),
    revisar_expresiones(
        Contexto,
        Seleccion,
        R1
    ),
    revisar_condicion(
        ContextoWhere,
        Condicion,
        R2
    ),
    revisar_expresiones(
        ContextoWhere,
        Agrupacion,
        R3
    ),
       revisar_ordenamiento(
        Contexto,
        Ordenamiento,
        R4
    ),
    revisar_relaciones_filtros(
        Tabla,
        Condicion,
        R5
    ),
    append([R1, R2, R3, R4, R5], Resultados).

% Revisar expresiones
% Caso base: no quedan expresiones por revisar.
revisar_expresiones(_, [], []).


% Caso recursivo: revisar la primera expresion
% y continuar con las restantes.
revisar_expresiones(Tabla,[Expresion|Resto],Resultados):-
    revisar_expresion(Tabla, Expresion, R1),
    revisar_expresiones(Tabla, Resto, R2),
    append(R1, R2, Resultados).


% Expresiones basicas que no contienen operaciones.
revisar_expresion(_, columna(_), []).
revisar_expresion(_, numero(_), []).
revisar_expresion(_, texto(_), []).
revisar_expresion(_, asterisco, []).


% Revisar una funcion y sus argumentos.
revisar_expresion(
    Tabla,
    funcion(Nombre, Argumentos),
    Resultados
):-
    revisar_argumentos_operacion(
        Tabla,
        Nombre,
        Argumentos,
        R1
    ),
    revisar_expresiones(Tabla, Argumentos, R2),
    append(R1, R2, Resultados).

% Revisar los argumentos de una operacion
% Caso base: no quedan argumentos.
revisar_argumentos_operacion(_, _, [], []).


% Caso recursivo.
revisar_argumentos_operacion(
    Tabla,
    Operacion,
    [Argumento|Resto],
    Resultados
) :-
    revisar_operando(
        Tabla,
        Operacion,
        Argumento,
        R1
    ),
    revisar_argumentos_operacion(
        Tabla,
        Operacion,
        Resto,
        R2
    ),
    append(R1, R2, Resultados).


% Revisar un operando
% Aplicar las reglas cuando el operando es una columna.
revisar_operando(
    Contexto,
    Operacion,
    columna(Columna),
    Resultados
) :-
    obtener_contexto(
        Contexto,
        Tabla,
        Condicion,
        Agrupacion
    ),

    revisar_operacion_contextual(
        Tabla,
        Operacion,
        Columna,
        Condicion,
        Agrupacion,
        Resultados
    ).

% Revisar DISTINCT sin perder la operacion original.
revisar_operando(
    Tabla,
    Operacion,
    distinto(Expresion),
    Resultados
) :-
    revisar_operando(
        Tabla,
        Operacion,
        Expresion,
        Resultados
    ).


% Otros operandos se revisan mediante el recorrido
% de expresiones.
revisar_operando(_, _, numero(_), []).
revisar_operando(_, _, texto(_), []).
revisar_operando(_, _, asterisco, []).
revisar_operando(_, _, funcion(_, _), []).
revisar_operando(_, _, operacion(_, _, _), []).
revisar_operando(_, _, negativo(_), []).
revisar_operando(_, _, subconsulta(_), []).

% Revisar la expresion contenida en un alias.
revisar_expresion(
    Tabla,
    alias(Expresion, _),
    Resultados
) :-
    revisar_expresion(
        Tabla,
        Expresion,
        Resultados
    ).


% Revisar la expresion contenida en DISTINCT.
revisar_expresion(
    Tabla,
    distinto(Expresion),
    Resultados
) :-
    revisar_expresion(
        Tabla,
        Expresion,
        Resultados
    ).


% Revisar una operacion aritmetica.

revisar_expresion(
    Tabla,
    operacion(Operacion, Izquierda, Derecha),
    Resultados
) :-
    revisar_operando(
        Tabla,
        Operacion,
        Izquierda,
        R1
    ),
    revisar_operando(
        Tabla,
        Operacion,
        Derecha,
        R2
    ),
    revisar_expresion(Tabla, Izquierda, R3),
    revisar_expresion(Tabla, Derecha, R4),
    append([R1, R2, R3, R4], Resultados).

% Revisar una expresion con negativos
revisar_expresion(
    Tabla,
    negativo(Expresion),
    Resultados
) :-
    revisar_operando(
        Tabla,
        resta,
        Expresion,
        R1
    ),
    revisar_expresion(Tabla, Expresion, R2),
    append(R1, R2, Resultados).


% Revisar condiciones con WHERE

% No existe clausula WHERE.
revisar_condicion(_, sin_condicion, []).

% Revisar una comparacion
revisar_condicion(
    Contexto,
    comparacion(Operacion, Izquierda, Derecha),
    Resultados
) :-
    obtener_contexto(
        Contexto,
        Tabla,
        _,
        _
    ),
    revisar_comparacion_directa(
        Contexto,
        Operacion,
        Izquierda,
        Derecha,
        R1
    ),
    revisar_expresion(Contexto, Izquierda, R2),
    revisar_expresion(Contexto, Derecha, R3),
    revisar_filtro(
        Tabla,
        Operacion,
        Izquierda,
        Derecha,
        R4
    ),
    append([R1, R2, R3, R4], Resultados).

% Comparacion directa entre dos columnas.
revisar_comparacion_directa(
    Contexto,
    Operacion,
    columna(C1),
    columna(C2),
    Resultados
) :-
    !,

    obtener_contexto(
        Contexto,
        Tabla,
        _,
        _
    ),

    revisar_comparacion_completa(
        Tabla,
        Operacion,
        C1,
        C2,
        Resultados
    ).

% Otras comparaciones no se comprueban
% mediante E05 en esta primera version.
revisar_comparacion_directa(_, _, _, _, []).


% Revisar condiciones AND.
revisar_condicion(
    Tabla,
    y(Izquierda, Derecha),
    Resultados
) :-
    revisar_condicion(Tabla, Izquierda, R1),
    revisar_condicion(Tabla, Derecha, R2),
    append(R1, R2, Resultados).


% Revisar condiciones OR.
revisar_condicion(
    Tabla,
    o(Izquierda, Derecha),
    Resultados
) :-
    revisar_condicion(Tabla, Izquierda, R1),
    revisar_condicion(Tabla, Derecha, R2),
    append(R1, R2, Resultados).

% Revisar agrupaciones
% Caso base.
revisar_ordenamiento(_, [], []).

% Caso recursivo.
revisar_ordenamiento(
    Tabla,
    [orden(Expresion, _)|Resto],
    Resultados
) :-
    revisar_expresion(Tabla, Expresion, R1),
    revisar_ordenamiento(Tabla, Resto, R2),
    append(R1, R2, Resultados).

% Revisar subconsultas.
revisar_expresion(
    _,
    subconsulta(Consulta),
    Resultados
) :-
    revisar_consulta(Consulta, Resultados).


% Dependencias directas entre expresiones.
dependencia_directa(
    funcion(_, Argumentos),
    Dependencia
) :-
    member(Dependencia, Argumentos).


dependencia_directa(
    operacion(_, Izquierda, _),
    Izquierda
).


dependencia_directa(
    operacion(_, _, Derecha),
    Derecha
).


dependencia_directa(
    alias(Expresion, _),
    Expresion
).


dependencia_directa(
    distinto(Expresion),
    Expresion
).


dependencia_directa(
    negativo(Expresion),
    Expresion
).

% Dependencias indirectas.
% Caso base: existe una dependencia directa.
depende_de(Expresion, Dependencia) :-
    dependencia_directa(
        Expresion,
        Dependencia
    ).


% Caso recursivo: existe una dependencia intermedia.
depende_de(Expresion, Dependencia) :-
    dependencia_directa(
        Expresion,
        Intermedia
    ),
    depende_de(
        Intermedia,
        Dependencia
    ).

% Recuperar todas las columnas de las que depende una expresi�n.
columnas_dependientes(Expresion, Columnas) :-
    findall(
        Columna,
        depende_de(Expresion, columna(Columna)),
        Lista
    ),
    sort(Lista, Columnas).


% Recuperar las dependencias de las expresiones
% seleccionadas por una consulta.
dependencias_sql(SQL, Dependencias) :-
    analizar_sql(
        SQL,
        consulta(Seleccion, _, _, _, _)
    ),
    findall(
        dependencia(Expresion, Columnas),
        (
            member(Expresion, Seleccion),
            columnas_expresion(Expresion, Columnas)
        ),
        Dependencias
    ).


columnas_expresion(columna(Columna), [Columna]) :-
    !.

columnas_expresion(Expresion, Columnas) :-
    columnas_dependientes(Expresion, Columnas).


obtener_contexto(
    contexto(Tabla, Condicion, Agrupacion),
    Tabla,
    Condicion,
    Agrupacion
) :-
    !.


obtener_contexto(
    Tabla,
    Tabla,
    sin_condicion,
    []
) :-
    atom(Tabla).


explicar_revision(
    Pregunta,
    SQL,
    explicacion(
        Intenciones,
        Operaciones,
        ResultadosIniciales,
        ResultadosFinales
    )
) :-
    analizar_sql(
        SQL,
        Estructura
    ),

    interpretar_pregunta(
        Pregunta,
        Intenciones
    ),

    obtener_operaciones(
        Estructura,
        Operaciones
    ),

    revisar_consulta(
        Estructura,
        ResultadosIniciales
    ),

    revisar_sql(
        Pregunta,
        SQL,
        ResultadosFinales
    ).
