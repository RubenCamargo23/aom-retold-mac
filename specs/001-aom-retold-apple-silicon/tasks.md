# Tasks 001

Legend: `[x]` done · `[ ]` open · `(H)` requires a human

## Phase 0 — Diagnosis
- [x] T001 Back up the original wrapper before any change
- [x] T002 Fix black Steam UI on Wine 11 by removing `-cef-*` flags
- [x] T003 Reproduce game crash `0x143720FBC` on Wine 11, Wine 10, CX24
- [x] T004 Rule out AVX, overlay, MSVC runtime, Windows version as causes

## Phase 1 — Engine build (FR1, FR2, NFR1)
- [x] T010 `scripts/01-dependencias.sh` — Homebrew deps
- [x] T011 `scripts/02-fuentes.sh` — sources (repo, tarball or download) + patches
- [x] T012 `patches/0001-ntdll-winedllpath-prepend.patch` (FR2)
- [x] T013 `scripts/03-configurar.sh` — configure + `config.h` fixes (pipe2, sonames, vulkan)
- [x] T014 `scripts/04-compilar.sh` — make + arm64 sfnt2fon + install-lib

## Phase 2 — Wrapper integration (FR3–FR8, FR10)
- [x] T020 `scripts/05-instalar-en-wrapper.sh` — swap engine, keep `wine.orig`
- [x] T021 `scripts/configurar_plist.py` — env vars, D3DMetal, msync, flags
- [x] T022 `scripts/windows11.py` — Windows 11 registry + backups
- [x] T023 (H) First Steam login typed by the user

## Phase 3 — Verification (FR9, acceptance)
- [x] T030 `scripts/06-verificar.sh` static checks
- [x] T031 `scripts/06-verificar.sh --lanzar` runtime check
- [x] T032 (H) Main menu visible — confirmed on M1 Pro, macOS 26.6

## Phase 4 — Distribution (FR11, NFR2, NFR4)
- [x] T040 Vendor CrossOver 26.3.0 source in `fuentes/`
- [x] T041 Release v1.0.0 with prebuilt Wine, Sikarugir Frameworks, DXMT/DXVK + SHA256SUMS
- [x] T042 `scripts/00-descargar-precompilado.sh`
- [x] T043 `AGENTS.md`, `llms.txt`, specs
- [x] T044 Guides in 12 languages

## Phase 5 — UX
- [x] T050 Loading window with launch stages (`loader/`, `scripts/07-pantalla-de-carga.sh`)
- [ ] T051 (H) Confirm loading window on a cold launch

## Backlog
- [ ] T100 Steam UI visible with CX26 engine (try DXMT d3d11 for `steamwebhelper.exe` via AppDefaults)
- [ ] T101 Build with OpenGL/EGL support
- [ ] T102 Make `05` clear `$TMPDIR/winetemp-*` automatically when the app path changes
- [ ] T103 Test on M2/M3/M4 and macOS 27
- [ ] T104 Evaluate multiplayer
