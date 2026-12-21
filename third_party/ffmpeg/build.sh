#!/usr/bin/env bash
set -euo pipefail

target=${1:?target is required}
jobs=${JOBS:-$(nproc)}
recipe=$(cd -- "$(dirname -- "$0")" && pwd)
work=${FFMPEG_BUILD_ROOT:-/}
prefix=${work%/}/dependencies
build_root=${work%/}/build
out=${2:-${work%/}/output}
sources="$recipe/sources"
notices="$recipe/licenses"
read -r version < "$recipe/VERSION"
suffix=
cross=
android_api=24
ndk_version=28.2.13676358
ffmpeg_target=()
x264_target=()

case "$target" in
    linux-amd64)
        host=x86_64-linux-gnu
        ;;
    linux-arm64)
        host=aarch64-linux-gnu
        cross="$host-"
        ffmpeg_target=(--enable-cross-compile --pkg-config=pkg-config --arch=aarch64 --target-os=linux "--cross-prefix=$cross")
        ;;
    windows-amd64)
        host=x86_64-w64-mingw32
        cross="$host-"
        suffix=.exe
        ffmpeg_target=(--enable-cross-compile --pkg-config=pkg-config --arch=x86_64 --target-os=mingw32 "--cross-prefix=$cross" --extra-ldexeflags=-static --extra-libs=-lssp)
        ;;
    android-arm64-v8a|android-armeabi-v7a|android-x86_64)
        ndk=${RURI_FFMPEG_NDK:-"${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}/ndk/$ndk_version"}
        if ! grep -Fxq "Pkg.Revision = $ndk_version" "$ndk/source.properties"; then
            echo "Android NDK $ndk_version is required (set RURI_FFMPEG_NDK)." >&2
            exit 1
        fi
        llvm="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin"
        case "$target" in
            android-arm64-v8a) host=aarch64-linux-android; arch=aarch64; triple=$host ;;
            android-armeabi-v7a) host=arm-linux-androideabi; arch=arm; triple=armv7a-linux-androideabi ;;
            android-x86_64) host=x86_64-linux-android; arch=x86_64; triple=$host ;;
        esac
        export PATH="$llvm:$PATH"
        export CC="$triple$android_api-clang" AR=llvm-ar RANLIB=llvm-ranlib STRIP=llvm-strip
        export CFLAGS="${CFLAGS:+$CFLAGS }-fPIC"
        ffmpeg_target=(--enable-cross-compile --pkg-config=pkg-config "--arch=$arch" --target-os=android
            "--cc=$CC" "--as=$CC" "--ar=$AR" "--ranlib=$RANLIB" "--strip=$STRIP" --enable-pic
            --disable-indev=android_camera
            --extra-ldexeflags=-Wl,-z,max-page-size=16384)
        x264_target=(--enable-pic)
        if [[ "$target" == android-armeabi-v7a ]]; then
            ffmpeg_target+=(--cpu=armv7-a)
            x264_target+=(--extra-cflags=-march=armv7-a)
        fi
        ;;
    *)
        echo "Unsupported platform $target" >&2
        exit 2
        ;;
esac

if [[ -n "$cross" ]]; then
    x264_target=("--cross-prefix=$cross")
fi

if [[ "$target" != android-* ]]; then
    export CC="${cross}gcc" AR="${cross}ar" RANLIB="${cross}ranlib" STRIP="${cross}strip"
fi
export PKG_CONFIG_LIBDIR="$prefix/lib/pkgconfig"
export LC_ALL=C.UTF-8

(cd "$sources" && sha256sum --check SHA256SUMS)
mkdir -p "$build_root" "$prefix" "$out/bin"
out=$(cd -- "$out" && pwd)

unpack() {
    local component=$1 archive=$2
    mkdir -p "$build_root/$component"
    tar -xzf "$sources/$archive" --no-same-owner --strip-components=1 -C "$build_root/$component"
    cd "$build_root/$component"
}

autoconf_library() {
    local component=$1 archive=$2
    shift 2
    unpack "$component" "$archive"
    ./configure --build=x86_64-linux-gnu "--host=$host" "--prefix=$prefix" --disable-shared --enable-static "$@"
    make -j"$jobs"
    make install
}

unpack zlib zlib-1.3.2.tar.gz
CHOST="$host" ./configure --static "--prefix=$prefix"
make -j"$jobs" libz.a
make install

autoconf_library libogg libogg-1.3.6.tar.gz
autoconf_library libvorbis libvorbis-1.3.7.tar.gz --disable-oggtest
autoconf_library opus opus-1.6.1.tar.gz --disable-extra-programs --disable-doc
autoconf_library lame lame-3.100.tar.gz --disable-frontend --disable-decoder

unpack x264 x264-0480cb05.tar.gz
./configure "--host=$host" "${x264_target[@]}" "--prefix=$prefix" --enable-static \
    --disable-cli --disable-opencl --disable-lavf --disable-swscale
make -j"$jobs"
make install

unpack ffmpeg ffmpeg-d4070a14ce.tar.gz
./configure "${ffmpeg_target[@]}" "--prefix=$out" "--extra-version=${version#*-}" \
    "--extra-cflags=-I$prefix/include" "--extra-ldflags=-L$prefix/lib" \
    --pkg-config-flags=--static --disable-autodetect --disable-debug --disable-doc --disable-ffplay \
    --enable-small --enable-lto --disable-devices \
    --disable-protocols --enable-protocol=file,fd,pipe,http,tcp \
    --disable-muxers --enable-muxer=adts,asf,avi,flac,matroska,mov,mp3,mp4,ogg,opus,wav,webm,image2pipe,webvtt,null \
    --disable-encoders --enable-encoder=libx264,libmp3lame,aac,alac,flac,libopus,libvorbis,ac3,eac3,pcm_s16be,pcm_s24be,pcm_s32be,pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le,pcm_f64le,pcm_u8,adpcm_ima_wav,wmav2,png,mjpeg,webvtt,movtext,srt \
    --disable-filters --enable-filter=abuffer,abuffersink,buffer,buffersink,aformat,anull,aresample,atrim,format,loudnorm,null,pan,scale,setsar,trim,anullsrc,sine,testsrc2,color,thumbnail \
    --enable-indev=lavfi \
    --disable-shared --enable-static --enable-gpl --enable-version3 \
    --enable-libx264 --enable-libmp3lame --enable-libopus --enable-libvorbis --enable-zlib || { tail -n 100 ffbuild/config.log; exit 1; }
make -j"$jobs" "ffmpeg$suffix" "ffprobe$suffix"
install -m 755 "ffmpeg$suffix" "ffprobe$suffix" "$out/bin/"
"$STRIP" --strip-unneeded "$out/bin/ffmpeg$suffix" "$out/bin/ffprobe$suffix"
sed -n 's/^#define FFMPEG_CONFIGURATION "\(.*\)"$/\1/p' config.h > "$out/buildconf.txt"
{
    printf 'Target: %s\n' "$target"
    if [[ "$target" == android-* ]]; then
        cat "$ndk/source.properties"
        printf 'Android API: %s\nELF max page size: 16384\n' "$android_api"
    fi
    "$CC" --version
    if [[ "$target" == android-* ]]; then
        make --version
        pkg-config --version
        if [[ "$target" == android-x86_64 ]]; then
            nasm -v
        fi
    else
        dpkg-query -W
    fi
} > "$out/toolchain.txt"
mkdir -p "$out/licenses"
cp -a "$notices/." "$out/licenses/"
install -m 644 "$recipe/redistribution/IJG.txt" "$out/licenses/"
if [[ "$target" == windows-amd64 ]]; then
    install -m 644 /usr/share/doc/gcc-mingw-w64-x86-64-posix/copyright "$out/licenses/MinGW-runtime.txt"
fi
if [[ "$target" == android-* ]]; then
    android_notices="$recipe/redistribution/android"
    cmp "$ndk/NOTICE" "$android_notices/Android-NDK-NOTICE.txt"
    cmp "$ndk/NOTICE.toolchain" "$android_notices/Android-NDK-toolchain-NOTICE.txt"
    install -m 644 "$android_notices/"*.txt "$out/licenses/"
fi
install -m 644 "$recipe/SOURCE.txt" "$out/SOURCE.txt"
(cd "$out" && sha256sum -- bin/* buildconf.txt toolchain.txt SOURCE.txt licenses/* > SHA256SUMS)
