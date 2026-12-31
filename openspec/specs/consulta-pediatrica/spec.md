# consulta-pediatrica Specification

## Purpose
Define la ventana de consultas pediátricas de la aplicación Qt. Es la migración fiel del `FrmConsultaPediatrica` de VB.NET: lista de las consultas del paciente, diagnóstico de enfermería, exploración física por sistemas en pestañas, tratamientos indicados y recomendaciones de cuidado, con ciclo nueva/grabar/borrar sobre la tabla de consultas pediátricas, construida solo con controles custom de la biblioteca QML `Gx*`.

## Requirements

### Requirement: Geometría fiel al VB.NET en ventana pequeña

La ventana SHALL presentar un área de contenido de 1008×561 con posicionamiento absoluto idéntico al diseñador VB.NET:

- `Dados pessoais` en (2,2) 567×147, con el subgrupo `Lista de consultas` en (7,43) 554×100.
- `Motivo da consulta` en (575,2) 430×68.
- El desplegable de diagnóstico de enfermería en (575,76) 426×22 y el campo de otro diagnóstico en (616,113) 385×36.
- `Exploração física` en (2,155) 999×211, con una zona de 11 pestañas en (6,19) 988×182: `Sinais clínicos`, `Respiratório`, `Eliminação`, `Circulatório`, `Pele`, `Olho`, `Ouvido`, `Boca`, `Abdómen/pélvis`, `Neurológico` y `Endócrino`.
- Una segunda zona de 3 pestañas en (12,380) 820×173: `Tratamentos indicados (1-5)`, `Tratamentos indicados (6-10)` y `Recomendações de cuidados da criança`.
- Los 4 botones en columna, de 158×32: `Salir` en (837,388), `Guardar Consulta` en (838,430), `Nueva Consulta` en (837,471) y `Borrar Consulta` en (838,511).

La ventana SHALL ser plenamente usable a ese tamaño sin recortes ni barras de desplazamiento. Solo se admiten ajustes de pocos píxeles necesarios para los títulos de sección o para que los rótulos de las pestañas quepan, y SHALL documentarse en el diseño del change.

#### Scenario: Apertura a tamaño base

- **WHEN** se abre la ventana de consultas pediátricas
- **THEN** todos los grupos, las dos zonas de pestañas, la lista y los botones caben en 1008×561 y son usables sin recortes ni desplazamiento

#### Scenario: Rótulos de pestañas completos

- **WHEN** se muestra la zona de 11 pestañas en inglés, español o portugués
- **THEN** todas las pestañas son visibles a la vez y ningún rótulo se recorta

### Requirement: Barra de título propia solo con cerrar

La ventana SHALL ser un diálogo modal sin decoración del sistema. SHALL usar la misma barra de título propia que las ventanas de historia (logo, título `Pediatric Consultation` traducido, arrastre para mover) y SHALL mostrar, de los botones de ventana, solo el de cerrar, precedido por los dos botones de zoom que define `zoom-ventanas-hijas`. El botón de cerrar SHALL cerrar la ventana sin grabar.

#### Scenario: Solo botón de cerrar

- **WHEN** se muestra la barra de título de la ventana de consultas pediátricas
- **THEN** de los botones de ventana solo aparece el de cerrar, precedido por los dos botones de zoom; no hay botones de minimizar ni maximizar/restaurar

#### Scenario: Cierre sin grabar

- **WHEN** el usuario pulsa el botón de cerrar o `Salir` con cambios sin grabar
- **THEN** la ventana se cierra sin persistir esos cambios

### Requirement: Contenido fiel con controles custom y pestañas

La ventana SHALL reproducir los controles del VB.NET:

- Nombre y fecha de la consulta, ambos de solo lectura.
- Lista de consultas con las columnas fecha y motivo.
- Motivo multilínea, de hasta 500 caracteres.
- Diagnóstico de enfermería y otro diagnóstico.
- En las 11 pestañas de exploración física:
  - Peso (kg, 2 decimales), talla, temperatura (ºC, 1 decimal), glucosa, frecuencia cardiaca, saturación de oxígeno y días de tos, con sus decimales.
  - Los desplegables de cada sistema.
  - Las casillas de cada sistema, incluida `Tosse`.
  - Los campos de texto de cada sistema.
- 10 filas de tratamiento indicado con principio activo, descripción, vía, días, dosis, frecuencia y perfusión en ml/h (entero).
- 5 recomendaciones de cuidado.

Todos los campos editables SHALL construirse solo con controles custom de la biblioteca QML `Gx*`. Las dos zonas de pestañas SHALL usar el mismo componente de pestañas tematizado que la historia de embarazo. Los textos de la interfaz SHALL obtenerse con `qsTr()` (o `tr()` en C++) con el inglés como lengua fuente; el portugués SHALL ser portugués europeo (la norma de Guinea-Bisáu, con el Acuerdo Ortográfico de 1990), con los títulos con mayúscula solo inicial y las opciones de los desplegables en mayúsculas como en los demás idiomas.

#### Scenario: Inventario completo de controles

- **WHEN** se recorren las pestañas de la ventana
- **THEN** cada pestaña muestra sus controles del VB.NET y la ventana presenta además los datos personales con la lista, el motivo, el diagnóstico, las 10 filas de tratamiento, las 5 recomendaciones y los 4 botones

#### Scenario: Casilla de tos persistida

- **GIVEN** una consulta pediátrica con la casilla `Tosse` marcada y 3 días de tos
- **WHEN** se graba y se vuelve a seleccionar la consulta
- **THEN** la casilla `Tosse` aparece marcada y los días de tos valen 3

### Requirement: Desplegables de dominio en el idioma activo

Cada desplegable SHALL ofrecer las opciones de su dominio del VB.NET, empezando por la opción vacía `-`, y SHALL persistir el entero de la opción, independiente del idioma. Los dominios son:

- Diagnóstico de enfermería, relación peso/altura y altura/edad, consciencia, estado mental, perímetro braquial y tests.
- Tipo de tiraje y severidades.
- Secreciones, heces, orina y vómitos.
- Relleno capilar y cianosis.
- Exantema, infección y edema.
- Secreción ocular, dolor de oído, secreción del oído y otoscopia.
- Amígdalas, dolor de boca y signos abdominales.
- Recomendaciones de cuidado.
- Principios activos, vías de administración y días de administración.

Los principios activos SHALL conservar sus códigos del VB.NET, incluidos los no consecutivos (`OTROS:`, `Desinfectante:` y `Tratamiento local:` con los códigos 1000–1002). Las opciones SHALL mostrarse en el idioma activo y reetiquetarse en caliente al cambiar de idioma, conservando la selección.

#### Scenario: Desplegables en el idioma activo

- **GIVEN** la ventana de consultas pediátricas abierta con la interfaz en inglés
- **WHEN** se despliega cualquier desplegable de dominio
- **THEN** sus opciones se muestran en inglés; al cambiar a español o portugués se muestran en ese idioma sin perder la selección

#### Scenario: Valor persistido independiente del idioma

- **GIVEN** una consulta grabada con un principio activo de código 1001 con la interfaz en portugués
- **WHEN** se reabre la consulta con la interfaz en inglés
- **THEN** el desplegable muestra la misma opción en inglés y la base de datos guarda el entero 1001

### Requirement: Lista de consultas y consulta en edición

La ventana SHALL abrirse para un paciente con historia pediátrica. SHALL mostrar el nombre del paciente y la lista de sus consultas ordenada de la más reciente a la más antigua. Cada fila SHALL mostrar la fecha y hora de la consulta y el motivo.

Al abrir, el formulario SHALL presentar una consulta nueva fechada en el momento actual, con `Nueva Consulta` y `Borrar Consulta` deshabilitados, la primera pestaña de cada zona seleccionada y el foco en el motivo.

Seleccionar una fila SHALL cargar esa consulta y habilitar `Nueva Consulta` y `Borrar Consulta`. `Nueva Consulta` SHALL limpiar el formulario (desplegables en `-`, casillas desmarcadas, numéricos a cero) y preparar una consulta nueva fechada en el momento actual, con los dos botones deshabilitados.

Si la carga de la lista falla, SHALL avisar y cerrar la ventana sin bloquear la principal.

#### Scenario: Apertura con consultas previas

- **GIVEN** un paciente con historia pediátrica y consultas guardadas
- **WHEN** se abre su ventana de consultas pediátricas
- **THEN** la lista muestra sus consultas de la más reciente a la más antigua y el formulario presenta una consulta nueva con la fecha actual

#### Scenario: Seleccionar una consulta

- **GIVEN** la ventana abierta con consultas en la lista
- **WHEN** el usuario selecciona una fila
- **THEN** todas las pestañas muestran los valores guardados de esa consulta y `Nueva Consulta` y `Borrar Consulta` quedan habilitados

#### Scenario: Preparar una consulta nueva

- **GIVEN** una consulta existente cargada en el formulario
- **WHEN** el usuario pulsa `Nueva Consulta`
- **THEN** todos los campos de todas las pestañas vuelven a su valor vacío, la fecha pasa a ser la actual y `Nueva Consulta` y `Borrar Consulta` quedan deshabilitados

### Requirement: Grabado y borrado sin cerrar la ventana

`Guardar Consulta` SHALL persistir todos los campos de todas las pestañas en la tabla de consultas pediátricas: SHALL insertar si la consulta es nueva y modificar si existe, conservando la fecha y hora de una consulta existente. Las columnas de la tabla que la ventana no gestiona SHALL conservar su valor. Tras grabar, la ventana SHALL seguir abierta, la lista SHALL reflejar el cambio y `Nueva Consulta` y `Borrar Consulta` SHALL quedar habilitados.

`Borrar Consulta` SHALL pedir confirmación y eliminar la consulta en edición. Después, la SHALL quitar de la lista y SHALL dejar el formulario con una consulta nueva.

Si el grabado o el borrado fallan, SHALL avisar sin perder los datos en pantalla.

#### Scenario: Guardar consulta nueva

- **GIVEN** una consulta nueva con campos rellenos en varias pestañas y dos tratamientos indicados
- **WHEN** el usuario pulsa `Guardar Consulta`
- **THEN** se inserta la consulta con su fecha y hora, aparece la primera de la lista, la ventana sigue abierta y al volver a seleccionarla todas las pestañas conservan sus valores

#### Scenario: Guardar consulta existente

- **GIVEN** una consulta existente seleccionada y modificada
- **WHEN** el usuario pulsa `Guardar Consulta`
- **THEN** se actualiza esa consulta sin cambiar su fecha y hora ni las columnas no gestionadas

#### Scenario: Borrar consulta con confirmación

- **GIVEN** una consulta existente seleccionada
- **WHEN** el usuario pulsa `Borrar Consulta` y confirma
- **THEN** la consulta se elimina de la base de datos y de la lista, y el formulario presenta una consulta nueva
