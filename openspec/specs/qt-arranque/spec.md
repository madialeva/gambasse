# Spec: Arranque de la aplicación Qt

## Purpose

Define el arranque y la configuración global de la aplicación Qt del dispensario:
despliegue autocontenido (MinGW, sin dependencias de sistema), pantalla de Splash,
conexión a la base de datos SQLite, selección de idioma (Español/Portugués con
banderas) y selección de tema visual (claro/oscuro).

## Requirements

### Requirement: Despliegue autocontenido en un único ejecutable
La aplicación Qt SHALL distribuirse en Windows como un único ejecutable autocontenido (`Gambasse.exe`) que se ejecute en los PCs destino sin instalar runtimes del sistema, sin acceso a internet y sin permisos de administrador. La carpeta de distribución SHALL contener ese ejecutable y, junto a él, el `config.ini`, la base de datos y `fotos/`, que la aplicación crea si no existen. La aplicación SHALL localizar su configuración y sus datos en la carpeta del ejecutable, o en la ruta indicada con `--base`. La distribución MUST NOT incluir lanzador, subdirectorio `lib/`, DLLs ni plugins de Qt o de MinGW.

#### Scenario: Ejecución en PC limpio sin internet
- **GIVEN** un PC con Windows 10 o superior sin Qt instalado y sin conexión a internet
- **WHEN** se copia `Gambasse.exe` a una carpeta y se ejecuta
- **THEN** la aplicación arranca correctamente sin pedir el Visual C++ Redistributable ni ningún otro instalador

#### Scenario: Estructura de la carpeta de distribución
- **GIVEN** una carpeta en la que se ha ejecutado la aplicación
- **WHEN** se inspecciona
- **THEN** contiene `Gambasse.exe`, el `config.ini`, la base de datos y `fotos/`, sin `lib/` ni DLLs

#### Scenario: Localización de configuración y datos
- **GIVEN** la aplicación arrancada con doble clic sobre `Gambasse.exe`
- **WHEN** necesita su `config.ini`, la base de datos o las fotos
- **THEN** los localiza en la carpeta del ejecutable

#### Scenario: Ruta base explícita
- **GIVEN** la aplicación arrancada con `--base <carpeta>`
- **WHEN** necesita su `config.ini`, la base de datos o las fotos
- **THEN** los localiza en `<carpeta>` y no en la del ejecutable

#### Scenario: Compilación con MinGW
- **GIVEN** el proyecto configurado para Windows con el compilador cruzado GCC 16 de toolchain-cpp
- **WHEN** se compila
- **THEN** el ejecutable resultante no depende de `vcruntime140.dll`/`msvcp140.dll` ni de las DLLs del runtime de MinGW, y solo importa DLLs de Windows

### Requirement: Pantalla de Splash inicial
La aplicación SHALL mostrar al arrancar una pantalla de presentación (Splash) sin bordes, centrada en la pantalla, con la imagen de logotipo escalada a **560×430 píxeles**, que se cierra automáticamente tras 3 segundos dando paso a la ventana principal. La ventana principal SHALL mostrarse maximizada por defecto si no hay geometría guardada en `config.ini`, o en modo ventana normal centrada en el área disponible de su pantalla si el usuario la dejó restaurada (según `qt-pantalla-pacientes`).

#### Scenario: Arranque normal
- **GIVEN** la aplicación se inicia con un recurso de logotipo de cualquier dimensión nativa
- **WHEN** se ejecuta el `.exe`
- **THEN** aparece la pantalla de Splash sin bordes, centrada, con tamaño 560×430 y el logotipo ajustado a esa área

#### Scenario: Transición a la pantalla principal
- **GIVEN** la pantalla de Splash visible y un `config.ini` sin geometría guardada de la ventana principal
- **WHEN** transcurren 3 segundos
- **THEN** la pantalla de Splash se cierra y la ventana principal se muestra maximizada

#### Scenario: Transición a la pantalla principal en modo normal guardado
- **GIVEN** la pantalla de Splash visible y un `config.ini` con la ventana principal en modo normal
- **WHEN** transcurren 3 segundos
- **THEN** la pantalla de Splash se cierra y la ventana principal se muestra en modo normal centrada en el área disponible de su pantalla

### Requirement: Interfaz multidioma (Español, Portugués e Inglés)
Todos los textos de la interfaz SHALL ser traducibles y la aplicación SHALL permitir seleccionar el idioma entre Español, Portugués e Inglés, persistiendo la elección entre ejecuciones. La traducción cubre únicamente la interfaz, no el contenido de datos. El selector de idioma SHALL presentarse como un botón que muestra la **bandera** y el **nombre** del idioma activo, y cuyo desplegable lista cada idioma con su bandera y su nombre.

#### Scenario: Selección de idioma
- **GIVEN** la aplicación instalada
- **WHEN** el usuario elige un idioma (Español, Portugués o Inglés)
- **THEN** todos los textos de los controles (etiquetas, cabeceras de columna, botones, mensajes, títulos) se muestran en el idioma elegido

#### Scenario: Bandera e identificación del idioma
- **GIVEN** la pantalla principal
- **WHEN** se observa el botón de idioma y su desplegable
- **THEN** el botón muestra la bandera y el nombre del idioma activo, y cada opción del desplegable muestra su bandera junto al nombre del idioma, incluida la bandera del Reino Unido para el Inglés

#### Scenario: Inglés como idioma origen
- **GIVEN** la interfaz en Español o Portugués
- **WHEN** el usuario elige Inglés
- **THEN** se muestran los textos de origen en inglés, sin cargar ningún catálogo de traducción

#### Scenario: Persistencia del idioma
- **GIVEN** un idioma seleccionado previamente
- **WHEN** la aplicación se vuelve a abrir
- **THEN** arranca directamente en el idioma guardado

#### Scenario: Idioma por defecto
- **GIVEN** una instalación sin idioma configurado
- **WHEN** la aplicación arranca por primera vez
- **THEN** se muestra en Portugués (comportamiento actual) hasta que el usuario elija otro

### Requirement: Selección de tema claro u oscuro
La aplicación SHALL permitir elegir entre un tema visual claro y uno oscuro mediante un botón con iconos de sol (claro) y luna (oscuro), siendo el tema **claro el por defecto**, y SHALL persistir la elección entre ejecuciones. El tema claro SHALL usar un fondo blanco roto (no brillante) con tipografía oscura.

#### Scenario: Tema por defecto
- **GIVEN** una instalación sin tema configurado
- **WHEN** la aplicación arranca por primera vez
- **THEN** se muestra con el tema claro (fondo blanco roto y texto oscuro)

#### Scenario: Cambio a tema oscuro
- **GIVEN** la aplicación con tema claro
- **WHEN** el usuario elige el tema oscuro en el botón de tema
- **THEN** la interfaz pasa a colores oscuros y el botón refleja el tema activo con el icono de luna

#### Scenario: Persistencia del tema
- **GIVEN** un tema seleccionado previamente
- **WHEN** la aplicación se vuelve a abrir
- **THEN** arranca directamente con el tema guardado

### Requirement: Conexión a la base de datos SQLite
La aplicación SHALL conectarse al arrancar a una base de datos SQLite cuya ruta es configurable (`database/path` en `config.ini`, por defecto `database.db`), pudiendo apuntar al mismo fichero utilizado por la aplicación .NET existente. Si el fichero no existe, la aplicación SHALL crearlo. Tras conectar, SHALL aplicar los parches de esquema pendientes mediante el mecanismo de migraciones antes de usar la base de datos. Las credenciales de conexión SHALL leerse de `config.ini` (`database/user` y `database/password`, con valores fijos por defecto) y pasarse a `QSqlDatabase`, aunque el driver SQLite no las requiera. La aplicación NO soporta otros motores de base de datos.

#### Scenario: Ruta configurada
- **GIVEN** un fichero de configuración con la ruta de la base de datos
- **WHEN** la aplicación arranca
- **THEN** abre la base de datos indicada usando el driver `QSQLITE`

#### Scenario: Base de datos inexistente
- **GIVEN** un arranque en un PC nuevo en el que el fichero `database.db` no existe
- **WHEN** la aplicación intenta conectarse
- **THEN** crea el fichero SQLite y le aplica el esquema completo mediante los parches embebidos, sin necesitar una base de datos distribuida

#### Scenario: Actualización del esquema al arrancar
- **GIVEN** una base de datos existente a la que le faltan parches de esquema
- **WHEN** la aplicación arranca
- **THEN** aplica los parches pendientes antes de mostrar la pantalla principal y deja el esquema al día

#### Scenario: Credenciales desde config.ini
- **GIVEN** un `config.ini` con `database/user` y `database/password`
- **WHEN** la aplicación abre la conexión
- **THEN** usa esos valores al configurar `QSqlDatabase`, manteniéndolos fijos de momento sin pedirlos al usuario

#### Scenario: Error de conexión
- **GIVEN** una ruta de base de datos inválida o inaccesible
- **WHEN** la aplicación intenta conectarse
- **THEN** muestra un mensaje de error claro al usuario en lugar de cerrarse silenciosamente
