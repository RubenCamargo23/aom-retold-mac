# Apple Silicon Mac에서 Age of Mythology: Retold 실행하기 (CrossOver 없이)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · **한국어** · [العربية](README.ar.md) · [हिन्दी](README.hi.md)

무료 도구만으로 M 시리즈 Mac에서 **Age of Mythology: Retold**(Steam 앱 1934680, DirectX 12 전용)를 실행하는
방법입니다. [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) 래퍼, Sikarugir에 포함된 D3DMetal, 그리고
**CrossOver 26.3 공개 소스 코드로 빌드한 Wine**(LGPL)을 사용합니다.
테스트 환경: MacBook Pro M1 Pro, 16 GB, macOS 26.6.

## 문제

Sikarugir 기본 엔진(Wine 11, Wine 10, CX24)에서는 게임이 열리자마자 종료됩니다. 게임의 변조 방지 기능이
일부러 수천 개의 잘못된 명령을 발생시키고 자체 예외 처리기로 처리하는데, 이 Wine 버전들은 이를 올바르게
전달하지 못해 `Unhandled illegal instruction at 0x143720FBC`로 충돌합니다. CrossOver 26은 이를 처리하며,
소스 코드도 공개되어 있습니다.

## 요구 사항

- Rosetta 2가 설치된 Apple Silicon Mac
- Steam과 게임이 설치된 Sikarugir 래퍼(엔진 10 또는 11, D3DMetal 활성화), 경로에 공백 없음
- 빌드 시: Xcode/Command Line Tools, Homebrew, 약 10 GB 여유 공간

## 빠른 설치

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## 소스에서 빌드

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Steam 첫 로그인은 직접 입력해야 합니다. 첫 실행은 몇 분 걸립니다.

## 알려진 문제

- 이 Wine에서는 Steam 화면이 검게 나오므로 Steam은 숨김 모드(`-silent`)로 시작해 바로 게임을 엽니다.
- 앱을 옮기거나 이름을 바꾸면 `CX_APPLEGPTK_LIBD3DSHARED_PATH`를 수정하고 `$TMPDIR/winetemp-*`를 삭제하세요.

## 포함되지 않은 것

D3DMetal(Apple 독점, Sikarugir에 포함), 게임, Steam. Wine/CrossOver 코드는 LGPL입니다.

전체 기술 정보: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
