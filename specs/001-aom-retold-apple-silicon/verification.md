# Verification 001

## Automated

```zsh
scripts/06-verificar.sh /Applications/AoMRetold.app            # static, exit 0 expected
scripts/06-verificar.sh /Applications/AoMRetold.app --lanzar   # runtime, exit 0 expected
```

| Check | Requirement | Pass condition |
|---|---|---|
| Rosetta 2 installed | — | `arch -x86_64 /usr/bin/true` succeeds |
| Engine = CrossOver 26.3 | FR1 | `SharedSupport/wine/version` contains `26.3` |
| ntdll has the patch | FR2 | `strings ntdll.so` contains `WINEDLLPATH_PREPEND` |
| D3DMetal present | FR2 | `renderer/d3dmetal/wine/x86_64-windows/d3d12.dll` and `external/libd3dshared.dylib` exist |
| Env vars | FR3–FR5 | `CLI Custom Commands` contains the three exports and the correct path |
| Plist | FR6, FR8 | `D3DMETAL=1`, `WINEMSYNC=0`, flags contain `-applaunch 1934680` |
| Windows 11 | FR7 | `user.reg` contains `"Version"="win11"` |
| Game installed | — | `appmanifest_1934680.acf` and `AoMRT_s.exe` exist |
| Steam login | FR4 | new `Logged On` line in `Steam/logs/connection_log.txt` |
| Game launched | FR9 | new `Game process added : AppID 1934680` in `Steam/logs/console_log.txt` |
| Game alive | FR9 | `pgrep -f AoMRT_s.exe` succeeds 60 s later |

## Manual (human)

1. First launch: type the Steam password / 2FA yourself (agents must not).
2. The game's main menu appears (first launch can take several minutes).
3. Start a skirmish for 5 minutes: no crash, audio plays.

## Evidence (reference run, 2026-12-12, M1 Pro, macOS 26.6)

```
[2026-12-12 20:28:28] [Logged On, 4, 7] ... RecvMsgClientLogOnResponse() : processing complete
[2026-12-12 20:28:51] Game process added : AppID 1934680 "...\AoMRT_s.exe", ProcID 1104
```

## Troubleshooting map

| Symptom | Log / check | Fix |
|---|---|---|
| App opens nothing after moving it | `$TMPDIR/winetemp-*` | delete those folders; update `CX_APPLEGPTK_LIBD3DSHARED_PATH` |
| Steam asks for login every time | env | `CX_REPORT_REAL_USERNAME=1` |
| Huge `LastRunWine.log`, `server_register_wait` errors | `SharedSupport/Logs/LastRunWine.log` | `WINEMSYNC=0` |
| Game exits, `illegal instruction 0x143720FBC` | `LastRunWine.log` | engine is not CX26 (FR1) |
| Game exits, D3D12 errors | `+loaddll` in `WINEDEBUG` | D3DMetal not loaded: check FR2/FR3 |
| Wine segfault at start in `server_pipe` | crash report | rebuild with `HAVE_PIPE2` undefined |
