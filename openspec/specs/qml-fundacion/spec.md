# Spec: Fundación QML

## Purpose

Define la fundación QML de la aplicación: arranque QML, temas, idioma, ventanas sin marco con barra propia y biblioteca de controles custom declarativos, sobre el backend C++ existente sin cambios de comportamiento.

## Requirements

### Requirement: Arranque QML

La aplicación SHALL arrancar siempre la interfaz QML (splash y ventana principal QML) con `QQmlApplicationEngine`, sin interfaz Widgets ni argumento `--qml`. Los argumentos `--base`, `--check-db` y `--crud-selftest` SHALL funcionar como en la versión anterior. La aplicación MUST NOT reconocer `--svg2png`, que se retira. Si la base de datos no se puede abrir, la interfaz SHALL mostrar el error en una ventana QML con el tema y el idioma activos, tanto su título como su detalle, y terminar al cerrarla; el texto que añada el propio controlador de la base de datos MAY quedar en su idioma original. La interfaz SHALL escribir también el error en la salida de errores. Los modos de diagnóstico SHALL escribirlo en la consola, en inglés y sin cargar la interfaz.

#### Scenario: Arranque normal

- **WHEN** la aplicación arranca sin argumentos de diagnóstico
- **THEN** se muestra el splash QML y después la ventana principal QML

#### Scenario: Diagnósticos sin cambios

- **WHEN** se invoca con `--check-db` o `--crud-selftest`
- **THEN** produce la misma salida y código de retorno que la versión anterior

#### Scenario: Opción --svg2png retirada

- **WHEN** se invoca con `--svg2png <in.svg> <out.png> <alto>`
- **THEN** no genera ningún PNG ni escribe nada sobre la conversión, y trata esos argumentos como cualquier argumento desconocido

#### Scenario: Base de datos inaccesible

- **GIVEN** una base de datos que no se puede abrir
- **WHEN** la aplicación arranca
- **THEN** se muestra una ventana QML con el título "Database error" traducido y el detalle del fallo, y la aplicación termina con código 1 al cerrarla

#### Scenario: Detalle del error en el idioma activo

- **GIVEN** una base de datos que no se puede abrir y la interfaz configurada en español o portugués
- **WHEN** la aplicación arranca
- **THEN** el detalle del fallo se muestra en ese idioma, salvo el texto que añade el controlador de la base de datos, y la misma frase traducida se escribe en la salida de errores

#### Scenario: Error en modo de diagnóstico

- **GIVEN** una base de datos que no se puede abrir y la interfaz configurada en español o portugués
- **WHEN** se invoca con `--check-db`
- **THEN** el error se escribe en inglés en la consola, no se abre ninguna ventana y la aplicación termina con código 1

### Requirement: Temas claro y oscuro en QML

La interfaz QML SHALL ofrecer los temas `claro` y `oscuro` con la misma paleta y aspecto que la versión Widgets, salvo el fondo de la barra de título propia y el de las secciones, que SHALL diferenciarse del fondo de ventana (ver la barra propia y la biblioteca de controles); el tema activo SHALL persistir en `config.ini` y el cambio SHALL aplicarse en caliente sin reiniciar ni recargar datos.

#### Scenario: Persistencia del tema

- **GIVEN** la interfaz QML con tema oscuro seleccionado
- **WHEN** se cierra y se vuelve a abrir la aplicación
- **THEN** la interfaz QML arranca en tema oscuro

#### Scenario: Cambio de tema en caliente

- **GIVEN** la interfaz QML abierta con datos cargados
- **WHEN** se cambia de tema
- **THEN** todos los controles y ventanas adoptan la nueva paleta al instante sin perder estado ni recargar la base de datos

### Requirement: Idiomas de la interfaz QML

La interfaz QML SHALL estar disponible en inglés, español y portugués, con el inglés como lengua fuente; el idioma activo SHALL persistir en `config.ini` y el cambio SHALL aplicarse en caliente sin reiniciar ni recargar datos. El portugués SHALL ser portugués europeo (la norma de Guinea-Bisáu, con el Acuerdo Ortográfico de 1990).

#### Scenario: Persistencia del idioma

- **GIVEN** la interfaz QML en portugués
- **WHEN** se cierra y se vuelve a abrir la aplicación
- **THEN** la interfaz QML arranca en portugués

#### Scenario: Cambio de idioma en caliente

- **GIVEN** la interfaz QML abierta con datos cargados
- **WHEN** se cambia de idioma
- **THEN** todos los textos visibles se muestran en el nuevo idioma al instante sin perder estado ni recargar la base de datos

### Requirement: Ventanas QML sin marco con barra propia

Las ventanas QML SHALL ser sin decoración del sistema y usar la misma barra de título propia que las Widgets (logo, nombre `Gambasse`, arrastre para mover, minimizar/maximizar-restaurar con doble clic, cerrar). Tanto la ventana principal como las seis ventanas de historia y de consulta SHALL incluir los dos botones de zoom (reducir y ampliar): en la ventana principal situados a la izquierda de minimizar, maximizar/restaurar y cerrar (a la derecha del botón de tema), y en las ventanas hijas, que SHALL usar el modo solo-cerrar, inmediatamente a la izquierda del botón de cerrar. Las ventanas redimensionables SHALL poder redimensionarse por los bordes respetando su tamaño mínimo actual (incluido el mínimo escalado por zoom). El fondo de la barra de título SHALL ser distinto del fondo de la ventana en ambos temas para que la barra destaque: en claro, un verde azulado muy claro; en oscuro, un verde azulado oscuro y apagado; los textos, iconos y botones de la barra SHALL seguir siendo legibles sobre él. La aplicación y todas sus ventanas SHALL usar como icono (barra de tareas del escritorio, selector de ventanas) el mismo logo que la barra de título, en lugar del icono genérico por defecto. La barra SHALL ocupar todo el ancho de cada ventana, de extremo a extremo, y su alto SHALL acoger exactamente sus botones (ayuda, idioma, tema, zoom y botones de ventana) sobre su línea inferior, sin que ninguno sobresalga; el contenido de cada ventana SHALL empezar bajo la barra.

#### Scenario: Arrastre y botones de la principal

- **WHEN** se arrastra la barra de título de la ventana principal QML o se pulsan minimizar, maximizar/restaurar o cerrar
- **THEN** la ventana se mueve, minimiza, maximiza/restaura o se cierra como la ventana Widgets

#### Scenario: Botones de zoom en la barra de la principal

- **WHEN** se muestra la barra de título de la ventana principal
- **THEN** aparecen, de izquierda a derecha en el lado derecho, los botones Ayuda, idioma, tema, reducir zoom, ampliar zoom, minimizar, maximizar/restaurar y cerrar

#### Scenario: Hija solo con cerrar

- **WHEN** se muestra una ventana hija QML
- **THEN** de los botones de ventana solo aparece el de cerrar; no hay minimizar ni maximizar/restaurar ni gesto de doble clic. Las ventanas de historia y de consulta muestran además los dos botones de zoom inmediatamente a la izquierda del de cerrar

#### Scenario: Icono de la aplicación

- **WHEN** se arranca la aplicación
- **THEN** la barra de tareas del escritorio muestra el logo de Gambasse, el mismo de la barra de título, en lugar del icono por defecto

#### Scenario: Botones encajados en la barra

- **WHEN** se muestra la barra de título de la ventana principal o de una ventana de historia
- **THEN** los botones que muestra, de ayuda, idioma, tema, zoom y ventana, ocupan exactamente el alto de la barra sobre su línea inferior, sin sobresalir por arriba ni por abajo, y la barra cubre la ventana de extremo a extremo

#### Scenario: Barra de título diferenciada del fondo

- **GIVEN** la ventana principal o una ventana de historia abierta en tema claro u oscuro
- **WHEN** se observa la barra de título
- **THEN** su fondo es del tono verde azulado del tema activo, distinto del gris del fondo de la ventana, y el logo, el nombre y los botones se leen con claridad; al cambiar de tema el color de la barra cambia en caliente

### Requirement: Biblioteca de controles custom QML

La fundación SHALL incluir la biblioteca de controles custom QML `Gx*`: texto (`GxTextInput`), fecha (`GxDateInput`, `dd/MM/yyyy` con selector de calendario), numérico (`GxNumberInput`, con decimales), desplegable (`GxComboInput`), rótulo no editable (`GxLabel`) y casilla (`GxCheck`), todos con etiqueta integrada a la izquierda o encima, realce visual del campo enfocado, límite de caracteres y marca de obligatorio donde corresponda, siguiendo ambos temas. Los campos de entrada de texto, número y fecha SHALL mostrar su texto (y el texto de ayuda) completo en vertical, sin recortes, en la altura de campo de los formularios (21–22 px) con la fuente de la interfaz. La biblioteca SHALL incluir también la sección con título (`GxGroup`), usada por todas las pantallas para agrupar controles: una tarjeta de esquinas redondeadas con un fondo propio (azul suave que no se confunda con los botones) que la distingue del fondo de ventana en ambos temas, con su título en una etiqueta redondeada con relleno y colores invertidos respecto al texto del tema, montada sobre el borde superior de la tarjeta (mitad fuera y mitad dentro) sin tapar ningún control ni recortar el título; una sección anidada dentro de otra SHALL mostrar solo su borde y una etiqueta compacta. El desplegable SHALL persistir un dato independiente del idioma y la casilla SHALL admitir un modo solo lectura que ignora al usuario sin adoptar el aspecto deshabilitado.

#### Scenario: Propiedades comunes de los controles

- **WHEN** se usa cualquier control `Gx*` en un formulario
- **THEN** expone etiqueta, valor, longitud máxima y obligatoriedad, realza el campo enfocado y marca los obligatorios vacíos, en ambos temas

#### Scenario: Desplegable independiente del idioma

- **GIVEN** un `GxComboInput` con una opción elegida
- **WHEN** cambia el idioma de la interfaz
- **THEN** las opciones se muestran en el nuevo idioma, la selección se conserva y el dato persistido no cambia

#### Scenario: Fecha con calendario

- **WHEN** se pulsa el botón del campo de fecha
- **THEN** se abre un calendario y, al elegir un día, la fecha se escribe con formato `dd/MM/yyyy`

#### Scenario: Secciones homogéneas

- **GIVEN** la pantalla principal o una ventana de historia en tema claro u oscuro
- **WHEN** se muestran sus grupos de controles
- **THEN** cada grupo es una tarjeta redondeada con el mismo fondo azul suave del tema, distinta del fondo de la ventana, con su título completo en una etiqueta de colores invertidos sobre el borde superior que no tapa ningún control; los grupos anidados muestran solo su borde

#### Scenario: Texto de los campos sin recortes

- **GIVEN** un `GxTextInput`, `GxNumberInput` o `GxDateInput` de 21 px de alto en un formulario
- **WHEN** muestra un valor o su texto de ayuda
- **THEN** la línea de texto se ve entera, sin cortes por arriba ni por abajo, centrada verticalmente en la caja

### Requirement: Continuidad tras el corte

La interfaz QML SHALL usar la misma base de datos, el mismo `config.ini` y las mismas fotos que la versión Widgets a la que sustituye, en la misma carpeta raíz de la instalación, y SHALL aceptar `--base` para indicar otra. El build y el despliegue SHALL prescindir de QtWidgets y de `UxWidgets`, y el ejecutable de Windows SHALL llevar dentro los módulos QML que importan las vistas.

#### Scenario: Mismos datos tras actualizar

- **GIVEN** una base con pacientes, historias y fotos creada por la versión Widgets
- **WHEN** se abre con la versión QML
- **THEN** se ven y editan los mismos datos con las mismas reglas, fotos y configuración

#### Scenario: Paquete sin Widgets

- **WHEN** se genera el ejecutable de Windows
- **THEN** la aplicación no depende de QtWidgets y el ejecutable lleva los módulos Qt Quick que importan las vistas

### Requirement: Logotipo oficial

El logotipo oficial de la aplicación SHALL ser el de las dos figuras, un adulto marrón y un niño naranja cuyos brazos forman un corazón, con una hoja verde y, en el centro, un corazón abierto de un solo trazo rojo oscuro, ligeramente inclinado. El logotipo MUST NOT llevar la cruz central de la versión anterior. La barra de título de todas las ventanas, el icono de la aplicación (barra de tareas del escritorio, selector de ventanas) y la imagen del splash SHALL mostrar ese mismo logotipo.

#### Scenario: Barra de título e icono de la aplicación

- **WHEN** se arranca la aplicación y se muestra la ventana principal
- **THEN** la barra de título y la barra de tareas del escritorio muestran el logotipo con el corazón abierto rojo oscuro en el centro, sin cruz verde

#### Scenario: Ventanas hijas

- **WHEN** se abre una ventana de historia o de consulta
- **THEN** su barra de título muestra el mismo logotipo que la ventana principal

#### Scenario: Splash

- **WHEN** se muestra el splash al arrancar
- **THEN** el logotipo de la imagen del splash lleva el mismo corazón abierto rojo oscuro, sin cruz verde

### Requirement: Menú Ayuda de la ventana principal

La barra de título de la ventana principal SHALL ofrecer un menú Ayuda, inmediatamente a la izquierda del botón de idioma, que admite varias entradas. Por ahora SHALL tener una sola entrada, Información. Los textos SHALL seguir el idioma de la interfaz: `Ayuda` e `Información` en español, `Ajuda` e `Informação` en portugués, `Help` y `About` en inglés. Las ventanas hijas MUST NOT mostrar el menú Ayuda.

#### Scenario: Posición en la barra

- **WHEN** se muestra la ventana principal
- **THEN** el botón Ayuda aparece en la barra de título inmediatamente a la izquierda del botón de idioma

#### Scenario: Entrada del menú

- **WHEN** se pulsa el botón Ayuda
- **THEN** se despliega un menú con la entrada Información

#### Scenario: Ventanas hijas sin menú

- **WHEN** se abre una ventana de historia o de consulta
- **THEN** su barra de título no muestra el botón Ayuda

#### Scenario: Cambio de idioma

- **GIVEN** la ventana principal abierta
- **WHEN** se cambia el idioma de la interfaz a español, portugués o inglés
- **THEN** el botón y la entrada del menú se muestran al instante con los textos de ese idioma

### Requirement: Despliegue de los menús de la barra

Los menús de la barra de título de la ventana principal (Ayuda, idioma y tema) SHALL desplegarse debajo de la barra, alineados con el borde izquierdo de su botón y sin taparlo, y SHALL escalarse con el mismo factor de zoom que la ventana principal. Los avisos de los botones de la barra (incluidos idioma y tema) SHALL mostrarse igualmente debajo de su botón y escalados con el factor de zoom de la ventana.

#### Scenario: Menú debajo de su botón

- **WHEN** se pulsa el botón Ayuda, el de idioma o el de tema (con o sin zoom activo)
- **THEN** su menú se despliega debajo de la barra, alineado con el borde izquierdo del botón, escalado con el factor de la ventana, y el botón sigue viéndose entero

### Requirement: Diálogo de información del producto

La entrada Información SHALL abrir un diálogo modal, centrado en la ventana, que describa el producto de forma muy simple. El diálogo SHALL mostrar:

- el logo de Gambasse, centrado y a un tamaño contenido, acorde con el diálogo;
- el nombre de la aplicación, su versión y su licencia, MIT;
- el lenguaje de desarrollo, C++ con su edición, indicando que es un estándar ISO;
- el compilador y su versión, GCC, con su licencia: GPL v3 con la excepción de la biblioteca de ejecución de GCC;
- el uso de Qt y su versión, con su licencia, LGPL v3;
- el uso de la fuente Noto Sans, con su licencia, SIL OFL 1.1, y un enlace que muestra dentro de la aplicación sus avisos de copyright y el texto de la licencia;
- un enlace a la página del producto en GitHub.

Las versiones de la aplicación, del compilador y de Qt y la edición de C++ SHALL ser las de la compilación en ejecución, no valores escritos a mano. El enlace SHALL abrirse en el navegador del sistema. Los textos SHALL seguir el idioma de la interfaz y los colores SHALL seguir el tema activo, con el enlace legible en ambos temas. Tanto el diálogo de información como el diálogo de licencia de la fuente SHALL escalarse con el factor de zoom de la ventana principal, renderizando el logo a la resolución mostrada, y SHALL caber enteros en la ventana a cualquier nivel de zoom (incluido el tamaño base `1008×561` sin zoom) en los tres idiomas. SHALL cerrarse con su botón Aceptar o con la tecla Escape, sin alterar el estado de la pantalla principal.

#### Scenario: Contenido del diálogo

- **WHEN** se elige la entrada Información del menú Ayuda
- **THEN** se abre, centrado en la ventana, un diálogo con el logo centrado, el nombre `Gambasse`, la versión, la licencia MIT, C++ como estándar ISO, GCC con su versión y su licencia, Qt con su versión y su licencia, la fuente con su licencia, y el enlace a GitHub

#### Scenario: Versiones de la compilación

- **GIVEN** un ejecutable compilado con una versión de la aplicación, un compilador y un Qt determinados
- **WHEN** se abre el diálogo de información
- **THEN** las versiones mostradas son exactamente las de esa compilación, y al compilar con otras versiones el diálogo muestra las nuevas sin editar sus textos

#### Scenario: Enlace a GitHub

- **WHEN** se pulsa el enlace del diálogo
- **THEN** se abre `https://github.com/madialeva/gambasse` en el navegador del sistema y el diálogo sigue abierto

#### Scenario: Cierre

- **GIVEN** el diálogo de información abierto
- **WHEN** se pulsa Aceptar o la tecla Escape
- **THEN** el diálogo se cierra y la pantalla principal queda como estaba

#### Scenario: Modalidad

- **GIVEN** el diálogo de información abierto
- **WHEN** se pulsa sobre la pantalla principal, fuera del diálogo
- **THEN** la pantalla principal no reacciona y el diálogo sigue abierto

#### Scenario: Idioma y tema

- **GIVEN** la interfaz en español, portugués o inglés y en tema claro u oscuro
- **WHEN** se abre el diálogo de información
- **THEN** sus textos están en ese idioma, sus colores son los del tema y el enlace se lee con claridad sobre el fondo del diálogo

#### Scenario: Cabe en la ventana base

- **GIVEN** la ventana principal a su tamaño base de 1008×561
- **WHEN** se abre el diálogo de información en cualquiera de los tres idiomas
- **THEN** el diálogo se ve entero dentro de la ventana, sin recortar ningún texto

#### Scenario: Cabe en la ventana con zoom

- **GIVEN** la ventana principal con zoom activo (por ejemplo letra de 17 px)
- **WHEN** se abre el diálogo de información en cualquiera de los tres idiomas
- **THEN** el diálogo se ve centrado, escalado con el factor de la ventana, con el logo renderizado a la resolución mostrada y entero dentro de ella

#### Scenario: Licencia de la fuente

- **GIVEN** el diálogo de información abierto, con o sin conexión a la red
- **WHEN** se pulsa el enlace de la licencia de la fuente
- **THEN** se abre sobre él otro diálogo, escalado con el mismo factor que la ventana principal, con los avisos de copyright y el texto completo de la licencia, que se puede recorrer con la barra de desplazamiento, y al cerrarlo se vuelve al diálogo de información

### Requirement: Catálogos de traducción completos

Los catálogos de español y portugués SHALL tener una traducción definitiva para todos los textos que recogen: MUST NOT quedar entradas marcadas como sin terminar ni vacías. Cada traducción SHALL conservar los marcadores `%n` de su texto fuente. Los catálogos compilados que lleva la aplicación SHALL corresponderse con sus fuentes. Una prueba automática SHALL fallar si no se cumple alguna de estas condiciones.

#### Scenario: Mensajes de las migraciones traducidos

- **GIVEN** la interfaz en español o portugués
- **WHEN** una migración del esquema falla o no se puede crear el directorio de la base de datos
- **THEN** el mensaje se muestra en ese idioma, con los datos del fallo en el lugar de sus marcadores

#### Scenario: Catálogo incompleto detectado

- **WHEN** un catálogo tiene una entrada sin terminar o vacía, una traducción pierde un marcador `%n` o un catálogo compilado no coincide con su fuente
- **THEN** la prueba de los catálogos falla e indica el idioma y el texto afectados

### Requirement: Textos enteros en todas las ventanas

Todos los textos que muestra una ventana al abrirse, en cualquiera de sus pestañas, SHALL leerse enteros en inglés, español y portugués: etiquetas, casillas, títulos, fechas, valores fijos y textos de ayuda. Para ello SHALL admitirse mover o ensanchar controles respecto al diseñador original y abreviar textos. Una prueba automática SHALL recorrer la ventana principal y las tres historias y consultas en los tres idiomas y fallar indicando los textos cortados. La misma prueba SHALL fallar si un texto no usa la fuente de la interfaz, porque su medida no valdría. Las opciones de los desplegables y los valores que escribe el usuario quedan fuera.

#### Scenario: Texto cortado detectado

- **WHEN** un texto de una ventana tiene menos ancho del que necesita, se sale de un grupo que lo recorta o queda debajo de otro control
- **THEN** la prueba falla e indica la ventana, el idioma y el texto

#### Scenario: Texto medido con otra fuente

- **WHEN** un texto de una ventana no usa la fuente de la interfaz
- **THEN** la prueba falla e indica ese texto y su fuente

#### Scenario: Fechas enteras

- **GIVEN** una ventana con campos de fecha, en cualquiera de los tres idiomas
- **WHEN** se muestran vacíos o con una fecha
- **THEN** se lee entero `dd/mm/yyyy` o la fecha

### Requirement: Fuente de la interfaz incluida en la aplicación

La aplicación SHALL llevar dentro del ejecutable la fuente de la interfaz, Noto Sans en sus estilos normal y negrita, sin modificar, y SHALL usarla en todos sus textos, con un tamaño base de 13 px y sin ajuste de glifos (*hinting*), de modo que cada texto mida lo mismo en cualquier sistema, sean cuales sean sus fuentes y su configuración. Los modos de diagnóstico MUST NOT cargarla. Los símbolos que esa fuente no contiene SHALL dibujarse como formas: la marca de las casillas, los cuadrados de maximizar y restaurar, y la flecha de orden de la tabla. Las pruebas automáticas SHALL ejecutarse sin ninguna fuente del sistema y SHALL fallar si un texto de los catálogos o de las vistas usa un carácter que la fuente no tiene. Lo que el usuario escriba en otros alfabetos MAY mostrarse con una fuente del sistema. El zoom de la ventana principal (`zoom-ventana-principal`) y de las ventanas de historia y de consulta (`zoom-ventanas-hijas`) SHALL ampliar esa letra junto con toda la ventana, en la misma proporción, de modo que ningún texto cambie de medida respecto a su control.

#### Scenario: Sistema sin fuentes

- **GIVEN** un sistema sin ninguna fuente instalada
- **WHEN** arranca la aplicación
- **THEN** todos los textos y símbolos se ven igual que en cualquier otro sistema

#### Scenario: Mismos anchos en cualquier sistema

- **GIVEN** dos sistemas con fuentes y configuración de fuentes distintas
- **WHEN** se abre la misma ventana en el mismo idioma
- **THEN** cada texto mide lo mismo en los dos

#### Scenario: Tamaño de letra del escritorio

- **GIVEN** un escritorio configurado con otro tamaño de letra
- **WHEN** arranca la aplicación
- **THEN** la interfaz mantiene su tamaño de letra, 13 px sin zoom, y las ventanas se ven igual

#### Scenario: Símbolos dibujados

- **WHEN** se marca una casilla, se ordena una columna de la tabla o se maximiza la ventana
- **THEN** la marca, la flecha y los cuadrados se ven con el color del tema, sin depender de ninguna fuente

#### Scenario: Carácter sin glifo detectado

- **WHEN** un catálogo o una vista usan un carácter que la fuente no tiene
- **THEN** la prueba falla e indica el fichero y el carácter

#### Scenario: Letra ampliada por el zoom

- **GIVEN** la ventana principal o una ventana de historia o de consulta con un tamaño de letra de 15 px
- **WHEN** se compara cada texto con su control
- **THEN** el texto ocupa la misma proporción del control que con 13 px, y sigue usando la fuente de la interfaz sin ajuste de glifos

### Requirement: Textos del español corregidos

El catálogo español SHALL nombrar los principios activos con su denominación común española y las marcas comerciales con mayúscula, y SHALL usar los términos clínicos correctos. SHALL usar una sola forma para cada cosa: `Historia pediátrica`, `Historia de adulto` e `Historia de embarazo`, y lo mismo con `Consulta`; `Guardar` para grabar datos; y `GRAVE` para el grado más alto de una afección. Corregir un texto mostrado MUST NOT alterar los datos grabados.

#### Scenario: Principio activo corregido en un dato ya grabado

- **GIVEN** una consulta pediátrica grabada con el principio activo metformina
- **WHEN** se abre en español
- **THEN** el desplegable muestra `Metformina` y el código grabado no cambia

#### Scenario: Nombres regulares

- **GIVEN** la interfaz en español
- **WHEN** se observan los botones de la pantalla principal y los títulos de las ventanas
- **THEN** las historias y consultas se nombran siempre de la misma forma, por ejemplo `Crear historia de adulto` y `Consulta de embarazo`

#### Scenario: Portugués sin cambios

- **GIVEN** la interfaz en portugués
- **WHEN** se compara lo que muestra antes y después de este cambio
- **THEN** los textos son los mismos, salvo los mensajes que antes no tenían traducción y las etiquetas `Última menstruação:` y `Parto provável:` de la historia de embarazo, abreviadas para que la fecha se vea entera, y la línea nueva de la fuente en el diálogo de información

### Requirement: Calendario en el idioma de la interfaz

El calendario del campo de fecha SHALL mostrar el mes y los días en el idioma de la interfaz, sea cual sea el idioma del sistema. La cabecera SHALL mostrar el nombre del mes con mayúscula inicial, seguido del año. Los días de la semana SHALL mostrarse abreviados a tres letras con mayúscula inicial: `Seg Ter Qua Qui Sex Sáb Dom` en portugués, `Lun Mar Mié Jue Vie Sáb Dom` en español y `Mon Tue Wed Thu Fri Sat Sun` en inglés. La semana SHALL empezar en lunes en los tres idiomas y con cualquier sistema, y cada número de día SHALL quedar en la columna de su día de la semana. El mes y los días SHALL leerse enteros, sin solaparse, con la fuente de la interfaz y el color de texto del tema activo. Un cambio de idioma SHALL aplicarse al calendario al instante. Una prueba automática SHALL abrir el calendario en los tres idiomas, con un idioma de sistema distinto del de la interfaz. Las fechas de los campos MUST NOT cambiar de formato: siguen siendo `dd/MM/yyyy` en cualquier idioma y con cualquier sistema.

#### Scenario: Mes en el idioma de la interfaz

- **GIVEN** un sistema en un idioma distinto del de la interfaz
- **WHEN** se abre el calendario en marzo de 1990
- **THEN** la cabecera muestra `Março 1990` en portugués, `Marzo 1990` en español y `March 1990` en inglés

#### Scenario: Días legibles con un sistema en portugués

- **GIVEN** un sistema en `pt_PT` o `pt_GW`, cuyos nombres cortos de día son palabras enteras como `segunda`
- **WHEN** se abre el calendario en cualquiera de los tres idiomas
- **THEN** los días se muestran con las abreviaturas de tres letras de ese idioma, cada una entera en su columna y sin solaparse con las demás

#### Scenario: Semana que empieza en lunes

- **GIVEN** un sistema cuya semana empieza en domingo, como `en_US` o `pt_PT`
- **WHEN** se abre el calendario en marzo de 1990 en cualquiera de los tres idiomas
- **THEN** la primera columna es el lunes y el día 1, que fue jueves, queda en la cuarta columna, bajo `Qui`, `Jue` o `Thu`

#### Scenario: Cambio de idioma con el calendario abierto

- **GIVEN** el calendario abierto en un mes
- **WHEN** cambia el idioma de la interfaz
- **THEN** la cabecera y los días se muestran en el nuevo idioma al instante, y el calendario sigue en el mismo mes

#### Scenario: Calendario en ambos temas

- **GIVEN** el tema claro o el oscuro
- **WHEN** se abre el calendario
- **THEN** la cabecera y los días se muestran con el color de texto del tema, legibles sobre el fondo del calendario

#### Scenario: Texto del calendario cortado detectado

- **WHEN** el nombre de un mes o de un día no cabe en su sitio, se solapa con otro, usa otra fuente o contiene un carácter que la fuente no tiene
- **THEN** la prueba falla e indica el idioma y el texto

#### Scenario: Formato de fecha independiente del idioma

- **GIVEN** cualquiera de los tres idiomas y cualquier idioma de sistema
- **WHEN** se elige un día en el calendario
- **THEN** la fecha se escribe en el campo con formato `dd/MM/yyyy`
