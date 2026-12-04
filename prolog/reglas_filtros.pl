% REGLAS SEMANTICAS PARA FILTROS SQL

:- encoding(utf8).

:- ensure_loaded('conocimiento.pl').
:- ensure_loaded('valores_dataset.pl').
:- ensure_loaded('contexto.pl').

% Para textos que sean similares
valor_similar(
    Tabla,
    Columna,
    Valor,
    Sugerencia
) :-
    atom(Valor),
    valor_registrado(
        Tabla,
        Columna,
        Sugerencia
    ),
    atom(Sugerencia),
    Valor \== Sugerencia,
    downcase_atom(Valor, Normalizado1),
    downcase_atom(
        Sugerencia,
        Normalizado2
    ),
    Normalizado1 == Normalizado2.

% Detectar valores que pertenecen a otras columnas
valor_en_otra_columna(
    Tabla,
    Columna,
    Valor,
    OtraColumna
) :-
    valor_registrado(
        Tabla,
        OtraColumna,
        Valor
    ),

    Columna \== OtraColumna.

% Reglas de igualdad

% Caso 1: columna fuera del catálogo
revisar_valor(_, Columna, _, []) :-
    \+ columna_catalogo(Columna),
    !.

% Caso 2: valor registrado correctamente
revisar_valor(Tabla,Columna,Valor,[]) :-
    valor_registrado(Tabla,Columna,Valor),
    !.

% Caso 3: diferencia de mayúsculas y minúsculas
revisar_valor(
    Tabla,
    Columna,
    Valor,
    [
        resultado(
            advertencia,
            e07,
            Descripcion,
            Sugerencia
        )
    ]
) :-
    valor_similar(
        Tabla,
        Columna,
        Valor,
        ValorCorrecto
    ),
    !,
    format(
        atom(Descripcion),
        'El valor ~q no coincide exactamente con los valores de ~w.',
        [Valor, Columna]
    ),
    format(
        atom(Sugerencia),
        'Considere utilizar el valor registrado ~q.',
        [ValorCorrecto]
    ).

% Caso 4: valor encontrado en otra columna
revisar_valor(
    Tabla,
    Columna,
    Valor,
    [
        resultado(
            advertencia,
            e06,
            Descripcion,
            Sugerencia
        )
    ]
) :-
    valor_en_otra_columna(
        Tabla,
        Columna,
        Valor,
        OtraColumna
    ),

    !,

    format(
        atom(Descripcion),
        'El valor ~q no esta registrado en la columna ~w.',
        [Valor, Columna]
    ),

    format(
        atom(Sugerencia),
        'El valor aparece en la columna ~w. Verifique si corresponde utilizarla.',
        [OtraColumna]
    ).

% Caso 5: valor no encontrado
revisar_valor(
    _,
    Columna,
    Valor,
    [
        resultado(
            advertencia,
            e06,
            Descripcion,
            Sugerencia
        )
    ]
) :-
    format(
        atom(Descripcion),
        'El valor ~q no esta registrado en la columna ~w.',
        [Valor, Columna]
    ),

    format(
        atom(Sugerencia),
        'Revise los valores disponibles para la columna ~w.',
        [Columna]
    ).


% Normalizar los caracteres
minuscula_ascii(Caracter, Minuscula) :-
    char_code(Caracter, Codigo),
    Codigo >= 65,
    Codigo =< 90,
    !,
    NuevoCodigo is Codigo + 32,
    char_code(Minuscula, NuevoCodigo).

minuscula_ascii(Caracter, Caracter).

% Predicado para consultas LIKE
coincide_like(Patron, Texto) :-
    atom(Patron),
    atom(Texto),
    atom_chars(Patron, CaracteresPatron),
    atom_chars(Texto, CaracteresTexto),
    maplist(
        minuscula_ascii,
        CaracteresPatron,
        PatronNormalizado
    ),
    maplist(
        minuscula_ascii,
        CaracteresTexto,
        TextoNormalizado
    ),
    coincide_patron(
        PatronNormalizado,
        TextoNormalizado
    ).

% Caso base
coincide_patron([], []).


% Interpretar %
% El porcentaje puede representar cero caracteres.
coincide_patron(['%'|Resto], Texto) :-
    coincide_patron(Resto, Texto).

% El porcentaje puede consumir un caracter
% y continuar consumiendo otros.

coincide_patron(['%'|Resto], [_|Texto]) :-
    coincide_patron(['%'|Resto], Texto).

% Interpretar el símbolo _
coincide_patron(['_'|Resto], [_|Texto]) :-
    coincide_patron(Resto, Texto).

% Interpretar caracteres normales
coincide_patron([C|Resto], [C|Texto]) :-
    C \== '%',
    C \== '_',
    coincide_patron(Resto, Texto).


% Buscar coincidencias
valor_coincidente(Tabla,Columna,Patron,Valor) :-
    valor_registrado(Tabla,Columna,Valor),
    atom(Valor),
    coincide_like(Patron, Valor).

% Consultar todos los productos que coinciden
setof(
    Producto,
    valor_coincidente(
        precios,
        nombre_producto,
        'Papa %',
        Producto
    ),
    R
).


% Revisar un patron
revisar_like(_, Columna, _, []) :-
    \+ columna_catalogo(Columna),
    !.

revisar_like(Tabla,Columna,Patron,[]) :-
    valor_coincidente(Tabla,Columna,Patron,_),
    !.

revisar_like(
    _,
    Columna,
    Patron,
    [
        resultado(
            advertencia,
            e06,
            Descripcion,
            Sugerencia
        )
    ]
) :-
    format(
        atom(Descripcion),
        'El patron ~q no coincide con los valores registrados en ~w.',
        [Patron, Columna]
    ),
    format(
        atom(Sugerencia),
        'Revise el patron LIKE o consulte los valores disponibles de ~w.',
        [Columna]
    ).


% Detectar relaciones incompatibles entre filtros
% Definir las relaciones que conocemos
relacion_catalogo(
    canton,
    provincia,
    canton_provincia
).

relacion_catalogo(
    nombre_mercado,
    canton,
    mercado_canton
).

relacion_catalogo(
    nombre_producto,
    categoria_producto,
    producto_categoria
).

relacion_catalogo(
    nombre_producto,
    unidad_equivalencia,
    producto_presentacion
).

% Comprobar una relación dinámicamente
relacion_registrada(
    Columna1,
    Valor1,
    Columna2,
    Valor2
) :-
    relacion_catalogo(
        Columna1,
        Columna2,
        Predicado
    ),
    call(
        Predicado,
        Valor1,
        Valor2
    ).

% Detectar relaciones no registradas
advertencia_relacion(
    precios,
    Condicion,
    resultado(
        advertencia,
        e06,
        Descripcion,
        Sugerencia
    )
) :-
    relacion_catalogo(
        Columna1,
        Columna2,
        _
    ),
    valor_restringido(
        Condicion,
        Columna1,
        Valor1
    ),
    valor_restringido(
        Condicion,
        Columna2,
        Valor2
    ),
    valor_registrado(
        precios,
        Columna1,
        Valor1
    ),
    valor_registrado(
        precios,
        Columna2,
        Valor2
    ),
    \+ relacion_registrada(
        Columna1,
        Valor1,
        Columna2,
        Valor2
    ),
    format(
        atom(Descripcion),
        'La combinacion ~w = ~q y ~w = ~q no esta registrada.',
        [Columna1, Valor1, Columna2, Valor2]
    ),
    format(
        atom(Sugerencia),
        'Verifique la relacion entre ~w y ~w.',
        [Columna1, Columna2]
    ).


revisar_relaciones_filtros(
    Tabla,
    Condicion,
    Resultados
) :-
    findall(
        Resultado,
        advertencia_relacion(
            Tabla,
            Condicion,
            Resultado
        ),
        Resultados
    ).

% Filtros individuales
% Igualdad entre columna y texto.

revisar_filtro(
    Tabla,
    igual,
    columna(Columna),
    texto(Valor),
    Resultados
) :-
    !,

    revisar_valor(
        Tabla,
        Columna,
        Valor,
        Resultados
    ).


% Igualdad entre columna y numero.

revisar_filtro(
    Tabla,
    igual,
    columna(Columna),
    numero(Valor),
    Resultados
) :-
    !,

    revisar_valor(
        Tabla,
        Columna,
        Valor,
        Resultados
    ).


% Igualdad con operandos invertidos.
revisar_filtro(
    Tabla,
    igual,
    texto(Valor),
    columna(Columna),
    Resultados
) :-
    !,
    revisar_valor(
        Tabla,
        Columna,
        Valor,
        Resultados
    ).


revisar_filtro(
    Tabla,
    igual,
    numero(Valor),
    columna(Columna),
    Resultados
) :-
    !,
    revisar_valor(
        Tabla,
        Columna,
        Valor,
        Resultados
    ).


% Comparacion LIKE sobre columnas textuales.
revisar_filtro(
    Tabla,
    like,
    columna(Columna),
    texto(Patron),
    Resultados
) :-
    columna(Tabla, Columna, text, _),
    !,
    revisar_like(
        Tabla,
        Columna,
        Patron,
        Resultados
    ).


% Otros tipos de filtros.
revisar_filtro(_, _, _, _, []).
