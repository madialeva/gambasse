# Spec: Toolchain

## Purpose

Compilador, estándar de C++ y versión de Qt con los que se construye gambasse: C++26 con GCC 16 y Qt 6.12, instalados sin root y los mismos en local y en el CI.

## Requirements

### Requirement: C++26 con Qt 6.12
El proyecto SHALL compilarse en C++26 contra Qt 6.12 en todos sus builds: la aplicación, las pruebas y el paquete Linux. La configuración MUST fallar si encuentra una versión de Qt anterior a 6.12. El código MUST NOT incluir caminos alternativos para otras versiones de Qt.

#### Scenario: Build de desarrollo
- **WHEN** se configura y se compila el preset de desarrollo
- **THEN** todo el código del proyecto se compila en C++26 y enlaza con Qt 6.12

#### Scenario: Qt anterior
- **WHEN** se configura el proyecto apuntando a un Qt 6.6
- **THEN** la configuración falla indicando que se necesita Qt 6.12

### Requirement: Toolchain de toolchain-cpp
El proyecto SHALL obtener su compilador y sus kits de Qt de los componentes de toolchain-cpp, en una versión de toolchain-cpp que fija el proyecto, clonado junto a él. El proyecto MUST NOT incluir scripts que construyan o instalen esas dependencias. Los presets MUST encontrarlas sin variables de entorno, con rutas relativas al directorio padre del proyecto, y los scripts del proyecto MUST usar por defecto el mismo directorio de instalación.

#### Scenario: Máquina nueva
- **WHEN** el desarrollador clona toolchain-cpp junto al proyecto, en la versión fijada, e instala los componentes del build nativo
- **THEN** el preset nativo configura y compila sin más pasos, y `ctest --preset native` pasa

#### Scenario: Ejecutable autocontenido
- **WHEN** el desarrollador instala además el componente del Qt estático de toolchain-cpp para la base `x86-64` y genera el ejecutable autocontenido
- **THEN** el build estático encuentra el kit sin más configuración

#### Scenario: Ejecutable de Windows
- **WHEN** el desarrollador instala además los componentes para Windows de toolchain-cpp, el compilador cruzado y el Qt para Windows, y genera el ejecutable de Windows
- **THEN** el build de Windows encuentra el compilador y los kits de Qt, el de Windows y el de escritorio como host, sin más configuración

#### Scenario: toolchain-cpp en otro sitio
- **WHEN** el desarrollador tiene toolchain-cpp en otra ruta
- **THEN** puede usarlo cambiando las rutas en un `CMakeUserPresets.json` y la variable del directorio de instalación de los scripts, sin tocar ningún fichero versionado

### Requirement: Compilador GCC 16
El proyecto SHALL compilarse con el GCC 16 de toolchain-cpp, en la versión de toolchain-cpp que fija el proyecto: el compilador nativo para Linux y el compilador cruzado para Windows. La configuración MUST fallar antes de compilar ningún fichero del proyecto si el compilador no es GCC 16 o posterior, en cualquier plataforma. El mensaje de error MUST decir qué compilador se encontró y cuál se necesita.

#### Scenario: Compilador del proyecto
- **WHEN** se configura el preset de desarrollo con el GCC 16 de toolchain-cpp
- **THEN** la configuración termina sin errores

#### Scenario: Compilador antiguo
- **WHEN** se configura el proyecto con GCC 14
- **THEN** la configuración falla sin compilar ningún fichero del proyecto e indica que encontró GCC 14 y que se necesita GCC 16

#### Scenario: Compilador cruzado para Windows
- **WHEN** se configura el build de Windows con el compilador cruzado GCC 16 de toolchain-cpp
- **THEN** la configuración termina sin errores

#### Scenario: Kit MinGW de Qt en Windows
- **WHEN** se configura el proyecto en Windows con la MinGW 13.1 del kit de Qt
- **THEN** la configuración falla indicando que se necesita GCC 16
- **AND** el mensaje remite al build de Windows desde Linux

#### Scenario: Instalar el compilador
- **WHEN** el desarrollador, con el GCC 16 del sistema (`gcc-toolset-16`) instalado, instala el componente de compilador nativo de toolchain-cpp, en la versión que fija el proyecto, en una máquina que no lo tiene
- **THEN** el compilador queda construido e instalado sin root, y el preset de desarrollo lo encuentra sin más configuración

#### Scenario: Instalar Qt
- **WHEN** el desarrollador instala el componente del kit de escritorio de Qt de toolchain-cpp, en la versión que fija el proyecto, en una máquina que no lo tiene
- **THEN** Qt 6.12 de escritorio queda instalado sin root, con todo lo que necesitan la aplicación y las pruebas, y el preset de desarrollo lo encuentra sin más configuración

### Requirement: Ejecutables de desarrollo sin preparar el entorno
Los ejecutables que genera el build de desarrollo, la aplicación y las pruebas, SHALL arrancar sin variables de entorno ni configuración del sistema adicionales, aunque la biblioteca estándar de C++ del sistema sea más antigua que la del compilador.

#### Scenario: Aplicación en una shell nueva
- **WHEN** se ejecuta la aplicación compilada con el preset de desarrollo desde una shell sin `LD_LIBRARY_PATH`
- **THEN** arranca usando la biblioteca estándar de C++ de GCC 16

#### Scenario: Pruebas
- **WHEN** se ejecutan las pruebas del preset de desarrollo desde una shell sin `LD_LIBRARY_PATH`
- **THEN** todas las suites arrancan

### Requirement: El CI con la misma toolchain que en local
El CI SHALL compilar y probar el proyecto con el `gcc-toolset-16` del sistema, en la versión exacta de cuyas fuentes construye su compilador nativo la versión fijada de toolchain-cpp, y con Qt instalado por el componente de esa versión. MUST fallar si esa versión de GCC no es la del compilador nativo de toolchain-cpp. La instalación SHALL reutilizarse mientras no cambien la versión de toolchain-cpp, la del toolset ni los componentes, también tras pruebas fallidas. SHALL fallar si qmllint da algún aviso o si algún QML no tiene su formato.

#### Scenario: Versión de GCC desalineada
- **WHEN** el GCC del toolset que instala el CI no es la versión del compilador nativo de la versión fijada de toolchain-cpp
- **THEN** el CI falla e indica las dos versiones

#### Scenario: Versión fijada del toolset
- **WHEN** el repositorio del sistema publica una versión posterior del toolset
- **THEN** el CI sigue instalando la versión de la que toolchain-cpp construye su compilador nativo

#### Scenario: Segunda ejecución
- **WHEN** el CI se ejecuta de nuevo sin cambiar la versión de toolchain-cpp ni sus componentes
- **THEN** reutiliza la toolchain instalada sin volver a instalar Qt

#### Scenario: Cambio de versión de toolchain-cpp
- **WHEN** un cambio fija otra versión de toolchain-cpp
- **THEN** el CI vuelve a instalar la toolchain con esa versión

#### Scenario: Aviso de qmllint
- **WHEN** un cambio introduce un fichero QML con un aviso de qmllint
- **THEN** el CI falla y muestra el aviso

#### Scenario: Ejecución completa
- **WHEN** se abre un pull request sin problemas de compilación, pruebas ni QML
- **THEN** el CI compila con GCC 16 y Qt 6.12, revisa el QML y pasa todas las pruebas

### Requirement: Ejecución del CI
El CI SHALL ejecutarse en cada pull request, en cada push a una rama `develop/**` o `release/**`, y cuando el desarrollador lo lanza a mano sobre cualquier rama. Una ejecución nueva de la misma rama o del mismo pull request SHALL cancelar la que esté en curso. La comprobación de la versión del programa contra el nombre de la rama SHALL hacerse solo en los push. El CI MUST NOT tener permisos para escribir en el repositorio.

#### Scenario: Rama de un cambio antes del PR
- **WHEN** el desarrollador lanza el CI a mano sobre una rama `change/**` que aún no tiene PR
- **THEN** el CI compila, revisa el QML y pasa las pruebas sobre esa rama, como en un PR
- **AND** no compara la versión del programa con el nombre de la rama

#### Scenario: Push seguido
- **WHEN** se hace push a un PR mientras su ejecución anterior sigue en curso
- **THEN** la ejecución anterior se cancela y solo termina la nueva

#### Scenario: Push a la rama de desarrollo
- **WHEN** se hace push a `develop/vX.Y.Z`
- **THEN** el CI se ejecuta y comprueba que la versión del programa es `X.Y.Z`
