# 在 Apple Silicon Mac 上运行《神话时代：重述版》（无需 CrossOver）

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · **中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

使用免费工具在 M 系列芯片的 Mac 上运行 **Age of Mythology: Retold**（Steam 应用 1934680，仅支持 DirectX 12）：
[Sikarugir](https://github.com/Sikarugir-App/Sikarugir) 封装程序、Sikarugir 自带的 D3DMetal，以及
**由 CrossOver 26.3 公开源代码编译的 Wine**（LGPL）。
测试环境：MacBook Pro M1 Pro，16 GB，macOS 26.6。

## 问题

使用 Sikarugir 自带的引擎（Wine 11、Wine 10、CX24）时，游戏一打开就立即关闭。游戏的防篡改保护会故意触发
数千条非法指令，并用自己的异常处理程序处理。这些 Wine 版本无法正确传递这些异常，游戏崩溃并显示
`Unhandled illegal instruction at 0x143720FBC`。CrossOver 26 可以正确处理，而且其源代码是公开的。

## 要求

- 带有 Rosetta 2 的 Apple Silicon Mac
- Sikarugir，以及已安装 Steam 和游戏的封装程序（引擎 10 或 11，启用 D3DMetal），路径中不能有空格
- 编译需要：Xcode/Command Line Tools、Homebrew，约 10 GB 可用空间

## 快速安装

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## 从源代码编译

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

首次登录 Steam 需要你自己输入。第一次启动需要几分钟。

## 已知问题

- 使用此 Wine 时 Steam 界面为黑色，因此 Steam 以隐藏方式启动（`-silent`）并直接打开游戏。
- 如果移动或重命名应用：更新 `CX_APPLEGPTK_LIBD3DSHARED_PATH` 并删除 `$TMPDIR/winetemp-*`。

## 不包含的内容

D3DMetal（Apple 专有，随 Sikarugir 提供）、游戏和 Steam。Wine/CrossOver 代码采用 LGPL 许可。

完整技术细节：[English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
