#!/usr/bin/env python3
"""Writes the notices of the third-party components included in the static Qt.

The self-contained executables link Qt statically, so they are distributed with the
copyright and the license of every component Qt carries (README, License). They are
taken from the attribution files (qt_attribution.json) of the Qt sources that
toolchain-cpp keeps, so they are always those of the version that is linked.

    make-qt-notices.py <sources> <linux|windows> <output>

<sources> is toolchain-cpp's software/src/qt-<version>. The components that are not in
an executable are left out by name: a new one is included until it is listed here.
Fails, naming it, if a module or the text of a license is missing.
"""

import json
import sys
from pathlib import Path

# The modules Gambasse links
MODULES = ("qtbase", "qtdeclarative", "qtsvg")

# Whole directories that go in no executable: the Wayland platform and Qt Test
SKIPPED_DIRS = {"wayland", "testlib"}

# Components of other platforms or of Qt's own build
SKIPPED = {
    "android-native-style", "android-gradle-wrapper", "dejayvu", "qeventdispatcher_cf",
    "cocoa-platform-plugin", "cmake-runcmake-test-modules",
}
SKIPPED_BY_TARGET = {
    # Direct3D and tablets are of Windows; FreeType and zlib are the system's on Linux
    "linux": {
        "d3d12memoryallocator", "wintab", "rhi-miniengine-d3d12-mipmap",
        "freetype", "freetype-zlib", "freetype-bdf", "freetype-pcf", "zlib",
    },
    "windows": {"forkfd", "xcb-xinput", "libdbus-1-headers"},
}

# Alternatives to a license Qt offers and Gambasse does not choose
UNUSED_TEXTS = {"GPL-2.0-only", "GPL-2.0-or-later"}

RULE = "=" * 78


def fail(message):
    sys.exit(f"error: {message}")


def read(path):
    try:
        return path.read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        fail(f"cannot read {path}")


def component(entry, directory, licenses, texts):
    """The section of a component; adds to texts the license texts it names."""
    holders = entry.get("Copyright", "")
    if isinstance(holders, list):
        holders = "\n".join(holders)
    if entry.get("CopyrightFile"):
        holders += "\n" + read(directory / entry["CopyrightFile"])

    files = entry.get("LicenseFiles") or []
    if entry.get("LicenseFile"):
        files = [entry["LicenseFile"], *files]
    for name in entry["LicenseId"].replace("(", " ").replace(")", " ").split():
        if name in ("AND", "OR", "WITH") or name in UNUSED_TEXTS:
            continue
        text = licenses / f"{name}.txt"
        if text.is_file():
            texts[name] = text
        elif not files:
            fail(f"no text of the license {name} of {entry['Name']}: {text} is missing")

    section = (f"{RULE}\n{entry['Name']} {entry.get('Version', '')}".rstrip()
               + f"\n{entry.get('Homepage', '')}\n"
               f"License: {entry.get('License', '')} ({entry['LicenseId']})\n{RULE}\n\n"
               f"{holders.strip()}\n")
    for name in files:
        section += "\n" + read(directory / name) + "\n"
    return section


def main():
    if len(sys.argv) != 4 or sys.argv[2] not in SKIPPED_BY_TARGET:
        sys.exit(f"usage: {sys.argv[0]} <sources> <linux|windows> <output>")
    sources, target, output = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
    skipped = SKIPPED | SKIPPED_BY_TARGET[target]
    version = sources.name.removeprefix("qt-")

    sections, texts = [], {}
    for module in MODULES:
        root = sources / f"{module}-everywhere-src-{version}"
        if not (root / "LICENSES").is_dir():
            fail(f"the sources of {module} are missing: {root}")
        for file in sorted((root / "src").rglob("qt_attribution.json")):
            if SKIPPED_DIRS & set(file.relative_to(root).parts):
                continue
            entries = json.loads(read(file), strict=False)
            for entry in entries if isinstance(entries, list) else [entries]:
                if entry["Id"] not in skipped:
                    sections.append(component(entry, file.parent, root / "LICENSES", texts))
    if not sections:
        fail(f"no component found in {sources}")

    document = (f"Third-party components included in Qt {version} (Qt Base, Qt Declarative,\n"
                "Qt SVG), statically linked into Gambasse. Generated from the attribution files\n"
                "of the Qt sources. The standard text of each license named is at the end.\n\n")
    document += "\n\n".join(sections)
    for name in sorted(texts):
        document += f"\n\n{RULE}\nLICENSE TEXT: {name}\n{RULE}\n\n{read(texts[name])}\n"
    output.write_text(document, encoding="utf-8")
    print(f">> {output.name}: {len(sections)} components of Qt {version} ({target})")


if __name__ == "__main__":
    main()
