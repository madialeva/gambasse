# consulta-embarazo Specification

## Purpose
Define la ventana de consultas de embarazo de la aplicación Qt. Es la migración fiel del `FrmConsultaMullerGravida` de VB.NET: lista de las consultas de la paciente, tratamientos dados en la consulta con las pautas fijas informativas, exploración física y ciclo nueva/grabar/borrar sobre la tabla de consultas de embarazo, construida solo con controles custom de la biblioteca QML `Gx*`.

## Requirements

### Requirement: Geometría fiel al VB.NET en ventana pequeña

La ventana SHALL presentar un área de contenido de 1008×341 con posicionamiento absoluto idéntico al diseñador VB.NET:

- `Dados pessoais` en (2,2) 555×201, con el subgrupo `Lista de consultas` en (7,43) 544×152.
- `Motivo da consulta` en (565,2) 440×68.
- `Tratamentos dados agora` en (565,76) 441×174.
- `Exploração física` en (2,209) 555×126, con los subgrupos anidados `Altura uterina` en (210,11) 126×66, `Urina` en (341,11) 115×66 y `Edemas` en (465,11) 84×83.
- Los 4 botones: `Nueva Consulta` en (846,262) 158×32, `Guardar Consulta` en (569,300) 158×32, `Salir` en (735,300) 103×32 y `Borrar Consulta` en (846,300) 158×32.

La ventana SHALL ser plenamente usable a ese tamaño sin recortes ni barras de desplazamiento. Solo se admiten ajustes de pocos píxeles necesarios para el título de sección sobre el borde, y SHALL documentarse en el diseño del change.

#### Scenario: Apertura a tamaño base

- **WHEN** se abre la ventana de consultas de embarazo
- **THEN** todos los grupos, campos, la lista y los botones caben en 1008×341 y son usables sin recortes ni desplazamiento

#### Scenario: Fidelidad de posiciones

- **WHEN** se compara cada control con el diseñador `FrmConsultaMullerGravida.Designer.vb`
- **THEN** cada grupo, subgrupo, campo y botón conserva su ubicación y tamaño originales, salvo los ajustes documentados

### Requirement: Barra de título propia solo con cerrar

La ventana SHALL ser un diálogo modal sin decoración del sistema. SHALL usar la misma barra de título propia que las ventanas de historia (logo, título `Pregnancy Consultation` traducido, arrastre para mover) y SHALL mostrar, de los botones de ventana, solo el de cerrar, precedido por los dos botones de zoom que define `zoom-ventanas-hijas`. El botón de cerrar SHALL cerrar la ventana sin grabar.

#### Scenario: Solo botón de cerrar

- **WHEN** se muestra la barra de título de la ventana de consultas de embarazo
- **THEN** de los botones de ventana solo aparece el de cerrar, precedido por los dos botones de zoom; no hay botones de minimizar ni maximizar/restaurar

#### Scenario: Cierre sin grabar

- **WHEN** el usuario pulsa el botón de cerrar o `Salir` con cambios sin grabar
- **THEN** la ventana se cierra sin persistir esos cambios

### Requirement: Contenido fiel con controles custom

La ventana SHALL reproducir los controles del VB.NET:

- Nombre y fecha de la consulta, ambos de solo lectura.
- Lista de consultas con las columnas fecha y motivo.
- Motivo multilínea, de hasta 500 caracteres.
- En los tratamientos dados ahora, 4 filas editables de dosis, medicamento y próxima dosis (Ca, vitamina C, otras vitaminas y profilaxis de la malaria; texto de hasta 50 caracteres) y 3 filas de pauta fija de solo lectura:
  - Fe: `60 mg/dia`, `Sulfato ferroso`, `Até ao parto`.
  - Ácido fólico: `4 mg/dia`, `Vitamina B9`, `Até ao 5.º mês`.
  - Desparasitación: `2.º/3.º trim.`, `Mebendazol`, `Dose única`.
- En la exploración física:
  - Peso (kg, 1 decimal) y temperatura (ºC, 1 decimal).
  - Altura y perímetro abdominal (cm, enteros).
  - Vómitos, auscultación fetal y posición fetal (texto de hasta 100 caracteres).
  - Altura uterina en semanas y centímetros (enteros).
  - Las casillas de orina (leucocitosis, proteinuria) y de edemas (MMI, cara, general).

Las filas de pauta fija son informativas y no SHALL persistirse. Todos los campos editables SHALL construirse solo con controles custom de la biblioteca QML `Gx*`. Los textos de la interfaz SHALL obtenerse con `qsTr()` (o `tr()` en C++) con el inglés como lengua fuente; el portugués SHALL ser portugués europeo (la norma de Guinea-Bisáu, con el Acuerdo Ortográfico de 1990), con los títulos con mayúscula solo inicial y las opciones de los desplegables en mayúsculas como en los demás idiomas.

#### Scenario: Inventario completo de controles

- **WHEN** se abre la ventana
- **THEN** aparecen los datos personales con la lista, el motivo, las 7 filas de tratamientos con sus rótulos, la exploración física con sus 3 subgrupos anidados, y los 4 botones

#### Scenario: Pautas fijas de solo lectura

- **WHEN** el usuario intenta editar las filas de hierro, ácido fólico o desparasitación
- **THEN** los campos no son editables, muestran la pauta fija en el idioma activo y no se graban con la consulta

### Requirement: Lista de consultas y consulta en edición

La ventana SHALL abrirse para una paciente con historia de embarazo. SHALL mostrar el nombre de la paciente y la lista de sus consultas ordenada de la más reciente a la más antigua. Cada fila SHALL mostrar la fecha y hora de la consulta y el motivo.

Al abrir, el formulario SHALL presentar una consulta nueva fechada en el momento actual, con `Nueva Consulta` y `Borrar Consulta` deshabilitados y el foco en el motivo.

Seleccionar una fila SHALL cargar esa consulta y habilitar `Nueva Consulta` y `Borrar Consulta`. `Nueva Consulta` SHALL limpiar el formulario y preparar una consulta nueva fechada en el momento actual, con los dos botones deshabilitados.

Si la carga de la lista falla, SHALL avisar y cerrar la ventana sin bloquear la principal.

#### Scenario: Apertura con consultas previas

- **GIVEN** una paciente con historia de embarazo y consultas guardadas
- **WHEN** se abre su ventana de consultas de embarazo
- **THEN** la lista muestra sus consultas de la más reciente a la más antigua y el formulario presenta una consulta nueva con la fecha actual

#### Scenario: Seleccionar una consulta

- **GIVEN** la ventana abierta con consultas en la lista
- **WHEN** la usuaria selecciona una fila
- **THEN** el formulario muestra los valores guardados de esa consulta, incluidos peso y temperatura con su decimal, y `Nueva Consulta` y `Borrar Consulta` quedan habilitados

#### Scenario: Preparar una consulta nueva

- **GIVEN** una consulta existente cargada en el formulario
- **WHEN** se pulsa `Nueva Consulta`
- **THEN** los campos editables se limpian, las pautas fijas se mantienen, la fecha pasa a ser la actual y `Nueva Consulta` y `Borrar Consulta` quedan deshabilitados

### Requirement: Grabado y borrado sin cerrar la ventana

`Guardar Consulta` SHALL persistir todos los campos editables en la tabla de consultas de embarazo: SHALL insertar si la consulta es nueva y modificar si existe, conservando la fecha y hora de una consulta existente. Tras grabar, la ventana SHALL seguir abierta, la lista SHALL reflejar el cambio y `Nueva Consulta` y `Borrar Consulta` SHALL quedar habilitados.

`Borrar Consulta` SHALL pedir confirmación y eliminar la consulta en edición. Después, la SHALL quitar de la lista y SHALL dejar el formulario con una consulta nueva.

Si el grabado o el borrado fallan, SHALL avisar sin perder los datos en pantalla.

#### Scenario: Guardar consulta nueva

- **GIVEN** una consulta nueva con motivo y exploración rellenos
- **WHEN** se pulsa `Guardar Consulta`
- **THEN** se inserta la consulta con su fecha y hora, aparece la primera de la lista y la ventana sigue abierta con `Nueva Consulta` y `Borrar Consulta` habilitados

#### Scenario: Guardar consulta existente

- **GIVEN** una consulta existente seleccionada y modificada
- **WHEN** se pulsa `Guardar Consulta`
- **THEN** se actualiza esa consulta sin cambiar su fecha y hora

#### Scenario: Borrar consulta con confirmación

- **GIVEN** una consulta existente seleccionada
- **WHEN** se pulsa `Borrar Consulta` y se confirma
- **THEN** la consulta se elimina de la base de datos y de la lista, y el formulario presenta una consulta nueva
