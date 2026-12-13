# Apple Silicon Mac で Age of Mythology: Retold を動かす（CrossOver 不要）

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · **日本語** · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

無料ツールだけで M シリーズ Mac 上で **Age of Mythology: Retold**（Steam アプリ 1934680、DirectX 12 専用）を
動かす方法です。[Sikarugir](https://github.com/Sikarugir-App/Sikarugir) ラッパー、Sikarugir 付属の D3DMetal、
そして **CrossOver 26.3 の公開ソースコードからビルドした Wine**（LGPL）を使います。
動作確認：MacBook Pro M1 Pro、16 GB、macOS 26.6。

## 問題

Sikarugir 付属のエンジン（Wine 11、Wine 10、CX24）では、ゲームが起動してすぐに終了します。ゲームの改ざん防止機能は
意図的に何千もの不正命令を発生させ、独自の例外ハンドラーで処理します。これらの Wine では正しく渡されず、
`Unhandled illegal instruction at 0x143720FBC` でクラッシュします。CrossOver 26 はこれを正しく処理でき、
ソースコードも公開されています。

## 必要なもの

- Rosetta 2 を入れた Apple Silicon Mac
- Steam とゲームをインストール済みの Sikarugir ラッパー（エンジン 10 または 11、D3DMetal 有効）、パスに空白なし
- ビルドする場合：Xcode/Command Line Tools、Homebrew、約 10 GB の空き容量

## クイックインストール

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## ソースからビルド

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Steam への最初のログインはご自身で入力してください。初回起動には数分かかります。

## 既知の問題

- この Wine では Steam の画面が黒くなるため、Steam は非表示（`-silent`）で起動し、直接ゲームを開きます。
- アプリを移動・名前変更した場合は `CX_APPLEGPTK_LIBD3DSHARED_PATH` を更新し、`$TMPDIR/winetemp-*` を削除してください。

## 含まれないもの

D3DMetal（Apple 独自、Sikarugir に付属）、ゲーム本体、Steam。Wine/CrossOver のコードは LGPL です。

技術的な詳細：[English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
