# Spec: Historia de embarazo (Qt)

## Purpose

Define la ventana de historia clínica de embarazo de la aplicación Qt: migración fiel del `FrmHistoriaMullerGravida` de VB.NET con su geometría pensada para monitores pequeños, sus subgrupos anidados y sus 2 pestañas de tratamientos, construida con controles custom de la biblioteca QML `Gx*` y conectada a la tabla de embarazo.

## Requirements

### Requirement: Geometría fiel al VB.NET en ventana pequeña

La ventana SHALL presentar, a su tamaño base, un tamaño cliente de 1008×561 con posicionamiento absoluto idéntico al diseñador VB.NET, salvo los ajustes para que los textos se lean enteros, entre ellos la exploración física y el grupo de tratamientos, reorganizados: los grupos en sus ubicaciones y tamaños (`Dados pessoais` en (2,2) 482×109, `História da gravidez` en (2,113) 482×181, `História da grávida` en (2,295) 482×263, `Habitação` en (492,2) 514×87, `Exploração física` en (492,95) 514×151 con sus 3 subgrupos anidados `Altura uterina` en (168,11) 128×66, `Urina` en (302,11) 116×66 y `Edemas` en (424,11) 84×83, grupo de tratamientos en (492,248) 514×270 con su `TabControl` de 2 pestañas `Tratamento prévio` y `Tratamentos dados agora`) y los 3 botones inferiores (`Borrar Historia` en (565,524), `Guardar Historia` en (716,524), `Salir` en (867,524), cada uno de 137×32). La primera columna de la exploración física SHALL presentar, de arriba abajo, el peso, la altura, la temperatura y el perímetro abdominal, y el tabulador SHALL recorrerlos en ese orden. Ningún texto de la exploración física SHALL cortarse en ninguno de los tres idiomas. Las fechas de apertura, de última menstruación y de parto probable SHALL verse enteras en los tres idiomas, para lo que la fecha de apertura se ensancha y las etiquetas de las otras dos se abrevian. La ventana SHALL ser plenamente usable a 1008×561 sin recortes ni barras de desplazamiento. Con un tamaño de letra mayor, la ventana SHALL escalar entera como define `zoom-ventanas-hijas`, sin cambiar las posiciones relativas de sus controles.

#### Scenario: Apertura a tamaño base

- **WHEN** se abre la ventana de historia de embarazo en un monitor pequeño a 1008×561
- **THEN** todos los grupos, campos, pestañas y botones caben y son usables sin recortes ni desplazamiento

#### Scenario: Fidelidad de posiciones

- **WHEN** se compara cada control con el diseñador `FrmHistoriaMullerGravida.Designer.vb`
- **THEN** cada grupo, subgrupo, pestaña, campo y botón conserva su ubicación y tamaño originales, salvo los ajustes para que los textos se lean enteros

#### Scenario: Fechas enteras

- **GIVEN** la ventana en inglés, español o portugués
- **WHEN** se muestran las fechas de apertura, de última menstruación y de parto probable, vacías o con una fecha escrita
- **THEN** se lee entera la fecha o el texto de ayuda `dd/mm/yyyy`, y también su etiqueta

#### Scenario: Textos de la exploración física enteros

- **GIVEN** la ventana en inglés, español o portugués
- **WHEN** se muestra la exploración física
- **THEN** todos sus rótulos y casillas se leen enteros, incluidos `Temperatura (ºC):`, `Leucocitosis` y `General`

#### Scenario: Temperatura debajo de la altura

- **WHEN** se muestra la exploración física
- **THEN** la temperatura aparece debajo de la altura y, al tabular desde el peso, el foco pasa por la altura, la temperatura y el perímetro abdominal

#### Scenario: Filas de los tratamientos

- **WHEN** se abre cualquiera de las 2 pestañas de tratamientos
- **THEN** todas sus filas caben en la pestaña y el grupo termina por encima de los botones

### Requirement: Barra de título propia solo con cerrar

La ventana SHALL ser sin decoración del sistema y usar la misma barra de título propia que la ventana principal y las de pediátrica y adulto (logo, nombre `Gambasse`, arrastre para mover), pero, de los botones de ventana, solo con el de cerrar (sin minimizar ni maximizar/restaurar), precedido por los dos botones de zoom que define `zoom-ventanas-hijas`. El botón de cerrar SHALL cerrar la ventana sin grabar.

#### Scenario: Solo botón de cerrar

- **WHEN** se muestra la barra de título de la ventana de embarazo
- **THEN** de los botones de ventana solo aparece el de cerrar, precedido por los dos botones de zoom; no hay botones de minimizar ni maximizar/restaurar

#### Scenario: Cierre sin grabar

- **WHEN** el usuario pulsa el botón de cerrar o `Salir`
- **THEN** la ventana se cierra sin persistir cambios

### Requirement: Contenido fiel con controles custom y pestañas

La ventana SHALL reproducir los 92 controles de formulario del VB.NET y SHALL construir todos los campos editables y de selección solo con controles custom de la biblioteca QML: texto con `GxTextInput`, fechas (última menstruación, probable parto, 5 fechas de tratamiento previo) con `GxDateInput`, numéricos con `GxNumberInput`, el desplegable (`AnimaisDomesticos`) con `GxComboInput`, casillas con `GxCheck` y rótulos con `GxLabel`. Las 2 pestañas de tratamientos (`Tratamento prévio` con 16 controles, `Tratamentos dados agora` con sus filas de medicamento/dosis/próxima dosis) SHALL ser botones de pestaña de Qt Quick Controls con el aspecto del tema sobre un marco de página propio, única excepción admitida al no existir pestañas en la biblioteca `Gx*`. Los textos de la interfaz SHALL obtenerse con `qsTr()` (o `tr()` en C++) con el inglés como lengua fuente; el portugués SHALL ser portugués europeo (la norma de Guinea-Bisáu, con el Acuerdo Ortográfico de 1990), con los títulos con mayúscula solo inicial y las opciones de los desplegables en mayúsculas como en los demás idiomas.

#### Scenario: Inventario completo de controles

- **WHEN** se abre la ventana
- **THEN** aparecen los grupos con sus controles (datos personales, embarazo con partos/abortos/serologías, mujer embarazada con enfermedades crónicas, vivenda con animales domésticos y mosquiteras de padres/niños, exploración física con vómitos, posición y auscultación fetal, altura uterina, orina y edemas, y las 2 pestañas de tratamientos con sus filas de fecha/medicamento/dosis, y los 3 botones inferiores)

#### Scenario: Pestañas de tratamientos

- **WHEN** se abre el grupo de tratamientos
- **THEN** las 2 pestañas `Tratamento prévio` y `Tratamentos dados agora` muestran sus filas (medicamento, dosis, próxima dosis) con los valores guardados o vacías en historia nueva

#### Scenario: Desplegable en el idioma activo

- **GIVEN** la ventana de historia de embarazo abierta con la interfaz en inglés
- **WHEN** se despliega el selector de animales domésticos
- **THEN** todas sus opciones se muestran en inglés; al cambiar a español o portugués, las opciones se muestran en ese idioma sin perder la selección, y el valor persistido sigue siendo el entero independiente del idioma

### Requirement: Apertura de historia nueva o existente

La ventana SHALL abrirse para una paciente dada con su historia existente cargada en los controles, o con una historia nueva cuando no exista (nombre de la paciente informado, fecha de apertura = hoy). Con historia nueva, el botón `Borrar Historia` SHALL estar deshabilitado; con historia existente, SHALL estar habilitado. Si la carga falla, SHALL avisar y cerrar sin bloquear la principal.

#### Scenario: Historia existente

- **GIVEN** una paciente con historia de embarazo guardada
- **WHEN** se abre su historia de embarazo
- **THEN** los controles muestran los valores guardados (incluidas ambas pestañas) y `Borrar Historia` está habilitado

#### Scenario: Historia nueva

- **GIVEN** una paciente sin historia de embarazo que cumple los criterios
- **WHEN** se crea su historia de embarazo
- **THEN** el nombre de la paciente aparece informado, la fecha de apertura es hoy y `Borrar Historia` está deshabilitado

### Requirement: Grabado y borrado con cierre

`Guardar Historia` SHALL persistir todos los campos (insertar si es nueva, modificar si existe) en la tabla de embarazo (`b04_*`, incluidas las fechas nulas de tratamiento y parto) y cerrar la ventana informando del éxito. `Borrar Historia` SHALL pedir confirmación, eliminar la historia existente y cerrar la ventana. Si el grabado o el borrado fallan, SHALL avisar sin perder los datos en pantalla salvo cierre explícito.

#### Scenario: Guardar historia nueva

- **GIVEN** una historia de embarazo nueva rellena
- **WHEN** la usuaria pulsa `Guardar Historia`
- **THEN** se inserta la fila de embarazo de la paciente, la ventana se cierra y la principal refleja que ya existe historia

#### Scenario: Guardar historia existente

- **GIVEN** una historia de embarazo existente modificada
- **WHEN** la usuaria pulsa `Guardar Historia`
- **THEN** se actualiza la fila de embarazo de la paciente y la ventana se cierra

#### Scenario: Borrar historia existente

- **GIVEN** una historia de embarazo existente abierta
- **WHEN** la usuaria pulsa `Borrar Historia` y confirma
- **THEN** se elimina la fila de embarazo de la paciente y la ventana se cierra
