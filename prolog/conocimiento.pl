% BASE DE CONOCIMIENTO DEL DATASET MAG

:- encoding(utf8).

% tabla(Nombre).
% Nombre de la tabla utilizada en la base de datos
tabla(precios).

% --------------------------------------------------------------------------------------

% columna(Tabla, Nombre, TipoSQLite, TipoSemantico).
% Usamos 4 argumentos para poder diferenciar dos columnas que tengan el mismo tipo pero significados diferentes

columna(precios, fecha_toma, text, fecha_observacion).
columna(precios, fecha_registro, text, fecha_registro).
columna(precios, codigo_provincia, integer, identificador).
columna(precios, provincia, text, ubicacion).
columna(precios, codigo_canton, integer, identificador).
columna(precios, canton, text, ubicacion).
columna(precios, nombre_mercado, text, mercado).
columna(precios, categoria_producto, text, categoria).
columna(precios, nombre_producto, text, producto).
columna(precios, unidad_medida_presentacion, text, unidad_medida).
columna(precios, cantidad, real, peso_presentacion).
columna(precios, unidad_equivalencia, text, presentacion).
columna(precios, precio_presentacion, real, precio_presentacion).
columna(precios, precio_kilo, real, precio_unitario).

% --------------------------------------------------------------------------------------



% dominio(TipoSemantico, Dominio).
% Con la finalidad de conocer a qu� dominio pertenece una columna

dominio(fecha_observacion, temporal).
dominio(fecha_registro, temporal).

dominio(identificador, identificacion).

dominio(ubicacion, categorico).
dominio(mercado, categorico).
dominio(categoria, categorico).
dominio(producto, categorico).
dominio(unidad_medida, categorico).
dominio(presentacion, categorico).

dominio(peso_presentacion, peso).

dominio(precio_presentacion, monetario).
dominio(precio_unitario, monetario).


% Operaciones que se utilizar�n en las consultas

% Operaciones de agregacion.
agregacion(sum).
agregacion(avg).
agregacion(min).
agregacion(max).
agregacion(count).


% Operaciones aritmeticas.
aritmetica(sum).
aritmetica(avg).
aritmetica(suma).
aritmetica(resta).
aritmetica(multiplicacion).
aritmetica(division).


% Operaciones de comparacion.
comparacion(igual).
comparacion(diferente).
comparacion(mayor).
comparacion(menor).
comparacion(mayor_igual).
comparacion(menor_igual).


% Relaciones semanticas de los dominios
% relacionado_con(Columna1, Columna2).

% Geograficos
relacionado_con(codigo_provincia, provincia).
relacionado_con(codigo_canton, canton).

% Productos
relacionado_con(nombre_producto, categoria_producto).

% Unidades de medida
relacionado_con(cantidad, unidad_medida_presentacion).
relacionado_con(cantidad, unidad_equivalencia).
relacionado_con(precio_presentacion, cantidad).
relacionado_con(precio_presentacion, unidad_equivalencia).

% Precios
relacionado_con(precio_kilo, precio_presentacion).


% Predicados para las consultas

% Recuperar el tipo semantico de una columna
tipo_semantico(Tabla, Columna, Tipo):- columna(Tabla, Columna, _, Tipo).

% Recuperar el dominio de una columna
dominio_columna(Tabla, Columna, Dominio) :-
    tipo_semantico(Tabla, Columna, Tipo),
    dominio(Tipo, Dominio).

% Determinar si una columna es num�rica
tipo_numerico(integer).
tipo_numerico(real).

columna_numerica(Tabla, Columna) :-
    columna(Tabla, Columna, Tipo, _),
    tipo_numerico(Tipo).


% Tipos semanticos relacionados con precios.
tipo_precio(precio_unitario).
tipo_precio(precio_presentacion).

% Determinar si una columna representa un precio.
columna_precio(Tabla, Columna) :-
    tipo_semantico(Tabla, Columna, Tipo),
    tipo_precio(Tipo).


% Dominios que no pueden ser compararse directamente
% incompatibles(Dominio1, Dominio2).

incompatibles(identificacion, temporal).
incompatibles(identificacion, monetario).
incompatibles(identificacion, peso).

incompatibles(temporal, monetario).
incompatibles(temporal, peso).

incompatibles(monetario, peso).

% En a�adimos reglas en caso de que se consulte los dominios en sentido
% contrario
dominios_incompatibles(D1, D2) :- incompatibles(D1, D2).
dominios_incompatibles(D1, D2) :- incompatibles(D2, D1).


% Operaciones sensibles a diferencias de presentacion.
operacion_presentacion(avg).
operacion_presentacion(min).
operacion_presentacion(max).


% Caracteristicas necesarias para comparar
% precios por presentacion.
caracteristica_presentacion(nombre_producto).
caracteristica_presentacion(unidad_equivalencia).
caracteristica_presentacion(cantidad).


% Columnas cuyos valores se encuentran
% representados en la base de conocimiento.

columna_catalogo(codigo_provincia).
columna_catalogo(provincia).
columna_catalogo(codigo_canton).
columna_catalogo(canton).
columna_catalogo(nombre_mercado).
columna_catalogo(categoria_producto).
columna_catalogo(nombre_producto).
columna_catalogo(unidad_medida_presentacion).
columna_catalogo(unidad_equivalencia).
