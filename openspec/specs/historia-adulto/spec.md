# Spec: Historia de adulto (Qt)

## Purpose

Define la ventana de historia clínica de adulto de la aplicación Qt: migración fiel del `FrmHistoriaAdulto` de VB.NET con su geometría pensada para monitores pequeños, construida solo con controles custom de la biblioteca QML `Gx*` y conectada a la tabla de adulto.

## Requirements

### Requirement: Geometría fiel al VB.NET en ventana pequeña

La ventana SHALL presentar, a su tamaño base, un tamaño cliente de 1008×383 con posicionamiento absoluto idéntico al diseñador VB.NET: los 4 `GroupBox` en sus ubicaciones y tamaños (`Dados pessoais` en (2,2) 482×109, `História do adulto` en (2,117) 482×263, `Habitação` en (492,2) 514×109, `Sinais vitais` en (492,117) 514×134) y los 3 botones inferiores (`Borrar Historia` en (560,348), `Guardar Historia` en (714,348), `Salir` en (867,348), cada uno de 137×32). La ventana SHALL ser plenamente usable a 1008×383 sin recortes ni barras de desplazamiento. Con un tamaño de letra mayor, la ventana SHALL escalar entera como define `zoom-ventanas-hijas`, sin cambiar las posiciones relativas de sus controles.

#### Scenario: Apertura a tamaño base

- **WHEN** se abre la ventana de historia de adulto en un monitor pequeño a 1008×383
- **THEN** todos los grupos, campos y botones caben y son usables sin recortes ni desplazamiento

#### Scenario: Fidelidad de posiciones

- **WHEN** se compara cada control con el diseñador `FrmHistoriaAdulto.Designer.vb`
- **THEN** cada grupo, campo y botón conserva su ubicación y tamaño originales, salvo los ajustes para que los textos se lean enteros

### Requirement: Barra de título propia solo con cerrar

La ventana SHALL ser sin decoración del sistema y usar la misma barra de título propia que la ventana principal y la pediátrica (logo, nombre `Gambasse`, arrastre para mover), pero, de los botones de ventana, solo con el de cerrar (sin minimizar ni maximizar/restaurar), precedido por los dos botones de zoom que define `zoom-ventanas-hijas`. El botón de cerrar SHALL cerrar la ventana sin grabar.

#### Scenario: Solo botón de cerrar

- **WHEN** se muestra la barra de título de la ventana de adulto
- **THEN** de los botones de ventana solo aparece el de cerrar, precedido por los dos botones de zoom; no hay botones de minimizar ni maximizar/restaurar

#### Scenario: Cierre sin grabar

- **WHEN** el usuario pulsa el botón de cerrar o `Salir`
- **THEN** la ventana se cierra sin persistir cambios

### Requirement: Contenido fiel con controles custom

La ventana SHALL reproducir los 32 controles de formulario del VB.NET y SHALL construir todos los campos editables y de selección solo con controles custom de la biblioteca QML: texto con `GxTextInput`, fecha con `GxDateInput`, numéricos con `GxNumberInput` (incluidos los signos vitales con sus decimales), el desplegable (`AnimaisDomesticos`) con `GxComboInput`, casillas (diabetes, VIH, hepatite, control sanitario, vivenda) con `GxCheck` y el rótulo `Doenças crónicas` con `GxLabel`. No SHALL mezclarse controles estándar de Qt Quick sin tematizar en la ventana. Los textos de la interfaz SHALL obtenerse con `qsTr()` (o `tr()` en C++) con el inglés como lengua fuente; el portugués SHALL ser portugués europeo (la norma de Guinea-Bisáu, con el Acuerdo Ortográfico de 1990), con los títulos con mayúscula solo inicial y las opciones de los desplegables en mayúsculas como en los demás idiomas.

#### Scenario: Inventario completo de controles

- **WHEN** se abre la ventana
- **THEN** aparecen los 4 grupos con sus controles (datos personales con alergias, historia del adulto con enfermedades crónicas, profesión, número de hijos y conflictos, vivenda con animales domésticos, y signos vitales con peso, altura, temperatura, IMC, consciencia, glucemia, F.C. y F.R., y los 3 botones inferiores)

#### Scenario: Sin controles estándar mezclados

- **WHEN** se inspeccionan los campos de la ventana
- **THEN** cada campo editable, desplegable, casilla o rótulo es un control custom `Gx*` de la biblioteca QML

#### Scenario: Desplegable en el idioma activo

- **GIVEN** la ventana de historia de adulto abierta con la interfaz en inglés
- **WHEN** se despliega el selector de animales domésticos
- **THEN** todas sus opciones se muestran en inglés; al cambiar a español o portugués, las opciones se muestran en ese idioma sin perder la selección, y el valor persistido sigue siendo el entero independiente del idioma

### Requirement: Apertura de historia nueva o existente

La ventana SHALL abrirse para un paciente dado con su historia existente cargada en los controles, o con una historia nueva cuando no exista (nombre del paciente informado, fecha de apertura = hoy). Con historia nueva, el botón `Borrar Historia` SHALL estar deshabilitado; con historia existente, SHALL estar habilitado. Si la carga falla, SHALL avisar y cerrar sin bloquear la principal.

#### Scenario: Historia existente

- **GIVEN** un paciente con historia de adulto guardada
- **WHEN** se abre su historia de adulto
- **THEN** los controles muestran los valores guardados y `Borrar Historia` está habilitado

#### Scenario: Historia nueva

- **GIVEN** un paciente sin historia de adulto que cumple los criterios
- **WHEN** se crea su historia de adulto
- **THEN** el nombre del paciente aparece informado, la fecha de apertura es hoy y `Borrar Historia` está deshabilitado

### Requirement: Grabado y borrado con cierre

`Guardar Historia` SHALL persistir todos los campos (insertar si es nueva, modificar si existe) en la tabla de adulto (`b03_*`) y cerrar la ventana informando del éxito. `Borrar Historia` SHALL pedir confirmación, eliminar la historia existente y cerrar la ventana. Si el grabado o el borrado fallan, SHALL avisar sin perder los datos en pantalla salvo cierre explícito.

#### Scenario: Guardar historia nueva

- **GIVEN** una historia de adulto nueva rellena
- **WHEN** el usuario pulsa `Guardar Historia`
- **THEN** se inserta la fila de adulto del paciente, la ventana se cierra y la principal refleja que ya existe historia

#### Scenario: Guardar historia existente

- **GIVEN** una historia de adulto existente modificada
- **WHEN** el usuario pulsa `Guardar Historia`
- **THEN** se actualiza la fila de adulto del paciente y la ventana se cierra

#### Scenario: Borrar historia existente

- **GIVEN** una historia de adulto existente abierta
- **WHEN** el usuario pulsa `Borrar Historia` y confirma
- **THEN** se elimina la fila de adulto del paciente y la ventana se cierra
