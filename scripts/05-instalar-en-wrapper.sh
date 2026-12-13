#!/bin/zsh
# Sustituye el engine de un wrapper de Sikarugir por el Wine compilado y lo configura
# para Age of Mythology: Retold.
#
# Uso:  ./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
#
# IMPORTANTE: la ruta del wrapper NO debe contener espacios (el launcher de Sikarugir falla).
# Cierra la ventana "Configure" del wrapper antes de ejecutar esto: al cerrarse guarda
# sus valores y pisa los cambios hechos al Info.plist.
set -e
DIR="${0:A:h}"; source "$DIR/config.sh"

W="${1:?Indica la ruta del wrapper .app}"
[[ "$W" == *" "* ]] && { echo "La ruta del wrapper no puede tener espacios"; exit 1; }
SS="$W/Contents/SharedSupport"
[ -d "$SS/wine" ] || { echo "$W no parece un wrapper de Sikarugir"; exit 1; }

echo "Guardando el engine original en wine.orig"
[ -d "$SS/wine.orig" ] || mv "$SS/wine" "$SS/wine.orig"
mkdir -p "$SS/wine"
ditto "$STAGE" "$SS/wine"
echo "wine-11.0 CrossOver ${CX_VERSION} (compilado desde fuentes)" > "$SS/wine/version"

echo "Configurando Info.plist"
python3 -I "$DIR/configurar_plist.py" "$W"

echo "Poniendo la botella en Windows 11"
python3 -I "$DIR/windows11.py" "$SS/prefix"

echo "Hecho. Abre $W"
