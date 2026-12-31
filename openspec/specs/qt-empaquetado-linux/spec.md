# Spec: Empaquetado Linux

## Purpose

Define la distribución de producción para Linux: una carpeta autocontenida, empaquetada en tar.gz, que se extrae y se ejecuta sin instalar Qt, sin instalador y sin permisos de administrador, con la misma disposición de datos que la distribución de Windows.

## Requirements

### Requirement: Paquete Linux autocontenido en tar.gz
El proyecto SHALL generar, con un único script (`deploy-linux.sh`), una carpeta de distribución Linux x86_64 y su archivo `gambasse-<versión>-linux-x86_64.tar.gz`, donde `<versión>` es la versión del programa declarada en `CMakeLists.txt`. La carpeta SHALL incluir la aplicación, las librerías de Qt que usa, los plugins de Qt (plataforma, imágenes, SQLite), los módulos QML que importa la interfaz y la biblioteca estándar de C++ del compilador del proyecto, de modo que ejecutarla no requiera Qt instalado en el sistema, una biblioteca estándar de C++ tan reciente como la del compilador ni acceso a internet. El archivo SHALL conservar los permisos de ejecución.

#### Scenario: Ejecución en un sistema sin Qt
- **GIVEN** un sistema Linux x86_64 soportado sin Qt instalado
- **WHEN** se extrae el tar.gz y se ejecuta el ejecutable de la raíz de la carpeta
- **THEN** la aplicación arranca y muestra la interfaz sin que el usuario instale ni configure nada más

#### Scenario: Biblioteca estándar de C++ del sistema más antigua
- **GIVEN** un sistema Linux x86_64 soportado cuya biblioteca estándar de C++ es anterior a la de GCC 16
- **WHEN** se ejecuta la aplicación del paquete
- **THEN** arranca usando la biblioteca estándar de C++ incluida en el paquete

#### Scenario: Permisos tras extraer
- **WHEN** se extrae el tar.gz con un gestor de archivos o con `tar`
- **THEN** el ejecutable de la raíz tiene el permiso de ejecución sin que el usuario lo marque

#### Scenario: Carpeta relocalizable
- **WHEN** la carpeta extraída se mueve o copia a otra ruta (por ejemplo, un USB)
- **THEN** la aplicación sigue arrancando desde la nueva ubicación

#### Scenario: Nombre del archivo
- **GIVEN** `CMakeLists.txt` declara la versión `1.0.0`
- **WHEN** se ejecuta `deploy-linux.sh`
- **THEN** se genera `gambasse-1.0.0-linux-x86_64.tar.gz`

### Requirement: Datos junto al ejecutable
La distribución Linux SHALL guardar `config.ini`, la base de datos y `fotos/` en la carpeta extraída, en la raíz y no dentro de `lib/`, igual que la distribución de Windows. El script MUST NOT incluir una base de datos con datos de pacientes en el paquete. Si la base de datos no existe, la aplicación SHALL crearla y migrarla en el primer arranque.

#### Scenario: Primer arranque sin base de datos
- **GIVEN** una carpeta recién extraída sin `database.db`
- **WHEN** se ejecuta la aplicación
- **THEN** se crea `database.db` en la carpeta extraída con el esquema actual y la aplicación abre la pantalla de pacientes vacía

#### Scenario: Persistencia entre ejecuciones
- **GIVEN** un paciente guardado en una ejecución anterior
- **WHEN** se vuelve a ejecutar la aplicación desde la misma carpeta
- **THEN** el paciente y su foto siguen disponibles

#### Scenario: Sin datos de desarrollo en el paquete
- **GIVEN** un `database.db` de desarrollo en la raíz del repositorio
- **WHEN** se genera el paquete
- **THEN** el tar.gz no contiene ningún `database.db`

### Requirement: Compatibilidad declarada
La distribución SHALL documentar la distribución Linux mínima soportada y las librerías de sistema que no incluye (por ejemplo, las de OpenGL y fuentes). La distribución mínima SHALL determinarse por la versión de glibc más alta que exige el contenido del paquete, que el script SHALL mostrar al terminar, y MUST NOT ser más exigente que glibc 2.34. Cuando falte una librería de sistema necesaria, el arranque SHALL fallar con un mensaje que la nombre y el `LEEME-linux.txt` SHALL indicar cómo instalarla.

#### Scenario: Instrucciones para el usuario
- **WHEN** el usuario abre el `LEEME-linux.txt` del paquete
- **THEN** encuentra los pasos para extraer y arrancar la aplicación y la lista de librerías de sistema que puede necesitar

#### Scenario: glibc mínima del paquete
- **WHEN** se genera el paquete
- **THEN** el script muestra la versión de glibc más alta que exige su contenido, que no pasa de 2.34
