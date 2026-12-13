# Age of Mythology: Retold su Mac con Apple Silicon (senza CrossOver)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Italiano** · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

Come avviare **Age of Mythology: Retold** (Steam, app 1934680, solo DirectX 12) su un Mac con chip M usando
strumenti gratuiti: un wrapper [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), il D3DMetal incluso in
Sikarugir e un **Wine compilato dal codice sorgente pubblico di CrossOver 26.3** (LGPL).
Testato su MacBook Pro M1 Pro, 16 GB, macOS 26.6.

## Il problema

Con i motori di Sikarugir (Wine 11, Wine 10, CX24) il gioco si apre e si chiude subito. La protezione
anti-manomissione provoca di proposito migliaia di istruzioni illegali e le gestisce con un proprio gestore di
eccezioni. Queste versioni di Wine non le consegnano correttamente e il gioco termina con
`Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 lo gestisce, e il suo codice sorgente è pubblico.

## Requisiti

- Mac Apple Silicon con Rosetta 2
- Sikarugir con un wrapper in cui siano installati Steam e il gioco (motore 10 o 11, D3DMetal attivo), percorso senza spazi
- Per compilare: Xcode/Command Line Tools, Homebrew e ~10 GB liberi

## Installazione rapida

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## Compilare dai sorgenti

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Il primo accesso a Steam devi farlo tu. Il primo avvio richiede alcuni minuti.

## Problemi noti

- L'interfaccia di Steam è nera con questo Wine; per questo Steam parte nascosto (`-silent`) e apre direttamente il gioco.
- Se sposti o rinomini l'app, aggiorna `CX_APPLEGPTK_LIBD3DSHARED_PATH` ed elimina `$TMPDIR/winetemp-*`.

## Cosa NON è incluso

D3DMetal (proprietario di Apple, incluso in Sikarugir), il gioco e Steam. Il codice di Wine/CrossOver è LGPL.

Dettagli tecnici completi: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
