#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

if (( $# != 1 )); then
    echo 'Usage: archive-source.sh EXISTING_OUTPUT_DIRECTORY' >&2
    exit 2
fi
recipe=$(cd -- "$(dirname -- "$0")" && pwd)
root=$(cd -- "$recipe/../.." && pwd)
output=$(cd -- "$1" && pwd)
read -r version < "$recipe/VERSION"
name="ruri-ffmpeg-$version-sources.tar.gz"
paths=(third_party/ffmpeg .github/workflows/build-ffmpeg.yml)
if [[ -n $(git -C "$root" status --porcelain --untracked-files=all -- "${paths[@]}") ]]; then
    echo 'Commit the FFmpeg sources and build recipe before archiving them.' >&2
    exit 1
fi
if [[ -e "$output/$name" || -L "$output/$name" ]]; then
    echo "FFmpeg corresponding source already exists: $output/$name" >&2
    exit 1
fi
git -C "$root" archive --format=tar.gz --output="$output/$name" HEAD "${paths[@]}"
printf '%s\n' "$output/$name"
