# Spec: Pantalla principal de pacientes (Qt)

## Purpose

Define la pantalla principal de la aplicación Qt: listado de pacientes en memoria
con filtro por columna en vivo (con comodín), panel de detalle maestro-detalle
(datos, dirección y foto) con **alta, modificación y borrado de pacientes**, y
botones contextuales de historia/consulta, con tamaño de ventana compatible con
equipos antiguos.

## Requirements

### Requirement: Tamaño de ventana compatible y escalable
La pantalla principal SHALL usar como tamaño base `1008×561` (máximo útil de los portátiles antiguos aún en uso), siendo plenamente usable a esa resolución; ese tamaño base (escalado por `letra / 13` cuando hay zoom activo, según `zoom-ventana-principal`) SHALL ser su tamaño mínimo (no se puede reducir por debajo, ni mediante el gestor de ventanas ni mediante los bordes de redimensionado). Sin configuración guardada en `config.ini`, la pantalla principal SHALL arrancar **maximizada** para aprovechar monitores de mayor resolución mediante sus layouts elásticos; si el usuario la restaura o redimensiona, SHALL poder trabajar en modo ventana normal con el tamaño elegido.

#### Scenario: Equipo antiguo de baja resolución
- **GIVEN** un portátil antiguo con resolución limitada
- **WHEN** se abre la pantalla principal a 1008×561
- **THEN** todos los elementos (rejilla, filtro, panel de detalle, botones) caben y son usables sin recortes

#### Scenario: Pantalla moderna de mayor resolución
- **GIVEN** un PC con pantalla de mayor resolución y un `config.ini` sin sección `ventana`
- **WHEN** se abre la pantalla principal por primera vez o el usuario la redimensiona
- **THEN** arranca maximizada y el contenido se redistribuye aprovechando todo el espacio disponible sin posiciones fijas por píxel

#### Scenario: Apertura en el tamaño mínimo
- **GIVEN** la pantalla principal en modo ventana normal con tamaño preferido `1008×561` y letra de 13 px
- **WHEN** se abre o se restaura la ventana principal
- **THEN** la ventana mide `1008×561` y al intentar reducirla con el ratón desde cualquier borde o esquina no baja de ese tamaño

### Requirement: Estado y tamaño de la ventana principal recordados

La aplicación SHALL persistir en `config.ini` (sección `ventana`) si la ventana principal estaba maximizada (`maximizada`, por defecto `true`) y su tamaño normal preferido (`ancho` y `alto`, enteros ≥ `1008×561`, por defecto `1008×561`). En modo normal SHALL abrirse centrada en el área útil con ese tamaño ajustado al mínimo escalado y al área útil. Minimizar a la barra de tareas MUST NOT guardarse ni cambiar el estado de arranque, y las demás secciones de `config.ini` MUST NOT cambiar.

#### Scenario: Arranque tras cerrar en modo normal redimensionada
- **GIVEN** que el usuario restauró la ventana principal, la redimensionó a `1280×720` y cerró la aplicación
- **WHEN** vuelve a arrancar la aplicación en un monitor con área útil de `1920×1040`
- **THEN** `config.ini` guarda `maximizada=false`, `ancho=1280` y `alto=720` en la sección `ventana`, y la ventana principal arranca en modo normal con tamaño `1280×720`, centrada en `1920×1040`

#### Scenario: Arranque tras volver a maximizar
- **GIVEN** que el usuario maximizó la ventana principal después de haberla tenido en `1280×720` y cerró la aplicación
- **WHEN** vuelve a arrancar la aplicación
- **THEN** la ventana principal arranca maximizada y, si el usuario pulsa Restaurar, adopta el tamaño `1280×720`

#### Scenario: Cierre estando minimizada en la barra de tareas
- **GIVEN** la ventana principal maximizada (o normal a `1280×720`) que el usuario minimiza a la barra de tareas
- **WHEN** se cierra y se vuelve a arrancar la aplicación
- **THEN** la ventana arranca visible en su estado anterior (maximizada o normal a `1280×720`), nunca minimizada

#### Scenario: config.ini de una versión anterior o valores no válidos
- **GIVEN** un `config.ini` sin la sección `ventana`, o con `maximizada=quizas`, `ancho=pequeño`, `alto=100`
- **WHEN** arranca la aplicación
- **THEN** `maximizada` toma `true` (si era inválida o ausente), el tamaño normal toma al menos `1008×561`, y las secciones `database`, `idioma`, `tema` y `letra` conservan sus valores

#### Scenario: Tamaño guardado mayor que la pantalla actual
- **GIVEN** un `config.ini` con `maximizada=false`, `ancho=1600` y `alto=900`
- **WHEN** se arranca la aplicación en un monitor con área útil de `1366×728`
- **THEN** la ventana principal arranca en modo normal con tamaño `1366×728`, centrada en el área útil, sin sobrescribir el tamaño preferido guardado si el usuario no la redimensiona

### Requirement: Listado completo de pacientes en memoria
La pantalla principal SHALL cargar la lista completa de pacientes desde la tabla `b01_patient` en memoria y mostrarla en una rejilla, dado que el volumen es bajo (unos pocos miles). La **primera columna** de la rejilla SHALL ser el **código** numérico del paciente (`id`). Al arrancar, la rejilla SHALL presentarse ordenada **alfabéticamente de forma ascendente por la columna Nombre**, de manera insensible a mayúsculas/minúsculas y según el idioma de la interfaz (acentos y ñ, como precisa «Orden de la rejilla según el idioma de la interfaz»), y con la **primera fila seleccionada**. La rejilla (cabecera y filas) SHALL presentarse enmarcada por un borde de 1 px del color de borde de los campos del tema activo, como el marco de la rejilla del aplicativo original. Las columnas numéricas **Código** y **Edad** SHALL mostrar su contenido y su cabecera centrados. Cada columna SHALL ser al menos tan ancha como su cabecera (con el indicador de orden) en el idioma activo, de modo que ningún título de columna se corte en español, portugués ni inglés.

#### Scenario: Carga inicial
- **GIVEN** la base de datos contiene pacientes
- **WHEN** se muestra la pantalla principal
- **THEN** la rejilla lista todos los pacientes con sus columnas, siendo la primera el Código y a continuación Nome, Sexo, Idade, Data Nascimento, Enderezo, Coabitantes, Pessoa Contacto

#### Scenario: Orden alfabético inicial
- **GIVEN** la aplicación recién arrancada
- **WHEN** se muestra la rejilla de pacientes
- **THEN** las filas aparecen ordenadas por la columna Nombre en orden ascendente (A→Z según el idioma de la interfaz, insensible a mayúsculas y respetando acentos)

#### Scenario: Selección inicial de la primera fila
- **GIVEN** la rejilla cargada con pacientes
- **WHEN** se muestra la pantalla principal
- **THEN** la primera fila aparece seleccionada y el panel de detalle (datos, dirección y foto) y los botones contextuales se muestran poblados con ese primer paciente

#### Scenario: Columnas numéricas centradas
- **GIVEN** la rejilla con pacientes
- **WHEN** se muestran las columnas Código y Edad
- **THEN** sus valores y sus cabeceras aparecen centrados en la columna, y el resto de columnas sigue alineado a la izquierda

#### Scenario: Cabeceras completas en cualquier idioma
- **GIVEN** la interfaz en español, portugués o inglés, con la rejilla ordenada por cualquier columna
- **WHEN** se muestra la cabecera de la rejilla
- **THEN** ningún título de columna aparece cortado, incluido "Código" con el indicador de orden

#### Scenario: Rejilla enmarcada
- **GIVEN** la pantalla principal en tema claro u oscuro
- **WHEN** se muestra la rejilla de pacientes
- **THEN** la cabecera y las filas quedan dentro de un borde de 1 px del color de borde de los campos del tema, visible en los cuatro lados

### Requirement: Filtro por columna en vivo con comodín
La rejilla SHALL ofrecer una fila de filtro con una caja de texto por columna, situada bajo la cabecera, que filtra los resultados en vivo a medida que se teclea, sin abrir ningún diálogo modal. El filtro por defecto coincide por **prefijo** (insensible a mayúsculas) y soporta el comodín `*` como "cualquier secuencia de caracteres".

#### Scenario: Filtro por prefijo
- **GIVEN** la rejilla con pacientes cargados
- **WHEN** el usuario escribe `mar` en la caja de filtro de la columna Nome
- **THEN** la rejilla muestra solo los pacientes cuyo nome empieza por "mar" (p. ej. "Maria", "Marcos"), actualizándose con cada pulsación

#### Scenario: Comodín de cualquier secuencia
- **GIVEN** la rejilla con pacientes cargados
- **WHEN** el usuario escribe `*mar` en la caja de filtro de la columna Nome
- **THEN** la rejilla muestra los pacientes cuyo nome contiene "mar" en cualquier posición (p. ej. "remar", "premar", "Maria")

#### Scenario: Filtro combinado en varias columnas
- **GIVEN** la rejilla con pacientes cargados
- **WHEN** el usuario escribe texto en las cajas de filtro de dos columnas distintas
- **THEN** la rejilla muestra solo las filas que cumplen ambos filtros a la vez

#### Scenario: Limpiar filtro
- **GIVEN** un filtro activo en una columna
- **WHEN** el usuario borra el texto de esa caja de filtro
- **THEN** la rejilla deja de aplicar ese filtro y vuelve a mostrar las filas correspondientes

### Requirement: Panel de detalle del paciente seleccionado
La pantalla SHALL mostrar la foto del paciente seleccionado en un recuadro de **240×204** (el tamaño de la foto en el aplicativo original VB.NET) situado a la derecha de la rejilla (pegado al borde derecho de la ventana y con su borde superior alineado con el de la rejilla, con los dos botones de la foto justo debajo y, bajo ellos, los botones de crear historia); la imagen SHALL mostrarse centrada en el recuadro, conservando su proporción, reducida solo si es mayor que el recuadro y nunca ampliada ni deformada; el recuadro SHALL estar enmarcado por un borde de 1 px del color de borde de los campos del tema, como la rejilla, visible aunque la foto lo llene y los datos del paciente en dos secciones ubicadas **bajo la rejilla**: "Datos básicos" a la izquierda y "Dirección" a la derecha, con el mismo aspecto de sección que los grupos de las ventanas de historia; sus filas SHALL ir juntas a la altura de campo y cada sección SHALL medir lo que ocupe su contenido, de modo que ambas se vean completas con la ventana en su tamaño base. La sección "Datos básicos" SHALL mostrar el **código** del paciente (a la izquierda del nombre) con la etiqueta no editable del tema visual, **siempre en solo lectura**, no editable ni elegible ni en modo edición.

Los campos editables del detalle SHALL usar los controles de entrada custom del tema visual, que integran la **etiqueta del campo dentro del propio control**, con una disposición común (etiqueta a la izquierda del campo), y SHALL ofrecer realce visual del campo enfocado. En **modo ver** aparecen bloqueados (no editables) reflejando el paciente seleccionado, y en **modo edición** permiten introducir o modificar los valores (nombre, sexo, fecha de nacimiento, edad estimada, dirección, cohabitantes, contacto, nº hermanos). La **fecha de nacimiento** SHALL presentarse en un campo de texto con formato `dd/MM/yyyy` que incorpora un botón que abre un selector de calendario para elegir la fecha. El campo de **nombre** SHALL forzar la entrada tecleada a **mayúsculas** y se SHALL marcar como **obligatorio**, con realce visual cuando queda vacío. El sexo SHALL presentarse mediante el control de selección con etiqueta integrada y los valores persistidos `Home`/`Muller`, y la edad estimada y el nº hermanos mediante campos numéricos con sus rangos.

Los campos de texto editables SHALL imponer un **número máximo de caracteres** acorde a la columna de `b01_patient` que representan, impidiendo teclear o pegar más allá de ese límite (no se permite excederlo en ningún momento, sin necesidad de validación posterior al grabar): nombre = **200**, dirección = **100**, cohabitantes = **100**, persona de contacto = **100**.

#### Scenario: Selección de un paciente
- **GIVEN** la rejilla de pacientes en modo ver
- **WHEN** el usuario selecciona una fila
- **THEN** la foto se muestra a la derecha de la rejilla y los datos del paciente aparecen en las secciones "Datos básicos" (con su código) y "Dirección", con los campos bloqueados

#### Scenario: Código en alta de paciente
- **GIVEN** la pantalla en modo ver
- **WHEN** el usuario pulsa Añadir
- **THEN** en "Datos básicos" aparece el nuevo código calculado (`MAX(id)+1`) en solo lectura, sin posibilidad de editarlo ni elegirlo

#### Scenario: Paciente sin foto
- **GIVEN** un paciente seleccionado sin fichero de foto asociado
- **WHEN** se muestra su detalle
- **THEN** se presenta una imagen por defecto en lugar de la foto

#### Scenario: Nombre en mayúsculas
- **GIVEN** un alta o modificación en curso
- **WHEN** el usuario teclea el nombre del paciente
- **THEN** el texto se muestra y se guarda en mayúsculas, con independencia de cómo lo escriba

#### Scenario: Resalte del campo obligatorio
- **GIVEN** un alta o modificación en curso
- **WHEN** el campo de nombre queda vacío
- **THEN** el control muestra el realce visual de campo obligatorio, sin impedir continuar tecleando

#### Scenario: Selector de calendario en la fecha de nacimiento
- **GIVEN** un alta o modificación en curso
- **WHEN** el usuario pulsa el botón del campo de fecha de nacimiento
- **THEN** se abre un calendario y, al elegir un día, la fecha se escribe en el campo con formato `dd/MM/yyyy`

#### Scenario: Etiqueta integrada del campo
- **GIVEN** el panel de detalle visible
- **WHEN** el usuario cambia el idioma de la interfaz
- **THEN** la etiqueta de cada control de entrada se muestra traducida, junto a su campo

#### Scenario: Límite de caracteres del nombre
- **GIVEN** un alta o modificación en curso con el campo Nombre enfocado
- **WHEN** el usuario teclea o pega un texto que supera los 200 caracteres
- **THEN** el campo solo admite los primeros 200 caracteres y descarta el exceso, sin permitir nunca superar ese límite

#### Scenario: Límite de caracteres de los campos de dirección
- **GIVEN** un alta o modificación en curso
- **WHEN** el usuario teclea o pega más de 100 caracteres en Dirección, Cohabitantes o Persona de contacto
- **THEN** cada campo admite como máximo 100 caracteres y descarta el exceso, sin permitir nunca superar ese límite

#### Scenario: Tamaño de la foto como el original
- **GIVEN** un paciente seleccionado con foto o sin ella (imagen por defecto)
- **WHEN** se muestra su detalle
- **THEN** el recuadro de la foto mide 240×204 y la imagen aparece centrada en él, sin ampliarse ni deformarse; si es mayor que el recuadro, se reduce conservando su proporción, y el recuadro muestra su borde de 1 px en los cuatro lados

### Requirement: Alta, modificación y borrado de pacientes
La pantalla SHALL permitir crear, modificar y borrar pacientes desde la propia pantalla principal mediante una barra de botones (Añadir, Modificar, Borrar, Guardar, Cancelar) situada encima de "Datos básicos", que actúa sobre el panel de datos editable, persistiendo los cambios en la base de datos. Durante la edición, la rejilla SHALL deshabilitarse para no cambiar de paciente a mitad de operación.

#### Scenario: Estados de los botones
- **GIVEN** la pantalla en modo ver
- **WHEN** no hay edición en curso
- **THEN** están habilitados Añadir, Modificar y Borrar, y deshabilitados Guardar y Cancelar; al entrar en modo edición se invierte (Guardar y Cancelar habilitados; Añadir/Modificar/Borrar y la rejilla deshabilitados)

#### Scenario: Alta de un paciente
- **GIVEN** la pantalla en modo ver
- **WHEN** el usuario pulsa Añadir, rellena los datos y pulsa Guardar
- **THEN** se inserta un nuevo paciente (con código `MAX(id)+1`) en la base de datos, aparece en la rejilla y queda seleccionado, y la pantalla vuelve a modo ver

#### Scenario: Modificación de un paciente
- **GIVEN** un paciente seleccionado
- **WHEN** el usuario pulsa Modificar, cambia datos y pulsa Guardar
- **THEN** se actualizan los datos en la base de datos y en la rejilla; si cambian los campos que componen el nombre del fichero de su foto, dicho fichero se renombra para no perderse

#### Scenario: Aviso de duplicado
- **GIVEN** un alta o modificación en curso
- **WHEN** ya existe otro paciente con el mismo nombre, fecha de nacimiento, sexo y edad estimada
- **THEN** se avisa al usuario y la operación no se guarda, permaneciendo en modo edición

#### Scenario: Borrado de un paciente
- **GIVEN** un paciente seleccionado en modo ver
- **WHEN** el usuario pulsa Borrar y confirma
- **THEN** el paciente se elimina de la base de datos junto con sus historias y consultas (en cascada) y sus ficheros de foto (el del formato actual y el heredado `fotos/<id>.jpg`), y desaparece de la rejilla

#### Scenario: Cancelar la edición
- **GIVEN** un alta o modificación en curso
- **WHEN** el usuario pulsa Cancelar
- **THEN** se descartan los cambios, se recargan los datos del paciente seleccionado y la pantalla vuelve a modo ver

### Requirement: Gestión interactiva de la foto del paciente
La pantalla SHALL ofrecer, entre el recuadro de la foto y el primer botón de crear historia, una fila con dos botones en horizontal, **Editar foto** y **Borrar foto**, con el mismo estilo destacado que el resto de botones. Juntos, con su separación, SHALL medir lo mismo de ancho que un botón de crear historia y SHALL repartirse ese ancho a partes iguales. Con la ventana en su tamaño base, la foto, esta fila y los tres botones de crear historia SHALL caber por encima de la sección "Dirección", sin solaparla, con todos los botones a la misma altura que los demás botones de la pantalla y sin reducir la foto ni las secciones de datos. Ambos botones SHALL habilitarse solo con un paciente seleccionado y en modo ver, nunca durante un alta o una modificación; **Borrar foto** SHALL exigir además que el paciente tenga foto.

**Editar foto** SHALL servir tanto para añadir la primera foto como para cambiarla, y SHALL abrir el selector de ficheros del sistema para elegir una imagen: JPEG, PNG o BMP, con la opción de ver cualquier fichero. La imagen elegida SHALL guardarse en `fotos/` como JPEG, con el nombre de fichero del formato actual del paciente. SHALL guardarse orientada según sus datos EXIF y, si es mayor que 240×204, reducida para caber en ese tamaño conservando su proporción; las menores SHALL guardarse a su tamaño, sin ampliarse. La foto nueva SHALL sustituir a la anterior del paciente, incluida una heredada `fotos/<id>.jpg`, que se elimina, y SHALL mostrarse de inmediato. Si la carpeta `fotos/` no existe, SHALL crearse. Si el fichero elegido no es una imagen legible o la foto no se puede guardar, SHALL avisarse al usuario y la foto anterior SHALL quedar intacta.

**Borrar foto** SHALL pedir confirmación y, al aceptar, SHALL eliminar los ficheros de foto del paciente (el del formato actual y el heredado `fotos/<id>.jpg`), y el recuadro SHALL mostrar la imagen por defecto.

#### Scenario: Botones de la foto bajo el recuadro
- **GIVEN** la pantalla principal en su tamaño base 1008×561 con un paciente seleccionado
- **WHEN** se muestra la columna de la foto
- **THEN** bajo el recuadro de 240×204 aparecen "Editar foto" y "Borrar foto" uno junto al otro, de igual ancho y midiendo juntos lo mismo que un botón de crear historia
- **AND** debajo siguen los tres botones de crear historia, con la misma altura que los demás botones de la pantalla, todo por encima de la sección "Dirección" y sin reducir la foto ni las secciones de datos

#### Scenario: Botones de la foto en el idioma activo
- **GIVEN** la interfaz en español, portugués o inglés
- **WHEN** se muestra la columna de la foto
- **THEN** los botones dicen "Editar foto" y "Borrar foto" en español, "Editar foto" y "Apagar foto" en portugués, y "Edit photo" y "Delete photo" en inglés

#### Scenario: Botones de la foto con un paciente sin foto
- **GIVEN** un paciente seleccionado en modo ver que no tiene fichero de foto
- **WHEN** se muestra su detalle
- **THEN** "Editar foto" está habilitado y "Borrar foto" deshabilitado

#### Scenario: Botones de la foto sin paciente o en edición
- **GIVEN** un alta o una modificación en curso, o ningún paciente seleccionado
- **WHEN** se muestra la columna de la foto
- **THEN** "Editar foto" y "Borrar foto" aparecen deshabilitados

#### Scenario: Añadir o cambiar la foto
- **GIVEN** un paciente seleccionado en modo ver
- **WHEN** el usuario pulsa "Editar foto" y elige una imagen JPEG de 1200×900
- **THEN** se guarda en `fotos/` un JPEG de 240×180 con el nombre de fichero del formato actual del paciente, que sustituye a su foto anterior
- **AND** el recuadro muestra la foto nueva de inmediato y "Borrar foto" queda habilitado

#### Scenario: Imagen menor que el recuadro
- **GIVEN** un paciente seleccionado en modo ver
- **WHEN** el usuario elige como foto una imagen de 100×80
- **THEN** la foto se guarda a 100×80, sin ampliarse

#### Scenario: Foto con orientación EXIF
- **GIVEN** una foto de móvil cuyos datos EXIF indican que hay que girarla para verla derecha
- **WHEN** el usuario la elige como foto del paciente
- **THEN** la foto se guarda ya girada y se ve derecha en el recuadro

#### Scenario: Imagen con transparencia
- **GIVEN** una imagen PNG con zonas transparentes
- **WHEN** el usuario la elige como foto del paciente
- **THEN** las zonas transparentes se guardan en blanco

#### Scenario: Sustitución de una foto heredada
- **GIVEN** un paciente cuya foto es el fichero heredado `fotos/<id>.jpg`
- **WHEN** el usuario elige una foto nueva
- **THEN** la foto nueva se guarda con el nombre de fichero del formato actual y el fichero heredado se elimina

#### Scenario: Carpeta de fotos inexistente
- **GIVEN** que no existe la carpeta `fotos/` en la carpeta de datos de la aplicación
- **WHEN** el usuario elige una foto para un paciente
- **THEN** se crea la carpeta `fotos/` y la foto se guarda en ella

#### Scenario: Cancelar la selección de la foto
- **GIVEN** un paciente seleccionado en modo ver
- **WHEN** el usuario pulsa "Editar foto" y cierra el selector sin elegir ningún fichero
- **THEN** la foto del paciente no cambia

#### Scenario: Fichero que no es una imagen
- **GIVEN** un paciente con foto
- **WHEN** el usuario elige un fichero que no es una imagen legible
- **THEN** se muestra un aviso y la foto anterior se mantiene sin cambios

#### Scenario: Borrar la foto
- **GIVEN** un paciente con foto seleccionado en modo ver
- **WHEN** el usuario pulsa "Borrar foto" y confirma
- **THEN** se eliminan sus ficheros de foto (formato actual y heredado) y el recuadro muestra la imagen por defecto
- **AND** "Borrar foto" queda deshabilitado

#### Scenario: Cancelar el borrado de la foto
- **GIVEN** un paciente con foto seleccionado en modo ver
- **WHEN** el usuario pulsa "Borrar foto" y no confirma
- **THEN** la foto se mantiene sin cambios

### Requirement: Etiquetas de sexo en el idioma activo
La columna Sexo de la rejilla y el selector de sexo del detalle SHALL mostrar
etiquetas traducidas al idioma activo, con `Male`/`Female` como textos de origen
en inglés. Al cambiar el idioma de la interfaz, ambas SHALL actualizarse de
inmediato sin recargar la lista desde la base de datos. El valor persistido SHALL
seguir siendo el entero 0/1 y NO SHALL depender del idioma.

#### Scenario: Columna Sexo en portugués
- **GIVEN** la interfaz en portugués
- **WHEN** se muestra la rejilla de pacientes
- **THEN** la columna Sexo muestra `Homem`/`Mulher` en lugar de `Home`/`Muller`

#### Scenario: Selector de sexo en español
- **GIVEN** la interfaz en español y el detalle en modo edición
- **WHEN** se despliega el selector de sexo
- **THEN** las opciones se muestran como `Hombre`/`Mujer`

#### Scenario: Cambio de idioma en caliente
- **GIVEN** la pantalla con una fila seleccionada y el idioma en portugués
- **WHEN** el usuario cambia el idioma a español
- **THEN** la columna Sexo y el selector se actualizan a las etiquetas en español sin recargar la lista desde la base de datos

#### Scenario: Persistencia independiente del idioma
- **GIVEN** una alta o modificación en curso con un sexo elegido
- **WHEN** el usuario graba
- **THEN** se persiste el valor entero 0/1 y no el texto mostrado, de modo que el idioma no afecta al dato guardado

### Requirement: Botones contextuales de Historia y Consulta operativos
La pantalla SHALL ubicar las acciones de **entrar** a Historia y Consulta (Pediátrica, Adulto, Muller Gravida) en la barra de herramientas superior, justificadas a la izquierda (dejando los controles de idioma y tema a la derecha), y las tres acciones de **crear historia** (pediátrica, adulto, embarazada) en la columna derecha, **bajo la foto** del paciente. Los botones de entrar SHALL mostrarse solo cuando ya existe la historia correspondiente y SHALL ocultarse de forma efectiva en caso contrario; los botones de crear SHALL estar **siempre visibles** y habilitarse solo cuando proceda (no existe ya esa historia y el paciente encaja por edad/sexo), quedando deshabilitados en caso contrario. Todos los botones SHALL compartir un estilo destacado (fondo azul según el tema, tipografía en negrita). Las acciones pediátricas (entrar a Historia pediátrica y crear historia pediátrica) SHALL abrir la ventana de historia pediátrica para el paciente seleccionado (nueva o existente según corresponda); las acciones de adulto SHALL abrir la ventana de historia de adulto y las de embarazo la ventana de historia de embarazo para la paciente seleccionada (nueva o existente según corresponda). Las acciones de Consulta SHALL abrir la ventana de consultas del tipo correspondiente (pediátrica, adulto o embarazo) para el paciente seleccionado; ninguna acción de la barra queda inerte.

#### Scenario: Paciente con historia pediátrica
- **GIVEN** un paciente que ya tiene historia pediátrica
- **WHEN** se selecciona el paciente
- **THEN** en la barra superior se muestran los botones de Historia y Consulta pediátrica y el botón "Crear historia pediátrica" (bajo la foto) queda deshabilitado

#### Scenario: Ocultación efectiva de botones sin historia
- **GIVEN** un paciente que no tiene historia de un tipo dado (pediátrica, adulto o embarazada)
- **WHEN** se selecciona ese paciente
- **THEN** los botones de Historia y Consulta de ese tipo no aparecen en la barra (se ocultan de forma fiable, sin reaparecer tras redibujarse la barra)

#### Scenario: Paciente menor de edad sin historia pediátrica
- **GIVEN** un paciente con franja de edad o edad ≤ 16 sin historia pediátrica
- **WHEN** se selecciona el paciente
- **THEN** el botón "Crear historia pediátrica" (bajo la foto) queda habilitado, mientras que "Crear historia de adulto" permanece deshabilitado y no se muestran botones de Historia/Consulta de adulto en la barra

#### Scenario: Sin paciente seleccionado
- **GIVEN** la pantalla sin ninguna fila seleccionada
- **WHEN** no hay paciente activo
- **THEN** no se muestra ningún botón de Historia/Consulta en la barra y los tres botones "Crear historia" permanecen visibles pero deshabilitados

#### Scenario: Entrar a la historia pediátrica
- **GIVEN** un paciente seleccionado con la acción pediátrica disponible (botón de Historia pediátrica en la barra o botón "Crear historia pediátrica" habilitado bajo la foto)
- **WHEN** el usuario activa esa acción pediátrica
- **THEN** se abre la ventana de historia pediátrica del paciente (con su historia existente o una nueva), en lugar del aviso de no implementado

#### Scenario: Paciente con historia de adulto

- **GIVEN** un paciente adulto que ya tiene historia de adulto
- **WHEN** se selecciona el paciente
- **THEN** en la barra superior se muestran los botones de Historia y Consulta de adulto y el botón "Crear historia de adulto" (bajo la foto) queda deshabilitado

#### Scenario: Paciente con historia de embarazo

- **GIVEN** una paciente que ya tiene historia de embarazo
- **WHEN** se selecciona la paciente
- **THEN** en la barra superior se muestran los botones de Historia y Consulta de embarazo y el botón "Crear historia de embarazo" (bajo la foto) queda deshabilitado

#### Scenario: Entrar a la historia de adulto

- **GIVEN** un paciente seleccionado con la acción de adulto disponible (botón de Historia de adulto en la barra o botón "Crear historia de adulto" habilitado bajo la foto)
- **WHEN** el usuario activa esa acción de adulto
- **THEN** se abre la ventana de historia de adulto del paciente (con su historia existente o una nueva), en lugar del aviso de no implementado

#### Scenario: Entrar a la historia de embarazo

- **GIVEN** una paciente seleccionada con la acción de embarazo disponible (botón de Historia de embarazo en la barra o botón "Crear historia de embarazo" habilitado bajo la foto)
- **WHEN** el usuario activa esa acción de embarazo
- **THEN** se abre la ventana de historia de embarazo de la paciente (con su historia existente o una nueva), en lugar del aviso de no implementado

#### Scenario: Entrar a la consulta pediátrica

- **GIVEN** un paciente seleccionado con historia pediátrica (botón de Consulta pediátrica visible en la barra)
- **WHEN** el usuario pulsa el botón de Consulta pediátrica
- **THEN** se abre la ventana de consultas pediátricas del paciente con su lista de consultas y una consulta nueva, en lugar del aviso de no implementado

#### Scenario: Entrar a la consulta de adulto

- **GIVEN** un paciente seleccionado con historia de adulto (botón de Consulta de adulto visible en la barra)
- **WHEN** el usuario pulsa el botón de Consulta de adulto
- **THEN** se abre la ventana de consultas de adulto del paciente con su lista de consultas y una consulta nueva

#### Scenario: Entrar a la consulta de embarazo

- **GIVEN** una paciente seleccionada con historia de embarazo (botón de Consulta de embarazo visible en la barra)
- **WHEN** el usuario pulsa el botón de Consulta de embarazo
- **THEN** se abre la ventana de consultas de embarazo de la paciente con su lista de consultas y una consulta nueva

### Requirement: Pantalla de pacientes atenuada tras una ventana de formulario

Mientras una ventana de historia o de consulta esté abierta delante de la pantalla de pacientes, esta SHALL mostrarse atenuada por completo (barra de título incluida) con un velo semitransparente del tema, de modo que solo la ventana de delante parezca activa. El velo SHALL aparecer y desaparecer con un fundido breve y SHALL retirarse al cerrar la ventana de formulario, sin bloquear la pantalla de pacientes después.

#### Scenario: Abrir una historia o una consulta

- **GIVEN** la pantalla de pacientes con un paciente seleccionado
- **WHEN** el usuario abre su historia o su consulta
- **THEN** la pantalla de pacientes, barra de título incluida, queda atenuada tras un velo en ambos temas

#### Scenario: Cerrar la ventana de formulario

- **GIVEN** una ventana de historia o de consulta abierta con la pantalla de pacientes atenuada
- **WHEN** el usuario la cierra
- **THEN** el velo desaparece y la pantalla de pacientes vuelve a responder con normalidad

### Requirement: Orden de la rejilla según el idioma de la interfaz

El orden alfabético de las columnas de texto de la rejilla de pacientes SHALL seguir el idioma de la interfaz y MUST NOT depender del idioma del sistema ni de la compilación: el ejecutable de desarrollo, el paquete Linux y los ejecutables autónomos de Linux y Windows SHALL ordenar igual. Las mayúsculas MUST NOT influir en el orden. Cada letra acentuada SHALL ordenarse junto a su letra sin acento y, a igualdad de letras, el texto sin acento SHALL ir antes. En español la `Ñ` SHALL ser una letra propia, detrás de la `N`; en portugués y en inglés SHALL ordenarse como una `N`. Los espacios y los signos SHALL ir antes que las cifras, y las cifras antes que las letras. Las columnas numéricas, Código y Edad, SHALL ordenarse por su valor. Un cambio de idioma SHALL reordenar la rejilla al instante, por la misma columna y en el mismo sentido, sin recargar la base de datos. La aplicación MUST NOT escribir avisos sobre la ordenación en la salida de errores.

#### Scenario: La Ñ en español

- **GIVEN** los pacientes `OLIVEIRA`, `ÑANDÚ`, `NZINGA`, `NÚÑEZ` y `NUNO`, con la interfaz en español
- **WHEN** la rejilla se ordena por Nombre en sentido ascendente
- **THEN** el orden es `NUNO`, `NÚÑEZ`, `NZINGA`, `ÑANDÚ`, `OLIVEIRA`

#### Scenario: La Ñ en portugués y en inglés

- **GIVEN** los mismos pacientes, con la interfaz en portugués o en inglés
- **WHEN** la rejilla se ordena por Nombre en sentido ascendente
- **THEN** el orden es `ÑANDÚ`, `NÚÑEZ`, `NUNO`, `NZINGA`, `OLIVEIRA`

#### Scenario: Acentos y mayúsculas

- **GIVEN** los pacientes `CUNHA`, `maria`, `CÉSAR`, `ALVES`, `CESAR` y `ÁLVARO`, en cualquiera de los tres idiomas
- **WHEN** la rejilla se ordena por Nombre en sentido ascendente
- **THEN** el orden es `ÁLVARO`, `ALVES`, `CESAR`, `CÉSAR`, `CUNHA`, `maria`

#### Scenario: Espacios, signos y cifras

- **GIVEN** los pacientes `DACOSTA`, `DA COSTA`, `D'ALMEIDA`, `ANABELA`, `ANA 2`, `ANA 10` y `ANA`
- **WHEN** la rejilla se ordena por Nombre en sentido ascendente
- **THEN** el orden es `ANA`, `ANA 10`, `ANA 2`, `ANABELA`, `D'ALMEIDA`, `DA COSTA`, `DACOSTA`

#### Scenario: Sistema en otro idioma o sin idioma

- **GIVEN** el sistema en `C` o en `en_US`, con cualquier compilación, incluido el ejecutable autónomo de Linux
- **WHEN** se muestra la rejilla con la interfaz en español
- **THEN** el orden es el de los escenarios anteriores para el español, `ÁLVARO` va antes que `ALVES`, y no se escribe ningún aviso sobre la ordenación en la salida de errores

#### Scenario: Columnas numéricas

- **GIVEN** pacientes con los códigos 2 y 10
- **WHEN** la rejilla se ordena por Código en sentido ascendente
- **THEN** el 2 va antes que el 10

#### Scenario: Cambio de idioma

- **GIVEN** la rejilla ordenada por Nombre en sentido ascendente con `NUNO` y `ÑANDÚ`, con la interfaz en español
- **WHEN** se cambia la interfaz a portugués
- **THEN** `ÑANDÚ` pasa al instante antes que `NUNO`, la rejilla sigue ordenada por Nombre en sentido ascendente y la base de datos no se recarga

### Requirement: Selección conservada al reordenar

Al reordenar la rejilla, pulsando una cabecera o cambiando de idioma, SHALL seguir seleccionado el mismo paciente en su nueva posición. La fila resaltada, el panel de detalle, los botones contextuales y las acciones (`Modificar`, `Borrar`, la foto, las historias y las consultas) SHALL referirse siempre a ese paciente. Reordenar durante una edición MUST NOT cambiar el paciente que se edita.

#### Scenario: Orden invertido con un paciente seleccionado

- **GIVEN** los pacientes `ALFA`, `BRAVO`, `CHARLIE`, `DELTA` y `ECHO`, ordenados por Nombre en sentido ascendente, con `ALFA` seleccionado
- **WHEN** se pulsa la cabecera Nombre
- **THEN** el orden pasa a descendente, la fila resaltada es la de `ALFA`, ahora la última, el panel de detalle muestra `ALFA` y `Modificar` edita `ALFA`

#### Scenario: Borrar tras reordenar

- **GIVEN** `ALFA` seleccionado y la rejilla reordenada al pulsar una cabecera
- **WHEN** se pulsa `Borrar` y se acepta la confirmación, que nombra a `ALFA`
- **THEN** se borra `ALFA` y ningún otro paciente

#### Scenario: Orden por otra columna

- **GIVEN** un paciente seleccionado
- **WHEN** se pulsa la cabecera de otra columna
- **THEN** la fila resaltada y el panel de detalle siguen siendo los de ese paciente

#### Scenario: Cambio de idioma con un paciente seleccionado

- **GIVEN** `ÑANDÚ` seleccionado con la interfaz en español
- **WHEN** se cambia la interfaz a portugués y su fila cambia de posición
- **THEN** la fila resaltada y el panel de detalle siguen siendo los de `ÑANDÚ`

#### Scenario: Cambio de idioma durante una edición

- **GIVEN** un paciente en edición
- **WHEN** se cambia de idioma y su fila cambia de posición
- **THEN** se sigue editando el mismo paciente y la fila resaltada es la suya
