# zoom-ventanas-hijas Specification

## Purpose

Define el zoom de las ventanas de historia y de consulta (pediátrica, de adulto y de embarazo): el usuario agranda o reduce el tamaño de letra con el teclado y toda la ventana escala en la misma proporción, sin bajar nunca de su tamaño base ni salirse de la pantalla.

## Requirements

### Requirement: Tamaño base como mínimo

Las ventanas de historia y de consulta (pediátrica, de adulto y de embarazo) SHALL tener como tamaño mínimo su tamaño base: letra de 13 px y la geometría que describe la spec de cada ventana. Con el tamaño de letra en 13 px, cada ventana SHALL verse igual que antes de existir el zoom.

#### Scenario: Apertura sin zoom guardado

- **GIVEN** un `config.ini` sin tamaño de letra guardado
- **WHEN** se abre la ventana de historia pediátrica
- **THEN** la ventana mide 1020×608 (el contenido de 1008×561 más la barra de título y los márgenes) y cada control está en las coordenadas de su spec

#### Scenario: Reducir en el tamaño base

- **GIVEN** una ventana hija con letra de 13 px
- **WHEN** el usuario pulsa `Ctrl` + `−`
- **THEN** ni la letra ni la ventana cambian

### Requirement: Botones de zoom en la barra de título

La barra de título de las ventanas de historia y de consulta SHALL mostrar dos botones, ampliar y reducir, a la izquierda del de cerrar, cada uno con una lupa dibujada con un `+` o un `−`. Cada pulsación SHALL aumentar o reducir el tamaño de letra en 1 px, entre 13 px y 26 px. Un botón SHALL estar deshabilitado mientras su acción no pueda cambiar el tamaño de letra. Los botones MUST NOT quitar el foco al campo que lo tiene.

#### Scenario: Ampliar con el botón

- **GIVEN** la historia pediátrica con letra de 13 px en una pantalla donde cabe más grande
- **WHEN** el usuario pulsa el botón de ampliar
- **THEN** la letra pasa a 14 px y la ventana crece

#### Scenario: Reducir con el botón

- **GIVEN** una ventana hija con letra de 15 px
- **WHEN** el usuario pulsa el botón de reducir
- **THEN** la letra pasa a 14 px y la ventana encoge

#### Scenario: Reducir deshabilitado al tamaño base

- **GIVEN** una ventana hija con letra de 13 px
- **WHEN** se muestra su barra de título
- **THEN** el botón de reducir se ve deshabilitado, pulsarlo no cambia nada y el de ampliar sigue habilitado

#### Scenario: Ampliar deshabilitado en el límite de la pantalla

- **GIVEN** un área útil de 1366×728 y la historia pediátrica con letra de 15 px
- **WHEN** se muestra su barra de título
- **THEN** el botón de ampliar se ve deshabilitado y pulsarlo no cambia nada

#### Scenario: Ampliar deshabilitado en el máximo

- **GIVEN** una ventana hija con letra de 26 px
- **WHEN** se muestra su barra de título
- **THEN** el botón de ampliar se ve deshabilitado

#### Scenario: Foco conservado

- **GIVEN** el foco en un campo de texto que contiene `abc`
- **WHEN** el usuario pulsa un botón de zoom
- **THEN** la letra cambia, el campo sigue conteniendo `abc` y conserva el foco

#### Scenario: Lista o calendario abiertos

- **GIVEN** la lista de un desplegable o el calendario abiertos
- **WHEN** el usuario pulsa un botón de zoom
- **THEN** la lista o el calendario se cierran y la letra cambia

#### Scenario: Confirmación abierta

- **GIVEN** la confirmación de borrado abierta
- **WHEN** el usuario pulsa un botón de zoom
- **THEN** la letra y la ventana no cambian, y la confirmación sigue abierta

### Requirement: Avisos de los botones de zoom

Cada botón de zoom SHALL mostrar, al detener el puntero sobre él, un aviso con su nombre en el idioma de la interfaz: `Zoom in` y `Zoom out` en inglés, `Ampliar` y `Reducir` en español, y `Ampliar` y `Reduzir` en portugués.

#### Scenario: Aviso en el idioma activo

- **GIVEN** la interfaz en portugués
- **WHEN** el puntero se detiene sobre el botón de reducir
- **THEN** aparece el aviso `Reduzir`

#### Scenario: Cambio de idioma

- **GIVEN** una ventana hija abierta
- **WHEN** el idioma de la interfaz pasa de inglés a español
- **THEN** los avisos de los botones pasan a `Ampliar` y `Reducir`

### Requirement: Atajos de teclado del zoom

Con una de esas ventanas activa, `Ctrl` + `+` SHALL aumentar el tamaño de letra en 1 px y `Ctrl` + `−` SHALL reducirlo en 1 px, igual que los botones de la barra, y `Ctrl` + `0` SHALL devolverlo a 13 px. El tamaño SHALL quedar entre 13 px y 26 px. SHALL valer el `+` y el `−` del teclado principal y del numérico, y también `Ctrl` + `=`. Los atajos MUST NOT escribir en el campo que tiene el foco ni cambiar los datos del formulario.

#### Scenario: Aumentar

- **GIVEN** la historia pediátrica con letra de 13 px en una pantalla donde cabe más grande
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra pasa a 14 px y la ventana crece

#### Scenario: Reducir

- **GIVEN** una ventana hija con letra de 15 px
- **WHEN** el usuario pulsa `Ctrl` + `−`
- **THEN** la letra pasa a 14 px y la ventana encoge

#### Scenario: Restablecer

- **GIVEN** una ventana hija con letra de 17 px
- **WHEN** el usuario pulsa `Ctrl` + `0`
- **THEN** la letra vuelve a 13 px y la ventana a su tamaño base

#### Scenario: Máximo

- **GIVEN** una ventana hija con letra de 26 px
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** ni la letra ni la ventana cambian

#### Scenario: Foco en un campo de texto

- **GIVEN** el foco en un campo de texto que contiene `abc`
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra aumenta, el campo sigue conteniendo `abc` y conserva el foco

#### Scenario: Teclado numérico

- **WHEN** el usuario pulsa `Ctrl` con el `+` o el `−` del teclado numérico
- **THEN** la letra aumenta o se reduce igual que con las teclas del teclado principal

### Requirement: Atajos sin efecto con un elemento emergente abierto

Mientras la ventana muestra un diálogo de mensaje o de confirmación, la lista de un desplegable o el calendario, los atajos de zoom MUST NOT cambiar el tamaño de letra.

#### Scenario: Confirmación abierta

- **GIVEN** la confirmación de borrado abierta en una ventana hija
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra y la ventana no cambian, y la confirmación sigue abierta

#### Scenario: Lista de un desplegable abierta

- **GIVEN** la lista de un desplegable abierta
- **WHEN** el usuario pulsa `Ctrl` + `−`
- **THEN** la letra y la ventana no cambian

### Requirement: Escalado uniforme de la ventana

Al cambiar el tamaño de letra, toda la ventana SHALL escalar por el mismo factor, el tamaño de letra dividido entre 13: la barra de título, los grupos, los campos, las casillas, las pestañas, la lista de consultas, los botones y las imágenes. El ancho y el alto de la ventana SHALL ser los del tamaño base por ese factor, redondeados hacia arriba al píxel. Las posiciones y los tamaños relativos de los controles MUST NOT cambiar.

#### Scenario: Tamaño de la ventana

- **GIVEN** la historia pediátrica, de 1020×608 a su tamaño base
- **WHEN** la letra pasa a 15 px
- **THEN** la ventana mide 1177×702

#### Scenario: Posiciones relativas

- **WHEN** la letra de una ventana hija pasa a 15 px
- **THEN** cada control, la barra de título incluida, queda en su posición del tamaño base multiplicada por 15/13 y mide su tamaño base multiplicado por 15/13

#### Scenario: Estado conservado

- **GIVEN** una consulta con valores escritos y sin grabar, una pestaña elegida y el foco en un campo
- **WHEN** cambia el tamaño de letra
- **THEN** los valores, la pestaña y el foco se conservan

### Requirement: Textos enteros con zoom

Un texto que se lee entero al tamaño base SHALL leerse entero con cualquier tamaño de letra, en inglés, español y portugués. Una prueba automática SHALL comprobarlo en las seis ventanas con un tamaño de letra mayor que el base.

#### Scenario: Textos enteros con letra mayor

- **GIVEN** cada una de las seis ventanas con letra de 17 px, en inglés, español o portugués
- **WHEN** la prueba recorre sus textos, en todas sus pestañas
- **THEN** ninguno queda cortado, fuera de su grupo ni debajo de otro control

### Requirement: Nitidez con zoom

Con zoom, los textos, los símbolos dibujados (marca de casilla, flecha de desplegable, icono del calendario) y las imágenes (logo de la barra de título, diagrama corporal de la consulta de adulto) SHALL dibujarse a la resolución con la que se muestran. MUST NOT mostrarse como la ampliación de su imagen a tamaño base. Al tamaño base, la flecha y el icono del calendario SHALL conservar su forma y su tamaño actuales.

#### Scenario: Diagrama corporal

- **GIVEN** la consulta de adulto con letra de 20 px
- **WHEN** se muestra el diagrama corporal
- **THEN** su imagen se genera con el tamaño en píxeles con el que se ve, no con el del tamaño base

#### Scenario: Símbolos

- **GIVEN** una ventana hija con letra de 20 px
- **WHEN** se muestran un desplegable, un campo de fecha y una casilla marcada
- **THEN** la flecha, el icono del calendario y la marca tienen los bordes definidos, sin el desenfoque de una imagen ampliada

#### Scenario: Símbolos al tamaño base

- **GIVEN** la ventana principal o una ventana hija con letra de 13 px
- **WHEN** se muestran un desplegable y un campo de fecha
- **THEN** la flecha es el triángulo de 7×4 px y el icono del calendario la página de 16 px con cabecera y dos anillas, en el color del tema

### Requirement: Elementos emergentes con el zoom de su ventana

Los diálogos de mensaje y de confirmación, las listas de los desplegables, el calendario y los avisos de los botones de la barra SHALL mostrarse con el mismo factor que su ventana y enteros dentro de ella. La lista SHALL tener el ancho de su desplegable y quedar pegada a él, debajo si cabe y encima si no; el calendario SHALL quedar pegado a su campo de fecha con la misma regla. Los diálogos SHALL quedar centrados en la ventana y los avisos, debajo de su botón.

#### Scenario: Lista debajo de su desplegable

- **GIVEN** una ventana hija con letra de 17 px y un desplegable con sitio debajo
- **WHEN** se abre su lista
- **THEN** la lista empieza en el borde inferior del desplegable, tiene su mismo ancho y su letra es la de la ventana

#### Scenario: Lista sin sitio debajo

- **GIVEN** una ventana hija con letra de 17 px y un desplegable junto al borde inferior
- **WHEN** se abre su lista
- **THEN** la lista termina en el borde superior del desplegable, sin separarse de él, y queda entera dentro de la ventana

#### Scenario: Calendario

- **GIVEN** una ventana hija con letra de 17 px
- **WHEN** se pulsa el botón de un campo de fecha
- **THEN** el calendario aparece pegado al campo, con la letra de la ventana y entero dentro de ella

#### Scenario: Diálogo centrado

- **GIVEN** una ventana hija con letra de 17 px
- **WHEN** se pide borrar la historia o la consulta
- **THEN** la confirmación aparece centrada en la ventana, con la letra de la ventana

#### Scenario: Aviso de un botón de la barra

- **GIVEN** una ventana hija con letra de 17 px
- **WHEN** el puntero se detiene sobre el botón de ampliar, el de reducir o el de cerrar
- **THEN** el aviso aparece debajo del botón, centrado con él, con la letra de la ventana y entero dentro de ella

### Requirement: Límite del área útil de la pantalla

La ventana MUST NOT superar el área útil de su pantalla, la que deja libre la barra de tareas. Cada ventana SHALL mostrarse con el mayor tamaño de letra que, sin pasar del elegido por el usuario, la deja entera en esa área; así, una ventana más baja puede mostrar una letra mayor que otra más alta. Si ni el tamaño base cabe, la ventana SHALL mostrarse a su tamaño base. MUST NOT aparecer barras de desplazamiento.

#### Scenario: Aumentar hasta el límite

- **GIVEN** un área útil de 1366×728 y la historia pediátrica con letra de 15 px (1177×702)
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra y la ventana no cambian, porque con 16 px la ventana mediría 749 px de alto

#### Scenario: Ventana más baja, letra mayor

- **GIVEN** un área útil de 1366×728 y un tamaño de letra elegido de 17 px
- **WHEN** se abre la historia de adulto y, después, la historia pediátrica
- **THEN** la de adulto se muestra con 17 px (1334×563) y la pediátrica con 15 px (1177×702)

#### Scenario: Reducir desde un tamaño limitado

- **GIVEN** un tamaño elegido de 17 px y la historia pediátrica mostrada con 15 px por el límite de la pantalla
- **WHEN** el usuario pulsa `Ctrl` + `−`
- **THEN** la ventana pasa a 14 px y el tamaño elegido queda en 14 px

#### Scenario: Pantalla menor que el tamaño base

- **GIVEN** un área útil de 1024×560
- **WHEN** se abre la historia pediátrica
- **THEN** se muestra a su tamaño base, 1020×608, con letra de 13 px

#### Scenario: Área útil que se reduce

- **GIVEN** una ventana hija abierta con letra de 17 px
- **WHEN** el área útil de su pantalla pasa a ser menor, por un cambio de resolución o de pantalla
- **THEN** la ventana pasa al mayor tamaño de letra que cabe en la nueva área

### Requirement: Colocación de la ventana

La primera vez que se muestra, la ventana SHALL quedar centrada sobre la ventana principal; después SHALL abrirse donde quedó. Cada vez que cambia el tamaño de letra con el que se muestra, SHALL volver a centrarse sobre la principal con su nuevo tamaño, aunque el usuario la hubiera arrastrado; si el cambio ocurre con la ventana cerrada, SHALL centrarse al abrirse. La ventana SHALL desplazarse lo justo para quedar siempre entera dentro del área útil de la pantalla.

#### Scenario: Primera apertura centrada

- **WHEN** se abre una ventana hija por primera vez desde el arranque, con cualquier tamaño de letra
- **THEN** su centro coincide con el de la ventana principal

#### Scenario: Zoom tras arrastrar la ventana

- **GIVEN** una ventana hija que el usuario ha arrastrado a una esquina de la pantalla
- **WHEN** el usuario amplía o reduce la letra, con un botón o con el teclado
- **THEN** la ventana queda centrada sobre la principal, con su nuevo tamaño

#### Scenario: Arrastrar después del zoom

- **GIVEN** una ventana hija recentrada por un cambio de zoom
- **WHEN** el usuario la arrastra, la cierra y la vuelve a abrir sin cambiar el zoom
- **THEN** la ventana aparece donde la dejó

#### Scenario: Zoom sin efecto

- **GIVEN** una ventana hija arrastrada, con el tamaño de letra en su límite
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la ventana no cambia de tamaño ni se mueve

#### Scenario: Zoom cambiado desde la otra ventana

- **GIVEN** la ventana de consultas arrastrada a una esquina y cerrada
- **WHEN** el usuario cambia el zoom en una ventana de historia y después abre una consulta
- **THEN** la ventana de consultas aparece centrada sobre la principal

#### Scenario: Posición que ya no cabe

- **GIVEN** la historia de adulto arrastrada junto al borde inferior de la pantalla y cerrada
- **WHEN** se abre la historia pediátrica, más alta, sin cambiar el zoom
- **THEN** la ventana aparece desplazada hacia arriba lo justo para quedar entera dentro del área útil

#### Scenario: Principal junto a un borde

- **GIVEN** la ventana principal junto al borde derecho de la pantalla
- **WHEN** una ventana hija se centra sobre ella y no cabría entera
- **THEN** la ventana hija se desplaza a la izquierda lo justo para quedar entera dentro del área útil

### Requirement: Tamaño de letra recordado

El tamaño de letra elegido SHALL ser uno solo para las siete pantallas (la ventana principal y las seis ventanas de historia y de consulta) y SHALL guardarse en `config.ini`, en la clave `pixeles` de la sección `letra`, cada vez que cambia desde cualquiera de ellas. SHALL conservarse al cerrar las ventanas y al reiniciar la aplicación. Sin esa clave, o con un valor que no sea un número entero, el tamaño SHALL ser 13; un valor fuera de 13–26 SHALL ajustarse al extremo más cercano. Las demás claves de `config.ini` MUST NOT cambiar.

#### Scenario: De una ventana a otra

- **GIVEN** la ventana principal o la historia pediátrica con la letra subida a 15 px
- **WHEN** se abre la consulta de adulto o se vuelve a la ventana principal
- **THEN** todas muestran 15 px (dentro del límite de su pantalla)

#### Scenario: Tras reiniciar

- **GIVEN** un tamaño de letra elegido de 15 px
- **WHEN** se cierra la aplicación y se vuelve a arrancar
- **THEN** `config.ini` contiene `pixeles=15` en la sección `letra`, y tanto la ventana principal como las ventanas hijas se abren con 15 px (dentro del límite de su pantalla)

#### Scenario: config.ini anterior

- **GIVEN** un `config.ini` de una versión anterior, sin la sección `letra`
- **WHEN** arranca la aplicación y se abre una ventana hija
- **THEN** se muestra con 13 px y las secciones `database`, `idioma`, `tema` y `ventana` conservan sus valores

#### Scenario: Valor no válido

- **GIVEN** un `config.ini` con `pixeles=grande` en la sección `letra`
- **WHEN** se abre una ventana hija
- **THEN** se muestra con 13 px

#### Scenario: Valor fuera de rango

- **GIVEN** un `config.ini` con `pixeles=40` o `pixeles=5` en la sección `letra`
- **WHEN** se abre una ventana hija en una pantalla donde cabe
- **THEN** se muestra con 26 px o con 13 px, respectivamente

### Requirement: Pantallas sin zoom

El zoom MUST NOT cambiar la pantalla de inicio (`SplashWindow`), la ventana de error de arranque (`StartupError`) ni el selector de ficheros de foto (`PhotoDialog`), sea cual sea el tamaño de letra guardado.

#### Scenario: Pantalla de inicio y error de arranque con zoom guardado

- **GIVEN** un tamaño de letra guardado de 20 px
- **WHEN** arranca la aplicación o se muestra un error de base de datos al arrancar
- **THEN** la pantalla de inicio y la ventana de error de arranque mantienen su tamaño base con letra de 13 px
