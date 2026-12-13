# AGENTS.md — guide for AI agents

This repository documents and automates running **Age of Mythology: Retold** (Steam app 1934680, DirectX 12 only)
on **Apple Silicon Macs** without CrossOver, using a [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) wrapper,
Apple's D3DMetal (shipped with Sikarugir, not included here) and a **Wine built from the public CrossOver 26.3.0
source code** (LGPL).

Specs (spec-driven development): [specs/constitution.md](specs/constitution.md) and
[specs/001-aom-retold-apple-silicon/](specs/001-aom-retold-apple-silicon/) (`spec.md`, `plan.md`, `tasks.md`,
`verification.md`). Read the constitution before changing anything.

## Runbook for agents

### Rules
- **Never type, store or print Steam credentials or 2FA codes.** If Steam needs a login, stop and ask the human.
- Never delete wrappers, backups (`*-backup.app`, `wine.orig`, `*.reg.bak`) or the game folder without confirmation.
- Close the wrapper's *Configure* window before scripts edit `Info.plist` (it overwrites the file on close).
- Wine/Steam processes must be launched with `open` (SIP strips `DYLD_*` from sandboxed/nohup shells).

### 0. Preconditions (check, don't assume)
```zsh
uname -m                                   # arm64
arch -x86_64 /usr/bin/true && echo rosetta # Rosetta 2 installed
ls -d /Applications/Sikarugir*.app ~/Applications/Sikarugir 2>/dev/null   # Sikarugir present
```
The human must already have a Sikarugir wrapper (engine Sikarugir 10 or 11, D3DMetal enabled) with Steam and the
game installed, at a path **without spaces**, e.g. `/Applications/AoMRetold.app`.

### 1. Install
Fast path (prebuilt engine, ~2 min):
```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
```
From source (30–60 min; run `04` in the background and poll its log):
```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
```
Set `DONOR_WRAPPER=/path/to/any/Sikarugir.app` if `/Applications/AoMRetold.app` does not exist
(used for x86_64 freetype/gnutls at link time).

### 2. Verify (static)
```zsh
./06-verificar.sh /Applications/AoMRetold.app      # must print "Todo OK" and exit 0
```

### 3. Run
```zsh
open /Applications/AoMRetold.app
```
Steam starts hidden (`-silent`) and launches the game. First run takes minutes (Rosetta translation, ~100k
anti-tamper exceptions, D3DMetal shader compilation). If Steam has never logged in in this prefix, **ask the human**
to log in (temporarily remove `-silent` from Program Flags or use a Wine 11 wrapper to see the UI).

### 4. Verify (runtime)
```zsh
pkill -f 'steam.exe|AoMRT_s.exe' ; # only if YOU started them
./06-verificar.sh /Applications/AoMRetold.app --lanzar   # login + game process + alive 60 s → exit 0
```
Then ask the human to confirm the main menu is visible (agents cannot see the game window reliably).

### 5. Diagnose failures
- Wine log: `/Applications/AoMRetold.app/Contents/SharedSupport/Logs/LastRunWine.log`
- Steam logs: `.../prefix/drive_c/Program Files (x86)/Steam/logs/{connection_log,console_log,content_log}.txt`
- Symptom → fix table: [verification.md](specs/001-aom-retold-apple-silicon/verification.md#troubleshooting-map)
- More detail: set `Debug Mode` = 1 and `WINEDEBUG=+seh,+loaddll` in the plist, reproduce, restore afterwards.

### 6. Revert
```zsh
SS=/Applications/AoMRetold.app/Contents/SharedSupport
rm -rf "$SS/wine" && mv "$SS/wine.orig" "$SS/wine"          # ask the human first
cp "$SS/prefix/user.reg.bak" "$SS/prefix/user.reg"; cp "$SS/prefix/system.reg.bak" "$SS/prefix/system.reg"
```

## Key facts

- Root cause: the game's anti-tamper code raises ~100k intentional illegal-instruction exceptions handled by its own
  VEH and uses direct syscalls. Sikarugir Wine 11, Wine 10 and CX24 crash with
  `Unhandled illegal instruction at 0x143720FBC`. CrossOver 26.3 Wine handles it.
- Verified on MacBook Pro M1 Pro, 16 GB, macOS 26.6.
- Required runtime env (set via the wrapper's Info.plist `CLI Custom Commands`):
  `ROSETTA_ADVERTISE_AVX=1`, `CX_REPORT_REAL_USERNAME=1` (otherwise Wine DPAPI key changes and Steam loses its
  saved login), `CX_APPLEGPTK_LIBD3DSHARED_PATH=<wrapper>/Contents/SharedSupport/renderer/d3dmetal/external/libd3dshared.dylib`.
- `WINEMSYNC=0` (CrossOver msync + Sikarugir wineserver floods logs), `D3DMETAL=1`, Windows 11 build 22000,
  Steam flags `-silent -applaunch 1934680`.
- Known issue: Steam UI renders black with this Wine (built `--without-opengl`; CEF GPU process fails on D3DMetal d3d11).

## Layout

| Path | Content |
|---|---|
| `scripts/` | Build/install pipeline (`00` prebuilt download, `01`–`04` build, `05` install into wrapper). Shared vars in `scripts/config.sh` |
| `loader/AoMLoading.swift` | Loading window (AppKit). Installed by `scripts/07-pantalla-de-carga.sh` into `<wrapper>/Contents/Resources/AoMLoading.app` and opened from `CLI Custom Commands`; tracks Steam logs and closes when an `AoMRT_s.exe` window ≥ 640×480 is on screen |
| `patches/0001-ntdll-winedllpath-prepend.patch` | Adds `WINEDLLPATH_PREPEND` support to `dlls/ntdll/unix/loader.c` `set_dll_path()` so D3DMetal DLLs override builtins |
| `fuentes/crossover-26.3.0/` | Unmodified CrossOver 26.3.0 source tarball contents (wine, vkd3d, dxvk, moltenvk, freetype, gnutls, gstreamer, glib, ghostscript, busybox, cabextract…) |
| `docs/diagnostico.md` | Full diagnosis log (Spanish) |
| `README.md` + `README.en.md` + `i18n/` | User guide in 12 languages |
| GitHub Release `v1.0.0` | Prebuilt Wine (x86_64, runs under Rosetta), Sikarugir Frameworks, DXMT/DXVK renderers, `SHA256SUMS.txt` |

## Build notes (macOS 26 host, SDK 27)

- configure runs under `arch -x86_64`, with `--enable-archs=i386,x86_64 --with-mingw --without-opengl --without-vulkan --without-x`.
- Post-configure `include/config.h` fixes: undef `HAVE_PIPE2` (weak NULL symbol on macOS 26 → segfault in
  `server_pipe`), fix `SONAME_LIBFREETYPE`/`SONAME_LIBGNUTLS` (configure captures otool output), define
  `SONAME_LIBVULKAN` (needed by CW HACK 25909 in `win32u/vulkan.c`).
- `tools/sfnt2fon/sfnt2fon` is rebuilt natively for arm64 against Homebrew freetype.
- First `wineboot` needs `WINEDLLOVERRIDES="mscoree,mshtml="` to avoid an invisible Mono/Gecko dialog.
- Sikarugir's launcher caches `$TMPDIR/winetemp-*` with an `ntdll.so` symlink; delete it after moving the app.
  App path must not contain spaces.

## Not included (legal)

D3DMetal (Apple proprietary), the game, Steam. Each component in `fuentes/` keeps its own license.

## Conventions

Commit messages are in Spanish with gitmoji. Scripts are zsh; Python helpers run with `python3 -I`.
