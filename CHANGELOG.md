# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y [SemVer](https://semver.org/lang/es/).
Las notas completas de cada versión están en [docs/releases/](docs/releases/).

## [Sin publicar]

### Añadido
- Pantalla de carga que muestra la etapa del arranque y se cierra al aparecer el juego (`scripts/07-pantalla-de-carga.sh`).
- Al cerrar el juego, la pantalla de carga cierra Steam (`steam.exe -shutdown`) para que la app no quede abierta
  y vuelva a arrancar al siguiente clic.
- Modo Retina opcional para jugar a la resolución real de la pantalla (`scripts/08-alta-resolucion.sh`).

## [1.0.0] - 2026-12-12

### Añadido
- Wine compilado desde el código fuente de CrossOver 26.3.0 que ejecuta Age of Mythology: Retold en Apple Silicon.
- Parche `0001-ntdll-winedllpath-prepend` para que D3DMetal tenga prioridad sobre las DLL de Wine.
- Scripts `00`–`06`: descarga del precompilado, dependencias, fuentes, configure, compilación, instalación en el
  wrapper de Sikarugir y verificación automática.
- Código fuente completo de CrossOver 26.3.0 en `fuentes/`.
- Release con Wine precompilado, librerías de Sikarugir, renderers DXMT/DXVK y `SHA256SUMS.txt`.
- Guías en 12 idiomas, `AGENTS.md`, `llms.txt` y especificación SDD en `specs/`.

### Problemas conocidos
- La interfaz de Steam se ve negra con este Wine (Steam arranca con `-silent`).

[1.0.0]: https://github.com/RubenCamargo23/aom-retold-mac/releases/tag/v1.0.0
