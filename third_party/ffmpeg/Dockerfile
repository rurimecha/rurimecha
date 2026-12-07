FROM ubuntu:22.04@sha256:8a2321a92b438238f93b4346fff61bc4259c99fdd4d9b52ee86f153fee0c344f AS toolchain
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential ca-certificates gcc-aarch64-linux-gnu libc6-dev-arm64-cross \
        gcc-mingw-w64-x86-64-posix nasm pkg-config \
    && rm -rf /var/lib/apt/lists/*

FROM toolchain AS recipe
COPY . /recipe

FROM recipe AS android-builder
ARG TARGET
ARG JOBS
RUN --mount=type=bind,from=ndk,target=/ndk,ro \
    JOBS="$JOBS" RURI_FFMPEG_NDK=/ndk /recipe/build.sh "$TARGET"

FROM scratch AS android
COPY --from=android-builder /output/ /

FROM recipe AS desktop-builder
ARG TARGET
ARG JOBS
RUN JOBS="$JOBS" /recipe/build.sh "$TARGET"

FROM scratch AS desktop
COPY --from=desktop-builder /output/ /
