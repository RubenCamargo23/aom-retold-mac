#!/bin/zsh
# Instala las herramientas de compilación con Homebrew (arm64).
# - mingw-w64: compilador cruzado para las DLL de Windows (sirve aunque sea arm64)
# - bison y flex: generadores de parsers (las versiones de macOS son muy viejas)
# - gnutls y freetype: solo se usan sus headers; las librerías x86_64 salen del wrapper
set -e
xcode-select -p >/dev/null || { echo "Instala Xcode o las Command Line Tools primero"; exit 1; }
brew install mingw-w64 bison flex gnutls freetype
