# Tasks

## 1. Instrucciones y licencias

- [x] 1.1 Crear `packaging/windows/LEEME-windows.txt`, y verificar que las tres secciones de idioma tienen los mismos pasos (decisión 6).
- [x] 1.2 Ampliar `packaging/linux/LEEME-linux.txt`, con la unión de las librerías de los dos paquetes (decisión 5). Verificar en contenedores limpios de Ubuntu 22.04 y 24.04, Debian 12 y Fedora, en paralelo, que tras la orden de instalación `ldd` no da ningún `not found` y `--check-db` da `PATIENTS=0`, con el ejecutable estático y con el paquete de `deploy-linux.sh`.
- [x] 1.3 Crear `packaging/licenses/GCC-runtime-exception.txt` y `packaging/licenses/README.txt.in` (decisión 4), y verificar que los enlaces a las fuentes de Gambasse, Qt y toolchain-cpp responden.
- [x] 1.4 Crear `scripts/make-qt-notices.py` (decisión 3). Verificar que genera los avisos de los dos sistemas con los mismos componentes que en la 1.0.0 (42 en Linux y 47 en Windows), y que termina con error y nombra lo que falta si se quita un texto de licencia de una copia de las fuentes.
- [x] 1.5 Verificar que `ctest --preset native` pasa y hacer el commit del grupo.

## 2. Script de empaquetado

- [x] 2.1 Crear `scripts/package-release.sh` (decisiones 1, 2, 4 y 6) y añadir `dist/` a `.gitignore`. Verificar con `bash -n` y `shellcheck`.
- [x] 2.2 Verificar una ejecución completa:
  - `dist/` tiene los dos comprimidos con la versión 2.0.0, y `sha256sum -c` los da por buenos;
  - su contenido es el de la especificación, sin `database.db` ni `config.ini` aunque se pongan antes junto a los ejecutables;
  - `Gambasse` tiene permiso de ejecución, y los `.txt` del `.zip` tienen CRLF.
- [x] 2.3 Verificar los fallos: sin las fuentes de Qt (`SOFTWARE_DIR` apuntando a una copia incompleta) termina antes de compilar, nombra lo que falta y no cambia `dist/`; sin Wine en el `PATH` avisa y termina bien.
- [x] 2.4 Documentar en `docs/README-DEVELOPER.md` el script, los pasos para publicar y la glibc del ejecutable estático (decisiones 5, 7 y 8), y actualizar `AGENTS.md`. Verificar que lo escrito coincide con el script y que ningún fichero publicado nombra `openspec/`.
- [x] 2.5 Verificar que `ctest --preset native` pasa y hacer el commit del grupo.

## 3. OpenSpec en el repositorio

- [x] 3.1 Borrar los cambios archivados de la 1.0.0, quitar `openspec/` de `.gitignore` y actualizar `AGENTS.md` (decisión 9). Verificar que `git ls-files openspec` da la configuración, las 16 especificaciones y este cambio, sin datos personales ni rutas locales, y que pasan `openspec validate --all` y, para este cambio, `--strict`. (Con `--strict`, varias especificaciones de la 1.0.0 dan avisos por requisitos de más de 500 caracteres, que no se tocan aquí.)

## 4. Validación

- [x] 4.1 El usuario extrae el `.zip` en un Windows real y el `.tar.gz` en un Linux de escritorio, abre la aplicación con doble clic siguiendo el `LEEME` y da el visto bueno.

  Resultado: el usuario probó los dos comprimidos de la versión 2.0.0 y dio el visto bueno.

## Workflow follow-up

- Al aprobarse la propuesta: ampliar el título y el alcance del issue #69 a Linux y crear la rama `change/is69-release-archives` desde `develop/v2.0.0`.
- Tras el visto bueno: archivar el cambio y revisar los Non-Goals. Candidatos a issue: la firma de `Gambasse.exe` y el futuro de `deploy-linux.sh`, que afecta a #52, #53 y #55.
