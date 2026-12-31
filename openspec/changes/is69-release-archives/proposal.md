# Proposal

## Why

La release 1.0.0 publicó los ejecutables autocontenidos de Linux y Windows en dos comprimidos con instrucciones y licencias, pero se montaron con ficheros y un script temporales que no están en el repositorio. Sin ellos, la siguiente release habría que rehacerla a mano, con el riesgo de olvidar los avisos que exige el Qt enlazado estáticamente (LGPL v3).

El issue #69 pedía esto solo para Windows. Como la distribución a usuarios finales es ahora el ejecutable estático en los dos sistemas, el cambio cubre ambos.

## What Changes

- **Un script nuevo, `scripts/package-release.sh`,** genera con una sola orden lo que se sube a una release, en `dist/` (ignorado por git):
  - `gambasse-<versión>-linux-x86_64.tar.gz`, con el ejecutable estático de Linux;
  - `gambasse-<versión>-windows-x86_64.zip`, con `Gambasse.exe`;
  - `SHA256SUMS`.
- **Cada comprimido** lleva una carpeta con el ejecutable, su `LEEME` y `licenses/`. Nunca lleva `database.db` ni `config.ini`.
- **`packaging/windows/LEEME-windows.txt`,** nuevo, en español, portugués e inglés: dónde extraerlo, cómo arrancar, el aviso de SmartScreen, dónde están los datos y cómo actualizar una instalación anterior.
- **`packaging/linux/LEEME-linux.txt`** pasa a servir también para el ejecutable estático: explica la autorización para ejecutar y completa la lista de librerías del sistema. El paquete de `deploy-linux.sh` usa el mismo fichero.
- **Los avisos de licencia** se generan de las fuentes de Qt que conserva toolchain-cpp, para que correspondan siempre a la versión enlazada.
- **La documentación** describe el script y los pasos para publicar una release, y corrige la glibc mínima del ejecutable estático.
- **`openspec/` pasa a versionarse** en el repositorio: las especificaciones y los cambios desde este. Se borran los cambios archivados de la 1.0.0, que eran de la migración desde la aplicación original.

No cambian el código de la aplicación, el QML, las pruebas, el CI ni los scripts que generan los ejecutables.

## Capabilities

### New Capabilities

- `paquetes-publicacion`: los comprimidos con los ejecutables autocontenidos de Linux y Windows que se publican en una release: su contenido, sus instrucciones, sus licencias y las comprobaciones al generarlos.

### Modified Capabilities

Ninguna. Los requisitos de `qt-ejecutable-estatico`, `qt-ejecutable-windows` y `qt-empaquetado-linux` siguen iguales.

## Impact

- **Ficheros nuevos:** `scripts/package-release.sh`, `scripts/make-qt-notices.py`, `packaging/windows/LEEME-windows.txt` y `packaging/licenses/`.
- **Ficheros modificados:** `packaging/linux/LEEME-linux.txt`, `.gitignore`, `docs/README-DEVELOPER.md` y `AGENTS.md`.
- **Dependencias:** ninguna de producción. El script usa `python3`, `zip` y `unzip`, además de lo que ya piden `build-static.sh` y `build-windows.sh`.
- **Máquina del desarrollador:** necesita las fuentes que toolchain-cpp deja en `software/src` al construir `qt-static-x86-64`, `qt-mingw` y `gcc-mingw`.
- **Usuarios:** los comprimidos mantienen el nombre y la estructura de los de la 1.0.0.
