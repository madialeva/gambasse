#!/usr/bin/env bash
# Creates the archives published in a release (docs/README-DEVELOPER.md, "Release archives"), in dist/:
#
#   gambasse-<version>-linux-x86_64.tar.gz     the self-contained Linux executable
#   gambasse-<version>-windows-x86_64.zip      the self-contained Windows executable
#   SHA256SUMS
#
# Each one holds a single directory with the executable, its LEEME (end-user
# instructions in Spanish, Portuguese and English) and licenses/, and nothing else. The
# version is the one of CMakeLists.txt.
#
#   scripts/package-release.sh
#
# Always builds both executables first (build-static.sh and build-windows.sh), so that
# an old one is never published. Then it extracts the archives in an empty directory,
# checks their content and tries them: --check-db creates and migrates a database (the
# Windows one under Wine, if installed). dist/ only changes when everything passes.
#
# On demand only, and it publishes nothing. Besides what the two build scripts need, it
# takes Qt's licenses and those of MinGW-w64 from the sources toolchain-cpp keeps in
# software/src when it builds its qt-static-x86-64 and gcc-mingw components.
#
# Variables:
#   SOFTWARE_DIR    toolchain-cpp's installation directory  [../toolchain-cpp/software]
#   QT_VERSION      static Qt release                       [6.12.0]
#   MINGW_VERSION   MinGW-w64 release                       [14.0.0]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export SOFTWARE_DIR="${SOFTWARE_DIR:-$ROOT/../toolchain-cpp/software}"
export QT_VERSION="${QT_VERSION:-6.12.0}"
MINGW_VERSION="${MINGW_VERSION:-14.0.0}"

QT_SOURCES="$SOFTWARE_DIR/src/qt-$QT_VERSION"
MINGW="mingw-w64-v$MINGW_VERSION"
MINGW_TARBALL="$SOFTWARE_DIR/src/$MINGW.tar.bz2"
DIST="$ROOT/dist"

fail() {
    echo "error: $*" >&2
    exit 1
}

[[ $# -eq 0 ]] || { echo "usage: $0" >&2; exit 2; }

for tool in python3 tar zip unzip sha256sum; do
    command -v "$tool" >/dev/null 2>&1 || fail "$tool is not installed"
done
[[ -d "$QT_SOURCES" ]] ||
    fail "the sources of Qt are missing in $QT_SOURCES: run ../toolchain-cpp/install.sh qt-static-x86-64"
[[ -f "$MINGW_TARBALL" ]] ||
    fail "the sources of MinGW-w64 are missing in $MINGW_TARBALL: run ../toolchain-cpp/install.sh gcc-mingw"

VERSION="$(sed -n -E 's/^project\(Gambasse VERSION ([0-9.]+).*/\1/p' "$ROOT/CMakeLists.txt")"
[[ -n "$VERSION" ]] || fail "no version in CMakeLists.txt"
# The toolchain-cpp version the project pins
TOOLCHAIN_CPP_REF="$(sed -n -E 's/^ *TOOLCHAIN_CPP_REF: *//p' "$ROOT/.github/workflows/ci-linux.yml")"
[[ -n "$TOOLCHAIN_CPP_REF" ]] || fail "no TOOLCHAIN_CPP_REF in ci-linux.yml"

LINUX="gambasse-$VERSION-linux-x86_64"
WINDOWS="gambasse-$VERSION-windows-x86_64"

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT
STAGE="$WORK/stage"
OUT="$WORK/out"
TRIAL="$WORK/trial"
mkdir "$STAGE" "$OUT" "$TRIAL"

# add <source> <destination>: a file that is not executable
add() {
    install -m 644 "$1" "$2"
}

# licenses <linux|windows> <directory>: the licenses of the executable of that system
licenses() {
    local target="$1" dir="$2" texts="$QT_SOURCES/qtbase-everywhere-src-$QT_VERSION/LICENSES"
    install -d -m 755 "$dir"
    add "$ROOT/LICENSE.md" "$dir/Gambasse-MIT.txt"
    add "$texts/LGPL-3.0-only.txt" "$dir/LGPL-3.0.txt"
    add "$texts/GPL-3.0-only.txt" "$dir/GPL-3.0.txt"
    add "$ROOT/resources/fonts/OFL.txt" "$dir/NotoSans-OFL.txt"
    add "$ROOT/packaging/licenses/GCC-runtime-exception.txt" "$dir/GCC-runtime-exception.txt"
    python3 "$ROOT/scripts/make-qt-notices.py" "$QT_SOURCES" "$target" "$dir/Qt-third-party-notices.txt"
    sed -e "s/@VERSION@/$VERSION/g" -e "s/@QT_VERSION@/$QT_VERSION/g" \
        -e "s/@QT_SERIES@/${QT_VERSION%.*}/g" -e "s/@TOOLCHAIN_CPP_REF@/$TOOLCHAIN_CPP_REF/g" \
        "$ROOT/packaging/licenses/README.txt.in" >"$dir/README.txt"
    if [[ "$target" == windows ]]; then
        tar -xjOf "$MINGW_TARBALL" \
            "$MINGW/COPYING.MinGW-w64-runtime/COPYING.MinGW-w64-runtime.txt" >"$dir/MinGW-w64-runtime.txt"
        tar -xjOf "$MINGW_TARBALL" \
            "$MINGW/mingw-w64-libraries/winpthreads/COPYING" >"$dir/winpthreads.txt"
        cat >>"$dir/README.txt" <<'EOF'
  MinGW-w64-runtime.txt          the MinGW-w64 runtime
  winpthreads.txt                the winpthreads library
EOF
    fi
    chmod 644 "$dir"/*.txt
}

# expect <directory> <file>...: the extracted directory has those files and no other
expect() {
    local dir="$1" found wanted
    shift
    found="$(cd "$dir" && find . ! -type d | sort)"
    wanted="$(printf './%s\n' "$@" | sort)"
    if [[ "$found" != "$wanted" ]]; then
        diff <(echo "$wanted") <(echo "$found") >&2 || true
        fail "unexpected content in $(basename "$dir") (< expected, > found)"
    fi
}

# tried <directory> <output>: whether --check-db created the database there
tried() {
    if [[ "$2" != *"PATIENTS=0"* || ! -f "$1/database.db" ]]; then
        echo "$2" >&2
        fail "--check-db did not create the database in the extracted $(basename "$1")"
    fi
    echo ">> $(basename "$1") passed --check-db"
}

# The texts first: a missing license fails before the builds
licenses linux "$STAGE/$LINUX/licenses"
licenses windows "$STAGE/$WINDOWS/licenses"
add "$ROOT/packaging/linux/LEEME-linux.txt" "$STAGE/$LINUX/LEEME-linux.txt"
add "$ROOT/packaging/windows/LEEME-windows.txt" "$STAGE/$WINDOWS/LEEME-windows.txt"
# Notepad: Windows line endings, and a byte order mark in the texts that are not ASCII
find "$STAGE/$WINDOWS" -name '*.txt' -exec sed -i -e 's/\r$//' -e 's/$/\r/' {} +
sed -i '1s/^/\xEF\xBB\xBF/' "$STAGE/$WINDOWS/LEEME-windows.txt" \
    "$STAGE/$WINDOWS/licenses/Qt-third-party-notices.txt"

"$ROOT/scripts/build-static.sh"
"$ROOT/scripts/build-windows.sh"
# Only the executables: their directories may hold the data of a previous trial
install -m 755 "$ROOT/build-static/dist/Gambasse" "$STAGE/$LINUX/Gambasse"
install -m 755 "$ROOT/build-windows/dist/Gambasse.exe" "$STAGE/$WINDOWS/Gambasse.exe"

tar -C "$STAGE" --sort=name --owner=0 --group=0 --numeric-owner -czf "$OUT/$LINUX.tar.gz" "$LINUX"
(cd "$STAGE" && zip -qr9X "$OUT/$WINDOWS.zip" "$WINDOWS")

tar -C "$TRIAL" -xzf "$OUT/$LINUX.tar.gz"
unzip -q "$OUT/$WINDOWS.zip" -d "$TRIAL"
common=(licenses/{README,Gambasse-MIT,LGPL-3.0,GPL-3.0,NotoSans-OFL,GCC-runtime-exception,Qt-third-party-notices}.txt)
expect "$TRIAL/$LINUX" Gambasse LEEME-linux.txt "${common[@]}"
expect "$TRIAL/$WINDOWS" Gambasse.exe LEEME-windows.txt "${common[@]}" \
    licenses/MinGW-w64-runtime.txt licenses/winpthreads.txt

output="$(env -i QT_QPA_PLATFORM=offscreen "$TRIAL/$LINUX/Gambasse" --check-db 2>&1)" || true
tried "$TRIAL/$LINUX" "$output"

if command -v wine >/dev/null 2>&1; then
    # A temporary prefix and home, never the user's, as in build-windows.sh
    mkdir "$WORK/home"
    wine_env=(env -i "PATH=$PATH" "HOME=$WORK/home" "WINEPREFIX=$WORK/prefix" WINEDEBUG=-all
        "WINEDLLOVERRIDES=mscoree,mshtml=" QT_QPA_PLATFORM=offscreen)
    output="$("${wine_env[@]}" wine "$TRIAL/$WINDOWS/Gambasse.exe" --check-db 2>&1)" || true
    "${wine_env[@]}" wineserver -k 2>/dev/null || true
    "${wine_env[@]}" wineserver -w 2>/dev/null || true
    tried "$TRIAL/$WINDOWS" "$output"
else
    echo "warning: wine is not installed: $WINDOWS.zip was not tried" >&2
fi

(cd "$OUT" && sha256sum "$LINUX.tar.gz" "$WINDOWS.zip" >SHA256SUMS)
mkdir -p "$DIST"
mv -f "$OUT/$LINUX.tar.gz" "$OUT/$WINDOWS.zip" "$OUT/SHA256SUMS" "$DIST/"

echo ">> Release archives in $DIST:"
(cd "$DIST" && du -h "$LINUX.tar.gz" "$WINDOWS.zip" && cat SHA256SUMS)
