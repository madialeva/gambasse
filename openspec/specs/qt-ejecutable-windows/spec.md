# Spec: Ejecutable para Windows

## Purpose

Ejecutable autocontenido de Gambasse para Windows de 64 bits: un único `.exe` con Qt, sus plugins y módulos QML y el runtime de C++ enlazados estáticamente, compilado de forma cruzada desde Linux y bajo demanda, que es la distribución de la aplicación para Windows.

## Requirements

### Requirement: Ejecutable autocontenido para Windows
El build de Windows SHALL generarse en Linux con el compilador cruzado GCC 16 y el Qt 6.12 para Windows de toolchain-cpp, en la versión que fija el proyecto. SHALL producir un único ejecutable de la aplicación para Windows de 64 bits. Ese ejecutable MUST llevar dentro, enlazados estáticamente:
- Qt, con los plugins que usa la aplicación: plataforma Windows y offscreen, driver SQLite, imágenes JPEG y SVG, e iconos SVG;
- los módulos QML que importan las vistas;
- el runtime de C++ y el de hilos del compilador.

Las únicas DLLs que puede importar MUST ser DLLs de Windows presentes en Windows 10 1809, el mínimo de Qt 6.12, incluido el runtime universal de C (UCRT). El ejecutable MUST NOT necesitar ningún fichero a su lado para arrancar: ni DLLs, ni plugins, ni `qt.conf`, ni un lanzador.

#### Scenario: Ejecutable copiado a un Windows limpio
- **GIVEN** un PC con Windows 10 o posterior, sin Qt, sin MinGW, sin Visual C++ Redistributable y sin conexión a internet
- **WHEN** se copia `Gambasse.exe` a una carpeta vacía y se abre con doble clic, sin permisos de administrador
- **THEN** la aplicación arranca y muestra el splash y después la pantalla de pacientes

#### Scenario: Instalar los componentes para Windows
- **WHEN** el desarrollador instala los componentes para Windows de toolchain-cpp, en la versión que fija el proyecto, y genera el ejecutable de Windows
- **THEN** el build los encuentra sin más configuración

### Requirement: Comprobación del ejecutable de Windows
La generación del ejecutable de Windows SHALL fallar si el resultado importa alguna DLL que no esté en la lista de DLLs de Windows permitidas. El error MUST nombrar cada DLL que sobra. Al terminar bien SHALL mostrar las DLLs que importa el ejecutable.

Configurar el build de Windows con un Qt que no sea el estático para Windows MUST fallar antes de compilar ningún fichero del proyecto. El mensaje MUST decir qué Qt se encontró y dónde se espera el de Windows. Configurar el proyecto para Windows sin el modo estático MUST fallar del mismo modo y remitir al build de Windows.

#### Scenario: Ejecutable correcto
- **WHEN** se genera el ejecutable de Windows con los componentes instalados
- **THEN** la generación termina sin errores y muestra las DLLs que importa, todas de Windows

#### Scenario: Una DLL que sobra
- **WHEN** el ejecutable resultante importa `Qt6Core.dll`, `libstdc++-6.dll` o `libwinpthread-1.dll`
- **THEN** la generación falla y nombra esa DLL

#### Scenario: Kit de Qt equivocado
- **WHEN** se configura el build de Windows contra un Qt compartido
- **THEN** la configuración falla sin compilar ningún fichero del proyecto
- **AND** el mensaje indica el Qt encontrado y dónde se espera el Qt para Windows

#### Scenario: Build de Windows dinámico
- **WHEN** se configura el proyecto para Windows sin el modo estático
- **THEN** la configuración falla e indica que el build de Windows es el ejecutable autocontenido

### Requirement: Prueba de humo con Wine
Cuando Wine está disponible en la máquina que genera el ejecutable, la generación SHALL probar una copia del ejecutable en un directorio vacío, con un prefijo de Wine temporal y la plataforma offscreen: `--check-db` MUST crear y migrar la base de datos junto al ejecutable.

Si falla, la generación MUST fallar y mostrar la salida de la aplicación. Sin Wine, la generación SHALL avisar de que se salta la prueba y terminar bien. La prueba MUST NOT usar ni modificar el prefijo de Wine del usuario.

#### Scenario: Con Wine
- **WHEN** se genera el ejecutable de Windows en una máquina con Wine
- **THEN** la generación ejecuta `--check-db` bajo Wine y termina bien solo si la base de datos se crea y migra

#### Scenario: Sin Wine
- **WHEN** se genera el ejecutable de Windows en una máquina sin Wine
- **THEN** la generación avisa de que no hizo la prueba de humo y termina bien tras comprobar las DLLs

### Requirement: La misma aplicación en Windows
El ejecutable de Windows SHALL comportarse como el de desarrollo:
- `config.ini`, la base de datos y `fotos/` van en la carpeta del ejecutable, o en la ruta de `--base`;
- crea y migra la base de datos en el primer arranque;
- tiene las mismas vistas, controles, idiomas y temas;
- tiene los mismos modos de diagnóstico (`--check-db` y `--crud-selftest`), cuya salida llega a la consola desde la que se lanzan o a la redirección.

El ejecutable MUST NOT abrir una ventana de consola al arrancar la interfaz. El selector de fotos SHALL ser el diálogo nativo de Windows, como en los paquetes anteriores.

#### Scenario: Primer arranque
- **WHEN** se lanza el ejecutable en una carpeta sin `database.db`
- **THEN** crea y migra la base de datos en esa carpeta y muestra la pantalla de pacientes

#### Scenario: Diagnóstico desde una consola
- **WHEN** se lanza `Gambasse.exe --check-db` desde `cmd.exe` o redirigiendo su salida a un fichero
- **THEN** la salida del diagnóstico aparece en la consola o en el fichero y el proceso termina con éxito

#### Scenario: Idiomas, tema y foto
- **WHEN** se cambia el idioma entre español, portugués e inglés y el tema entre claro y oscuro, y se elige una imagen JPEG como foto de un paciente con el selector
- **THEN** la interfaz se muestra en ese idioma y con ese tema, con los iconos SVG de la barra de título
- **AND** el selector es el diálogo nativo de Windows, y la foto se guarda en `fotos/` y se muestra en la ficha

### Requirement: Actualizar una instalación existente
Una carpeta instalada con un paquete anterior (lanzador `gambasse.exe` en la raíz y la aplicación en `lib/`) SHALL poder actualizarse sustituyendo el ejecutable de la raíz por el nuevo y borrando `lib/`. La aplicación MUST usar la base de datos, `config.ini` y `fotos/` que ya están en la raíz, sin moverlos ni convertirlos más allá de las migraciones del esquema.

#### Scenario: Datos de una instalación anterior
- **GIVEN** una carpeta con el lanzador anterior, `lib/`, `config.ini`, `database.db` con pacientes y `fotos/`
- **WHEN** se sustituye el ejecutable de la raíz por el nuevo, se borra `lib/` y se abre la aplicación
- **THEN** se ven los mismos pacientes, con sus fotos y la configuración de idioma y tema

### Requirement: Build de Windows bajo demanda
El build de Windows SHALL ejecutarse solo cuando el desarrollador lo pide. Nada de lo siguiente MUST necesitar los componentes para Windows ni ejecutar el build de Windows:
- el build de desarrollo;
- la batería de pruebas;
- el paquete Linux;
- el ejecutable estático de Linux;
- el CI.

Un cambio MUST poder darse por terminado sin generar el ejecutable de Windows, salvo que modifique el propio build de Windows.

#### Scenario: Máquina sin los componentes de Windows
- **WHEN** el desarrollador no tiene instalados los componentes para Windows de toolchain-cpp
- **THEN** el build de desarrollo, las pruebas y el paquete Linux funcionan igual

#### Scenario: Generar sin los componentes
- **WHEN** se lanza la generación del ejecutable de Windows sin los componentes instalados
- **THEN** falla antes de compilar, nombra lo que falta e indica cómo instalarlo
