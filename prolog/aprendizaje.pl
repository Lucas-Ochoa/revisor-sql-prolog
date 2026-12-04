% ADMINISTRACION DEL APRENDIZAJE

:- encoding(utf8).

:- ensure_loaded('conocimiento.pl').

:- dynamic patron_aprendido/2.
:- dynamic excepcion_aprendida/4.
:- dynamic ruta_conocimiento_aprendido/1.

% Para que pueda encontrar el archivo evitando una ruta fija
:- prolog_load_context(directory, Directorio),
   directory_file_path(
       Directorio,
       'conocimiento_aprendido.pl',
       Ruta
   ),
   retractall(ruta_conocimiento_aprendido(_)),
   assertz(ruta_conocimiento_aprendido(Ruta)).


intencion_valida(promedio).
intencion_valida(maximo).
intencion_valida(minimo).
intencion_valida(conteo).
intencion_valida(suma).
intencion_valida(volumen_vendido).
intencion_valida(peso_presentaciones).
intencion_valida(costo_compra).
intencion_valida(identificadores).
intencion_valida(diferencia).

%Guardar conocimiento
guardar_conocimiento :-
    ruta_conocimiento_aprendido(Ruta),
    setup_call_cleanup(
        open(Ruta, write, Archivo, [encoding(utf8)]),
        escribir_conocimiento(Archivo),
        close(Archivo)
    ).

% Escribir los hechos
escribir_conocimiento(Archivo) :-
    format(
        Archivo,
        '% BASE DE CONOCIMIENTO APRENDIDO~n~n',
        []
    ),
    format(
        Archivo,
        ':- encoding(utf8).~n~n',
        []
    ),
    forall(
        patron_aprendido(Intencion, Patron),
        escribir_hecho(
            Archivo,
            patron_aprendido(Intencion, Patron)
        )
    ),
    forall(
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        ),
        escribir_hecho(
            Archivo,
            excepcion_aprendida(
                Codigo,
                Operacion,
                Columna,
                Condicion
            )
        )
    ).

escribir_hecho(Archivo, Hecho) :-
    write_term(
        Archivo,
        Hecho,
        [
            quoted(true),
            fullstop(true),
            nl(true)
        ]
    ).

% Cargar el conocimiento
cargar_conocimiento :-
    ruta_conocimiento_aprendido(Ruta),
    (
        exists_file(Ruta)
    ->
        setup_call_cleanup(
            open(Ruta, read, Archivo, [encoding(utf8)]),
            (
                retractall(patron_aprendido(_, _)),
                retractall(excepcion_aprendida(_, _, _, _)),
                leer_conocimiento(Archivo)
            ),
            close(Archivo)
        )
    ;
        true
    ).


% Leer los hechos recursivamente
leer_conocimiento(Archivo) :-
    read_term(Archivo, Termino, []),
    procesar_termino_leido(
        Termino,
        Archivo
    ).

% Caso base
procesar_termino_leido(end_of_file, _) :-
    !.

% Caso recursivo
procesar_termino_leido(Termino, Archivo) :-
    incorporar_conocimiento(Termino),
    leer_conocimiento(Archivo).


% Incorporar solo conocimientos permitidos
incorporar_conocimiento(
    patron_aprendido(Intencion, Patron)
) :-
    ground(patron_aprendido(Intencion, Patron)),
    intencion_valida(Intencion),
    patron_valido(Patron),
    !,
    (
        patron_aprendido(Intencion, Patron)
    ->
        true
    ;
        assertz(
            patron_aprendido(Intencion, Patron)
        )
    ).

% Excepciones
incorporar_conocimiento(
    excepcion_aprendida(
        Codigo,
        Operacion,
        Columna,
        Condicion
    )
) :-
    ground(
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        )
    ),
    excepcion_permitida(
        Codigo,
        Operacion,
        Columna,
        Condicion
    ),

    !,

    (
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        )
    ->
        true
    ;
        assertz(
            excepcion_aprendida(
                Codigo,
                Operacion,
                Columna,
                Condicion
            )
        )
    ).

incorporar_conocimiento(_).

% Validar un patron
patron_valido(Patron) :-
    is_list(Patron),
    Patron \= [],
    maplist(atom, Patron).


% Aprender un patron nuevo
aprender_patron(Intencion, Expresion) :-
    intencion_valida(Intencion),
    normalizar_pregunta(
        Expresion,
        Patron
    ),
    patron_valido(Patron),
    (
        patron_aprendido(Intencion, Patron)
    ->
        true
    ;
        assertz(
            patron_aprendido(Intencion, Patron)
        ),
        guardar_conocimiento
    ).

% Definir excepciones
excepcion_permitida(
    e01,
    sum,
    precio_kilo,
    compra_un_kilo_por_cotizacion
).

% Aprender una excepcion
aprender_excepcion(
    Codigo,
    Operacion,
    Columna,
    Condicion
) :-
    ground(
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        )
    ),
    excepcion_permitida(
        Codigo,
        Operacion,
        Columna,
        Condicion
    ),
    (
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        )
    ->
        true
    ;
        assertz(
            excepcion_aprendida(
                Codigo,
                Operacion,
                Columna,
                Condicion
            )
        ),
        guardar_conocimiento
    ).

    % Eliminar un patron aprendido
olvidar_patron(Intencion, Expresion) :-
    intencion_valida(Intencion),
    normalizar_pregunta(
        Expresion,
        Patron
    ),
    retract(
        patron_aprendido(
            Intencion,
            Patron
        )
    ),
    !,
    guardar_conocimiento.

% Eliminar una excepcion
olvidar_excepcion(
    Codigo,
    Operacion,
    Columna,
    Condicion
) :-
    ground(
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        )
    ),
    retract(
        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        )
    ),
    !,
    guardar_conocimiento.

% Eliminar todo el conocimiento aprendido
reiniciar_aprendizaje :-
    retractall(
        patron_aprendido(_, _)
    ),
    retractall(
        excepcion_aprendida(_, _, _, _)
    ),
    guardar_conocimiento.

% Consultar aprendidos
obtener_patrones_aprendidos(Patrones) :-
    findall(
        patron(Intencion, Patron),

        patron_aprendido(
            Intencion,
            Patron
        ),

        Patrones
    ).
obtener_excepciones_aprendidas(Excepciones) :-
    findall(
        excepcion(
            Codigo,
            Operacion,
            Columna,
            Condicion
        ),

        excepcion_aprendida(
            Codigo,
            Operacion,
            Columna,
            Condicion
        ),

        Excepciones
    ).


% Mostrar todos los conocimientos aprendidos.
mostrar_aprendizaje :-
    listing(patron_aprendido/2),
    listing(excepcion_aprendida/4).

:- initialization(cargar_conocimiento).

