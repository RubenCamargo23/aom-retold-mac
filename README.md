# Age of Mythology: Retold en Mac con Apple Silicon (sin CrossOver)

Cómo correr **Age of Mythology: Retold** (Steam, app 1934680, solo DirectX 12) en un Mac con chip M usando
herramientas gratuitas: un wrapper de [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), el D3DMetal que
trae Sikarugir y un **Wine compilado desde el código fuente público de CrossOver 26.3** (LGPL).

Probado en un MacBook Pro M1 Pro con 16 GB y macOS 26.6.

## El problema

Con los engines que trae Sikarugir (Wine 11, Wine 10, CX24) el juego abre y se cierra al instante. El ejecutable
del juego tiene una protección anti-manipulación que provoca a propósito miles de instrucciones ilegales y las
atiende con su propio manejador de excepciones. Esos Wine no se las entregan bien y el juego muere con
`Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 sí lo maneja, y su código fuente es público.

Detalle completo en [docs/diagnostico.md](docs/diagnostico.md).

## Requisitos

- Mac con Apple Silicon y Rosetta 2 (`softwareupdate --install-rosetta`)
- Xcode o Command Line Tools, y Homebrew
- [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) con un wrapper ya creado en el que estén instalados
  Steam y el juego (engine Sikarugir 10 u 11 y D3DMetal activado)
- Unos 10 GB libres para la compilación (más los ~34 GB del juego)

## Pasos

```zsh
cd scripts
./01-dependencias.sh                 # mingw-w64, bison, flex, headers de gnutls/freetype
./02-fuentes.sh                      # descarga el código de CrossOver 26.3 y aplica patches/
./03-configurar.sh                   # configure x86_64 + correcciones de config.h
./04-compilar.sh                     # 30-60 min
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
```

`config.sh` tiene las rutas (carpeta de trabajo `~/cxbuild` y el wrapper del que se toman freetype y gnutls).

El paso 5 guarda el engine original en `Contents/SharedSupport/wine.orig`, instala el nuevo, configura el
`Info.plist` y pone la botella en Windows 11. Antes de ejecutarlo cierra la ventana *Configure* del wrapper.

Al abrir la app, Steam arranca oculto, inicia sesión y lanza el juego solo. La primera vez tarda varios minutos.

## Qué se cambia y por qué

| Cambio | Motivo |
|---|---|
| Engine = Wine de CrossOver 26.3 compilado | Maneja la protección del juego |
| Parche `0001-ntdll-winedllpath-prepend` | Hace que las DLL de D3DMetal tengan prioridad sobre las de Wine (Sikarugir usa `WINEDLLPATH_PREPEND`) |
| `CX_APPLEGPTK_LIBD3DSHARED_PATH` | Ruta de `libd3dshared.dylib` que el Wine de CrossOver necesita para D3DMetal |
| `CX_REPORT_REAL_USERNAME=1` | CrossOver dice que el usuario es `crossover`; la clave de DPAPI cambia y Steam no puede leer la sesión guardada |
| `ROSETTA_ADVERTISE_AVX=1` | Rosetta anuncia AVX/AVX2 |
| `WINEMSYNC = 0` | El msync de CrossOver no encaja con el wineserver del wrapper: millones de errores y logs de GB |
| Windows 11 (build 22000) | Recomendado para el juego |
| `-silent -applaunch 1934680` | Steam oculto y arranque directo del juego |

Correcciones de `config.h` tras configure (en `03-configurar.sh`):

- `HAVE_PIPE2` desactivado: con el SDK de macOS 27, `pipe2` queda como símbolo débil nulo en macOS 26 y Wine se cae.
- `SONAME_LIBFREETYPE` / `SONAME_LIBGNUTLS`: configure guarda basura de `otool`.
- `SONAME_LIBVULKAN` definido: lo usa un parche de CodeWeavers aunque Vulkan esté desactivado.

## Problemas conocidos

- **La interfaz de Steam se ve negra** con este Wine (se compila sin OpenGL y el proceso GPU de Chromium falla con
  D3DMetal). Por eso se arranca con `-silent`. Para navegar la tienda o la biblioteca usa un wrapper con el Wine 11
  de Sikarugir sin flags `-cef-*`; puede compartir la carpeta del juego con un enlace simbólico.
- **Si mueves o renombras la app**: actualiza la ruta de `CX_APPLEGPTK_LIBD3DSHARED_PATH` en *Configure → Unix
  Commands* y borra las carpetas `winetemp-*` de `$TMPDIR` (guardan un enlace a la ruta vieja de `ntdll.so`).
- La ruta de la app no puede tener espacios.
- Tarda en abrir: Steam inicia sesión y revisa actualizaciones antes de lanzar el juego, Rosetta traduce el código la
  primera vez, la protección del juego genera unas 100 000 excepciones al iniciar y D3DMetal compila shaders.

## Revertir

- Engine: `rm -rf Contents/SharedSupport/wine && mv Contents/SharedSupport/wine.orig Contents/SharedSupport/wine`
- Registro: `user.reg.bak` y `system.reg.bak` en el prefix
- Info.plist: desde *Configure* del wrapper

## Aviso legal

- Wine y el código de CrossOver son LGPL; aquí solo hay scripts y un parche. El código se descarga de CodeWeavers.
- D3DMetal es software propietario de Apple (Game Porting Toolkit); no se incluye, se usa el que trae Sikarugir.
- Necesitas tu propia copia del juego en Steam.
- Si te sirve, considera apoyar a CodeWeavers, que mantiene gran parte de Wine.
