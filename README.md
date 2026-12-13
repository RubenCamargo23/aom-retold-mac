# Age of Mythology: Retold en Mac con Apple Silicon (sin CrossOver)

🌐 **Español** · [English](README.en.md) · [Português](i18n/README.pt.md) · [Français](i18n/README.fr.md) · [Deutsch](i18n/README.de.md) · [Italiano](i18n/README.it.md) · [Русский](i18n/README.ru.md) · [中文](i18n/README.zh.md) · [日本語](i18n/README.ja.md) · [한국어](i18n/README.ko.md) · [العربية](i18n/README.ar.md) · [हिन्दी](i18n/README.hi.md)

Cómo correr **Age of Mythology: Retold** (Steam, app 1934680, solo DirectX 12) en un Mac con chip M usando
herramientas gratuitas: un wrapper de [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), el D3DMetal que
trae Sikarugir y un **Wine compilado desde el código fuente público de CrossOver 26.3** (LGPL).

Probado en un MacBook Pro M1 Pro con 16 GB y macOS 26.6.

## Contenido del repositorio

| Ruta | Qué es |
|---|---|
| [scripts/](scripts/) | Scripts para compilar, instalar y configurar |
| [loader/](loader/) | Pantalla de carga (Swift) que se muestra mientras arranca el juego |
| [patches/](patches/) | Parche de Wine para que cargue D3DMetal |
| [fuentes/crossover-26.3.0/](fuentes/crossover-26.3.0/) | Código fuente completo de CrossOver 26.3.0 tal como lo publica CodeWeavers (wine, vkd3d, dxvk, moltenvk, freetype, gnutls, gstreamer, glib…) |
| [docs/diagnostico.md](docs/diagnostico.md) | Todo lo que se probó y cómo se resolvió cada error |
| [AGENTS.md](AGENTS.md) | Guía y runbook para agentes de IA (instalar, ejecutar, verificar) |
| [specs/](specs/) | Especificación (spec-driven development): constitución, spec, plan, tareas y verificación |
| [CHANGELOG.md](CHANGELOG.md) · [docs/releases/](docs/releases/) | Historial de versiones y notas de cada release |
| [Releases](https://github.com/RubenCamargo23/aom-retold-mac/releases) | Binarios: Wine compilado, librerías de Sikarugir y renderers DXMT/DXVK |

## El problema

Con los engines que trae Sikarugir (Wine 11, Wine 10, CX24) el juego abre y se cierra al instante. El ejecutable
del juego tiene una protección anti-manipulación que provoca a propósito miles de instrucciones ilegales y las
atiende con su propio manejador de excepciones. Esos Wine no se las entregan bien y el juego muere con
`Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 sí lo maneja, y su código fuente es público.

## Requisitos

- Mac con Apple Silicon y Rosetta 2 (`softwareupdate --install-rosetta`)
- [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) con un wrapper ya creado en el que estén instalados
  Steam y el juego (engine Sikarugir 10 u 11 y D3DMetal activado)
- Para compilar: Xcode o Command Line Tools, Homebrew y unos 10 GB libres

## Instalación rápida (Wine precompilado)

```zsh
cd scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./07-pantalla-de-carga.sh /Applications/AoMRetold.app   # ventana de carga mientras arranca (opcional)
./08-alta-resolucion.sh /Applications/AoMRetold.app   # resolución Retina completa (opcional)
./06-verificar.sh                    # comprueba la instalación (añade --lanzar para probar el juego)
```

## Compilar desde el código fuente

```zsh
cd scripts
./01-dependencias.sh                 # mingw-w64, bison, flex, headers de gnutls/freetype
./02-fuentes.sh                      # copia el código de fuentes/ (o lo descarga) y aplica patches/
./03-configurar.sh                   # configure x86_64 + correcciones de config.h
./04-compilar.sh                     # 30-60 min
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

`config.sh` tiene las rutas (carpeta de trabajo `~/cxbuild` y el wrapper del que se toman freetype y gnutls).

El paso 5 guarda el engine original en `Contents/SharedSupport/wine.orig`, instala el nuevo, configura el
`Info.plist` y pone la botella en Windows 11. Antes de ejecutarlo cierra la ventana *Configure* del wrapper.

Al abrir la app, Steam arranca oculto, inicia sesión y lanza el juego solo. La primera vez tarda varios minutos.
Con el paso 7 aparece una ventana de carga que muestra la etapa (Steam, sesión, juego) y se cierra sola cuando
aparece el juego. Después vigila en segundo plano y, al salir del juego, cierra Steam para que la app no quede
abierta (si no, el siguiente clic no hace nada). Su código está en [loader/AoMLoading.swift](loader/AoMLoading.swift).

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

## Licencias y lo que NO se incluye

- Wine y el código de CrossOver son LGPL 2.1+; cada componente de `fuentes/` conserva su propia licencia.
  Los binarios del Release se compilaron a partir de ese código.
- Las librerías de Sikarugir y los renderers DXMT/DXVK son software libre con sus propias licencias (ver cada proyecto).
- **D3DMetal no se incluye**: es software propietario de Apple (Game Porting Toolkit) y su licencia no permite
  redistribuirlo. Viene con Sikarugir.
- **No se incluye el juego ni Steam**: necesitas tu propia copia del juego.
- Si te sirve, considera apoyar a CodeWeavers, que mantiene gran parte de Wine.
