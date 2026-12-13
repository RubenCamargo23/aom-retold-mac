# Age of Mythology: Retold auf Macs mit Apple Silicon (ohne CrossOver)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · **Deutsch** · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

So läuft **Age of Mythology: Retold** (Steam, App 1934680, nur DirectX 12) auf einem Mac mit M-Chip – nur mit
kostenlosen Werkzeugen: ein [Sikarugir](https://github.com/Sikarugir-App/Sikarugir)-Wrapper, das mit Sikarugir
gelieferte D3DMetal und ein **aus dem öffentlichen CrossOver-26.3-Quellcode gebautes Wine** (LGPL).
Getestet auf MacBook Pro M1 Pro, 16 GB, macOS 26.6.

## Das Problem

Mit den Engines von Sikarugir (Wine 11, Wine 10, CX24) startet das Spiel und schließt sich sofort wieder. Der
Manipulationsschutz des Spiels löst absichtlich tausende illegale Instruktionen aus und behandelt sie mit einem
eigenen Exception-Handler. Diese Wine-Versionen leiten sie nicht korrekt weiter, das Spiel stürzt ab mit
`Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 kommt damit zurecht, und der Quellcode ist öffentlich.

## Voraussetzungen

- Apple-Silicon-Mac mit Rosetta 2
- Sikarugir mit einem Wrapper, in dem Steam und das Spiel installiert sind (Engine 10 oder 11, D3DMetal aktiv),
  Pfad ohne Leerzeichen
- Zum Bauen: Xcode/Command Line Tools, Homebrew und ~10 GB frei

## Schnellinstallation

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## Aus dem Quellcode bauen

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Die erste Steam-Anmeldung musst du selbst eingeben. Der erste Start dauert einige Minuten.

## Bekannte Probleme

- Die Steam-Oberfläche ist mit diesem Wine schwarz; Steam startet deshalb versteckt (`-silent`) und öffnet direkt das Spiel.
- Wenn du die App verschiebst oder umbenennst: `CX_APPLEGPTK_LIBD3DSHARED_PATH` anpassen und `$TMPDIR/winetemp-*` löschen.

## Was NICHT enthalten ist

D3DMetal (Apple-proprietär, kommt mit Sikarugir), das Spiel und Steam. Der Wine/CrossOver-Code steht unter LGPL.

Vollständige technische Details: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
