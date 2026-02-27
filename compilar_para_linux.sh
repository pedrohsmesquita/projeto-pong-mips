#!/bin/bash
set -e

RAYLIB_SRC="./Raylib/src"
BUILD_DIR="./build"
OUTPUT="./game"
SRC_FILES="main.c mover.c"

echo "==> Verificando dependências do sistema..."
check_header() {
    echo "" | gcc -include "$1" -x c - -fsyntax-only 2>/dev/null
}

echo "==> Verificando dependências..."
MISSING_HEADERS=(
    "GL/gl.h"
    "X11/Xlib.h"
    "X11/extensions/Xrandr.h"
    "X11/extensions/XInput2.h"
    "X11/Xcursor/Xcursor.h"
)

MISSING=0
for header in "${MISSING_HEADERS[@]}"; do
    if ! check_header "$header"; then
        echo "  [FALTANDO] $header"
        MISSING=1
    else
        echo "  [OK] $header"
    fi
done

if [ $MISSING -eq 1 ]; then
    echo ""
    echo "Erro: Headers faltando. Instale os pacotes correspondentes:"
    echo ""
    echo "  Debian/Ubuntu:  sudo apt install libgl1-mesa-dev libx11-dev libxrandr-dev libxinerama-dev libxi-dev libxcursor-dev"
    echo "  Fedora/RHEL:    sudo dnf install mesa-libGL-devel libX11-devel libXrandr-devel libXinerama-devel libXi-devel libXcursor-devel"
    echo "  Arch Linux:     sudo pacman -S mesa libx11 libxrandr libxinerama libxi libxcursor"
    echo "  openSUSE:       sudo zypper install Mesa-libGL-devel libX11-devel libXrandr-devel libXinerama-devel libXi-devel libXcursor-devel"
    echo ""
    exit 1
fi

echo "==> Compilando Raylib via Makefile oficial..."
mkdir -p "$BUILD_DIR"

make -C "$RAYLIB_SRC" \
    PLATFORM=PLATFORM_DESKTOP \
    RAYLIB_LIBTYPE=STATIC \
    RAYLIB_BUILD_MODE=RELEASE \
    RAYLIB_RELEASE_PATH="$(pwd)/$BUILD_DIR" \
    -j$(nproc)

echo "==> Compilando projeto..."
gcc $SRC_FILES \
    -I"$RAYLIB_SRC" \
    -L"$BUILD_DIR" \
    -lraylib \
    -lGL \
    -lm \
    -lpthread \
    -ldl \
    -lrt \
    -lX11 \
    -lXrandr \
    -lXinerama \
    -lXi \
    -lXcursor \
    -O2 \
    -o "$OUTPUT"

echo "==> Pronto! Execute com: $OUTPUT"