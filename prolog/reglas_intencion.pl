% REGLAS DE INTENCION Y CORRESPONDENCIA SQL

:- encoding(utf8).

:- ensure_loaded('analizador_intencion.pl').
:- ensure_loaded('conocimiento.pl').

% Recuperar operaciones de una expresion

% Una funcion representa una operacion.
operacion_expresion(
    funcion(Nombre, _),
    Nombre
).

% Una expresion aritmetica representa una operacion.
operacion_expresion(
    operacion(Nombre, _, _),
    Nombre
).

% Sobre operaciones anidadas
operacion_expresion(Expresion, Operacion) :-
    dependencia_directa(
        Expresion,
        Dependencia
    ),
    operacion_expresion(
        Dependencia,
        Operacion
    ).

% Considerar subconsultas
operacion_expresion(
    subconsulta(Consulta),
    Operacion
) :-
    operacion_consulta(
        Consulta,
        Operacion
    ).

% Operaciones de SELECT
operacion_consulta(
    consulta(Seleccion, _, _, _, _),
    Operacion
) :-
    member(
        Expresion,
        Seleccion
    ),
    operacion_expresion(
        Expresion,
        Operacion
    ).

obtener_operaciones(Consulta, Operaciones) :-
    findall(
        Operacion,
        operacion_consulta(
            Consulta,
            Operacion
        ),
        Lista
    ),
    sort(Lista, Operaciones).


% Operaciones esperadas segun la intencion.
operacion_esperada(promedio, avg).
operacion_esperada(maximo, max).
operacion_esperada(minimo, min).
operacion_esperada(conteo, count).
operacion_esperada(suma, sum).
operacion_esperada(diferencia, resta).

% Operaciones incompatibles
operacion_incompatible(sum, count).
operacion_incompatible(sum, avg).
operacion_incompatible(sum, min).
operacion_incompatible(sum, max).

operacion_incompatible(avg, count).
operacion_incompatible(avg, sum).
operacion_incompatible(avg, min).
operacion_incompatible(avg, max).

operacion_incompatible(count, avg).
operacion_incompatible(count, sum).
operacion_incompatible(count, min).
operacion_incompatible(count, max).

operacion_incompatible(min, max).
operacion_incompatible(max, min).

intencion_operativa(Intenciones, Intencion) :-
    member(Intencion, Intenciones),

    operacion_esperada(Intencion, _),

    \+ intencion_excluida(
        Intencion,
        Intenciones
    ).

intencion_excluida(conteo, Intenciones) :-
    memberchk(
        volumen_vendido,
        Intenciones
    ).

intencion_excluida(conteo, Intenciones) :-
    memberchk(
        peso_presentaciones,
        Intenciones
    ).

% Detectar incompatibilidad
advertencia_intencion(
    Intenciones,
    Operaciones,
    resultado(
        advertencia,
        e08,
        Descripcion,
        Sugerencia
    )
) :-
    intencion_operativa(
        Intenciones,
        Intencion
    ),

    operacion_esperada(
        Intencion,
        Esperada
    ),

    \+ memberchk(
        Esperada,
        Operaciones
    ),

    member(
        Realizada,
        Operaciones
    ),

    operacion_incompatible(
        Esperada,
        Realizada
    ),

    format(
        atom(Descripcion),
        'La pregunta sugiere ~w, pero la consulta utiliza ~w.',
        [Esperada, Realizada]
    ),

    format(
        atom(Sugerencia),
        'Verifique si corresponde utilizar ~w.',
        [Esperada]
    ).



revisar_correspondencia(
    Intenciones,
    Operaciones,
    Resultados
) :-
    findall(
        Resultado,
        advertencia_intencion(
            Intenciones,
            Operaciones,
            Resultado
        ),
        Lista
    ),

    sort(Lista, Resultados).

ajustar_resultado_intencion(
    Intenciones,
    resultado(advertencia, e03, _, _),
    [
        resultado(
            error,
            e03,
            'La pregunta solicita cantidades vendidas, pero cantidad representa el peso de una presentacion.',
            'Utilice un dataset que registre volumen de ventas.'
        )
    ]
) :-
    memberchk(
        volumen_vendido,
        Intenciones
    ),

    !.

%ujstificar la suma de pesos
ajustar_resultado_intencion(
    Intenciones,
    resultado(advertencia, e03, _, _),
    []
) :-
    memberchk(
        peso_presentaciones,
        Intenciones
    ),
    memberchk(
        suma,
        Intenciones
    ),
    \+ memberchk(
        volumen_vendido,
        Intenciones
    ),
    !.

% Suma incorrecta con promedios
ajustar_resultado_intencion(
    Intenciones,
    resultado(advertencia, e01, _, _),
    [
        resultado(
            error,
            e01,
            'Se estan sumando precios cuando la pregunta solicita un promedio.',
            'Considere utilizar AVG sobre la columna de precios.'
        )
    ]
) :-
    memberchk(
        promedio,
        Intenciones
    ),
    \+ memberchk(
        suma,
        Intenciones
    ),
    \+ memberchk(
        diferencia,
        Intenciones
    ),
    !.

ajustar_resultado_intencion(
    _,
    Resultado,
    [Resultado]
).


% Recorrer todos los resultados
% Caso base.
ajustar_resultados_intencion(
    _,
    [],
    []
).


% Caso recursivo.
ajustar_resultados_intencion(
    Intenciones,
    [Resultado|Resto],
    Resultados
) :-
    ajustar_resultado_intencion(
        Intenciones,
        Resultado,
        R1
    ),
    ajustar_resultados_intencion(
        Intenciones,
        Resto,
        R2
    ),
    append(R1, R2, Resultados).


% Reconocer una compra hipotética específica
condicion_excepcion(
    compra_un_kilo_por_cotizacion,
    Pregunta
) :-
    normalizar_pregunta(
        Pregunta,
        Palabras
    ),
    contiene_patron(
        [comprar, un, kilo],
        Palabras
    ),
    contiene_patron(
        [por, cada, cotizacion],
        Palabras
    ),
    \+ contiene_patron(
        [no],
        Palabras
    ),
    \+ contiene_patron(
        [sin],
        Palabras
    ).

% Comprobar la estructura SQL
consulta_compatible_excepcion(
    consulta(
        [funcion(sum, [columna(precio_kilo)])],
        precios,
        _,
        [],
        _
    ),
    sum,
    precio_kilo,
    compra_un_kilo_por_cotizacion
).

% Comprobar si existe una excepcion aplicable
excepcion_aplicable(Pregunta, Consulta, e01) :-
    excepcion_aprendida(
        e01,
        sum,
        precio_kilo,
        compra_un_kilo_por_cotizacion
    ),
    condicion_excepcion(
        compra_un_kilo_por_cotizacion,
        Pregunta
    ),
    consulta_compatible_excepcion(
        Consulta,
        sum,
        precio_kilo,
        compra_un_kilo_por_cotizacion
    ).

% Excepciones sobre resultados
% Caso base
aplicar_excepciones(_, _, [], []).

% Caso recursivo
aplicar_excepciones(
    Pregunta,
    Consulta,
    [resultado(advertencia, Codigo, _, _)|Resto],
    Resultados
) :-
    excepcion_aplicable(
        Pregunta,
        Consulta,
        Codigo
    ),
    !,
    aplicar_excepciones(
        Pregunta,
        Consulta,
        Resto,
        Resultados
    ).


% Caso recursivo sin excepcion
aplicar_excepciones(
    Pregunta,
    Consulta,
    [Resultado|Resto],
    [Resultado|Resultados]
) :-
    aplicar_excepciones(
        Pregunta,
        Consulta,
        Resto,
        Resultados
    ).
