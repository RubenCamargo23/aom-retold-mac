#!/bin/zsh
# Compila la pantalla de carga (loader/AoMLoading.swift), la instala dentro del wrapper y hace
# que se abra cada vez que se lanza la app.
#
# Uso:  ./07-pantalla-de-carga.sh /Applications/AoMRetold.app
# Cierra la ventana "Configure" del wrapper antes de ejecutarlo.
set -e
DIR="${0:A:h}"
W="${1:?Indica la ruta del wrapper .app}"
APP="$W/Contents/Resources/AoMLoading.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
swiftc -O -o "$APP/Contents/MacOS/AoMLoading" "$DIR/../loader/AoMLoading.swift"
cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.local.aomretold.loading</string>
  <key>CFBundleName</key><string>AoMLoading</string>
  <key>CFBundleExecutable</key><string>AoMLoading</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
</dict></plist>
EOF
codesign -s - --force "$APP"

python3 -I - "$W" <<'EOF'
import plistlib, sys
w = sys.argv[1].rstrip("/")
p = f"{w}/Contents/Info.plist"
d = plistlib.load(open(p, "rb"))
cmd = f'open "{w}/Contents/Resources/AoMLoading.app"'
cli = d.get("CLI Custom Commands", "")
if "AoMLoading.app" not in cli:
    d["CLI Custom Commands"] = (cli.rstrip("; ") + "; " if cli.strip() else "") + cmd
plistlib.dump(d, open(p, "wb"))
print(d["CLI Custom Commands"])
EOF
echo "Pantalla de carga instalada en $APP"
