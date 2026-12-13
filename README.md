**[▶ 哔哩哔哩｜专为 ASMR 和同人音声打造！Ruri 音声管理与播放工具介绍](https://www.bilibili.com/video/BV1xSC2zqEv4/)**

# Rurimecha · 你的私人 ASMR 与同人音声作品库

[简体中文](README.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [English](README.en.md)

> *「主人，音声库我已经整理好了。今晚想从哪一部接着听？」*

**Rurimecha（简称 Ruri）** 帮你整理和收听自己收藏的 ASMR、同人音声与视频。添加已有媒体文件夹即可按封面、声优、社团、标签或 RJ 编号找作品，选好音效版或格式后边看台本边听，下次从上次的位置继续。

[在线演示](https://asmr.rurimecha.top/) · [下载正式版](https://github.com/rurimecha/rurimecha/releases/latest) · [官网与使用指南](https://rurimecha.top/) · [安装与使用手册](docs/USAGE.md) · [功能一览](docs/FEATURES.md)

> **当前正式版** [v0.3.6](https://github.com/rurimecha/rurimecha/releases/tag/v0.3.6) · `0.3.6+68`
>
> 用 Android 连接服务器时，请将手机应用和服务器更新到同一版本。

想先体验界面与播放，可打开[在线演示站](https://asmr.rurimecha.top/)并在登录页选择「游客体验」（游客不保存收藏和收听进度）。Ruri 不提供音声作品，请添加自己拥有的媒体文件。

![Ruri 作品库示例，展示封面、声优、标签与底部播放栏](docs/screenshots/library.webp)

**快速入口：** [Windows 安装](docs/USAGE.md#windows-安装) · [Linux 安装](docs/USAGE.md#linux-安装) · [Docker 与 NAS 安装](docs/USAGE.md#docker-安装) · [Android 收听](docs/USAGE.md#在-android-上收听)

---

## 为什么用 Ruri 整理你的音声收藏

- **保留原目录，两种方式浏览：** 直接添加硬盘、NAS 或手机里的文件夹，原文件留在原地不挪动。想按原文件夹找就看「目录」，想按封面逛就看「作品库」。
- **多版本与多格式，听你想听的那一份：** 音效版、无音效版、特典和 MP3 / WAV / FLAC 清晰分开，播放前随手切换。支持保存多语作品资料，边听原版音频边看中文介绍。
- **记得什么，就能用什么找：** 用标题、部分 RJ 编号、声优、社团或标签组合就能快速定位作品，还能按分级、评分与是否有字幕筛选。可为 RJ 作品获取 DLsite 资料或手动编辑，也支持浏览内置 ASMR.one 与 Kikoeru 兼容音声库。
- **台本字幕与续听，睡前更省心：** 播放时同步跟随时间轴台本与字幕（网页支持台本浮窗，Android 支持悬浮字幕），配合睡眠定时与 ±10 秒跳转。随时暂停，下次自动接上进度。
- **电脑、网页与手机，在线离线都能听：** 装在 Windows、Linux 或 NAS 上即可用浏览器或只读 WebDAV 播放器收听。Android 既可独立整理手机本机文件，也可连服务器把选中的作品版本、目录或单文件下载离线听。
- **收藏、推荐与隐私保护：** 用收藏集整理作品、用播放列表记住曲目顺序；在「收听与推荐」查看统计和推荐，在作品详情里打私人评分。身边有人时一键开启隐私模式遮住封面和文字，点小眼睛可临时看 3 秒。

完整能力清单见 [功能一览](docs/FEATURES.md)。

---

## 无需授权与授权增强

Ruri 仅限个人非商业使用，基础整理与日常收听无需产品授权；进阶功能按所用媒体库激活授权：

| 使用范围 | 说明 |
| --- | --- |
| **无需授权即可使用** | Android 本机媒体库的整理与播放；内置管理员（`admin`）通过网页、Android 或只读 WebDAV 使用服务器媒体库的日常整理、搜索筛选、多版本与台本播放、收藏统计、隐私模式、上传解压、离线下载及备份迁移。 |
| **需要授权增强** | **多用户账号**与**游客体验**（服务器授权）、**珍藏片段**（保存喜爱的音视频片段以便重听，播放需原文件可用）、**AI 能力**（翻译作品资料/台本/显示名，语音识别生成字幕草稿）、**智能选路**（辅助访问 DLsite 与 ASMR Online）。 |

> **测试授权与费用：** 测试期间可在 [Ruri 官网](https://rurimecha.top/) 凭邮箱免费领取测试授权（发放后 7 天内激活，激活后可用 31 天，到期后可用同一邮箱再申），每份含 **2 个设备名额**（服务器与 Android 本机各占 1 个）。预计正式收费为每台设备人民币 5 元/月或 30 元永久授权，最终以正式公布为准。

---

## 从这里开始：安装并完成第一次播放

### 1. 选择适合你设备的安装方式

| 使用设备 | 安装方式 | 详细说明 |
| --- | --- | --- |
| **Windows x64 电脑** | 下载 `.msi` 安装包双击安装（无需命令行），从开始菜单打开 **Rurimecha** | [Windows 安装](docs/USAGE.md#windows-安装) |
| **Linux x86-64 / ARM64 电脑或 NAS** | x86-64 选 `amd64`，ARM64 选 `arm64`，解压后运行 `sudo ./install.sh`（需 systemd 与 glibc 2.35+） | [Linux 安装](docs/USAGE.md#linux-安装) |
| **Docker（x86-64 / ARM64 NAS 或主机）** | 下载 [`compose.yaml`](https://raw.githubusercontent.com/rurimecha/rurimecha/main/packaging/docker/compose.yaml)，在 `.env` 填写镜像版本与媒体路径后运行 `docker compose up -d` | [Docker 安装与端口设置](docs/USAGE.md#docker-安装) |
| **Android 手机** | 安装对应架构 `.apk`（主流手机选 `arm64-v8a`），可直接使用「本机媒体库」或「连接服务器」 | [在 Android 上收听](docs/USAGE.md#在-android-上收听) |

### 2. 首次设置管理员密码（仅服务器）

- **Windows / Linux / Docker 服务器：** 首次打开需为 `admin` 设置自己的密码。Windows 桌面窗口会自动填入默认管理密码，直接输入新密码即可；Linux 与 Docker 先按页面提示读取 `default-admin-password.txt`（Linux 执行 `sudo cat /var/lib/rurimecha/default-admin-password.txt`，Docker 执行 `docker compose exec core cat /data/default-admin-password.txt`），再设置新密码登录。
- **Android 手机：** 选择「本机媒体库」**无需设置服务器密码**，直接进入下一步添加手机文件夹；选择「连接服务器」时，填写已运行服务器的地址并用已有账号登录。

### 3. 添加你的媒体文件夹

1. 在首页点「添加媒体文件夹」（服务器选存放音声或视频的目录，Docker 选容器内映射路径 `/media/library`；Android 本机库直接选择手机中的文件夹）。
2. 按需勾选自动扫描、归档、资料获取等选项并保存。

### 4. 查看后台任务并开始播放

- Ruri 会在后台扫描并整理目录，可在「后台任务」查看进度与结果；若出现异常，检查目录路径或读取权限后可再次运行。
- 完成后，从「目录」或「作品库」打开任意作品即可播放。

**局域网访问**  Docker 示例默认仅允许宿主机访问。要从手机或其他电脑连接，请同时配置端口映射和 Ruri 的「局域网范围」。手机上的 `127.0.0.1` 指手机自身。

**检查更新**  Android 启动时会检查应用更新。Windows 和网页端会在管理员登录或恢复会话后检查更新。发现新版时，点「查看更新」选择安装方式，安装包不会自动下载。旧版或已关闭自动检查时，可在「我的 → 版本与更新」中点「检查更新」。

---

## 界面预览

以下截图使用虚构作品、自制封面、静音音频和示例台本。

### 目录浏览：保留音效版、无音效版与特典原有层级

![目录浏览保留无音效版、特典和音效版的原有文件夹层级](docs/screenshots/folders.webp)

### 作品详情：资料、标签、多版本与文件一目了然

![作品详情展示封面、标签、播放组切换与收录文件](docs/screenshots/work.webp)

### 播放与台本：同步跟随时间轴台本与底部播放控制

![播放页展示封面、右侧时间轴台本与底部播放控制栏](docs/screenshots/player.webp)

### 后台任务：查看扫描记录、状态、耗时与日志入口

![后台任务展示目录扫描任务列表、完成状态、耗时统计与日志入口](docs/screenshots/jobs.webp)

---

需要对接其他客户端或开发自己的工具，可查看 [公开 API 文档](docs/api/README.md)（日常安装与使用无需阅读）。

## 免责声明

Rurimecha 是用于整理和播放音声的自托管软件。Rurimecha 项目不提供、托管、销售或分发音声作品。媒体文件由用户自行添加，或来自用户自行配置的第三方来源。

Rurimecha 仅限个人非商业使用。不得使用 Rurimecha 向第三方提供商业服务，例如收费托管或出售媒体库访问权限。

以上使用限制仅适用于 Rurimecha 自有软件。随安装包提供的 FFmpeg 和 FFprobe 按 GPLv3 或更新版本提供，可按该许可使用、修改和再分发。打开安装包所在的发行页，在附件中下载对应的 FFmpeg 源码；Android 也可在「版本与更新 → 第三方许可」查看许可和下载源码。其他第三方组件按各自的许可证使用。[发行下载](https://github.com/rurimecha/rurimecha/releases)

音声作品及其封面、台本等内容的著作权和相关权利归相应权利人所有。请在适用法律和作品授权允许的范围内使用内容，并遵守所连接的第三方服务条款。

用户对自行添加或下载的内容、所配置的第三方来源，以及通过自己的服务器分享内容的行为负责。向他人开放媒体库前，请确认你有权分享其中的作品。
