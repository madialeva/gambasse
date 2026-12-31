# Design

## Context

Motivación en `proposal.md` (Why). Los comprimidos de la 1.0.0 se hicieron con un script, unos `LEEME` y unos avisos de licencia temporales, que son el punto de partida.

Lo que condiciona el diseño:

- `scripts/build-static.sh` y `scripts/build-windows.sh` ya compilan desde cero, comprueban y prueban los ejecutables en `build-static/dist` y `build-windows/dist`. En `build-static/dist` puede haber un `database.db` de haber abierto la aplicación allí.
- toolchain-cpp conserva en `software/src` las fuentes de Qt descomprimidas y el tarball de MinGW-w64. Su Qt no lleva parches.
- `deploy-linux.sh` copia `packaging/linux/LEEME-linux.txt` en el paquete con librerías compartidas.
- La prueba de la 1.0.0 en contenedores mostró que la lista de paquetes del `LEEME` tiene que ser completa: faltaba `libxcb-shape0` en Ubuntu 22.04.

## Goals / Non-Goals

**Goals:**
- Que los comprimidos de cualquier versión salgan del repositorio con una orden, sin pasos manuales que se puedan olvidar.
- Que un aviso de licencia que falte sea un error, no un olvido.

**Non-Goals:**
- Publicar en GitHub desde el script o desde un workflow. Se documentan los pasos con `gh`.
- Firmar `Gambasse.exe` para evitar el aviso de SmartScreen.
- Añadir los avisos de licencia al paquete de `deploy-linux.sh`, que no se publica.
- Retirar `deploy-linux.sh` o cambiar el nombre de su `.tar.gz`.
- Reducir el tamaño de los ejecutables (#85).

## Decisions

### 1. Un script aparte que llama a los dos de build

`scripts/package-release.sh` lee la versión de `project()`, ejecuta `build-static.sh` y `build-windows.sh` uno tras otro y empaqueta `build-static/dist/Gambasse` y `build-windows/dist/Gambasse.exe`.

Siempre compila. Una opción para empaquetar lo ya compilado permitiría publicar un ejecutable de otra versión o de otro commit, y el ahorro es de pocos minutos en algo que se hace una vez por release.

*Alternativa:* añadir el empaquetado a cada script de build. Descartada: esos scripts se usan también para probar el build estático, sin necesidad de un paquete, y se repetiría la parte de licencias.

### 2. Lista cerrada de contenido y salida al final

El script monta cada carpeta en un directorio temporal copiando ficheros uno a uno, nunca un directorio de build. Después crea los comprimidos allí mismo, los extrae en otro directorio, compara la lista de ficheros con la esperada y hace la prueba de `--check-db`. Solo si todo pasa los mueve a `dist/`, con `SHA256SUMS`, sustituyendo los de la misma versión. Así un fallo no deja en `dist/` un paquete a medias.

La prueba de Windows sigue las reglas de `build-windows.sh`: prefijo y `HOME` temporales, nunca `~/.wine`.

### 3. Avisos de Qt generados, no versionados

`scripts/make-qt-notices.py <fuentes> <linux|windows> <salida>` lee los `qt_attribution.json` de `qtbase`, `qtdeclarative` y `qtsvg` de `QT_VERSION` y escribe, por componente, nombre, versión, copyright y licencia, y al final el texto de cada licencia nombrada.

- Se excluyen por lista los componentes que no van en cada ejecutable: Android, macOS, WebAssembly, Wayland, las pruebas, y los del otro sistema. Un componente nuevo que no esté en la lista se incluye, así que un olvido da un aviso de más, nunca de menos.
- Si falta el texto de una licencia, termina con error.

*Alternativa:* versionar el fichero generado (unos 250 KB). Descartada: quedaría desfasado al cambiar de Qt sin que nada lo detecte.

### 4. El resto de licencias

| Fichero | Origen |
|---|---|
| `Gambasse-MIT.txt` | `LICENSE.md` |
| `LGPL-3.0.txt`, `GPL-3.0.txt` | `LICENSES/` de `qtbase` |
| `NotoSans-OFL.txt` | `resources/fonts/OFL.txt` |
| `GCC-runtime-exception.txt` | `packaging/licenses/`, versionado |
| `MinGW-w64-runtime.txt`, `winpthreads.txt` (solo Windows) | el tarball de MinGW-w64 de toolchain-cpp |
| `README.txt` | `packaging/licenses/README.txt.in` |

La excepción de GCC se versiona porque en la 1.0.0 se tomó de un paquete cualquiera del sistema que la trae, y es un texto que no cambia. En `README.txt.in` se sustituyen la versión de Gambasse, la de Qt y la de toolchain-cpp, esta última la que fija `TOOLCHAIN_CPP_REF` en el CI. Los enlaces a las fuentes apuntan a la etiqueta `v<versión>`.

### 5. Un solo `LEEME-linux.txt`

El fichero actual se amplía con lo que necesita el ejecutable estático y lo siguen usando los dos paquetes. La orden de instalación pasa a ser la unión de las librerías de ambos. Instalar alguna de más no perjudica, y dos ficheros casi iguales en tres idiomas acabarían divergiendo.

Los requisitos pasan a Ubuntu 22.04, Debian 12, Fedora 36 y RHEL 9. El ejecutable estático pide `GLIBC_2.35` (`_dl_find_object`), que EL9 ofrece aunque su glibc sea la 2.34, pero Fedora 35 no. `docs/README-DEVELOPER.md` dice hoy «glibc 2.34» y se corrige.

### 6. `LEEME-windows.txt` en LF y UTF-8 en el repositorio

`.gitattributes` normaliza a LF. El script convierte a CRLF los `.txt` del `.zip` y añade la marca BOM al `LEEME`, para que el Bloc de notas de cualquier Windows 10 muestre bien los acentos.

### 7. `dist/` y el nombre repetido

El `.tar.gz` de publicación conserva el nombre de la 1.0.0, que es también el de `deploy-linux.sh`. Los separa el directorio: `dist/` contiene solo lo que se publica. La documentación lo dice expresamente.

*Alternativa:* renombrar el de `deploy-linux.sh`. Descartada en este cambio: su nombre es un requisito de `qt-empaquetado-linux`, y el futuro de ese paquete merece decidirse aparte.

### 8. Documentación para publicar

`docs/README-DEVELOPER.md` gana una sección con los pasos usados en la 1.0.0: crear `release/vX.Y.Z`, generar los paquetes, probarlos en un Windows real, crear la release en borrador con `gh release create --draft` y publicarla, que crea la etiqueta. `AGENTS.md` recoge el script, sus reglas y que lo publicado son los ejecutables estáticos.

### 9. `openspec/` versionado desde este cambio

Hasta la 1.0.0, `openspec/` estaba ignorado por git: sus cambios documentaban la migración desde la aplicación original. Desde este cambio se versiona. Se conservan las especificaciones, que describen la aplicación actual, y se borran los 40 cambios archivados de la migración, que ya no interesan. `AGENTS.md` pasa a decir que `openspec/` es público y que los artefactos van en los commits de cada grupo.

## Risks / Trade-offs

- [Faltan las fuentes de Qt en `software/src`, por ejemplo tras limpiar la carpeta] → El script lo comprueba antes de compilar y dice qué componente de toolchain-cpp reinstalar.
- [Un paquete de la lista cambia de nombre en una distribución nueva] → Se prueba en contenedores de las distribuciones soportadas al cambiar la lista; no en cada release.
- [Los avisos incluyen componentes que no se usan] → Es intencionado: sobra texto, pero no falta ninguno.
- [`--check-db` no abre la interfaz] → La interfaz se prueba a mano en un Windows real antes de publicar, y así consta en los pasos.
- [La generación tarda varios minutos] → Es bajo demanda y se hace una vez por release.
