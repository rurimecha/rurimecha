#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

if (( $# != 1 )); then
    echo 'Usage: record-build.sh FFMPEG_BUILD_DIRECTORY' >&2
    exit 2
fi
recipe=$(cd -- "$(dirname -- "$0")" && pwd)
source=$(cd -- "$1" && pwd)
read -r version < "$recipe/VERSION"
name="ruri-ffmpeg-$version-sources.tar.gz"
if [[ -e "$source/RETAINED.SHA256SUMS" || -L "$source/RETAINED.SHA256SUMS" ]]; then
    echo 'FFmpeg build checksums already exist.' >&2
    exit 1
fi
files=("$name")
for target in linux-amd64 linux-arm64 windows-amd64 android-arm64-v8a android-armeabi-v7a android-x86_64; do
    dir="$source/$target"
    (cd "$dir" && sha256sum --check --strict SHA256SUMS)
    if [[ "$target" == android-* ]]; then
        python3 "$recipe/verify-android.py" "${target#android-}" "$dir"
    fi
    files+=("$target/SHA256SUMS")
done
(cd "$source" && sha256sum -- "${files[@]}") > "$source/RETAINED.SHA256SUMS.tmp"
mv -- "$source/RETAINED.SHA256SUMS.tmp" "$source/RETAINED.SHA256SUMS"
