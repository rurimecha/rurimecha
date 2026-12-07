# Rurimecha FFmpeg 构建

`9.0.2-rurimecha.3` 包含独立运行的 `ffmpeg` 和 `ffprobe`。六个目标共用同一份源码。

| 目标 | 打包用途 | 运行要求 |
| --- | --- | --- |
| `linux-amd64` | Linux x86-64 和 Docker linux/amd64 | glibc 2.35 或更新版本 |
| `linux-arm64` | Linux AArch64 和 Docker linux/arm64 | glibc 2.35 或更新版本 |
| `windows-amd64` | Windows x64 安装包 | 64 位 Windows |
| `android-arm64-v8a` | ARM64 APK | Android 7.0（API 24）或更新版本 |
| `android-armeabi-v7a` | ARMv7 APK | Android 7.0（API 24）或更新版本 |
| `android-x86_64` | x86-64 APK | Android 7.0（API 24）或更新版本 |

## 固定源码与构建配置

`sources/` 含上游源码归档。[SHA256SUMS](sources/SHA256SUMS) 固定了每个归档的内容。

| 组件 | 固定版本及来源 |
| --- | --- |
| FFmpeg | 9.0.2 分支提交 [`d4070a14cecc7e29eb278f9b6036c2284255f70d`](https://github.com/FFmpeg/FFmpeg/tree/d4070a14cecc7e29eb278f9b6036c2284255f70d) |
| x264 | VideoLAN x264 提交 [`0480cb05fa188d37ae87e8f4fd8f1aea3711f7ee`](https://github.com/mirror/x264/tree/0480cb05fa188d37ae87e8f4fd8f1aea3711f7ee) |
| LAME | [3.100](https://sourceforge.net/projects/lame/files/lame/3.100/) |
| Opus | [1.6.1](https://downloads.xiph.org/releases/opus/opus-1.6.1.tar.gz) |
| libogg | [1.3.6](https://downloads.xiph.org/releases/ogg/libogg-1.3.6.tar.gz) |
| libvorbis | [1.3.7](https://downloads.xiph.org/releases/vorbis/libvorbis-1.3.7.tar.gz) |
| zlib | [1.3.2](https://zlib.net/fossils/zlib-1.3.2.tar.gz) |

[Dockerfile](Dockerfile) 固定桌面构建的 Ubuntu 基础镜像。[build.sh](build.sh) 使用 GCC、AArch64 GCC、MinGW-w64 和 Android NDK r28c（`28.2.13676358`）。脚本在解压前校验归档，并静态链接上述媒体库。FFmpeg 启用 GPL 与 version3，提供 H.264、MP3、Opus、Vorbis 和内置 AAC 编码、缩放和响度处理、`fd` 可寻址输入与字幕、图片处理。每份产物附构建配置、工具链记录和文件摘要。

构建启用 `--enable-small` 和 LTO，保留全部解码器、解封装器、解析器及位流过滤器；输出编码、封装、滤镜和协议按 Ruri 实际调用范围配置。图片封面、视频预览、文字字幕、声道选择、响度标准化和音频分析所需组件以及构建验收夹具均保留。输入设备仅保留验收使用的 `lavfi`。两个工具继续独立运行，媒体库静态链接，不链接进 Core 或客户端。

Android 工具为独立的 PIE 可执行文件。它们的 ELF 加载段支持 16 KiB 页大小，只动态使用 Android 基础系统库。APK 安装时将两个工具提取到原生库安装目录。工具包包含 [Android NDK 通知](redistribution/android)、[IJG 声明](redistribution/IJG.txt) 和 [对应源码指引](SOURCE.txt)。

此目录的构建脚本和对应的 GitHub Actions 构建配置按 [MIT](LICENSE.build) 授权。上游源码沿用各自的许可证。构建后的 FFmpeg 工具按 GPL-3.0-or-later 分发，随包携带 [许可文本](licenses)。

## 复用已核验的构建

首次核验六个目标后，在构建目录生成 `RETAINED.SHA256SUMS`，随六个目标目录和对应源码归档一起保留。后续发行从该目录复用已核验的原文件。旧 `9.0.2-rurimecha.1` 归档继续使用原 `prebuilt.SHA256SUMS` 校验。

## 在 GitHub Actions 构建

在 **Actions → Build FFmpeg tools → Run workflow** 手动启动。填写同一工作流成功生成六个目标的运行 ID 可复用现有构建。留空会重新编译六个目标并生成对应源码附件。[GitHub 托管 runner](https://docs.github.com/en/actions/reference/runners/github-hosted-runners)

在私有分发仓库运行时，工作流会核对源码归档中的 Git 提交，计算所选运行中的平台工具包和源码包的校验和，再一起保存到 `ghcr.io/rurimecha/ffmpeg-tools`。给 Core 仓库授予该包的 Actions 读取权限，并将运行摘要中的 `sha256:…` 保存到 Core 仓库变量 `RURI_FFMPEG_DIGEST`。此后候选版打包按摘要下载，升级工具时才需要更新该变量。[GHCR 跨仓库读取权限](https://docs.github.com/en/packages/learn-github-packages/configuring-a-packages-access-control-and-visibility#ensuring-workflow-access-to-your-package)

## 在 Linux 上构建和核验

桌面目标使用 Docker Buildx。Android 目标需要 Linux x86-64、`make`、`pkg-config`、`nasm` 和固定版本的 Android NDK。脚本通过 `ANDROID_HOME` 或 `ANDROID_SDK_ROOT` 定位 SDK，也可用 `RURI_FFMPEG_NDK` 指定完整 NDK 目录。具备 Buildx 的环境也可为 Dockerfile 选择 `--target android`，并用 `--build-context ndk=<NDK 目录>` 提供同一版本的 NDK。

```sh
out=releases/ffmpeg/9.0.2-rurimecha.3
mkdir -p "$out"
for target in linux-amd64 linux-arm64 windows-amd64 android-arm64-v8a android-armeabi-v7a android-x86_64; do
  third_party/ffmpeg/build-tools.sh "$target" "$out/$target"
done
```

在对应桌面系统上使用 `smoke.py` 检查探测、跳转、编码、预览和字幕，参数为目标和工具目录。安卓构建会运行 `verify-android.py` 检查三个安装目标的 ABI、ELF、许可和摘要。客户端验收时为每个 ABI 在对应 Android 设备的应用进程内执行工具，检查授权文件读取和取消。

提交本次构建配置后生成对应源码，记录已核验产物的摘要，再准备应用打包输入。

```sh
third_party/ffmpeg/archive-source.sh "$out"
third_party/ffmpeg/record-build.sh "$out"
third_party/ffmpeg/pack-prebuilt.sh "$out" releases/ffmpeg/package-input
```

## 作为发行输入使用

Rurimecha 打包脚本接收六个目标工具归档、对应源码归档和 `SHA256SUMS`。每个分架构 APK 使用对应的两个工具和通知。Windows 安装包同时附上 [MinGW-w64 与 Winpthreads 8.0.0 声明](redistribution/windows-amd64)。Docker 选与镜像架构一致的 Linux 工具，基础镜像须有兼容的 glibc。

公开发行时，在二进制下载入口同时提供 `ruri-ffmpeg-9.0.2-rurimecha.3-sources.tar.gz`。发布容器镜像时，在镜像的说明页链接到对应发行版的源码。[GNU GPLv3 第 6 节](https://www.gnu.org/licenses/gpl-3.0.html#section6)

## 本地验证记录

`9.0.2-rurimecha.1` 在 Linux amd64 和 Windows x64 原生运行了 Ruri 播放回归，覆盖音频格式、响度标准化、内嵌字幕与封面、缓存和珍藏片段。Linux arm64 在 QEMU 中实跑了探测、跳转、三种音频编码、预览和字幕提取。两种 Linux 构建的最高 glibc 符号版本为 2.35。
