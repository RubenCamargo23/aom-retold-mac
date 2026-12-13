# Spec 001 — Age of Mythology: Retold on Apple Silicon

- **Status:** Implemented (v1.0.0)
- **Owner:** repository maintainer
- **Reference hardware:** MacBook Pro M1 Pro, 16 GB, macOS 26.6

## Problem

Age of Mythology: Retold (Steam app 1934680) is Windows-only and DirectX 12-only. On Apple Silicon, free Wine
builds shipped with Sikarugir (Wine 11, Wine 10, CrossOver 24 engine) start the game but it exits within seconds
with `Unhandled illegal instruction at 0x143720FBC`, caused by the game's anti-tamper code (intentional illegal
instructions handled by its own VEH, plus direct syscalls). Separately, the Steam client window rendered black.

## Goal

A user with an Apple Silicon Mac, a Sikarugir wrapper and their own copy of the game can double-click one app in
`/Applications` and play, without CrossOver or any paid software.

## User stories

- **US1** — As a player, I open `AoMRetold.app` and the game starts without touching Steam.
- **US2** — As a player, my Steam login is remembered between launches.
- **US3** — As a player, I can revert to the original wrapper engine.
- **US4** — As a contributor or AI agent, I can rebuild the Wine engine from source with scripts and verify the
  result automatically.
- **US5** — As a non-Spanish speaker, I can read the guide in my language.

## Functional requirements

| ID | Requirement | Verified by |
|---|---|---|
| FR1 | The wrapper engine is Wine built from CrossOver 26.3.0 source | `06-verificar.sh`: "Engine = CrossOver 26.3" |
| FR2 | D3DMetal DLLs take precedence over Wine builtins (`WINEDLLPATH_PREPEND`) | `06-verificar.sh`: ntdll patch check; D3DMetal files present |
| FR3 | `CX_APPLEGPTK_LIBD3DSHARED_PATH` points to the wrapper's `libd3dshared.dylib` | `06-verificar.sh` |
| FR4 | `CX_REPORT_REAL_USERNAME=1` so Wine DPAPI keys match and Steam keeps its session | `06-verificar.sh` + US2 manual check |
| FR5 | `ROSETTA_ADVERTISE_AVX=1` | `06-verificar.sh` |
| FR6 | `WINEMSYNC=0`, `D3DMETAL=1` | `06-verificar.sh` |
| FR7 | Prefix reports Windows 11 (build 22000) | `06-verificar.sh` |
| FR8 | Steam launches with `-silent -applaunch 1934680` | `06-verificar.sh` |
| FR9 | Launch reaches Steam login and spawns `AoMRT_s.exe`, which stays alive ≥ 60 s | `06-verificar.sh --lanzar` |
| FR10 | Original engine is kept in `wine.orig`; registry backups `*.reg.bak` | `05-instalar-en-wrapper.sh` |
| FR11 | A prebuilt engine can be installed without compiling | `00-descargar-precompilado.sh` |

## Non-functional requirements

- **NFR1** Build from a clean checkout with `01`–`04` on macOS 26 / Xcode SDK 27.
- **NFR2** No proprietary binaries in git or in Releases (see constitution §2).
- **NFR3** Wine logs must not grow unbounded (msync flood disabled by FR6).
- **NFR4** Guides available in 12 languages.

## Out of scope / known limitations

- Steam UI renders black with this engine (built `--without-opengl`). Workaround: use a Sikarugir Wine 11 wrapper
  without `-cef-*` flags to browse Steam.
- Multiplayer, mods, controller support and performance tuning were not evaluated.
- Intel Macs are not targeted.

## Acceptance criteria

1. `scripts/06-verificar.sh` exits 0.
2. `scripts/06-verificar.sh --lanzar` exits 0 with Steam already logged in once.
3. A human sees the game's main menu.
