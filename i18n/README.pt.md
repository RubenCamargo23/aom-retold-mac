# Age of Mythology: Retold em Mac com Apple Silicon (sem CrossOver)

🌐 [Español](../README.md) · [English](../README.en.md) · **Português** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

Como rodar **Age of Mythology: Retold** (Steam, app 1934680, somente DirectX 12) em um Mac com chip M usando
ferramentas gratuitas: um wrapper do [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), o D3DMetal incluído no
Sikarugir e um **Wine compilado a partir do código-fonte público do CrossOver 26.3** (LGPL).
Testado em MacBook Pro M1 Pro, 16 GB, macOS 26.6.

## O problema

Com os engines do Sikarugir (Wine 11, Wine 10, CX24) o jogo abre e fecha na hora. A proteção anti-adulteração do
jogo provoca de propósito milhares de instruções ilegais e as trata com seu próprio manipulador de exceções. Essas
versões do Wine não as entregam corretamente e o jogo morre com `Unhandled illegal instruction at 0x143720FBC`.
O CrossOver 26 resolve isso, e seu código-fonte é público.

## Requisitos

- Mac Apple Silicon com Rosetta 2
- Sikarugir com um wrapper onde Steam e o jogo estejam instalados (engine 10 ou 11, D3DMetal ativado), em um
  caminho sem espaços
- Para compilar: Xcode/Command Line Tools, Homebrew e ~10 GB livres

## Instalação rápida

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## Compilar a partir do código-fonte

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

O primeiro login na Steam deve ser feito por você. A primeira execução demora alguns minutos.

## Problemas conhecidos

- A interface da Steam fica preta com este Wine; por isso ela inicia oculta (`-silent`) e abre o jogo direto.
- Se mover ou renomear o app, atualize `CX_APPLEGPTK_LIBD3DSHARED_PATH` e apague `$TMPDIR/winetemp-*`.

## O que NÃO está incluído

D3DMetal (propriedade da Apple, vem com o Sikarugir), o jogo e a Steam. O código do Wine/CrossOver é LGPL.

Detalhes técnicos completos: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
