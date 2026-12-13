# Diagnóstico

Registro de lo que se probó y qué se encontró.

## 1. Ventana de Steam negra (Wine 11 de Sikarugir)

El wrapper tenía en *Program Flags* `-cef-disable-gpu -cef-disable-sandbox -cef-in-process-gpu -cef-disable-d3d11`.
Con esas flags el webhelper de Steam (Chromium) renderiza por software y el resultado sale negro. Al quitarlas,
Chromium usa ANGLE sobre D3D11 ("Apple M1 Pro") y la interfaz se ve bien.

## 2. El juego se cierra al pulsar Jugar

`AoMRT_s.exe` arranca y muere en segundos:

```
Unhandled illegal instruction at address 0x143720FBC
```

RVA 0x3720FBC, dentro de la sección protegida (punto de entrada en RVA 0x370DF80). La protección ejecuta
instrucciones ilegales a propósito, las atiende con su propio VEH y usa syscalls directas.

Lo que se probó sin éxito:

| Prueba | Resultado |
|---|---|
| `ROSETTA_ADVERTISE_AVX=1` (verificado con un test CPUID) | mismo fallo |
| Overlay de Steam desactivado | mismo fallo |
| Runtime de MSVC nativo | mismo fallo |
| Windows 11 / build 22000 | mismo fallo |
| Engine Sikarugir 10.0_8 | mismo fallo |
| Engine CX24.0.7 | mismo fallo; además Steam da 0x3008 (`net.inet.tcp.pcblist` no legible) |

## 3. CrossOver 26.3 compilado desde fuentes

Con el Wine de CrossOver 26.3 el juego pasa más de 100 000 excepciones de la protección y llega a `SteamAPI_Init`.
Lo que hubo que resolver:

1. **configure**: sin EGL → `--without-opengl`; sonames de freetype/gnutls con basura de otool.
2. **sfnt2fon** (herramienta de compilación) x86_64 no encontraba `libfreetype.dylib` → se compila en arm64.
3. **SONAME_LIBVULKAN** indefinido en `win32u/vulkan.c` (CW HACK 25909).
4. **Segfault al iniciar** en `server_pipe`: `pipe2` existe solo en el SDK de macOS 27; en macOS 26 el símbolo
   débil es NULL. Diagnosticado con el crash report y lldb → `HAVE_PIPE2` desactivado.
5. **wineboot --init colgado** por el diálogo invisible de Mono/Gecko → `WINEDLLOVERRIDES="mscoree,mshtml="`.
6. **D3DMetal no cargaba**: el Wine de CrossOver no soporta `WINEDLLPATH_PREPEND` (parche de Sikarugir) →
   `patches/0001-ntdll-winedllpath-prepend.patch`, y además `CX_APPLEGPTK_LIBD3DSHARED_PATH`.
7. **Log de 1 GB**: millones de `server_register_wait Failed ... 0x10000003` con msync → `WINEMSYNC=0`.
8. **Steam pedía iniciar sesión siempre**: "CrossOver Hack 12735" hace que `GetUserName` devuelva `crossover`.
   La DPAPI de Wine (`crypt32/protectdata.c`) deriva la clave del nombre de usuario, así que el token guardado no
   se podía descifrar → `CX_REPORT_REAL_USERNAME=1`.
9. **La app dejó de abrir al moverla a /Applications**: el launcher reutiliza `$TMPDIR/winetemp-*`, que tenía un
   enlace a `ntdll.so` en la ruta vieja.

Resultado: `Logged On ... 'OK'` y el proceso del juego queda vivo.

## 4. Pendiente

La interfaz de Steam se ve negra con este Wine: el proceso GPU de Chromium falla con el d3d11 de D3DMetal y la
alternativa por software sale negra. Ideas: usar DXMT solo para `steamwebhelper.exe`, o compilar con OpenGL (EGL).
