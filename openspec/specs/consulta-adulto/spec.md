# consulta-adulto Specification

## Purpose
Define la ventana de consultas de adulto de la aplicación Qt. Es la migración fiel del `FrmConsultaAdulto` de VB.NET: geometría pensada para monitores pequeños, lista de las consultas del paciente, diagrama de lesiones y ciclo nueva/grabar/borrar sobre la tabla de consultas de adulto, construida solo con controles custom de la biblioteca QML `Gx*`.

## Requirements

### Requirement: Geometría fiel al VB.NET en ventana pequeña

La ventana SHALL presentar un área de contenido de 1008×561 con posicionamiento absoluto idéntico al diseñador VB.NET:

- `Dados pessoais` en (2,2) 565×201, con el subgrupo `Lista de consultas` en (5,43) 554×152.
- `Motivo da consulta` en (575,2) 430×68.
- `Lesão` en (575,76) 430×318.
- `Exploração física` en (2,205) 565×352, con sus 7 subgrupos: `Respiratório`, `Circulatório`, `Pele e mucosas`, `Endócrino-metabólico`, `Eliminação`, `Distúrbios da saúde` y `Conduta`.
- Los 4 botones en columna, cada uno de 158×32: `Salir` en (842,399), `Guardar Consulta` en (842,436), `Nueva Consulta` en (842,475) y `Borrar Consulta` en (842,513).

La ventana SHALL ser plenamente usable a ese tamaño sin recortes ni barras de desplazamiento. Solo se admiten ajustes de pocos píxeles necesarios para el título de sección sobre el borde, y SHALL documentarse en el diseño del change.

#### Scenario: Apertura a tamaño base

- **WHEN** se abre la ventana de consultas de adulto en un monitor de 1008×561 útiles
- **THEN** todos los grupos, campos, la lista y los botones caben y son usables sin recortes ni desplazamiento

#### Scenario: Fidelidad de posiciones

- **WHEN** se compara cada control con el diseñador `FrmConsultaAdulto.Designer.vb`
- **THEN** cada grupo, campo y botón conserva su ubicación y tamaño originales, salvo los ajustes documentados

### Requirement: Barra de título propia solo con cerrar

La ventana SHALL ser un diálogo modal sin decoración del sistema. SHALL usar la misma barra de título propia que las ventanas de historia (logo, título `Adult Consultation` traducido, arrastre para mover) y SHALL mostrar, de los botones de ventana, solo el de cerrar, precedido por los dos botones de zoom que define `zoom-ventanas-hijas`. El botón de cerrar SHALL cerrar la ventana sin grabar.

#### Scenario: Solo botón de cerrar

- **WHEN** se muestra la barra de título de la ventana de consultas de adulto
- **THEN** de los botones de ventana solo aparece el de cerrar, precedido por los dos botones de zoom; no hay botones de minimizar ni maximizar/restaurar

#### Scenario: Cierre sin grabar

- **WHEN** el usuario pulsa el botón de cerrar o `Salir` con cambios sin grabar
- **THEN** la ventana se cierra sin persistir esos cambios

### Requirement: Contenido fiel con controles custom

La ventana SHALL reproducir los controles del VB.NET:

- Nombre y fecha de la consulta, ambos de solo lectura.
- Lista de consultas con las columnas fecha y motivo.
- Motivo multilínea, de hasta 500 caracteres.
- El diagrama del cuerpo humano con sus regiones numeradas y 8 filas de región (entero de 2 dígitos) y perjuicio (texto de hasta 100 caracteres).
- En la exploración física, 20 casillas y 8 campos de texto (descripciones de megalia, adenopatías, tos y alteración de orina, grados de deshidratación y subnutrición, otros y otra conducta), con sus longitudes máximas del VB.NET.

Todos los campos editables SHALL construirse solo con controles custom de la biblioteca QML `Gx*`, y no SHALL mezclarse controles estándar sin tematizar. Los textos de la interfaz SHALL obtenerse con `qsTr()` (o `tr()` en C++) con el inglés como lengua fuente; el portugués SHALL ser portugués europeo (la norma de Guinea-Bisáu, con el Acuerdo Ortográfico de 1990), con los títulos con mayúscula solo inicial y las opciones de los desplegables en mayúsculas como en los demás idiomas.

#### Scenario: Inventario completo de controles

- **WHEN** se abre la ventana
- **THEN** aparecen los datos personales con la lista, el motivo, el diagrama de lesiones con sus 8 filas región/perjuicio, los 7 subgrupos de exploración física con sus casillas y campos, y los 4 botones

#### Scenario: Sin controles estándar mezclados

- **WHEN** se inspeccionan los campos de la ventana
- **THEN** cada campo editable, casilla o rótulo es un control custom `Gx*` de la biblioteca QML

### Requirement: Lista de consultas y consulta en edición

La ventana SHALL abrirse para un paciente con historia de adulto. SHALL mostrar el nombre del paciente y la lista de sus consultas ordenada de la más reciente a la más antigua. Cada fila SHALL mostrar la fecha y hora de la consulta y el motivo.

Al abrir, el formulario SHALL presentar una consulta nueva fechada en el momento actual, con `Nueva Consulta` y `Borrar Consulta` deshabilitados y el foco en el motivo.

Seleccionar una fila de la lista SHALL cargar esa consulta en el formulario y habilitar `Nueva Consulta` y `Borrar Consulta`. `Nueva Consulta` SHALL limpiar el formulario y preparar una consulta nueva fechada en el momento actual, con los dos botones deshabilitados.

Si la carga de la lista falla, SHALL avisar y cerrar la ventana sin bloquear la principal.

#### Scenario: Apertura con consultas previas

- **GIVEN** un paciente con historia de adulto y tres consultas guardadas
- **WHEN** se abre su ventana de consultas de adulto
- **THEN** la lista muestra las tres consultas de la más reciente a la más antigua y el formulario presenta una consulta nueva con la fecha actual

#### Scenario: Seleccionar una consulta

- **GIVEN** la ventana abierta con consultas en la lista
- **WHEN** el usuario selecciona una fila
- **THEN** el formulario muestra los valores guardados de esa consulta y `Nueva Consulta` y `Borrar Consulta` quedan habilitados

#### Scenario: Preparar una consulta nueva

- **GIVEN** una consulta existente cargada en el formulario
- **WHEN** el usuario pulsa `Nueva Consulta`
- **THEN** los campos se limpian, la fecha pasa a ser la actual y `Nueva Consulta` y `Borrar Consulta` quedan deshabilitados

### Requirement: Grabado y borrado sin cerrar la ventana

`Guardar Consulta` SHALL persistir todos los campos en la tabla de consultas de adulto: SHALL insertar si la consulta es nueva y modificar si existe. La fecha y hora de una consulta existente SHALL conservarse, porque identifica la consulta. Tras grabar, la ventana SHALL seguir abierta, la lista SHALL reflejar el cambio y la consulta pasa a estar en edición con `Nueva Consulta` y `Borrar Consulta` habilitados.

`Borrar Consulta` SHALL pedir confirmación y eliminar la consulta en edición. Después, la SHALL quitar de la lista y SHALL dejar el formulario con una consulta nueva.

Si el grabado o el borrado fallan, SHALL avisar sin perder los datos en pantalla.

#### Scenario: Guardar consulta nueva

- **GIVEN** una consulta nueva con motivo y exploración rellenos
- **WHEN** el usuario pulsa `Guardar Consulta`
- **THEN** se inserta la consulta del paciente con su fecha y hora, aparece la primera de la lista, la ventana sigue abierta y `Nueva Consulta` y `Borrar Consulta` quedan habilitados

#### Scenario: Guardar consulta existente

- **GIVEN** una consulta existente seleccionada y modificada
- **WHEN** el usuario pulsa `Guardar Consulta`
- **THEN** se actualiza esa consulta sin cambiar su fecha y hora, y la lista muestra el motivo actualizado

#### Scenario: Borrar consulta con confirmación

- **GIVEN** una consulta existente seleccionada
- **WHEN** el usuario pulsa `Borrar Consulta` y confirma
- **THEN** la consulta se elimina de la base de datos y de la lista, y el formulario presenta una consulta nueva

#### Scenario: Cancelar el borrado

- **GIVEN** una consulta existente seleccionada
- **WHEN** el usuario pulsa `Borrar Consulta` y no confirma
- **THEN** la consulta sigue guardada y en edición
