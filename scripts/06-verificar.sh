#!/bin/zsh
# Verifica que la instalación esté bien. Pensado para personas y para agentes de IA.
#
# Uso:
#   ./06-verificar.sh [/Applications/AoMRetold.app]            # solo comprobaciones estáticas
#   ./06-verificar.sh [/Applications/AoMRetold.app] --lanzar   # además abre la app y espera al juego
#
# Código de salida: 0 = todo OK, 1 = alguna comprobación falló.
# Requiere que Steam ya tenga la sesión guardada (el usuario debe iniciar sesión una vez a mano;
# un agente nunca debe escribir credenciales).

W="${1:-/Applications/AoMRetold.app}"
LANZAR=0; [[ "$2" == "--lanzar" || "$1" == "--lanzar" ]] && LANZAR=1
[[ "$W" == "--lanzar" ]] && W=/Applications/AoMRetold.app
C="$W/Contents"; SS="$C/SharedSupport"; P="$SS/prefix"
STEAM="$P/drive_c/Program Files (x86)/Steam"
TIMEOUT="${TIMEOUT:-300}"
fallos=0

ok()   { print -P "%F{green}[OK]%f   $1"; }
mal()  { print -P "%F{red}[FALLO]%f $1"; fallos=$((fallos+1)); }
chk()  { if eval "$2" >/dev/null 2>&1; then ok "$1"; else mal "$1"; fi; }
pl()   { /usr/libexec/PlistBuddy -c "Print :'$1'" "$C/Info.plist" 2>/dev/null; }

echo "== Comprobaciones estáticas: $W"
chk "Rosetta 2 instalado"                       "arch -x86_64 /usr/bin/true"
chk "El wrapper existe"                         "[ -d '$SS/wine' ]"
chk "La ruta no tiene espacios"                 "[[ '$W' != *' '* ]]"
chk "Engine = CrossOver 26.3"                   "grep -q '26.3' '$SS/wine/version'"
chk "ntdll tiene el parche WINEDLLPATH_PREPEND" "strings '$SS/wine/lib/wine/x86_64-unix/ntdll.so' | grep -q WINEDLLPATH_PREPEND"
chk "D3DMetal presente (d3d12.dll)"             "[ -f '$SS/renderer/d3dmetal/wine/x86_64-windows/d3d12.dll' ]"
chk "libd3dshared.dylib presente"               "[ -f '$SS/renderer/d3dmetal/external/libd3dshared.dylib' ]"
chk "Info.plist D3DMETAL = 1"                   "[ \"\$(pl D3DMETAL)\" = 1 ]"
chk "Info.plist WINEMSYNC = 0"                  "[ \"\$(pl WINEMSYNC)\" = 0 ]"
chk "Program Flags con -applaunch 1934680"      "pl 'Program Flags' | grep -q 'applaunch 1934680'"
CLI="$(pl 'CLI Custom Commands')"
chk "ROSETTA_ADVERTISE_AVX=1"                   "print -r -- \"\$CLI\" | grep -q 'ROSETTA_ADVERTISE_AVX=1'"
chk "CX_REPORT_REAL_USERNAME=1"                 "print -r -- \"\$CLI\" | grep -q 'CX_REPORT_REAL_USERNAME=1'"
chk "CX_APPLEGPTK_LIBD3DSHARED_PATH apunta a este wrapper" \
    "print -r -- \"\$CLI\" | grep -q 'CX_APPLEGPTK_LIBD3DSHARED_PATH' && print -r -- \"\$CLI\" | grep -qF '$SS/renderer/d3dmetal/external/libd3dshared.dylib'"
chk "Botella en Windows 11"                     "grep -q '\"Version\"=\"win11\"' '$P/user.reg'"
chk "Steam instalado"                           "[ -f '$STEAM/steam.exe' ]"
chk "Juego instalado (appmanifest_1934680)"     "[ -f '$STEAM/steamapps/appmanifest_1934680.acf' ]"
chk "Ejecutable del juego presente"             "[ -e '$STEAM/steamapps/common/Age of Mythology Retold/AoMRT_s.exe' ]"

if (( LANZAR )); then
    echo "== Prueba en ejecución (hasta ${TIMEOUT}s)"
    if pgrep -f 'steam.exe|AoMRT_s.exe' >/dev/null; then
        mal "Ya hay Steam o el juego corriendo; ciérralos antes de la prueba"
    else
        INICIO="$(date '+%Y-%m-%d %H:%M:%S')"
        open "$W"
        login=0; juego=0; t=0
        while (( t < TIMEOUT )); do
            sleep 5; t=$((t+5))
            (( login )) || awk -v s="[$INICIO]" '$0 >= s && /Logged On/' "$STEAM/logs/connection_log.txt" 2>/dev/null | grep -q . && { login=1; ok "Steam inició sesión (${t}s)"; }
            (( juego )) || awk -v s="[$INICIO]" '$0 >= s && /Game process added : AppID 1934680/' "$STEAM/logs/console_log.txt" 2>/dev/null | grep -q . && { juego=1; ok "Steam lanzó el juego (${t}s)"; }
            (( juego )) && break
        done
        (( login )) || mal "Steam no inició sesión (¿falta iniciar sesión a mano una vez?)"
        if (( juego )); then
            sleep 60
            if pgrep -f AoMRT_s.exe >/dev/null; then ok "El juego sigue vivo 60s después de arrancar"
            else mal "El juego se cerró (revisa $SS/Logs/LastRunWine.log)"; fi
        else
            mal "El juego no arrancó en ${TIMEOUT}s"
        fi
        echo "Nota: el juego queda abierto. Una persona debe confirmar que se ve el menú principal."
    fi
fi

echo
if (( fallos == 0 )); then print -P "%F{green}Todo OK%f"; exit 0
else print -P "%F{red}$fallos comprobación(es) fallaron%f"; exit 1; fi
