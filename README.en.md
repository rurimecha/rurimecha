**[▶ Watch on Bilibili · How to organize and play ASMR and doujin audio with Ruri (in Chinese)](https://www.bilibili.com/video/BV1xSC2zqEv4/)**

# Rurimecha · Your Private ASMR & Doujin Audio Library

[简体中文](README.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [English](README.en.md)

> *"Master, your audio library is all organized. Which work would you like to continue tonight?"*

**Rurimecha (Ruri)** helps you organize and listen to your own ASMR, doujin audio, and video collection. Add your existing folders to find works by cover, voice actor, circle, tag, or RJ code, pick the edition and format you want, follow timed transcripts, and resume right where you left off.

[Live Demo](https://asmr.rurimecha.top/) · [Download Stable](https://github.com/rurimecha/rurimecha/releases/latest) · [Website & Guide](https://rurimecha.top/en/) · [Installation & Usage](docs/i18n/en/USAGE.md) · [Full Feature List](docs/i18n/en/FEATURES.md)

> **Current stable release** [v0.4.0](https://github.com/rurimecha/rurimecha/releases/tag/v0.4.0) · `0.4.0+71`
>
> **Explore audio works in the Ruri catalog.** Open it from Home or a work with an RJ code. Filter by performer and tags, explore voice traits and featured works, and see copies in your library. Voice traits open automatically on performer profiles, with scores on all eight axes. Long biographies appear in paragraphs. The current library needs a valid license. Guests cannot use the catalog. Work covers and ASMR creator avatars appear automatically when you open their details. Select the refresh icon to retry a failed image.
>
> **Improved Android playback.** On slow connections, Ruri allows more time for buffering when you switch tracks or resume. The queue skips unplayable tracks and keeps them available for a retry.
>
> **Import subtitles and review a whole group**  Server administrators and Android local library owners can open More actions → Import subtitles on a work and choose a ZIP or a single subtitle file. Pick a track manually if the names differ. Once you confirm, Ruri saves subtitles beside the audio using its name, or in Ruri for read-only folders. Select Overwrite to replace an existing file. Otherwise Ruri skips it. Select a playback group under Included content and choose Edit group subtitles to listen to each track and adjust timing on the waveform. Manual editing requires no AI license.
>
> In Background tasks, choose Stop and keep progress to resume subtitle generation within 48 hours. Discard and clean up removes the task and temporary files. Saved drafts and published subtitles stay in place. ASMR.one audio can stay online. Once subtitles are saved, replay the same track on its own or as part of the work in the same library to use them again.
>
> Models are ready after download and verification. Choose **Test model** to check one. Clear the CPU, GPU or online queue separately to cancel pending requests from all users in that queue.
>
> Install over the existing app on Windows and Android. Update the server at the same time if you use one. Keep your data directory or volume on Linux and Docker. Ruri upgrades the database on first launch. Do not open it with an older version. The next time Ruri organizes a source, it reassesses folders previously marked as separate works or ordinary folders. Names, tags and exclusions stay in place.
>
> Windows keeps your data and models by default on uninstall. Optional cleanup deletes the entire `data` folder, including downloaded works and originals waiting to be imported. Move files you want to keep elsewhere first.

Want to explore first? Open the [live demo](https://asmr.rurimecha.top/) and choose **Guest access** on the sign-in screen (guest favorites and progress are not saved). Ruri does not provide audio works—add media you own.

![Ruri library showing sample covers, voice actors, tags, and the playback bar](docs/screenshots/library.webp)

**Quick links:** [Windows Setup](docs/i18n/en/USAGE.md) · [Linux / Docker Setup](docs/i18n/en/USAGE.md) · [Android Listening](docs/i18n/en/USAGE.md)

---

## Why Use Ruri for Your Audio Collection

- **Keep your original folders, browse two ways:** Add folders on your PC, NAS, or phone without moving or renaming original files. Switch freely between your original folder tree and the cover-based work library.
- **Pick the exact edition and format:** SE, No-SE, bonus tracks, and MP3 / WAV / FLAC stay neatly separated so you can choose before hitting play. Save metadata in multiple languages and read descriptions in your language while hearing the original audio.
- **Find works by whatever you remember:** Locate works quickly by title, partial RJ code, voice actor, circle, or tag combinations, plus rating and subtitle filters. Fetch DLsite details for RJ works or edit manually, and browse the built-in ASMR.one or Kikoeru-compatible sources.
- **Follow new releases.** Select **Follow** on a performer or circle page, then open **Follows and releases**. The first check records existing works. Browsing does not add works to your library.
- **Browse ASMRMoon.** Open **Folders → ASMRMoon** to select and play tracks. Shared library users can see the metadata and file names. Each listener still needs access to play the files.
- **ASMR.one favorites and playlists.** View your favorites from the site under **Folders → ASMR.one → My favorites**. Add or remove favorites on the ASMR.one website. Under **Playlists**, you can add works to your own lists or remove them. Check visibility before confirming. Changes sync to ASMR.one and leave your Ruri collections unchanged.
- **Stream DLsite purchases.** Server administrators and Android local library owners can open **Folders → DLsite → My purchases** and sign in with the purchasing account. Select tracks and choose **Add and play** to stream them. To save all original files, choose **Download package** separately. Your track selection does not limit the download.
- **Sharing.** Your purchase list stays private. Once you add a work to a shared library, people with access can see file names and work details. Streaming requires your own purchasing account. Downloaded files follow library permissions, which may include guest and WebDAV access.
- **Site sign-in.** Use a trusted server and HTTPS for remote access. At sign-in, the server forwards your credentials to the selected site. Android local libraries send them directly from your phone. Ruri does not store site passwords. After restarting the app or server, you can continue as long as both your Ruri and site sessions are valid.
- **Check subtitles as you listen.** Administrators can generate subtitles from the player, adjust timing on the waveform, preview several lines together or transcribe one line again. Generating subtitles and transcribing audio require an AI license.
- **Timed transcripts and effortless resume:** Follow synced transcripts and subtitles as you listen (floating transcript window on web, floating subtitles on Android), with a sleep timer and ±10s skip. Pause anytime and pick up at the exact spot next time.
- **Desktop, web, and Android—online or offline:** Host on Windows, Linux, or NAS to listen via browser or read-only WebDAV players. On Android, use your phone's local folders standalone or connect to your server to download selected editions, folders, or individual files for offline listening.
- **Collections, recommendations, and privacy:** Organize works in collections and playlists, view stats and picks in Listening & recommendations, and add private ratings on work details. Turn on Privacy Mode anytime to mask covers and titles, with a quick 3-second peek eye button.

See the [Full Feature List](docs/i18n/en/FEATURES.md) for complete details.

---

## No License Needed vs. Licensed Enhancements

Ruri is for personal, non-commercial use. Everyday organization and playback work without a license; advanced features require activating a license for the library you use:

| Scope | Overview |
| --- | --- |
| **No license required** | Android local library organization and playback; built-in administrator (`admin`) access on Web, Android, and read-only WebDAV for everyday organizing, search and filters, multi-edition/transcript playback, collections and stats, privacy mode, upload/extraction, offline downloads, and backup/migration. |
| **Licensed enhancements** | **Multiple user accounts** and **Guest access** (server license), **Saved clips** (save favorite moments to replay; original media must remain available), **AI tools** (translating work details, transcripts, and display names; generating timed subtitles via speech recognition), **Ruri catalog** (find works, performers and ASMR creators and follow new releases, unavailable to guests), and **Smart routing** (DLsite, ASMR.one and ASMRMoon). |

> **Trial license** · Enter your name and email on the [Ruri website](https://rurimecha.top/en/#application-form) and select **Get trial license**. Your key will arrive by email. Activate it within 7 days of issue. The trial lasts 31 days from first activation. Once it expires, you can apply again with the same email address. Each license includes **2 device slots**. The server and the Android local library each use one slot when activated.

---

## Quick Start: From Install to First Play

### 1. Choose Your Platform

| Where you'll run Ruri | How to install | Guide |
| --- | --- | --- |
| **Windows x64 PC** | Double-click the `.msi` installer (no command line needed), then open **Rurimecha** from Start | [User Guide](docs/i18n/en/USAGE.md) |
| **Linux x86-64 / ARM64 PC or NAS** | Extract `amd64` or `arm64` and run `sudo ./install.sh` (requires systemd & glibc 2.35+) | [User Guide](docs/i18n/en/USAGE.md) |
| **Docker (x86-64 / ARM64 NAS or host)** | Download [`compose.yaml`](https://raw.githubusercontent.com/rurimecha/rurimecha/main/packaging/docker/compose.yaml), set image version and media path in `.env`, then run `docker compose up -d` | [User Guide](docs/i18n/en/USAGE.md) |
| **Android phone** | Install the matching `.apk` (most phones use `arm64-v8a`, 32-bit ARM devices use `armeabi-v7a`, and x86-64 devices use `x86_64`), then open **Local library** or **Connect to server** | [User Guide](docs/i18n/en/USAGE.md) |

### 2. Set Your Administrator Password (Server Only)

- **Windows / Linux / Docker servers:** Set your own password for `admin` on first launch. Windows desktop fills in the default password automatically; on Linux and Docker, read `default-admin-password.txt` as prompted (Linux: `sudo cat /var/lib/rurimecha/default-admin-password.txt`; Docker: `docker compose exec core cat /data/default-admin-password.txt`), then set your password.
- **Android phone:** **Local library** requires **no server password**—go straight to Step 3 to add phone folders. To connect to a server, enter your server's address and sign in with an existing account.

### 3. Add Your Media Folder

1. Select **Add media folder** on the home screen (pick your audio/video folder on Windows/Linux, `/media/library` inside Docker, or a folder on your phone for Android local library).
2. Choose automatic scan, archiving, or metadata options as needed and save.

### 4. Check Background Tasks & Start Listening

- Ruri scans and organizes your folder in the background. Open **Background tasks** to check status and results; if anything fails, check the folder path or permissions and run it again.
- Once ready, open **Folders** or **Library** and press play.

**LAN access**  The Docker example allows connections only from the host by default. To connect from a phone or another computer, configure both port mapping and Ruri’s **LAN range**. On a phone, `127.0.0.1` refers to the phone itself.

**Updates**  Ruri checks for updates when you start the Android app or when an administrator signs in or resumes a session on Windows or the web. Select **View update** to review installation options. Installers never download automatically. If you use an older version or disabled automatic checks, open **My library → Version and updates** and select **Check for updates**.

---

## Interface Preview

The screenshots below use fictional works, sample covers, silent audio files, and sample transcripts.

### Folder Browsing: Keep SE, No-SE, and Bonus Hierarchy Intact

![Folder view preserving original No-SE, Bonus, and SE subfolders](docs/screenshots/folders.webp)

### Work Details: Metadata, Tags, Editions, and Files in One Place

![Work details showing cover, tags, play group switcher, and included files](docs/screenshots/work.webp)

### Playback & Transcripts: Follow Timed Lines with Playback Controls

![Player screen showing cover art, synced timed transcript on the right, and bottom playback controls](docs/screenshots/player.webp)

### Background Tasks: Track Scan Records, Status, Duration, and Logs

![Background tasks screen showing directory scan list, completion status, duration summary, and log link](docs/screenshots/jobs.webp)

---

Building integrations or custom tools? See the [Public API Docs](docs/api/README.md) (not needed for everyday setup and listening).

## Disclaimer & Terms

Rurimecha is self-hosted software for personal, non-commercial use. The Rurimecha project does not provide, host, sell, or distribute audio works. Media files are added by the user or accessed through third-party sources configured by the user. Please respect copyright, source terms of service, and applicable laws, and ensure you have the right to share any content before opening your library to others.

These personal-use terms apply only to Rurimecha's own software. Bundled FFmpeg and FFprobe are provided under GPLv3 or later and may be used, modified, and redistributed under that license. Download the matching FFmpeg source from the assets on the same release page as your installer, or on Android via **Version and updates → Third-party licenses**. Other third-party components are governed by their respective licenses. [Releases](https://github.com/rurimecha/rurimecha/releases) · [Full Terms](README.md#免责声明)
