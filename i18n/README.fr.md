# Age of Mythology: Retold sur Mac Apple Silicon (sans CrossOver)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · **Français** · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

Comment lancer **Age of Mythology: Retold** (Steam, app 1934680, DirectX 12 uniquement) sur un Mac à puce M avec
des outils gratuits : un wrapper [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), le D3DMetal fourni avec
Sikarugir et un **Wine compilé à partir du code source public de CrossOver 26.3** (LGPL).
Testé sur MacBook Pro M1 Pro, 16 Go, macOS 26.6.

## Le problème

Avec les moteurs de Sikarugir (Wine 11, Wine 10, CX24), le jeu s'ouvre puis se ferme aussitôt. Sa protection
anti-falsification déclenche volontairement des milliers d'instructions illégales qu'elle gère avec son propre
gestionnaire d'exceptions. Ces versions de Wine ne les transmettent pas correctement et le jeu plante avec
`Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 le gère, et son code source est public.

## Prérequis

- Mac Apple Silicon avec Rosetta 2
- Sikarugir avec un wrapper contenant Steam et le jeu (moteur 10 ou 11, D3DMetal activé), chemin sans espaces
- Pour compiler : Xcode/Command Line Tools, Homebrew et ~10 Go libres

## Installation rapide

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## Compiler depuis les sources

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

La première connexion à Steam doit être faite par vous. Le premier lancement prend quelques minutes.

## Problèmes connus

- L'interface de Steam est noire avec ce Wine ; Steam démarre donc masqué (`-silent`) et lance le jeu directement.
- Si vous déplacez ou renommez l'app, mettez à jour `CX_APPLEGPTK_LIBD3DSHARED_PATH` et supprimez `$TMPDIR/winetemp-*`.

## Ce qui n'est PAS inclus

D3DMetal (propriété d'Apple, fourni avec Sikarugir), le jeu et Steam. Le code de Wine/CrossOver est sous LGPL.

Détails techniques complets : [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
