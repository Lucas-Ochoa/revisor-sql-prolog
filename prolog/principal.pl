% PUNTO DE ENTRADA DEL REVISOR SEMANTICO SQL

:- encoding(utf8).

:- ensure_loaded('analizador_semantico.pl').
:- ensure_loaded('aprendizaje.pl').


% Determinar el estado general de una revision.
clasificar_resultados([], correcta).

clasificar_resultados(Resultados, incorrecta) :-
    member(
        resultado(error, _, _, _),
        Resultados
    ),
    !.

clasificar_resultados(Resultados, advertencia) :-
    member(
        resultado(advertencia, _, _, _),
        Resultados
    ),
    !.


% evaluar_consulta(Pregunta, SQL, Estado, Resultados).
evaluar_consulta(
    Pregunta,
    SQL,
    Estado,
    Resultados
) :-
    (
        once(analizar_sql(SQL, _))
        ->
        once(revisar_sql(
            Pregunta,
            SQL,
            Resultados
        )),
        clasificar_resultados(
            Resultados,
            Estado
        )
        ;
        Estado = no_soportada,
        Resultados = []
    ).

% evaluar_consulta(SQL, Estado, Resultados).

evaluar_consulta(
    SQL,
    Estado,
    Resultados
) :-
    (
        once(analizar_sql(SQL, _))
        ->
        once(revisar_sql(SQL, Resultados)),
        clasificar_resultados(
            Resultados,
            Estado
        )
        ;
        Estado = no_soportada,
        Resultados = []
    ).


% Contar resultados de acuerdo con su nivel.

contar_resultados(
    Nivel,
    Resultados,
    Cantidad
) :-
    findall(
        Codigo,
        member(
            resultado(Nivel, Codigo, _, _),
            Resultados
        ),
        Lista
    ),
    length(Lista, Cantidad).


% Obtener el resumen de una revision.

resumen_resultados(
    Resultados,
    resumen(Errores, Advertencias)
) :-
    contar_resultados(
        error,
        Resultados,
        Errores
    ),
    contar_resultados(
        advertencia,
        Resultados,
        Advertencias
    ).


% Generar un informe completo de la consulta.

generar_informe(
    Pregunta,
    SQL,
    informe(
        Estado,
        Errores,
        Advertencias,
        Resultados
    )
) :-
    evaluar_consulta(
        Pregunta,
        SQL,
        Estado,
        Resultados
    ),
    resumen_resultados(
        Resultados,
        resumen(Errores, Advertencias)
    ).
