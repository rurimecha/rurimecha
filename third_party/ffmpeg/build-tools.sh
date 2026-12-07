#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

if (( $# != 2 )); then
    echo 'Usage: build-tools.sh TARGET NEW_OUTPUT_DIRECTORY' >&2
    exit 2
fi
recipe=$(cd -- "$(dirname -- "$0")" && pwd)
target=$1
output=$2
if [[ -e "$output" || -L "$output" ]]; then
    echo "FFmpeg output already exists: $output" >&2
    exit 1
fi
case "$target" in
    android-arm64-v8a|android-armeabi-v7a|android-x86_64)
        work=$(mktemp -d)
        trap 'rm -rf -- "$work"' EXIT
        FFMPEG_BUILD_ROOT="$work" "$recipe/build.sh" "$target" "$output"
        python3 "$recipe/verify-android.py" "${target#android-}" "$output"
        ;;
    linux-amd64|linux-arm64|windows-amd64)
        docker buildx build --platform linux/amd64 ${RURI_FFMPEG_DOCKER_NETWORK:+"--network=$RURI_FFMPEG_DOCKER_NETWORK"} \
            --build-arg "TARGET=$target" --build-arg "JOBS=${JOBS:-}" \
            --output "type=local,dest=$output" "$recipe"
        ;;
    *)
        echo "Unsupported FFmpeg target: $target" >&2
        exit 2
        ;;
esac
