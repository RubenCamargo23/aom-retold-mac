#!/bin/zsh
# Prepara el código fuente de CrossOver (LGPL) en $WORK/src/sources y le aplica los parches.
#
# Orden de preferencia:
#   1. Un .tar.gz pasado como argumento:  ./02-fuentes.sh ~/Desktop/crossover-sources-26.3.0.tar.gz
#   2. El código incluido en este repo (fuentes/crossover-26.3.0)
#   3. Descarga desde CodeWeavers
set -e
DIR="${0:A:h}"; source "$DIR/config.sh"
REPO_SRC="$DIR/../fuentes/crossover-${CX_VERSION}"

mkdir -p "$WORK/src"
if [ -n "$1" ]; then
    tar -xzf "$1" -C "$WORK/src"
elif [ -d "$REPO_SRC/wine" ]; then
    echo "Copiando el código incluido en el repo"
    mkdir -p "$WORK/src/sources"
    rsync -a "$REPO_SRC/" "$WORK/src/sources/"
else
    TARBALL="$WORK/crossover-sources-${CX_VERSION}.tar.gz"
    [ -f "$TARBALL" ] || curl -fL -o "$TARBALL" "$CX_URL"
    tar -xzf "$TARBALL" -C "$WORK/src"
fi

echo "Aplicando parches"
for p in "$DIR"/../patches/*.patch; do
    echo "  $(basename "$p")"
    patch -d "$SRC" -p1 --forward < "$p"
done
