# Spec: Ejecutable estático

## Purpose

Ejecutable autocontenido de Gambasse para Linux: un único fichero con Qt, sus plugins y módulos QML y el runtime de C++ enlazados estáticamente, que se puede copiar a otro equipo Linux y ejecutar sin instalar Qt ni las dependencias locales del proyecto. Se genera bajo demanda en la máquina del desarrollador, fuera del CI y del trabajo de cada cambio.

## Requirements

### Requirement: Ejecutable autocontenido
El build estático SHALL producir un único ejecutable de la aplicación. Ese ejecutable MUST llevar dentro, enlazados estáticamente:
- Qt, con los plugins que usa la aplicación: plataforma X11 y offscreen, driver SQLite, imágenes JPEG y SVG, e iconos SVG;
- los módulos QML que importan las vistas;
- el runtime de C++.

Sus dependencias dinámicas MUST ser solo librerías del sistema operativo: glibc, OpenGL/EGL, las de X11, fontconfig, freetype, zlib y las que estas arrastran. El ejecutable MUST NOT llevar run path ni depender de ninguna ruta del directorio de dependencias locales ni del árbol de build.

#### Scenario: Ejecutable copiado a otro directorio
- **WHEN** se copia el ejecutable a un directorio vacío y se lanza desde una shell sin `LD_LIBRARY_PATH` ni variables de Qt
- **THEN** arranca y muestra la ventana de la aplicación, sin `qt.conf`, `lib/` ni ningún otro fichero a su lado

#### Scenario: Otra distribución sin las dependencias locales
- **WHEN** se ejecuta el ejecutable en un sistema Linux de otra distribución, con glibc igual o posterior a la de la máquina que lo compiló, sus librerías de escritorio y ningún fichero del directorio de dependencias locales
- **THEN** arranca y muestra la ventana de la aplicación

### Requirement: Comprobación del ejecutable
La generación del ejecutable estático SHALL fallar en cualquiera de estos casos, y el error MUST nombrar cada librería, run path o nivel de CPU que sobra:
- el resultado necesita una librería compartida de Qt o del runtime de C++;
- necesita una librería del directorio de dependencias locales;
- lleva run path;
- declara que necesita un nivel de CPU superior a la base `x86-64`.

Configurar el build estático con un Qt que no es estático MUST fallar antes de compilar ningún fichero del proyecto. El mensaje MUST decir qué Qt se encontró y dónde se espera el estático.

#### Scenario: Ejecutable correcto
- **WHEN** se genera el ejecutable estático con el kit estático instalado
- **THEN** la generación termina sin errores y muestra las librerías dinámicas que necesita el ejecutable, todas del sistema operativo

#### Scenario: Una librería compartida que sobra
- **WHEN** el ejecutable resultante necesita `libQt6Core.so.6` o `libstdc++.so.6`
- **THEN** la generación falla y nombra esa librería

#### Scenario: Un nivel de CPU que sobra
- **WHEN** el ejecutable resultante declara que necesita `x86-64-v2`
- **THEN** la generación falla y nombra ese nivel

#### Scenario: Kit de Qt compartido
- **WHEN** se configura el build estático contra el kit de escritorio compartido
- **THEN** la configuración falla sin compilar ningún fichero del proyecto
- **AND** el mensaje indica que ese Qt no es estático y dónde se espera el Qt estático

### Requirement: La misma aplicación que el build de desarrollo
El ejecutable estático SHALL comportarse como el de desarrollo:
- `config.ini`, la base de datos y `fotos/` van junto al ejecutable, o en la ruta de `--base`;
- crea y migra la base de datos en el primer arranque;
- tiene las mismas vistas, controles, idiomas y temas;
- tiene los mismos modos de diagnóstico.

El selector de fotos MUST ser el de Qt Quick, con el idioma y el tema de la aplicación, como en el paquete Linux, y no un diálogo del escritorio.

#### Scenario: Primer arranque
- **WHEN** se lanza el ejecutable estático en un directorio sin `database.db`
- **THEN** crea y migra la base de datos junto al ejecutable y muestra la pantalla de pacientes

#### Scenario: Diagnóstico sin pantalla
- **WHEN** se lanza el ejecutable estático con `--check-db`, con `QT_QPA_PLATFORM=offscreen` y un entorno vacío (`env -i`)
- **THEN** termina con éxito, como el ejecutable de desarrollo

#### Scenario: Idiomas, tema y selector de fotos
- **WHEN** se cambia el idioma entre español, portugués e inglés y el tema entre claro y oscuro, y se abre el selector de fotos de un paciente
- **THEN** la interfaz y el selector se muestran en ese idioma y con ese tema
- **AND** los iconos SVG de la barra de título se ven como en el ejecutable de desarrollo

#### Scenario: Foto de un paciente
- **WHEN** se elige una imagen JPEG como foto de un paciente
- **THEN** se guarda en `fotos/` junto al ejecutable y se muestra en la ficha, como en el ejecutable de desarrollo

### Requirement: Build bajo demanda
El build estático SHALL ejecutarse solo cuando el desarrollador lo pide. Nada de lo siguiente MUST necesitar el Qt estático ni ejecutar el build estático:
- el build de desarrollo;
- la batería de pruebas;
- el paquete Linux;
- el CI.

Un cambio MUST poder darse por terminado sin generar el ejecutable estático, salvo que modifique el propio build estático.

#### Scenario: Máquina sin el kit estático
- **WHEN** se configura y se prueba el preset de desarrollo en una máquina sin el Qt estático
- **THEN** compila y `ctest --preset native` pasa como antes

#### Scenario: CI
- **WHEN** el CI se ejecuta sobre un push o un PR
- **THEN** no descarga ni compila el kit estático ni el ejecutable estático

#### Scenario: Cambio que no toca el build estático
- **WHEN** un cambio modifica la lógica o las vistas sin tocar los scripts ni la configuración del build estático
- **THEN** se da por terminado con las comprobaciones habituales, sin generar el ejecutable estático

### Requirement: Arranque en CPU x86-64 antiguas
El ejecutable estático SHALL arrancar en cualquier CPU x86-64, también en las anteriores al nivel `x86-64-v2`, como las Intel Core 2 o las AMD Phenom. Para ello MUST NOT declarar que necesita un nivel de CPU superior a la base `x86-64`, aunque los objetos de arranque de la máquina que lo compila declaren uno superior.

#### Scenario: Diagnóstico en una CPU anterior a x86-64-v2
- **WHEN** se lanza el ejecutable estático con `--check-db`, con `QT_QPA_PLATFORM=offscreen` y un entorno vacío (`env -i`), en una CPU sin SSE4.2 ni POPCNT
- **THEN** termina con éxito, sin el error `CPU ISA level is lower than required`
- **AND** no termina con `Illegal instruction`

#### Scenario: Interfaz en un ordenador antiguo
- **WHEN** se lanza el ejecutable estático en un ordenador con una CPU anterior a `x86-64-v2`, con Linux y un escritorio X11
- **THEN** arranca y muestra la ventana de la aplicación

#### Scenario: Máquina de compilación que declara un nivel superior
- **WHEN** se genera el ejecutable estático en una distribución cuyos objetos de arranque de glibc declaran `x86-64-v2`
- **THEN** el ejecutable generado no declara que necesite un nivel superior a la base `x86-64`
