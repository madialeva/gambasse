# zoom-ventana-principal Specification

## Purpose

Define el zoom de la ventana principal de pacientes por tamaño de letra (13–26 px, compartido con las ventanas de historia y de consulta): el usuario amplía o reduce la interfaz con los botones de la barra de título o con el teclado, todo el contenido escala uniformemente sobre su layout elástico, sin bajar nunca de su mínimo escalado ni superar el área útil de la pantalla.

## Requirements

### Requirement: Tamaño mínimo base y escalado

La ventana principal SHALL tener como tamaño mínimo base `1008×561` con letra de 13 px. Con un tamaño de letra `L` entre 13 px y 26 px, su tamaño mínimo SHALL ser `1008×561` escalado por `L / 13` redondeado hacia arriba al píxel. Los límites de la ventana y el redimensionado manual por los bordes (`ResizeHandles`) MUST impedir bajar de ese mínimo.

#### Scenario: Mínimo al tamaño base

- **GIVEN** la ventana principal en modo ventana normal con letra de 13 px
- **WHEN** el usuario intenta reducirla arrastrando un borde o una esquina
- **THEN** la ventana no baja de `1008×561` y conserva el mismo aspecto que sin zoom

#### Scenario: Mínimo con letra ampliada

- **GIVEN** la ventana principal en modo ventana normal con letra de 15 px (mínimo escalado `1164×648`)
- **WHEN** el usuario intenta reducirla arrastrando un borde o una esquina
- **THEN** la ventana no baja de `1164×648` y `minimumSize` vale `1164×648`

#### Scenario: Reducir en el tamaño base

- **GIVEN** la ventana principal con letra de 13 px
- **WHEN** el usuario pulsa `Ctrl` + `−`
- **THEN** ni la letra ni la ventana cambian

### Requirement: Botones de zoom en la barra de título de la ventana principal

La barra de título de la ventana principal SHALL mostrar los dos botones de lupa (reducir y ampliar) a la izquierda de minimizar, maximizar/restaurar y cerrar. Cada pulsación SHALL cambiar el tamaño de letra compartido (`letra/pixeles`) en 1 px entre 13 px y 26 px. Cada botón SHALL deshabilitarse cuando no pueda cambiar el tamaño mostrado y MUST NOT quitar el foco al control activo.

#### Scenario: Ampliar y reducir con los botones

- **GIVEN** la ventana principal con letra de 13 px en una pantalla donde cabe más grande
- **WHEN** el usuario pulsa el botón de ampliar y después el de reducir
- **THEN** la letra pasa a 14 px y vuelve a 13 px, actualizando `letra/pixeles`

#### Scenario: Botones deshabilitados en los límites

- **GIVEN** la ventana principal con letra de 13 px
- **WHEN** se observa la barra de título
- **THEN** el botón de reducir está deshabilitado y el de ampliar habilitado; al alcanzar el mayor tamaño que cabe en el área útil o 26 px, el botón de ampliar queda deshabilitado

#### Scenario: Foco conservado durante una edición

- **GIVEN** un paciente en edición con el foco en el campo Nombre que contiene `MARIA`
- **WHEN** el usuario pulsa el botón de ampliar
- **THEN** la letra aumenta, el campo sigue conteniendo `MARIA` y conserva el foco

#### Scenario: Desplegable o calendario abiertos al pulsar un botón

- **GIVEN** la lista del desplegable de sexo o el calendario de fecha de nacimiento abiertos en la ventana principal
- **WHEN** el usuario pulsa un botón de zoom de la barra de título
- **THEN** la lista o el calendario se cierran y el tamaño de letra cambia

#### Scenario: Diálogo modal abierto

- **GIVEN** el diálogo de información o una confirmación de borrado abiertos en la ventana principal
- **WHEN** el usuario intenta pulsar un botón de zoom de la barra de título
- **THEN** la letra y la ventana no cambian y el diálogo sigue abierto

### Requirement: Atajos de teclado del zoom en la ventana principal

Con la ventana principal activa, `Ctrl` + `+` (y `Ctrl` + `=`) SHALL aumentar el tamaño de letra compartido en 1 px, `Ctrl` + `−` SHALL reducirlo en 1 px y `Ctrl` + `0` SHALL devolverlo a 13 px, entre 13 px y 26 px, tanto en el teclado principal como en el numérico. Los atajos MUST NOT escribir en el campo enfocado ni alterar los datos en edición.

#### Scenario: Ampliar, reducir y restablecer con el teclado

- **GIVEN** la ventana principal activa con letra de 13 px en una pantalla donde cabe más grande
- **WHEN** el usuario pulsa `Ctrl` + `+`, luego `Ctrl` + `+`, luego `Ctrl` + `−` y finalmente `Ctrl` + `0`
- **THEN** el tamaño de letra pasa a 14 px, 15 px, 14 px y vuelve a 13 px

#### Scenario: Foco en un campo de texto o filtro

- **GIVEN** el foco en una caja de filtro o en el campo Nombre con `ABC`
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra aumenta, el texto sigue siendo `ABC` y el campo conserva el foco

#### Scenario: Teclado numérico

- **WHEN** el usuario pulsa `Ctrl` con el `+`, el `−` o el `0` del teclado numérico con la ventana principal activa
- **THEN** la letra aumenta, se reduce o se restablece igual que con las teclas del teclado principal

### Requirement: Atajos sin efecto con un elemento emergente abierto en la principal

Mientras la ventana principal muestra un diálogo modal (`AboutDialog`, licencia de fuente, aviso o confirmación), un menú de la barra de título (Ayuda, idioma o tema), la lista del desplegable de sexo o el calendario de fecha de nacimiento, los atajos de zoom MUST NOT cambiar el tamaño de letra.

#### Scenario: Menú de la barra abierto

- **GIVEN** el menú de idioma o de tema desplegado en la ventana principal
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra no cambia y el menú sigue abierto

#### Scenario: Diálogo o calendario abierto

- **GIVEN** el diálogo de información, una confirmación de borrado o el calendario abiertos en la ventana principal
- **WHEN** el usuario pulsa `Ctrl` + `+` o `Ctrl` + `−`
- **THEN** la letra no cambia

### Requirement: Escalado uniforme sobre el layout elástico

Todo el contenido de la ventana principal SHALL escalar por `letra / 13` sobre un escenario elástico de ancho `max(1008, anchoVentana / factor)` y alto `max(561, altoVentana / factor)`, cubriendo toda la ventana sin huecos ni recortes y aprovechando el espacio sobrante con sus layouts elásticos. El estado (selección, orden, filtros, edición y foco) MUST conservarse.

#### Scenario: Ventana maximizada con zoom

- **GIVEN** la ventana principal maximizada en un área útil de `1920×1040` con letra de 18 px (factor `18/13`)
- **WHEN** se muestra la pantalla
- **THEN** la ventana sigue maximizada a `1920×1040`, la barra de título y el contenido cubren todo el ancho y el alto sin huecos, y cada control y texto se dibuja escalado por `18/13`

#### Scenario: Estado conservado al cambiar el zoom

- **GIVEN** un filtro activo en la columna Nombre, un paciente en edición con cambios sin guardar y el foco en un campo
- **WHEN** cambia el tamaño de letra
- **THEN** el filtro, los cambios sin guardar y el foco se conservan intactos

### Requirement: Respuesta elástica del tamaño de la ventana al cambiar el zoom

Al cambiar el zoom, una ventana principal maximizada SHALL seguir maximizada. En modo normal SHALL conservar el tamaño preferido mientras quepa el mínimo escalado; si el mínimo lo supera, SHALL crecer lo justo (sin salirse del área útil) y volver hacia el tamaño preferido al reducir. El crecimiento forzado MUST NOT sobrescribir el tamaño guardado en `config.ini`.

#### Scenario: Ampliar con ventana maximizada

- **GIVEN** la ventana principal maximizada en `1920×1040` con letra de 13 px
- **WHEN** el usuario amplía la letra a 18 px
- **THEN** la ventana permanece maximizada en `1920×1040`

#### Scenario: Ampliar en modo normal cuando el mínimo aún cabe

- **GIVEN** la ventana principal en modo normal con tamaño `1400×800` y letra de 13 px en un área útil de `1920×1040`
- **WHEN** el usuario amplía la letra a 15 px (mínimo escalado `1164×648`)
- **THEN** la ventana mantiene su tamaño de `1400×800` y su contenido escala por `15/13`

#### Scenario: Ampliar en modo normal cuando el mínimo supera el tamaño actual y luego reducir

- **GIVEN** la ventana principal en modo normal con tamaño preferido `1008×561` y letra de 13 px en un área útil de `1920×1040`
- **WHEN** el usuario amplía la letra a 16 px (mínimo escalado `1241×691`)
- **THEN** la ventana crece a `1241×691` quedando entera dentro de `1920×1040`, mientras `config.ini` conserva `1008×561` como tamaño preferido
- **WHEN** a continuación el usuario pulsa `Ctrl` + `0`
- **THEN** la letra vuelve a 13 px y la ventana vuelve a `1008×561`

#### Scenario: Cambio de zoom hecho desde una ventana hija

- **GIVEN** la ventana principal abierta (maximizada o normal) y una ventana de historia o consulta abierta delante
- **WHEN** el usuario cambia el tamaño de letra en la ventana hija y después la cierra
- **THEN** la ventana principal muestra ya el nuevo tamaño de letra (limitado al área útil de su pantalla) aplicando las mismas reglas elásticas

### Requirement: Límite del área útil de la pantalla en la ventana principal

El mínimo escalado de la ventana principal MUST NOT superar el área útil de su pantalla: SHALL mostrarse el mayor tamaño de letra, hasta `letra/pixeles`, cuyo mínimo quepa en esa área (o 13 px si ni el base cabe), sin barras de desplazamiento de ventana. Al reducir desde un tamaño retenido por la pantalla, el elegido SHALL bajar desde el mostrado.

#### Scenario: Límite en pantalla de portátil

- **GIVEN** un área útil de `1366×728` y la ventana principal con letra de 16 px (mínimo escalado `1241×691`)
- **WHEN** el usuario pulsa `Ctrl` + `+`
- **THEN** la letra no cambia (con 17 px el mínimo mediría `1319×734`, superando 728 px de alto) y el botón de ampliar está deshabilitado

#### Scenario: Reducir desde un tamaño retenido por la pantalla

- **GIVEN** `letra/pixeles=20` y la ventana principal en un área útil de `1366×728`, mostrada con 16 px
- **WHEN** el usuario pulsa `Ctrl` + `−`
- **THEN** la ventana pasa a 15 px y `letra/pixeles` queda en 15

#### Scenario: Área útil menor que el tamaño base

- **GIVEN** un área útil de `1024×560` y `letra/pixeles=18`
- **WHEN** se abre la ventana principal
- **THEN** se muestra con letra de 13 px y mínimo `1008×561`

#### Scenario: Área útil que se reduce con la ventana abierta

- **GIVEN** la ventana principal abierta con letra de 18 px en `1920×1040`
- **WHEN** el área útil de su pantalla pasa a `1366×728`
- **THEN** la ventana se ajusta automáticamente a 16 px, el mayor tamaño que cabe en la nueva área

### Requirement: Elementos emergentes y diálogos de la principal con zoom

Los menús y avisos de la barra de título, la lista del desplegable de sexo, el calendario de fecha de nacimiento, los diálogos de aviso y confirmación de pacientes/fotos y el diálogo de Información (junto con el de licencia de la fuente) SHALL mostrarse escalados con el factor de la ventana principal y enteros dentro de ella.

#### Scenario: Menús y avisos de la barra escalados

- **GIVEN** la ventana principal con letra de 17 px
- **WHEN** se despliegan los menús de Ayuda, idioma o tema, o se detiene el puntero sobre un botón de la barra
- **THEN** cada menú aparece debajo de su botón, alineado a su borde izquierdo, escalado por `17/13`, y cada aviso aparece debajo de su botón escalado por `17/13`

#### Scenario: Desplegable y calendario de la principal escalados

- **GIVEN** la ventana principal en modo edición con letra de 17 px
- **WHEN** se abre el desplegable de sexo o el calendario de fecha de nacimiento
- **THEN** aparecen pegados a su control (encima si no caben debajo), con la letra escalada por `17/13` y enteros dentro de la ventana

#### Scenario: Diálogos centrados y escalados

- **GIVEN** la ventana principal con letra de 17 px
- **WHEN** se abre el diálogo de Información, el diálogo de licencia de la fuente o una confirmación de borrado
- **THEN** el diálogo aparece centrado en la ventana, escalado por `17/13` y entero dentro de ella

### Requirement: Nitidez con zoom en la ventana principal

Con zoom en la ventana principal, los textos, los símbolos dibujados (flecha de orden, lupas, cuadrados de maximizar/restaurar, flecha del desplegable, icono del calendario) y las imágenes vectoriales o de alta resolución (logo de la barra, logo del diálogo de Información, banderas de idioma, iconos de tema sol/luna) SHALL dibujarse a la resolución mostrada.

#### Scenario: Logo e iconos de la barra con zoom

- **GIVEN** la ventana principal con letra de 20 px
- **WHEN** se muestra la barra de título y el diálogo de Información
- **THEN** el logo de la barra, el logo del diálogo de Información, la bandera de idioma y el icono del tema se generan a la resolución escalada y las lupas y botones de ventana mantienen bordes nítidos

### Requirement: Textos enteros con zoom en la ventana principal

Todos los textos visibles de la ventana principal que se leen enteros al tamaño base SHALL leerse enteros con cualquier tamaño de letra, en inglés, español y portugués. Una prueba automática SHALL comprobarlo con un tamaño de letra mayor que el base en los tres idiomas.

#### Scenario: Textos enteros con letra mayor

- **GIVEN** la ventana principal con letra de 17 px en inglés, español o portugués
- **WHEN** la prueba recorre sus textos en el escenario
- **THEN** ninguno queda cortado, fuera de su grupo ni debajo de otro control
