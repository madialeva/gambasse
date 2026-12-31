# Spec: Paquetes de publicación

## Purpose

Comprimidos con los ejecutables autocontenidos de Gambasse para Linux y Windows que se publican en cada release, preparados para usuarios finales sin conocimientos técnicos y con las licencias que exige su distribución.

## Requirements

### Requirement: Generación con una sola orden
El proyecto SHALL generar con un único script los comprimidos de publicación de Linux y de Windows y un fichero con sus sumas SHA-256. El script MUST generar antes los dos ejecutables autocontenidos desde el código actual, y sus nombres MUST llevar la versión que declara `CMakeLists.txt`.

#### Scenario: Generar los paquetes
- **GIVEN** `CMakeLists.txt` declara la versión `2.0.0` y los componentes de toolchain-cpp están instalados
- **WHEN** el desarrollador lanza el script
- **THEN** obtiene `gambasse-2.0.0-linux-x86_64.tar.gz`, `gambasse-2.0.0-windows-x86_64.zip` y `SHA256SUMS`
- **AND** `sha256sum -c SHA256SUMS` da por buenos los dos comprimidos

#### Scenario: Ejecutables de una compilación anterior
- **GIVEN** quedan en los directorios de build ejecutables de una versión anterior
- **WHEN** el desarrollador lanza el script
- **THEN** los comprimidos llevan los ejecutables recién generados, no los anteriores

#### Scenario: Falla la generación de un ejecutable
- **WHEN** falla la compilación o la comprobación de uno de los dos ejecutables
- **THEN** el script termina con error y no deja comprimidos nuevos en el directorio de salida

### Requirement: Contenido de los comprimidos
Cada comprimido SHALL contener una única carpeta, con el nombre del comprimido sin su extensión, y en ella solo el ejecutable autocontenido, las instrucciones de su sistema y la carpeta `licenses/`. MUST NOT contener una base de datos, un `config.ini` ni fotos, aunque existan junto al ejecutable en la máquina que lo genera. El ejecutable de Linux MUST conservar el permiso de ejecución.

#### Scenario: Datos junto al ejecutable compilado
- **GIVEN** hay un `database.db` y un `config.ini` junto al ejecutable en el directorio de build
- **WHEN** se generan los comprimidos
- **THEN** ninguno de los dos los contiene

#### Scenario: Extraer en Linux
- **WHEN** el usuario extrae el `.tar.gz` con el gestor de archivos o con `tar`
- **THEN** obtiene una carpeta cuyo `Gambasse` tiene permiso de ejecución

#### Scenario: Extraer en Windows
- **WHEN** el usuario extrae el `.zip` con el Explorador de Windows
- **THEN** obtiene una carpeta con `Gambasse.exe`, `LEEME-windows.txt` y `licenses`, y la aplicación arranca con doble clic

### Requirement: Instrucciones para el usuario final
Cada comprimido SHALL incluir un `LEEME` en español, portugués e inglés, en lenguaje para usuarios sin conocimientos técnicos. MUST explicar cómo extraer y arrancar la aplicación, los avisos del sistema al abrirla por primera vez, dónde se guardan los datos, cómo copiarlos y los requisitos mínimos.

#### Scenario: Aviso de Windows
- **WHEN** Windows muestra «Windows protegió su PC» al abrir la aplicación
- **THEN** el usuario encuentra en `LEEME-windows.txt`, en su idioma, cómo continuar

#### Scenario: Actualizar en Windows
- **GIVEN** una instalación anterior con lanzador y carpeta `lib`
- **WHEN** el usuario sigue los pasos de actualización de `LEEME-windows.txt`
- **THEN** la nueva versión se abre con sus datos anteriores

#### Scenario: Falta una librería en Linux
- **GIVEN** un Ubuntu, Debian o Fedora soportado al que le faltan librerías de sistema que necesita la aplicación
- **WHEN** el usuario ejecuta la orden de instalación de `LEEME-linux.txt` para su distribución
- **THEN** no falta ninguna librería y la aplicación arranca

#### Scenario: Leer las instrucciones en Windows
- **WHEN** el usuario abre `LEEME-windows.txt` con el Bloc de notas
- **THEN** ve los acentos y los saltos de línea correctamente

### Requirement: Licencias y avisos
La carpeta `licenses/` de cada comprimido SHALL incluir la licencia de Gambasse, los textos de la LGPL v3 y la GPL v3, los avisos de los componentes de terceros incluidos en el Qt enlazado, la licencia de la fuente incrustada y la del runtime del compilador. MUST indicar dónde obtener las fuentes de Gambasse, de Qt y de la cadena de compilación, para poder volver a enlazar el ejecutable con otro Qt.

#### Scenario: Avisos de la versión enlazada
- **WHEN** se generan los comprimidos
- **THEN** los avisos de terceros son los de la versión de Qt con la que se enlazaron los ejecutables

#### Scenario: Componentes propios de Windows
- **WHEN** se abre `licenses/` del comprimido de Windows
- **THEN** contiene además las licencias del runtime de MinGW-w64 y de winpthreads

#### Scenario: Falta un texto de licencia
- **WHEN** no se encuentran las fuentes de Qt o el texto de una licencia que nombra uno de sus componentes
- **THEN** el script termina con error, nombra lo que falta y no deja comprimidos nuevos

### Requirement: Comprobación de los comprimidos
El script SHALL probar cada comprimido ya extraído en un directorio vacío: `--check-db` MUST crear y migrar la base de datos. Si falla, el script MUST terminar con error y no dejar comprimidos nuevos. Sin Wine, SHALL avisar de que no prueba el de Windows y continuar.

#### Scenario: Comprimidos correctos
- **WHEN** los dos ejecutables extraídos crean y migran su base de datos
- **THEN** el script termina bien y muestra la ruta, el tamaño y la suma de cada comprimido

#### Scenario: Máquina sin Wine
- **WHEN** se generan los comprimidos en una máquina sin Wine
- **THEN** el script avisa de que no probó el de Windows y genera los dos

### Requirement: Paquetes bajo demanda
Los comprimidos de publicación SHALL generarse solo cuando el desarrollador lo pide. El build de desarrollo, las pruebas y el CI MUST NOT necesitarlos ni generarlos, y el script MUST NOT publicar ni subir nada.

#### Scenario: CI
- **WHEN** el CI se ejecuta sobre un push o un PR
- **THEN** no genera los comprimidos de publicación

#### Scenario: Sin publicación automática
- **WHEN** el script termina bien
- **THEN** los comprimidos quedan solo en la máquina del desarrollador
