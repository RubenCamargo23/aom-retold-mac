#!/bin/zsh
# Compila Wine e instala el resultado en $STAGE (unos 500 MB).
#
# sfnt2fon es una herramienta que solo se ejecuta durante la compilación (genera las
# fuentes .fon). Compilada en x86_64 no encuentra libfreetype en tiempo de ejecución,
# así que se reemplaza por una versión arm64 nativa enlazada a la freetype de Homebrew.
set -e
DIR="${0:A:h}"; source "$DIR/config.sh"
cd "$BUILD"

run_make() { arch -x86_64 /bin/zsh -c "export PATH='$PATH'; make $*"; }

echo "Compilando herramientas"
run_make -j"$JOBS" tools/sfnt2fon/sfnt2fon

echo "Reemplazando sfnt2fon por una versión arm64 nativa"
clang -arch arm64 -O2 -o tools/sfnt2fon/sfnt2fon "$SRC/tools/sfnt2fon/sfnt2fon.c" \
    -Itools/sfnt2fon -I"$SRC/tools/sfnt2fon" -Iinclude -I"$SRC/include" -D__WINESRC__ \
    -I/opt/homebrew/include/freetype2 -L/opt/homebrew/lib -lfreetype
touch tools/sfnt2fon/sfnt2fon

echo "Compilando Wine (tarda entre 30 y 60 minutos)"
run_make -j"$JOBS"
run_make install-lib
echo "Listo: $STAGE"
