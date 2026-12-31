# Spec: Migraciones de esquema de la base de datos (Qt)

## Purpose

Mantener al día el esquema de la base de datos SQLite de la aplicación mediante
parches SQL embebidos en el ejecutable, versionados con la versión del programa y
aplicados en orden sobre el fichero, sin destruir bases de datos existentes.

## Requirements

### Requirement: Parches embebidos y versionado
El mecanismo SHALL obtener los parches SQL de los recursos embebidos en el
ejecutable, dentro de un directorio `bd/`. Cada parche SHALL nombrarse
`x.y.z.n_<slug>.sql`, donde `x.y.z` es la versión del programa (tres dígitos:
mayor, menor y hotfix) y `n` es una secuencia que **reinicia en cada versión del
programa**. La versión del programa SHALL proceder de una fuente de verdad única
fijada en el código del proyecto y alineada con la rama de desarrollo/liberación.
El primer parche SHALL ser el esquema inicial de la base de datos.

#### Scenario: Parches disponibles en los recursos
- **GIVEN** el ejecutable con parches SQL embebidos en el directorio de recursos `bd/`
- **WHEN** arranca el mecanismo de migraciones
- **THEN** detecta todos los parches `.sql` y determina su versión de programa y su secuencia a partir del nombre del fichero

#### Scenario: Secuencia reiniciada por versión
- **GIVEN** dos versiones de programa distintas, cada una con sus parches
- **WHEN** se numeran los parches
- **THEN** la secuencia empieza en `1` dentro de cada versión (p. ej. `1.0.0.1`, `1.0.0.2` y después `1.1.0.1`)

#### Scenario: Orden ascendente de aplicación
- **GIVEN** una base de datos nueva y varios parches pendientes (p. ej. `1.0.0.1`, `1.0.0.2`, `1.1.0.1`)
- **WHEN** se aplican las migraciones
- **THEN** se ejecutan en orden creciente de la tupla numérica `(x,y,z,n)`, sin saltarse ni reordenar ninguno

### Requirement: Histórico de parches aplicados
La base de datos SHALL disponer de una tabla de histórico `b00_bd_migrations` con
una fila por parche aplicado, identificada por la pareja (versión de programa,
secuencia) y con el nombre del parche, el instante de aplicación y su *checksum*.
Esta tabla SHALL ser la fuente de verdad para decidir qué parches están
pendientes.

#### Scenario: Registro de un parche aplicado
- **GIVEN** un parche pendiente que se aplica correctamente
- **WHEN** termina la ejecución del parche
- **THEN** se inserta en `b00_bd_migrations` una fila con su versión de programa, su secuencia, su nombre, la fecha/hora y su *checksum*

#### Scenario: Reejecución sin parches pendientes
- **GIVEN** una base de datos cuyo histórico contiene todas las versiones disponibles
- **WHEN** arranca la aplicación de nuevo
- **THEN** no se ejecuta ningún parche y no se altera el contenido de `b00_bd_migrations`

### Requirement: Aplicación de parches pendientes
El mecanismo SHALL aplicar únicamente los parches cuya pareja (versión de
programa, secuencia) no figure en el histórico, y NO SHALL ejecutar de nuevo los
ya registrados.

#### Scenario: Base de datos nueva
- **GIVEN** un fichero de base de datos recién creado y sin histórico
- **WHEN** arranca la aplicación
- **THEN** se aplican todos los parches disponibles y la base de datos queda con el esquema completo

#### Scenario: Base de datos desactualizada
- **GIVEN** una base de datos con los parches `1.0.0.1` y `1.0.0.2` aplicados y un parche `1.1.0.1` disponible
- **WHEN** arranca la aplicación
- **THEN** se aplica solo el parche `1.1.0.1` y los anteriores no se vuelven a ejecutar

#### Scenario: Parche fuera de orden
- **GIVEN** una base de datos con un parche de versión superior ya aplicado y un parche pendiente de versión inferior
- **WHEN** se calculan los parches pendientes
- **THEN** el mecanismo detecta el parche fuera de orden y aborta el arranque con un mensaje claro, sin aplicarlo

### Requirement: Detección de base de datos legacy (baseline)
Si el fichero de base de datos ya existe con las tablas clínicas (`b01`–`b08`)
pero sin tabla de histórico, el mecanismo SHALL registrar el parche inicial
`1.0.0.1` como ya aplicado SIN ejecutarlo y SHALL continuar aplicando los parches
posteriores. Los datos preexistentes NO SHALL modificarse.

#### Scenario: Base de datos existente sin histórico
- **GIVEN** una `database.db` que ya contiene las tablas clínicas y datos, pero no tiene `b00_bd_migrations`
- **WHEN** arranca la aplicación por primera vez con el mecanismo de migraciones
- **THEN** se crea la tabla de histórico, se marca el parche `1.0.0.1` como aplicado sin ejecutarlo, se conservan las tablas y los datos, y se aplican los parches posteriores

#### Scenario: Fichero vacío sin tablas clínicas
- **GIVEN** un fichero SQLite creado pero sin ninguna tabla clínica
- **WHEN** arranca la aplicación
- **THEN** no se considera legacy y se aplican todos los parches, empezando por el esquema inicial

### Requirement: Ejecución transaccional y error de migración
Cada parche SHALL ejecutarse dentro de una transacción. Si un parche falla, SHALL
revertirse por completo y el arranque SHALL abortarse con un mensaje claro,
quedando la base de datos en el estado anterior al parche fallido.

#### Scenario: Fallo al aplicar un parche
- **GIVEN** un parche cuya ejecución provoca un error
- **WHEN** se aplica la migración
- **THEN** se revierte la transacción, no queda registrado en el histórico y la aplicación informa del error sin continuar el arranque

#### Scenario: Base de datos intacta tras un fallo
- **GIVEN** una base de datos con datos y un parche que falla
- **WHEN** se aborta la migración
- **THEN** las tablas y los datos existentes permanecen sin cambios
