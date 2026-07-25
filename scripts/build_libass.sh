#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# MSV Player — Cross-compile libass + dependensi (freetype,
# fribidi, harfbuzz) untuk Android NDK, per ABI.
# ============================================================
# Prasyarat host (Ubuntu/Debian):
#   sudo apt-get install -y autoconf automake libtool pkg-config \
#       build-essential git meson ninja-build python3-pip
#
# Pakai: export ANDROID_NDK_HOME=/path/ke/ndk/26.1.10909125
#        ./scripts/build_libass.sh
# Output disalin ke: third_party/{freetype,fribidi,harfbuzz,libass}/<ABI>/
# ============================================================

: "${ANDROID_NDK_HOME:?Set dulu: export ANDROID_NDK_HOME=/path/ke/ndk/26.1.10909125}"

API=31
HOST_TAG="linux-x86_64"   # ganti "darwin-x86_64" kalau build di Mac
TOOLCHAIN="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/${HOST_TAG}"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT_DIR="$PROJECT_ROOT/third_party"
mkdir -p "$ROOT_DIR"   # Git tidak men-track direktori kosong — pastikan ada sebelum dipakai
SRC_DIR="$ROOT_DIR/_src"
BUILD_DIR="$ROOT_DIR/_build"

FREETYPE_TAG="VER-2-13-3"
FRIBIDI_TAG="v1.0.13"
HARFBUZZ_TAG="8.5.0"
LIBASS_TAG="0.17.3"

ABIS=("arm64-v8a")   # armeabi-v7a (32-bit) tidak didukung lagi

mkdir -p "$SRC_DIR" "$BUILD_DIR"

clone_if_missing() {
  local repo="$1" tag="$2" dest="$3"
  [ -d "$dest" ] || git clone --depth 1 --branch "$tag" "$repo" "$dest"
}

clone_if_missing "https://github.com/freetype/freetype.git" "$FREETYPE_TAG" "$SRC_DIR/freetype"
clone_if_missing "https://github.com/fribidi/fribidi.git"   "$FRIBIDI_TAG"  "$SRC_DIR/fribidi"
clone_if_missing "https://github.com/harfbuzz/harfbuzz.git" "$HARFBUZZ_TAG" "$SRC_DIR/harfbuzz"
clone_if_missing "https://github.com/libass/libass.git"     "$LIBASS_TAG"   "$SRC_DIR/libass"

setup_toolchain_env() {
  local abi="$1"
  case "$abi" in
    arm64-v8a)
      CLANG_TARGET="aarch64-linux-android"
      AUTOCONF_HOST="aarch64-linux-android"
      MESON_CPU_FAMILY="aarch64"
      ;;
    *) echo "ABI tidak didukung (proyek ini hanya arm64-v8a): $abi"; exit 1 ;;
  esac

  export AR="$TOOLCHAIN/bin/llvm-ar"
  export CC="$TOOLCHAIN/bin/${CLANG_TARGET}${API}-clang"
  export CXX="$TOOLCHAIN/bin/${CLANG_TARGET}${API}-clang++"
  export RANLIB="$TOOLCHAIN/bin/llvm-ranlib"
  export STRIP="$TOOLCHAIN/bin/llvm-strip"

  PREFIX="$BUILD_DIR/$abi"
  export PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig"
  export PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig"
  mkdir -p "$PREFIX"
}

meson_cross_file() {
  cat <<CROSSEOF
[binaries]
c = '$CC'
cpp = '$CXX'
ar = '$AR'
strip = '$STRIP'
pkgconfig = 'pkg-config'

[host_machine]
system = 'android'
cpu_family = '$MESON_CPU_FAMILY'
cpu = '$AUTOCONF_HOST'
endian = 'little'
CROSSEOF
}

build_freetype() {
  local abi="$1" pass="$2"
  setup_toolchain_env "$abi"
  pushd "$SRC_DIR/freetype" >/dev/null
  # PENTING: jangan cek `[ -f configure ]` — FreeType sudah menyertakan file
  # `configure` top-level di repo git-nya sejak awal clone, tapi itu BUKAN
  # hasil generate untuk builds/unix. autogen.sh WAJIB selalu dijalankan
  # agar builds/unix/configure (yang benar-benar dipakai) ter-generate.
  ./autogen.sh
  make distclean >/dev/null 2>&1 || true

  local hb_flag="--without-harfbuzz"
  [ "$pass" = "withhb" ] && hb_flag="--with-harfbuzz=yes"

  ./configure --host="$AUTOCONF_HOST" --prefix="$PREFIX" \
    --enable-static --disable-shared \
    --with-zlib=no --with-bzip2=no --with-png=no $hb_flag
  make -j"$(nproc)" && make install
  popd >/dev/null
}

build_fribidi() {
  local abi="$1"
  setup_toolchain_env "$abi"
  pushd "$SRC_DIR/fribidi" >/dev/null
  rm -rf build
  meson setup build --prefix="$PREFIX" --default-library=static \
    --buildtype=release -Ddocs=false -Dtests=false -Dbin=false \
    --cross-file <(meson_cross_file)
  ninja -C build install
  popd >/dev/null
}

build_harfbuzz() {
  local abi="$1"
  setup_toolchain_env "$abi"
  pushd "$SRC_DIR/harfbuzz" >/dev/null
  rm -rf build
  meson setup build --prefix="$PREFIX" --default-library=static \
    --buildtype=release -Dtests=disabled -Ddocs=disabled \
    -Dbenchmark=disabled -Dglib=disabled -Dicu=disabled \
    --cross-file <(meson_cross_file)
  ninja -C build install
  popd >/dev/null
}

build_libass() {
  local abi="$1"
  setup_toolchain_env "$abi"
  pushd "$SRC_DIR/libass" >/dev/null
  ./autogen.sh
  make distclean >/dev/null 2>&1 || true
  ./configure --host="$AUTOCONF_HOST" --prefix="$PREFIX" \
    --enable-static --disable-shared --disable-fontconfig
  make -j"$(nproc)" && make install
  popd >/dev/null
}

for abi in "${ABIS[@]}"; do
  echo "=================================================="
  echo ">> Build dependensi untuk ABI: $abi"
  echo "=================================================="
  PREFIX="$BUILD_DIR/$abi"

  build_freetype "$abi" "nohb"
  build_fribidi  "$abi"
  build_harfbuzz "$abi"
  build_freetype "$abi" "withhb"
  build_libass   "$abi"

  for lib in freetype fribidi harfbuzz libass; do
    dest="$ROOT_DIR/$lib/$abi"
    mkdir -p "$dest/include" "$dest/lib"
    cp -rL "$PREFIX/include/." "$dest/include/" 2>/dev/null || true
    find "$PREFIX/lib" -name "lib${lib}.a" -exec cp {} "$dest/lib/" \;
  done

  echo ">> Selesai: $abi"
done

echo "Semua dependensi siap di: $ROOT_DIR/{freetype,fribidi,harfbuzz,libass}/<ABI>/"
