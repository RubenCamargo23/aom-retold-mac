#!/bin/zsh
# Variables compartidas por todos los scripts. Ajusta las rutas si es necesario.

# Versión de CrossOver cuyo código fuente se compila
CX_VERSION="26.3.0"
CX_URL="https://media.codeweavers.com/pub/crossover/source/crossover-sources-${CX_VERSION}.tar.gz"

# Carpeta de trabajo (código fuente, compilación e instalación temporal)
WORK="${WORK:-$HOME/cxbuild}"
SRC="$WORK/src/sources/wine"
BUILD="$WORK/build"
STAGE="$WORK/install"

# Wrapper de Sikarugir del que se toman las librerías x86_64 (freetype, gnutls, MoltenVK...)
# Cualquier wrapper creado con Sikarugir Creator sirve.
DONOR_WRAPPER="${DONOR_WRAPPER:-$HOME/Applications/Sikarugir/AoMRetold.app}"
FW="$DONOR_WRAPPER/Contents/Frameworks"

# PATH con las herramientas de Homebrew (bison y flex modernos, mingw-w64)
export PATH="/opt/homebrew/opt/bison/bin:/opt/homebrew/opt/flex/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

JOBS="${JOBS:-$(sysctl -n hw.ncpu)}"
