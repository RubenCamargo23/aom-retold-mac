#!/bin/zsh
# Configura la compilación de Wine (CrossOver) para x86_64, ejecutándose bajo Rosetta.
# Después corrige en include/config.h tres detecciones erróneas de configure.
set -e
DIR="${0:A:h}"; source "$DIR/config.sh"

[ -d "$FW" ] || { echo "No encuentro $FW (ajusta DONOR_WRAPPER en config.sh)"; exit 1; }
mkdir -p "$BUILD"; cd "$BUILD"

arch -x86_64 /bin/zsh -c "
set -e
export PATH='$PATH'
export CC='clang -arch x86_64' CXX='clang++ -arch x86_64' OBJC='clang -arch x86_64'
export CFLAGS='-O2 -Wno-implicit-function-declaration -Wno-deprecated-declarations -Wno-format'
export CROSSCFLAGS='-O2'
export MACOSX_DEPLOYMENT_TARGET=11.0
export FREETYPE_CFLAGS='-I/opt/homebrew/include/freetype2' FREETYPE_LIBS='-L$FW -lfreetype'
export GNUTLS_CFLAGS='-I/opt/homebrew/include' GNUTLS_LIBS='-L$FW -lgnutls'
export PKG_CONFIG_LIBDIR=/nonexistent
'$SRC/configure' --prefix='$STAGE' --enable-archs=i386,x86_64 --disable-tests \
  --with-mingw --with-freetype --with-gnutls --with-coreaudio --with-opencl \
  --without-opengl --without-vulkan \
  --without-x --without-wayland --without-alsa --without-pulse --without-oss --without-udev --without-usb \
  --without-v4l2 --without-sane --without-gphoto --without-krb5 --without-gssapi --without-netapi --without-capi \
  --without-dbus --without-fontconfig --without-inotify --without-pcap --without-pcsclite --without-gstreamer \
  --without-sdl --without-cups --without-gettext --without-gettextpo
"

H="$BUILD/include/config.h"
echo "Corrigiendo include/config.h"
# 1) pipe2 solo existe desde macOS 27; con el SDK 27 configure lo detecta y en
#    macOS 26 queda como símbolo débil nulo -> el cargador de Wine se cae al iniciar.
sed -i '' 's|^#define HAVE_PIPE2 1|/* #undef HAVE_PIPE2 */|' "$H"
# 2) configure guarda la salida completa de otool en vez del nombre de la librería.
sed -i '' -e 's|^#define SONAME_LIBFREETYPE .*|#define SONAME_LIBFREETYPE "libfreetype.6.dylib"|' \
          -e 's|^#define SONAME_LIBGNUTLS .*|#define SONAME_LIBGNUTLS "libgnutls.30.dylib"|' "$H"
# 3) Un parche de CodeWeavers (CW HACK 25909) en win32u usa SONAME_LIBVULKAN aunque Vulkan esté desactivado.
sed -i '' 's|^/\* #undef SONAME_LIBVULKAN \*/|#define SONAME_LIBVULKAN "libvulkan.1.dylib"|' "$H"
grep -nE "PIPE2|SONAME_LIB(FREETYPE|GNUTLS|VULKAN)" "$H"
