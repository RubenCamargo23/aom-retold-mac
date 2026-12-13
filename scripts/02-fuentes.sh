#!/bin/zsh
# Descarga el código fuente de CrossOver (LGPL) y le aplica los parches de este repo.
# Si ya tienes el .tar.gz (por ejemplo en el Escritorio), pásalo como argumento:
#   ./02-fuentes.sh ~/Desktop/crossover-sources-26.3.0.tar.gz
set -e
DIR="${0:A:h}"; source "$DIR/config.sh"

TARBALL="${1:-$WORK/crossover-sources-${CX_VERSION}.tar.gz}"
mkdir -p "$WORK/src"
if [ ! -f "$TARBALL" ]; then
    echo "Descargando $CX_URL"
    curl -fL -o "$TARBALL" "$CX_URL"
fi

echo "Descomprimiendo en $WORK/src"
tar -xzf "$TARBALL" -C "$WORK/src"

echo "Aplicando parches"
for p in "$DIR"/../patches/*.patch; do
    echo "  $(basename "$p")"
    patch -d "$SRC" -p1 --forward < "$p"
done
