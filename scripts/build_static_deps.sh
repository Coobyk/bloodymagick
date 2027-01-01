#!/usr/bin/env bash
# Builds static third-party libraries for portable bloodymagick release binaries.
# Installs merged static archives into $PREFIX/lib:
#   libheif.a  - libheif + libde265 + x265 + libaom
#   libraw.a   - libraw + libjpeg-turbo + zlib
#   libavformat.a + libavcodec.a + libavutil.a + libswscale.a - FFmpeg
set -euo pipefail

PREFIX=${PREFIX:-/usr/local}
BUILD_DIR=${BUILD_DIR:-/tmp/bloodymagick-deps}
JOBS=${JOBS:-$(nproc)}

LIBDE265_VERSION=v1.0.15
X265_VERSION=3.6
AOM_VERSION=v3.11.0
LIBHEIF_VERSION=v1.19.5
LIBJPEG_VERSION=3.0.4
LIBRAW_VERSION=0.21.3
ZLIB_VERSION=1.3.1
FFMPEG_VERSION=n6.1.2

mkdir -p "$BUILD_DIR/src" "$BUILD_DIR/build" "$PREFIX/lib"

fetch() {
    local name=$1 url=$2
    if [ ! -d "$BUILD_DIR/src/$name" ]; then
        echo "==> fetching $name"
        mkdir -p "$BUILD_DIR/src/$name"
        curl -fsSL "$url" | tar -xz -C "$BUILD_DIR/src/$name" --strip-components=1
    fi
}

configure_cmake() {
    local name=$1 src=$2
    shift 2
    cmake -S "$src" -B "$BUILD_DIR/build/$name" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
        "$@"
}

cmake_build() {
    local name=$1
    cmake --build "$BUILD_DIR/build/$name" --parallel "$JOBS"
    cmake --install "$BUILD_DIR/build/$name"
}

echo "==> libde265 $LIBDE265_VERSION"
fetch libde265 "https://github.com/strukturag/libde265/archive/refs/tags/$LIBDE265_VERSION.tar.gz"
configure_cmake libde265 "$BUILD_DIR/src/libde265" \
    -DBUILD_SHARED_LIBS=OFF -DENABLE_SDL=OFF -DDISABLE_SSE=OFF
cmake_build libde265

echo "==> x265 $X265_VERSION"
fetch x265 "https://bitbucket.org/multicoreware/x265_git/get/$X265_VERSION.tar.gz"
configure_cmake x265 "$BUILD_DIR/src/x265/source" \
    -DENABLE_SHARED=OFF -DENABLE_CLI=OFF -DENABLE_LIBNUMA=OFF
cmake_build x265

echo "==> libaom $AOM_VERSION"
if [ ! -d "$BUILD_DIR/src/aom" ]; then
    echo "==> fetching aom"
    mkdir -p "$BUILD_DIR/src/aom"
    curl -fsSL "https://aomedia.googlesource.com/aom/+archive/refs/tags/$AOM_VERSION.tar.gz" \
        | tar -xz -C "$BUILD_DIR/src/aom"
fi
configure_cmake aom "$BUILD_DIR/src/aom" \
    -DBUILD_SHARED_LIBS=OFF -DENABLE_TESTS=OFF -DENABLE_EXAMPLES=OFF \
    -DENABLE_TOOLS=OFF -DENABLE_DOCS=OFF -DCONFIG_LIBYUV=OFF \
    -DCONFIG_AV1_ENCODER=1 -DCONFIG_AV1_DECODER=1
cmake_build aom

echo "==> libheif $LIBHEIF_VERSION"
fetch libheif "https://github.com/strukturag/libheif/archive/refs/tags/$LIBHEIF_VERSION.tar.gz"
PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig:$PREFIX/lib64/pkgconfig:${PKG_CONFIG_PATH:-}" \
configure_cmake libheif "$BUILD_DIR/src/libheif" \
    -DBUILD_SHARED_LIBS=OFF \
    -DENABLE_PLUGIN_LOADING=OFF \
    -DWITH_EXAMPLES=OFF -DWITH_GDK_PIXBUF=OFF -DBUILD_TESTING=OFF \
    -DWITH_LIBDE265=ON -DWITH_X265=ON -DWITH_AOM_DECODER=ON -DWITH_AOM_ENCODER=ON \
    -DWITH_DAV1D=OFF -DWITH_SvtEnc=OFF -DWITH_RAV1E=OFF \
    -DWITH_OpenH264_DECODER=OFF -DWITH_JPEG_DECODER=OFF -DWITH_JPEG_ENCODER=OFF \
    -DWITH_OpenJPEG_ENCODER=OFF -DWITH_OpenJPEG_DECODER=OFF -DWITH_OPENJPH_ENCODER=OFF \
    -DWITH_UNCOMPRESSED_CODEC=OFF -DWITH_LIBSHARPYUV=OFF
cmake_build libheif

echo "==> libjpeg-turbo $LIBJPEG_VERSION"
fetch libjpeg "https://github.com/libjpeg-turbo/libjpeg-turbo/archive/refs/tags/$LIBJPEG_VERSION.tar.gz"
configure_cmake libjpeg "$BUILD_DIR/src/libjpeg" \
    -DWITH_SIMD=OFF -DENABLE_SHARED=OFF -DENABLE_STATIC=ON
cmake_build libjpeg

echo "==> libraw $LIBRAW_VERSION"
fetch libraw "https://www.libraw.org/data/LibRaw-$LIBRAW_VERSION.tar.gz"
(
    cd "$BUILD_DIR/src/libraw"
    ./configure --prefix="$PREFIX" --libdir="$PREFIX/lib" \
        --disable-shared --enable-static --with-pic \
        --disable-openmp --disable-lcms --disable-jasper --disable-examples
    make -j"$JOBS"
    make install
)

echo "==> zlib $ZLIB_VERSION"
fetch zlib "https://github.com/madler/zlib/releases/download/v$ZLIB_VERSION/zlib-$ZLIB_VERSION.tar.gz"
(
    cd "$BUILD_DIR/src/zlib"
    ./configure --static --prefix="$PREFIX"
    make -j"$JOBS"
    make install
)

echo "==> ffmpeg $FFMPEG_VERSION"
fetch ffmpeg "https://github.com/FFmpeg/FFmpeg/archive/refs/tags/$FFMPEG_VERSION.tar.gz"
(
    cd "$BUILD_DIR/src/ffmpeg"
    ./configure --prefix="$PREFIX" --libdir="$PREFIX/lib" \
        --disable-shared --enable-static --enable-pic \
        --disable-programs --disable-doc --disable-network --disable-autodetect \
        --disable-avdevice --disable-avfilter --disable-postproc --disable-swresample \
        --disable-encoders --disable-muxers
    make -j"$JOBS"
    make install
)

echo "==> merging static archives"
merge_archive() {
    local out=$1
    shift
    local obj
    obj=$(mktemp --suffix=.o)
    ld -r --whole-archive "$@" --no-whole-archive -o "$obj"
    rm -f "$out"
    ar rcs "$out" "$obj"
    rm -f "$obj"
}

merge_archive "$PREFIX/lib/libheif.a" \
    "$PREFIX/lib/libheif.a" "$PREFIX/lib/libde265.a" "$PREFIX/lib/libx265.a" \
    "$PREFIX/lib/libaom.a"
merge_archive "$PREFIX/lib/libraw.a" \
    "$PREFIX/lib/libraw.a" "$PREFIX/lib/libjpeg.a" "$PREFIX/lib/libz.a"
touch "$PREFIX/.complete"
echo "==> static dependencies ready in $PREFIX/lib"
