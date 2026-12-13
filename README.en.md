# Age of Mythology: Retold on Apple Silicon Macs (without CrossOver)

🌐 [Español](README.md) · **English** · [Português](i18n/README.pt.md) · [Français](i18n/README.fr.md) · [Deutsch](i18n/README.de.md) · [Italiano](i18n/README.it.md) · [Русский](i18n/README.ru.md) · [中文](i18n/README.zh.md) · [日本語](i18n/README.ja.md) · [한국어](i18n/README.ko.md) · [العربية](i18n/README.ar.md) · [हिन्दी](i18n/README.hi.md)

How to run **Age of Mythology: Retold** (Steam app 1934680, DirectX 12 only) on an M-series Mac using free tools:
a [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) wrapper, the D3DMetal bundled with Sikarugir, and a
**Wine built from the public CrossOver 26.3 source code** (LGPL).

Tested on a MacBook Pro M1 Pro, 16 GB, macOS 26.6.

## Repository contents

| Path | What it is |
|---|---|
| [scripts/](scripts/) | Build, install, configure and verify scripts |
| [loader/](loader/) | Loading screen (Swift) shown while the game starts |
| [patches/](patches/) | Wine patch so D3DMetal gets loaded |
| [fuentes/crossover-26.3.0/](fuentes/crossover-26.3.0/) | Full CrossOver 26.3.0 source as published by CodeWeavers (wine, vkd3d, dxvk, moltenvk, freetype, gnutls, gstreamer, glib…) |
| [docs/diagnostico.md](docs/diagnostico.md) | Everything that was tried and how each error was solved (Spanish) |
| [AGENTS.md](AGENTS.md) | Guide and runbook for AI agents (install, run, verify) |
| [specs/](specs/) | Spec-driven development: constitution, spec, plan, tasks, verification |
| [CHANGELOG.md](CHANGELOG.md) · [docs/releases/](docs/releases/) | Version history and release notes |
| [Releases](https://github.com/RubenCamargo23/aom-retold-mac/releases) | Binaries: built Wine, Sikarugir libraries, DXMT/DXVK renderers |

## The problem

With the engines shipped by Sikarugir (Wine 11, Wine 10, CX24) the game opens and closes immediately. Its
anti-tamper code deliberately triggers thousands of illegal instructions and handles them with its own exception
handler. Those Wine versions don't deliver them correctly and the game dies with
`Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 handles it, and its source code is public.

## Requirements

- Apple Silicon Mac with Rosetta 2 (`softwareupdate --install-rosetta`)
- [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) with a wrapper where Steam and the game are installed
  (engine Sikarugir 10 or 11, D3DMetal enabled), at a path without spaces
- To build: Xcode or Command Line Tools, Homebrew and ~10 GB free

## Quick install (prebuilt Wine)

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./07-pantalla-de-carga.sh /Applications/AoMRetold.app   # loading window while it starts (optional)
./08-alta-resolucion.sh /Applications/AoMRetold.app   # full Retina resolution (optional)
./06-verificar.sh                    # checks the install (add --lanzar to test the game)
```

## Build from source

```zsh
cd scripts
./01-dependencias.sh                 # mingw-w64, bison, flex, gnutls/freetype headers
./02-fuentes.sh                      # copies fuentes/ (or downloads) and applies patches/
./03-configurar.sh                   # x86_64 configure + config.h fixes
./04-compilar.sh                     # 30-60 min
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Step 5 keeps the original engine in `Contents/SharedSupport/wine.orig`, installs the new one, configures
`Info.plist` and sets the bottle to Windows 11. Close the wrapper's *Configure* window first.

Opening the app starts Steam hidden, logs in and launches the game. The first launch takes several minutes.
The first Steam login must be typed by you.

## What changes and why

| Change | Reason |
|---|---|
| Engine = CrossOver 26.3 Wine, self-built | Handles the game's protection |
| Patch `0001-ntdll-winedllpath-prepend` | D3DMetal DLLs take precedence over Wine's (Sikarugir uses `WINEDLLPATH_PREPEND`) |
| `CX_APPLEGPTK_LIBD3DSHARED_PATH` | Path to `libd3dshared.dylib`, needed by CrossOver Wine for D3DMetal |
| `CX_REPORT_REAL_USERNAME=1` | CrossOver reports the user as `crossover`; the DPAPI key changes and Steam can't read its saved session |
| `ROSETTA_ADVERTISE_AVX=1` | Rosetta advertises AVX/AVX2 |
| `WINEMSYNC = 0` | CrossOver msync doesn't match the wrapper's wineserver: millions of errors, GB-sized logs |
| Windows 11 (build 22000) | Recommended for the game |
| `-silent -applaunch 1934680` | Hidden Steam, direct game launch |

`config.h` fixes after configure: `HAVE_PIPE2` undefined (SDK 27 vs macOS 26 → segfault),
`SONAME_LIBFREETYPE`/`SONAME_LIBGNUTLS` fixed (configure captures otool garbage), `SONAME_LIBVULKAN` defined.

## Known issues

- **Steam UI is black** with this Wine (built without OpenGL). Hence `-silent`. To browse Steam, use a Sikarugir
  Wine 11 wrapper without `-cef-*` flags; it can share the game folder via a symlink.
- **If you move or rename the app**: update `CX_APPLEGPTK_LIBD3DSHARED_PATH` in *Configure → Unix Commands* and
  delete `$TMPDIR/winetemp-*`.
- Slow first start: Steam login and updates, Rosetta translation, ~100,000 anti-tamper exceptions, shader compilation.

## Revert

- Engine: `rm -rf Contents/SharedSupport/wine && mv Contents/SharedSupport/wine.orig Contents/SharedSupport/wine`
- Registry: `user.reg.bak` and `system.reg.bak` in the prefix

## Licenses and what is NOT included

- Wine and CrossOver source are LGPL 2.1+; each component in `fuentes/` keeps its own license. Release binaries are
  built from that code. Sikarugir libraries and DXMT/DXVK are free software under their own licenses.
- **D3DMetal is not included**: Apple proprietary (Game Porting Toolkit), not redistributable. It comes with Sikarugir.
- **The game and Steam are not included**: you need your own copy.
- If this helps you, consider supporting CodeWeavers, who maintain much of Wine.
