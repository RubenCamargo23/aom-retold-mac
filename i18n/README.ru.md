# Age of Mythology: Retold на Mac с Apple Silicon (без CrossOver)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · **Русский** · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

Как запустить **Age of Mythology: Retold** (Steam, app 1934680, только DirectX 12) на Mac с чипом M бесплатными
средствами: обёртка [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), D3DMetal из комплекта Sikarugir и
**Wine, собранный из открытого исходного кода CrossOver 26.3** (LGPL).
Проверено на MacBook Pro M1 Pro, 16 ГБ, macOS 26.6.

## Проблема

С движками Sikarugir (Wine 11, Wine 10, CX24) игра открывается и сразу закрывается. Защита игры намеренно вызывает
тысячи недопустимых инструкций и обрабатывает их собственным обработчиком исключений. Эти версии Wine передают их
неправильно, и игра падает с `Unhandled illegal instruction at 0x143720FBC`. CrossOver 26 справляется, а его
исходный код открыт.

## Требования

- Mac с Apple Silicon и Rosetta 2
- Sikarugir с обёрткой, где установлены Steam и игра (движок 10 или 11, D3DMetal включён), путь без пробелов
- Для сборки: Xcode/Command Line Tools, Homebrew и ~10 ГБ свободного места

## Быстрая установка

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## Сборка из исходников

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Первый вход в Steam выполняете вы сами. Первый запуск занимает несколько минут.

## Известные проблемы

- Интерфейс Steam с этим Wine чёрный, поэтому Steam запускается скрыто (`-silent`) и сразу открывает игру.
- Если переместили или переименовали приложение: обновите `CX_APPLEGPTK_LIBD3DSHARED_PATH` и удалите `$TMPDIR/winetemp-*`.

## Что НЕ входит

D3DMetal (проприетарный, Apple; поставляется с Sikarugir), игра и Steam. Код Wine/CrossOver — LGPL.

Полные технические детали: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
