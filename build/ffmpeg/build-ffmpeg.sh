#!/usr/bin/env bash
# Builds LGPL-only FFmpeg shared libraries for Android: no encoders, no decoders.
# Usage: ./build-ffmpeg.sh            (all ABIs)
#        ./build-ffmpeg.sh arm64-v8a  (one ABI)
set -euo pipefail

FFMPEG_VERSION="9.1"
# Head of release/9.1 on 2026-12-22 (the n9.1 tag plus 56 fixes)
FFMPEG_COMMIT="e31618adba855f74c5b838f156cfddf3b76d10f9"
NDK_VERSION="28.1.13356709"
FFMPEG_SHA256="4f22b7fbfa929b90af83c6fb68dd9951477ce5873bfe24acf14104f6665cc79d"
API=29

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NDK="${ANDROID_HOME:?ANDROID_HOME is not set}/ndk/$NDK_VERSION"
BIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
TARBALL="ffmpeg-$FFMPEG_COMMIT.tar.gz"
SRC="$HERE/src/FFmpeg-$FFMPEG_COMMIT"

if [ "$#" -gt 0 ]; then ABIS=("$@"); else ABIS=(arm64-v8a armeabi-v7a x86_64); fi

mkdir -p "$HERE/src"
if [ ! -f "$HERE/src/$TARBALL" ]; then
  curl -fL -o "$HERE/src/$TARBALL" "https://github.com/FFmpeg/FFmpeg/archive/$FFMPEG_COMMIT.tar.gz"
fi
echo "$FFMPEG_SHA256  $HERE/src/$TARBALL" | sha256sum -c -
if [ ! -d "$SRC" ]; then
  tar -xf "$HERE/src/$TARBALL" -C "$HERE/src"
fi
# Without this file FFmpeg reports the commit of the surrounding Git repository
echo "release/$FFMPEG_VERSION-${FFMPEG_COMMIT:0:10}" > "$SRC/FF_VERSION"

for ABI in "${ABIS[@]}"; do
  case "$ABI" in
    arm64-v8a)   ARCH=aarch64; TRIPLE=aarch64-linux-android;    EXTRA_LD="-Wl,-z,max-page-size=16384"; EXTRA_CONF=() ;;
    armeabi-v7a) ARCH=arm;     TRIPLE=armv7a-linux-androideabi; EXTRA_LD="";                           EXTRA_CONF=(--cpu=armv7-a) ;;
    x86_64)      ARCH=x86_64;  TRIPLE=x86_64-linux-android;     EXTRA_LD="-Wl,-z,max-page-size=16384"; EXTRA_CONF=() ;;
    *) echo "Unknown ABI: $ABI" >&2; exit 1 ;;
  esac

  CC="$BIN/${TRIPLE}${API}-clang"
  [ -x "$CC" ] || { echo "Compiler not found: $CC" >&2; exit 1; }

  BUILD="$HERE/build/$ABI"
  PREFIX="$HERE/out/$ABI"
  rm -rf "$BUILD" "$PREFIX"
  mkdir -p "$BUILD" "$PREFIX"
  cd "$BUILD"

  CONFIG_ARGS=(
    --prefix="$PREFIX"
    --enable-cross-compile --target-os=android --arch="$ARCH"
    --cc="$CC"
    --ar="$BIN/llvm-ar" --nm="$BIN/llvm-nm" --ranlib="$BIN/llvm-ranlib" --strip="$BIN/llvm-strip"
    --enable-shared --disable-static --enable-pic --enable-small
    --disable-programs --disable-doc --disable-debug
    --disable-everything --disable-autodetect --disable-network
    --disable-avdevice --disable-avfilter --disable-swscale --disable-swresample
    --disable-asm
    --enable-protocol=file,fd
    --enable-demuxer=matroska,mov,srt,ass,webvtt,aac,ac3,eac3,mp3,flac,dts
    --enable-muxer=matroska,mp4
    --enable-parser=h264,hevc,av1,vp8,vp9,aac,ac3,dca,flac,opus,vorbis,mpegaudio
    --enable-bsf=aac_adtstoasc,h264_mp4toannexb,hevc_mp4toannexb,extract_extradata
    --extra-cflags="-O2 -fPIC"
  )
  if [ -n "$EXTRA_LD" ]; then CONFIG_ARGS+=(--extra-ldflags="$EXTRA_LD"); fi

  if echo "${CONFIG_ARGS[*]} ${EXTRA_CONF[*]}" | grep -qiE 'gpl|nonfree|version3'; then
    echo "Configure line contains a forbidden license flag" >&2; exit 1
  fi

  echo "== $ABI: configure =="
  "$SRC/configure" "${CONFIG_ARGS[@]}" "${EXTRA_CONF[@]}" > "$BUILD/configure.out" 2>&1 \
    || { tail -n 40 "$BUILD/configure.out"; exit 1; }

  grep -q '^#define FFMPEG_LICENSE "LGPL version 2.1 or later"' config.h \
    || { echo "License check failed for $ABI" >&2; grep -n 'FFMPEG_LICENSE' config.h; exit 1; }

  # Android cannot package versioned names like libavformat.so.63, so name them libavformat-63.so
  sed -i 's/^SLIBNAME_WITH_MAJOR=.*/SLIBNAME_WITH_MAJOR=$(SLIBPREF)$(FULLNAME)-$(LIBMAJOR)$(SLIBSUF)/' ffbuild/config.mak
  sed -i 's/^SLIB_INSTALL_NAME=.*/SLIB_INSTALL_NAME=$(SLIBNAME_WITH_MAJOR)/' ffbuild/config.mak
  sed -i 's/^SLIB_INSTALL_LINKS=.*/SLIB_INSTALL_LINKS=/' ffbuild/config.mak
  # The soname inside each library must match its installed file name
  sed -i '/^SHFLAGS=/ s/-soname,$(SLIBNAME)/-soname,$(SLIBNAME_WITH_MAJOR)/' ffbuild/config.mak
  grep -qF '$(FULLNAME)-$(LIBMAJOR)' ffbuild/config.mak \
    || { echo "Library renaming did not apply for $ABI" >&2; exit 1; }
  grep -q '^SHFLAGS=.*-soname,$(SLIBNAME_WITH_MAJOR)' ffbuild/config.mak \
    || { echo "Soname edit did not apply for $ABI" >&2; exit 1; }

  echo "== $ABI: build =="
  make -j"$(nproc)" > "$BUILD/make.out" 2>&1 || { tail -n 40 "$BUILD/make.out"; exit 1; }
  make install > "$BUILD/install.out" 2>&1 || { tail -n 40 "$BUILD/install.out"; exit 1; }

  printf '%s\n' "FFmpeg $FFMPEG_VERSION, commit $FFMPEG_COMMIT" "NDK $NDK_VERSION, API $API" \
    "configure ${CONFIG_ARGS[*]} ${EXTRA_CONF[*]}" > "$PREFIX/BUILD_INFO.txt"
  echo "== $ABI: done =="
done
