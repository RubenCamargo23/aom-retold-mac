# Plan 001 — Technical design

## Architecture

```
AoMRetold.app (Sikarugir wrapper, launcher arm64)
 └─ Contents/
    ├─ Info.plist                 FR3–FR8: env vars, D3DMETAL, WINEMSYNC, Program Flags
    ├─ Frameworks/                x86_64 libs from Sikarugir (freetype, gnutls, MoltenVK, SDL, GStreamer…)
    └─ SharedSupport/
       ├─ wine/                   FR1: Wine built from CrossOver 26.3.0 (x86_64, runs under Rosetta 2)
       ├─ wine.orig/              FR10: original engine
       ├─ renderer/d3dmetal/      D3DMetal (Apple, not redistributed) → d3d12/d3d11/dxgi
       └─ prefix/                 Windows 11 bottle with Steam + game
```

Launch flow: Sikarugir launcher → exports `CLI Custom Commands` and `WINEDLLPATH_PREPEND=renderer/d3dmetal/wine`
→ `wine steam.exe -silent -applaunch 1934680` → Steam logs in (DPAPI token) → spawns `AoMRT_s.exe` → D3D12 calls go
to D3DMetal → Metal.

## Decisions

| # | Decision | Alternatives rejected | Reason |
|---|---|---|---|
| D1 | Build CrossOver 26.3 Wine from source | Sikarugir Wine 10/11, CX24 engine | Only CX26 survives the anti-tamper exceptions |
| D2 | Keep Sikarugir as wrapper/launcher | Raw `wine` CLI, Whisky | Bundles D3DMetal, libs and a GUI; users already have it |
| D3 | Patch ntdll for `WINEDLLPATH_PREPEND` | Copy D3DMetal DLLs into `system32` | Keeps the prefix clean and matches Sikarugir's contract |
| D4 | `--without-opengl --without-vulkan` | Building EGL/MoltenVK paths | EGL unavailable; game only needs D3D12 → D3DMetal |
| D5 | Undef `HAVE_PIPE2` | Building with older SDK | SDK 27 declares `pipe2`, macOS 26 lacks it → NULL weak symbol segfault |
| D6 | `WINEMSYNC=0` | Patching wineserver | Mismatch between CX26 ntdll msync and Sikarugir wineserver |
| D7 | `CX_REPORT_REAL_USERNAME=1` | Re-login every launch | CrossOver Hack 12735 changes the DPAPI key |
| D8 | `-silent` | Fix CEF rendering | UI is black (D4); game launch does not need it |
| D9 | Vendor full source in `fuentes/`, binaries in Releases | Only link upstream | Reproducibility and indexing by agents; Git stays < 1 GB |

## Build pipeline

`00` (optional prebuilt) | `01` deps → `02` sources + patches → `03` configure + `config.h` fixes → `04` make
(sfnt2fon arm64) → `05` install into wrapper → `06` verify.

## Risks

- Steam client updates may change behavior or CEF requirements.
- Game patches may change the anti-tamper code.
- Sikarugir launcher changes (e.g. `winetemp-*` caching, env var names).
- Future macOS versions shipping `pipe2` make the D5 workaround unnecessary (harmless).
