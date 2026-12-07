#!/usr/bin/env bash
# Prepare the retained binaries for packaging without compiling FFmpeg.
set -euo pipefail
if (( $# != 2 )); then
    echo 'Usage: pack-prebuilt.sh EXISTING_FFMPEG_BUILD_DIRECTORY NEW_OUTPUT_DIRECTORY' >&2
    exit 2
fi
recipe=$(cd -- "$(dirname -- "$0")" && pwd)
source=$(cd -- "$1" && pwd)
output=$2
read -r version < "$recipe/VERSION"
source_name=ruri-ffmpeg-$version-sources.tar.gz
targets=(linux-amd64 linux-arm64 windows-amd64)
legacy_name=ruri-ffmpeg-9.0.2-rurimecha.1-sources.tar.gz
if [[ -f "$source/$legacy_name" && ! -e "$source/$source_name" ]]; then
    source_name="$legacy_name"
    (cd "$source" && sha256sum --check --strict "$recipe/prebuilt.SHA256SUMS")
else
    targets+=(android-arm64-v8a android-armeabi-v7a android-x86_64)
    files=("$source_name")
    for target in "${targets[@]}"; do
        files+=("$target/SHA256SUMS")
    done
    (cd "$source" && sha256sum -- "${files[@]}") | cmp "$source/RETAINED.SHA256SUMS" -
    for target in "${targets[@]}"; do
        (cd "$source/$target" && sha256sum --check --strict SHA256SUMS)
        if [[ "$target" == android-* ]]; then
            python3 "$recipe/verify-android.py" "${target#android-}" "$source/$target"
        fi
    done
fi
mkdir -- "$output"
cp -- "$source/$source_name" "$output/"
for target in "${targets[@]}"; do
    tar -czf "$output/ruri-ffmpeg-$target.tar.gz" -C "$source/$target" .
done
(cd "$output" && LC_ALL=C sha256sum ruri-ffmpeg-*.tar.gz > SHA256SUMS)
