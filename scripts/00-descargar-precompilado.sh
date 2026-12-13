#!/bin/zsh
# Atajo: descarga el Wine ya compilado desde el Release de GitHub en vez de compilarlo
# (sustituye los pasos 01 a 04). Después ejecuta 05-instalar-en-wrapper.sh.
set -e
DIR="${0:A:h}"; source "$DIR/config.sh"

REL="https://github.com/RubenCamargo23/aom-retold-mac/releases/download/v1.0.0"
FILE="wine-crossover-${CX_VERSION}-macos-x86_64.tar.xz"
TMP="$(mktemp -d)"

curl -fL -o "$TMP/$FILE" "$REL/$FILE"
curl -fL -o "$TMP/SHA256SUMS.txt" "$REL/SHA256SUMS.txt"
(cd "$TMP" && grep " $FILE\$" SHA256SUMS.txt | shasum -a 256 -c -)

mkdir -p "$STAGE"
tar -xJf "$TMP/$FILE" -C "$STAGE"
xattr -dr com.apple.quarantine "$STAGE" 2>/dev/null || true
rm -rf "$TMP"
echo "Wine precompilado en $STAGE. Siguiente: ./05-instalar-en-wrapper.sh /Applications/AoMRetold.app"
