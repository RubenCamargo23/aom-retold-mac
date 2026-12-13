"""Configura el Info.plist de un wrapper de Sikarugir para AoM Retold con el Wine de CrossOver."""
import plistlib
import sys

wrapper = sys.argv[1].rstrip("/")
plist_path = f"{wrapper}/Contents/Info.plist"
libd3dshared = f"{wrapper}/Contents/SharedSupport/renderer/d3dmetal/external/libd3dshared.dylib"

with open(plist_path, "rb") as f:
    d = plistlib.load(f)

d["Program Name and Path"] = "/Program Files (x86)/Steam/steam.exe"
# -silent: Steam arranca oculto (su interfaz se ve negra con este Wine)
# -applaunch: lanza el juego directamente al iniciar sesión
d["Program Flags"] = "-silent -applaunch 1934680"
d["D3DMETAL"] = 1          # Retold es DirectX 12
d["DXVK"] = 0
d["WINEMSYNC"] = 0         # el msync de CrossOver 26 no encaja con Sikarugir (millones de errores)
d["Debug Mode"] = 0
d["METAL_HUD"] = 0
d["CLI Custom Commands"] = (
    "export ROSETTA_ADVERTISE_AVX=1; "            # Rosetta expone AVX/AVX2
    "export CX_REPORT_REAL_USERNAME=1; "          # sin esto el usuario es 'crossover' y Steam no descifra la sesión guardada
    f'export CX_APPLEGPTK_LIBD3DSHARED_PATH="{libd3dshared}"'  # D3DMetal al estilo CrossOver
)

with open(plist_path, "wb") as f:
    plistlib.dump(d, f)
print(d["CLI Custom Commands"])
