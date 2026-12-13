#!/bin/zsh
# Activa (o desactiva) el modo Retina de Wine: el juego usa la resolución real de la pantalla
# (por ejemplo 3024x1964 en lugar de 1512x982). Más nitidez, pero más carga para la GPU.
#
# Uso:  ./08-alta-resolucion.sh /Applications/AoMRetold.app [y|n]
# Se aplica en el siguiente arranque del juego.
set -e
W="${1:?Indica la ruta del wrapper .app}"; V="${2:-y}"
SS="$W/Contents/SharedSupport"
WINEPREFIX="$SS/prefix" WINEDEBUG=-all "$SS/wine/bin/wine" reg add 'HKCU\Software\Wine\Mac Driver' /v RetinaMode /t REG_SZ /d "$V" /f
