# Rurimecha user guide

**Want to look around first?** Open the [demo](https://asmr.rurimecha.top/) and choose the guest experience on the sign-in page to browse and play demo works. Guest favorites and listening progress are not saved. Ruri does not provide audio works; add media folders you provide yourself.

**Choose how to get started:** Windows has an MSI installer and needs no command line; follow the sections below for Linux or Docker. Android can organize and play files on your phone or connect to a Ruri server. Ordinary playback and downloads require no product license and follow account permissions: Android plays phone files directly, and the built-in administrator can use the web app, WebDAV, and Android (signing in is still required to access a server). Creating and using additional server accounts, as well as treasured clips, AI, and smart routing, require an active license for the library you use.

**Trial license** · Enter your name and email on the [Ruri website](https://rurimecha.top/en/#application-form) and select **Get trial license**. Your key will arrive by email. Each license includes two device slots. Use the same key in **Settings and management > Server license** and the Android local library’s **Settings and management > Device license** to activate both, using one slot each. Use the same email address to apply again whenever your trial expires. If your current key can still be activated or your trial is still valid, applying again resends the original key. Activate within 7 days of issue. The trial lasts 31 days from first activation. If the email does not arrive, check spam, submit again later, or look up your existing license. Retrying does not extend the deadlines.

## Navigation and personal settings

On a phone, open **My library** from the bottom navigation for collections, playlists, listening history, saved clips, and listening recommendations. You can also adjust appearance, language and playback preferences, and manage your account, downloads, cache, server connections and updates. When landscape view hides the bottom navigation, use the navigation menu at the top left. On a wide screen, use the sidebar or select the avatar at the top right to open My library directly.

Administrators can open **Settings and management** from My library or the sidebar to manage media sources, scanning and archiving, AI, licenses, users, networking and migration. Members see the personal actions available to their account.

## Installation and first sign-in

Download the package for your platform from [GitHub Releases](https://github.com/rurimecha/rurimecha/releases) and verify its SHA-256. Servers support Linux and Docker on x86-64 or ARM64, and Windows on x64. Install the Android APK separately to use files on your phone or to connect to a running Ruri server. Your own computer can be the server; for a NAS or another computer, use its LAN address.

### Windows installation

1. Open the `.msi`, select **下一步** (Next), and choose an installation location. A `Rurimecha` subfolder is added unless that is already the selected folder name; upgrades keep the existing folder. Installation is for the current Windows user, requires no administrator privileges, and defaults to `%LOCALAPPDATA%\Programs\Rurimecha`. Each Windows user installs separately. If an older EXE version is installed, uninstall it in Windows Settings before installing the MSI; library data is kept.
2. On the installation options page, choose **下一步** (Next). No IP or port is required. New installations are available only on this computer; upgrades and reinstallation preserve existing network settings.
3. To add a desktop shortcut, select **安装后创建桌面快捷方式** on the installation options page. The box is unchecked for new installations. If needed, install Microsoft's [WebView2 Evergreen Runtime](https://developer.microsoft.com/microsoft-edge/webview2/) and reopen.
4. Open **Rurimecha** from Start. On the first-time setup page, enter and confirm a new password for `admin`, then choose **Set password and sign in**.

Closing the window hides it in the tray while Ruri keeps running. Double-click the tray icon to reopen; right-click it and choose **Exit Ruri** to stop or update. Data stays in `%LOCALAPPDATA%\Rurimecha\data`, independently of the installation folder. See Connection and network for access from other devices.

### Linux installation

Extract the full server package for your device. Choose `amd64` for x86-64 or `arm64` for ARM64 (AArch64), then open a terminal in the extracted folder and run:

```sh
sudo ./install.sh
```

Enter the listen IP and port, or press Enter for `0.0.0.0:8080`. A failed address/port check leaves existing network settings intact. The installer starts Ruri and enables startup on boot. Open `http://SERVER-LAN-IP:8080/` from another computer; the server needs no graphical desktop. Run `sudo cat /var/lib/rurimecha/default-admin-password.txt` on the server, enter the displayed default administrator password on the setup page, then choose and confirm your own password for `admin`.

Service installation requires systemd. Bundled media tools require glibc 2.35 or later, such as Ubuntu 22.04 or Debian 12. Data is in `/var/lib/rurimecha`. The `rurimecha` service user needs read access to media folders and their parents; do not make an entire media disk writable by everyone.

To choose settings explicitly:

```sh
sudo ./install.sh --listen-ip 192.168.1.20 --listen-port 18080
```

Use an IP the server owns. `0.0.0.0` means all IPv4 addresses; `127.0.0.1` is local only. Noninteractive new installations use defaults; existing installations retain settings unless arguments override them. Interactive upgrades can keep existing settings.

Without installing a service, run `./rurimecha-core -data-dir ./data` and leave the terminal open. Keep using the same data folder when upgrading.

### Docker installation

Use Docker and Docker Compose on an x86-64 or ARM64 Linux computer or NAS. The same tag selects the image for your device. On ARM64, remove `platform: linux/amd64` if it is present in an older Compose file. A NAS container interface can use the same image, mounts, and ports.

1. Download [compose.yaml](https://raw.githubusercontent.com/rurimecha/rurimecha/main/packaging/docker/compose.yaml) and [reset-admin-password.sh](https://raw.githubusercontent.com/rurimecha/rurimecha/main/packaging/docker/reset-admin-password.sh) into one folder. Create `.env` beside them:

```dotenv
RURI_IMAGE=docker.io/rurimecha/rurimecha:VERSION
RURI_MEDIA_DIR="/srv/media/ASMR"
```

Replace `VERSION` with the release version, or use `latest` for the latest stable release. The media path must already exist on the Docker host. With Docker Desktop Linux containers, a Windows path can be `D:/ASMR`; allow Docker to access that drive. Add `/media/library` inside Ruri, rather than the host path. The sample mount is read-only; transcripts can use Save to Ruri without media write permission.

2. Start Ruri:

```sh
docker compose up -d
```

Run `docker compose exec core cat /data/default-admin-password.txt` to obtain the default administrator password. Open `http://127.0.0.1:8080/` on the Docker host, enter that password, and choose your own administrator password. On a phone, `127.0.0.1` refers to the phone itself.

3. For other devices, first open **Settings and management > Network and access**. Keep the displayed current LAN ranges and add your home range on another line, for example `192.168.1.0/24` for addresses `192.168.1.x` with mask `255.255.255.0`. Docker's detected ranges may omit your home network. Keep the internal listen address at all IPv4 addresses; do not enter a host IP absent from the container. Then change the Compose port mapping, for example:

```yaml
ports:
  - "192.168.1.20:18080:8080"
```

Run `docker compose up -d` and connect using `http://192.168.1.20:18080/`. The previous localhost mapping no longer applies. Substitute your host's address and permit the port in its firewall. Mapping means **host address : external port : Ruri internal port**.

| Mapping | Address | Use |
| --- | --- | --- |
| `127.0.0.1:8080:8080` | `http://127.0.0.1:8080/` on the host | Local access or Nginx on the host |
| `192.168.1.20:18080:8080` | `http://192.168.1.20:18080/` | Other LAN devices |
| `8080:8080` | Port 8080 on all host addresses | Restrict access yourself |

To change only the external port, change the middle number and keep the final `8080`. Check with `docker compose ps`. See [Docker port publishing](https://docs.docker.com/engine/network/port-publishing/). Phones need the host's LAN IP and external port, not a `172.x.x.x` container address. Discovery may not cross Docker networking; enter the address manually if necessary.

4. Treasured clips, AI, and smart routing require a server license and a host identifier. On Linux, verify `/etc/machine-id` exists and is nonempty, then add its read-only mount under the existing `core` volumes:

```yaml
volumes:
  - ruri-data:/data
  - ${RURI_MEDIA_DIR}:/media/library:ro
  - /etc/machine-id:/run/ruri-host/machine-id:ro
```

Keep the top-level `volumes: ruri-data:` definition. Never copy another machine's identifier. Run `docker compose up -d`, then activate in **Settings and management > Server license**. On Windows Docker Desktop, run this in PowerShell in the Compose folder:

```powershell
(Get-CimInstance Win32_ComputerSystemProduct).UUID | Set-Content -Encoding ascii ./ruri-host-id
```

Replace the final mount with `./ruri-host-id:/run/ruri-host/machine-id:ro`. Keep this file when recreating containers; reactivate when moving machines. Without an identifier the administrator can still use the website and WebDAV.

Accounts, details, settings, and licensing are in `ruri-data`. **Keep the volume during upgrades; never run `docker compose down -v` to upgrade.** Media stays in the host media folder. Back up and move data and media separately.

### Set the administrator password

On a new installation, choose your own password for `admin`. Use that password for later sign-ins.

- **Windows desktop window:** The default administrator password is filled in automatically. Enter your new password twice and choose **Set password and sign in**.
- **Browser or Android connecting to a new server:** Enter the server's randomly generated **default administrator password**, then enter your own new password twice. The sign-in page also shows these instructions:
  - Windows: On the PC running Ruri, choose **More actions (⋯) → View default administrator password**. The file is `%LOCALAPPDATA%\Rurimecha\data\default-admin-password.txt`.
  - Linux service: Run `sudo cat /var/lib/rurimecha/default-admin-password.txt` in the server terminal.
  - Docker Compose: Run `docker compose exec core cat /data/default-admin-password.txt` in the server's Compose folder. With `docker run`, use `docker exec <container-name> cat /data/default-admin-password.txt`, replacing the container name. NAS users can also run `cat /data/default-admin-password.txt` in the container terminal.
  - Manual start or custom data folder: Read `default-admin-password.txt` in your chosen data folder. The startup message shows its location.

The default password is only for initial setup and cannot sign in. It becomes invalid and is deleted after setup; do not share it. Existing installations keep their accounts and passwords. If you forget your own password, follow Reset the administrator password without deleting data or volumes.

Open **My library > Account and signed-in devices > Change password**. Enter your current password and enter the new password twice. Administrators also enter new passwords twice when creating users or resetting passwords.

## Upgrading an existing installation

**When connecting to another device, update Ruri on both devices.**

Open **My library > Version and updates** and choose **Check for updates**. Administrators can view the server version and check for server updates; members and guests do not see server versions or updates. Android users can view and update their own phone app, including from the connection screen or local library. Sign in as an administrator before updating the Windows desktop app. If the check fails, try again or open the [official release page](https://github.com/rurimecha/rurimecha/releases/latest).

Ruri checks for Android app updates at startup. On Windows and the web, it checks when an administrator signs in or resumes a session. Select **View update** to review the version and installation options, or select × to dismiss the notice until the next launch. No installer downloads automatically. If the check fails or you turned off automatic checks in an older version, you can still check manually.

When an official release checks for updates, either automatically or when you request it, it may send its platform, version, randomly generated installation ID, and license status to the Ruri website. Ruri maintainers count distinct installations overall, by day and by week, and separate them by license status. The website keeps a pseudonymous installation ID and the last reported platform, date and license status indefinitely. It keeps only the last version reported by each installation within the past 30 days.

If an older version still opens an installation wizard, finish that update in the wizard. Subsequent updates can use the steps below.

- **Windows desktop.** Choose **Download and install** under **Version and updates**. When the download is ready, check the version and select **Update now** (**Yes** in older versions). Ruri closes, installs the update, and reopens automatically, keeping your installation folder and listening settings. You can cancel the download. If downloading or checking the package fails, keep using the current version and retry. When connected to Windows from a browser or phone, upgrade on that Windows computer.
- **Android.** Choose **Download and install** to see download progress or cancel downloading. If installation permission is needed, open system settings, find Ruri, allow app installation, and return to retry. Confirm installation in the system screen after downloading. If installation does not finish, return to Ruri and retry. After updating, reopen **Version and updates** to check the installed version. Installing over the existing app keeps your local library, license, settings, and access to selected folders.
- **Linux.** Download and extract the official server package for your architecture on the host. For a system service, run `sudo ./install.sh` from the new package and keep the existing listener settings and data. For a manual installation, stop Ruri and start the new binary with the same `-data-dir`.
- **Docker.** Set `RURI_IMAGE` in the original Compose `.env` to `docker.io/rurimecha/rurimecha:<new-version>`, then run `docker compose pull core` and `docker compose up -d core`. Keep the existing data volume and media mounts. For custom deployments, replace the image using your existing deployment method.

Ruri automatically upgrades supported databases on startup. Before upgrading the database, it creates a temporary backup in a `core.db.before-v…` folder in the data directory. Ruri automatically deletes this backup after a successful upgrade. Sign in with your existing account to continue. If startup fails, keep the data directory and any backup folder it contains. Check free disk space and write permissions, and follow the startup message to verify the version before retrying.

## Uninstalling on Windows

Exit Ruri from the system tray, then uninstall **Rurimecha** in Windows Settings → Installed apps. By default, Windows keeps your data and local models for reinstallation. Updating in place also keeps them.

**To clear local data**, press `Win+R` and open `%LOCALAPPDATA%\Rurimecha\data`. Move everything you want to keep outside that folder first. Check `downloads` for downloaded works and `uploads` for originals waiting to be imported. To use your license on another device, go to **Settings and management → Server license** and select **Release binding** before uninstalling.

Selecting **同时清除本机 Ruri 应用数据** (clear local data) and clicking **卸载** (Uninstall) permanently deletes the entire `data` folder. This includes downloaded works, pending imports, models downloaded by current and older versions, accounts, library details, collections, progress, transcripts, settings and local license information. Media outside that folder stays in place. If removal cannot start, exit Ruri and check that the data folder is writable and neither it nor any of its subfolders is a link. Retry or clear the checkbox to keep your data.

## Adding media folders

1. Sign in as an administrator and select **Add media path** on Home. On the media sources page, select **Add source** and choose **Server folder**. Pick the folder containing your audio or video. In the Windows desktop app, select the folder icon next to the path to open the Windows folder picker. In a browser connected to Windows, select a drive and folder or enter a path such as `C:\Music`. Docker users can choose `/media/library`.
2. Enable needed operations: automatic scanning finds files, archiving organizes works, details fetching gets details for RJ-numbered works, and media information extraction reads duration and tracks.
3. Browse files through media sources, or use the library for organized works. View progress and results in Background tasks.

If a work or folder shows **Source folder unavailable**, you can still browse the library. Check the drive, network share or folder permissions on the computer hosting your library, or contact an administrator. Once access is restored, select **Check again**, then **Retry** in the player to resume the track. You can leave the source in place. If your site sign-in expired, sign in to that site again.

In **Folder browser**, administrators can choose **Scan and organize** on a local source to find new files and group them into works. Select **Extract media information** to read missing durations and track details locally. With **Fetch work details** selected, Ruri sends work codes to enabled providers as needed to look up titles, voice actors and descriptions. Results are shared in the library. Audio and video stay local. Select **Background tasks** to check progress.

Administrators can open **Scan settings** or **Organization settings** in **Settings and management** to set how many sources to process at once. Use the minus and plus buttons or enter a whole number from 1 to 32, then select **Save settings**. Only tasks started after saving use the new limit.

Change each operation independently in Folder actions → Automatic processing. Manual scanning remains available when automatic scanning is off; other enabled operations can use existing scan results. Archiving needs a complete scan; reading duration only needs discovered files. Removing a source clears its library details, manual organization, and related collection/playlist entries while keeping original files. Media can be on mounted or network drives; keep application data on a local disk.

When only audio or video files change, Ruri updates media information if enabled. Automatic details fetching looks up newly numbered works and works whose product codes changed. To refresh existing details manually, use the refresh options in the work or folder menu.

In **Folders**, the built-in ASMR.one, DLsite and ASMRMoon cards appear above the sources you add. You can also open these three online views directly under **Online sources** on **Home** (members see ASMR.one and ASMRMoon). **Browse files** lists only files already added to your library. You can view this list without signing in to a site. If the list is empty, choose **Browse source works** to explore public works on ASMR.one. Server administrators and Android local library owners can open **My purchases** on DLsite, sign in with the account used for the purchase and add tracks. Administrators can rename these sources and set their proxies and server download folders. The built-in sources cannot be removed. ASMR.one sources you add separately remain independent. The voice actor page always opens the built-in source.

Server administrators and Android local library owners can open **Download tasks** next to **Browse files** on either source card. Each card shows only that source’s tasks. You can check progress without signing in to the site. **Clear record** keeps files that have already been saved.

Online sources in Ruri for Windows and in the Android local library can use the device’s system proxy. To choose a proxy for one source, enter it in that source’s settings. After changing the system proxy, refresh the directory or retry. Playback or downloads already underway keep their current connection.

In **Folders**, open the source menu and choose **Set server download folder**. Use the folder button to browse, or enter a server path. Choose **Test write access** to check the folder. Saving checks again and creates the folder if needed. If the check fails, choose another folder or grant the Ruri service account write access. Clearing the path and saving restores the default folder for DLsite and turns off server downloads for other online sources. Changing the destination leaves existing files in place.

For a kikoeru-compatible library, select that source type and enter its address. Browse and select works to add; optionally choose a server download folder to save files. Search at the top right finds works (expand search on a phone, then submit). Circle, tag, and voice actor tabs have their own name filters; open an entry to see works and return to the same list.

After adding a work from ASMR.one or another compatible source, server administrators can choose **Save work to server** on the work page. Alternatively, open **Browse files** and choose **Server save status** from a file or folder menu. In an Android local library the corresponding options are **Download to this device** and **Download status**.

Expand the tree to select folders or individual files. Selecting a work includes all its files, editions and formats. Selecting a folder includes its subfolders. You can include text and images. Check the file count and size, then choose **Start saving**. Web and Windows save to the Ruri server. Android local libraries save to the phone.

Original names and full paths are preserved under a source folder. Review every existing-path conflict and choose Overwrite or Skip, even for identical content. A failed replacement keeps the old file. Individual file errors do not stop the remaining selection. Open **Background tasks → Download tasks** to check progress, stop a download or delete a task record. After an interruption, continue the download here or select files again from the original work, folder or file.

The download dialog and **Background tasks → Download tasks** show transfer speed and the current direct connection or proxy, without credentials. **Stop saving** keeps downloaded content. **Resume download** continues the original task and skips completed files. Partial data is reused when the source supports resuming.

From the work menu, open **Edit work details → Cover**, choose a work image or a downloaded image as the default cover, and save. Every details language without its own cover uses this image. To choose a different image for one language, select **Language-specific cover**, then pick the language and image. Select **Use the default cover** and save to restore the shared cover.

Open Image category in the work’s files area to preview images, change their roles or choose the default cover. Images from compatible sources require a network connection. Select a failed preview to retry. Images larger than 16 MiB cannot be previewed; download them from the file list to view them.

Online folders and media information are obtained when adding compatible-source works. Choose **Reorganize** from the source folder menu to regroup works while keeping your name settings, tags and exclusions. File-type filters remain while entering subfolders, going up, or temporarily visiting another page within the same source. Back returns to a browsing location rather than undoing each filter change. Choosing another source or opening another work’s files restores the default file type. Entering a subfolder clears the name search; opening file details and returning preserves the search and browsing position. Clear filters restores the defaults immediately. A fresh start without restoring the previous browsing page uses default filters; save a filter to reuse it.

Administrators can choose **Refresh local files** on an online source in **Directories** to update files added, replaced or removed in the download folders of works already in the library. Local subtitles appear in the work and directory even when the source has no subtitles; no extra local source is needed. A local file takes precedence at the same path. Remove the local copy and refresh to use the online version again. Files and subtitles saved by Ruri appear directly. Changes made in other apps require a manual refresh; folders are not watched automatically. Refresh also reads local media information such as duration. A file that cannot provide this information does not prevent other files from becoming available.

After a download, Ruri reads duration and other information from the saved media in the background. Follow progress in **Background tasks**. If an existing download still has an unknown duration, an administrator can choose **Refresh local files** on its original online source, then start playback again from the work or file list when it finishes. No extra source or repeat download is needed.

For ASMR.one and compatible sources you added, set the server download folder first. The Android local library uses your current download location for those sources. If access expires, select the folder again and retry. DLsite packages use app storage on Android. Online downloads keep existing sources and do not create extra local sources. WebDAV can read subtitle files found during a refresh. Subtitles saved only in Ruri are unavailable as files.

In the directory list, open the sort menu and choose **Modified**, **File size** or **Media duration**. Use the adjacent arrow to reverse the order. Folders use their files, including subfolders: the latest modification time, total known sizes or total known durations. Only available files count by default; changing **File availability** changes this scope. Folders stay before files, and folders without the selected information appear after other folders. Ask an administrator to rescan after file changes. Administrators can add durations by choosing **Refresh selected fields → Fetch missing media information** in the folder menu.

### Find and organize ASMR

After upgrading, Ruri automatically reassesses folders previously marked as separate works or ordinary folders the next time it organizes the source. Subfolders that belong to a parent work are grouped within it. To skip a folder, choose **Exclude this folder and subfolders**. Choose **Lift exclusion** in the same menu to include it again. Both actions reorganize the source and keep your files, name settings and tags.

In **Works**, choose **Audio works** for numbered releases or **ASMR** for audio and video without a product code. Open a cover to play tracks, browse folders or filter by tags in the file list. Select a creator to find their works across sources. If several formats share the same track name, the list usually shows one. Open its folder for other formats.

In **Works → ASMR**, switch between **Works** and **Tracks**. Choose **Filter tags** to see match counts on covers. Open a work to see its matching tracks. Tap a content tag at the top to jump to those tracks or tap it again to remove it. Going back keeps your library filters. Edited work tags identify works only.

**All of** requires every selected tag on the same track. Under **Advanced filters**, **Any of** requires at least one match and **Exclude** hides tracks with any excluded tag. Counts show how many tracks would remain. **Play results** and **Shuffle** include every page. Use the menu to add results to the queue or a playlist. Narrow results to 5,000 tracks or fewer. Choose **Show in folder** on a track to find other formats.

Open the tag filter in Works or on a work’s details page to search for characters, relationships, interactions or sounds. Choose **Show more** to see the rest of a group. Remove individual selections to broaden your results. Each track shows up to five main tags by default. Expand the list to see the rest. Content warnings appear only when assigned.

Compilation and section names no longer add automatic tags to every track. You can still search filenames for episode numbers and editions. Tracks inherit manually assigned folder tags unless you set tags on an individual track.

You can add a creator folder, compilation or numbered release as a source. After organization, a creator or compilation appears as one work. Loose tracks in the top level of a general source also appear in Works. Numbered releases inside keep their own entries. If something is missing after an upgrade, organize the source again and check folder exclusions. Use your collections to pick tracks and arrange their order.

Administrators and Android local library owners can choose **Organize source folder** from a source menu or **Organize folder** from a subfolder menu. For a folder of recordings by one creator, select **Author**, enter the name and choose **Save and organize**. You can also choose a compilation or a work title. Choose **Edit media details** on a file to edit its tags, separated by commas. Choose **Restore automatic name detection** or **Restore automatic tags**, then **Save and organize** to reset just that setting. Original files stay unchanged. If someone else saved changes, reopen the menu before saving again.

### Add covers and thumbnails

Open automatic processing in the source menu or enable media information extraction when scanning and organizing. **Extract video stills** is on by default and takes one still from each video without a dedicated image. Turning it off keeps existing images and embedded covers available. Extraction only reads local files and complete downloads. It never downloads online media to make thumbnails. To fill gaps, refresh missing media information from the work or folder menu. Refresh the page after processing finishes. Retry media extraction if needed.

File lists prefer matching images or embedded artwork. ASMR works use your selected cover or the root folder cover first. Otherwise they can combine up to four images or display the name when there are none. Change the cover in the work details. New tags and covers can take until the background task finishes to appear.

### Listen from OpenList

1. As an administrator, add a source under Folders and sources and choose OpenList. Enter a name and site address including `https://` or `http://`. Leave both login fields blank for guest access. Connecting and saving sends credentials to that site. Prefer HTTPS and a read-only account. Folders requiring a separate password are unavailable.
2. Select **Connect and choose root folder**, open folders and check **Current root folder**. Choose only what you want to share. Add another source for each additional root.
3. Choose manual or automatic import. After saving, open **Browse and scan**. In manual mode, inspect the files and select **Add to library** beside a folder to share it with library members. Automatic import covers the entire root. Switching back to manual keeps imported works and manual assignments.
4. Play from Works. You can assign unrecognized folders manually. The first request may take a moment. Direct playback on Android is available for eligible guest files. The site sees the device IP address and requested file. Other streams go through the server.

In the **Browse and scan** menu, set discovery depth, request spacing and a scan interval. Depth limits quick discovery. Import still reads the files inside the work. Set the interval to 0 to disable scheduling. Resume a stopped scan, retry failed folders or refresh a subtree. If a folder suddenly appears empty, check the storage mount and accept an empty listing only if it really is empty.

Administrators can choose **Update OpenList password** on the source card. Wait for a scan to finish or stop it first. Ruri sends the new password to the original site for verification. On success it saves the password and retries failed folders. Otherwise it keeps the previous password. Use **Source settings** to test the connection or adjust scanning and caching.

Use **Source cache** to set a limit or clear temporary copies. Full-track caching is off by default and may download a track again. Download files explicitly to keep them. After configuring a server download folder, an administrator can select **Save and extract on server** for an imported archive. Ruri keeps the archive and creates a new folder beside it without overwriting an existing folder. Encrypted or incomplete multipart archives cannot be extracted. Remote originals remain untouched.

### Fetch details for remote works

As an administrator or Android local library owner, enable metadata fetching in library settings. On a source card, open **Source settings → Lookup settings** to turn on automatic lookup and choose covers, samples and description images. The built-in ASMR.one and DLsite sources fetch details on import by default. Enable this separately for OpenList, ASMRMoon and custom compatible sources.

By default, lookup covers new imports and changed product codes. Include existing works when enabling lookup or choose **Fill in existing works** for imported works with supported codes. Ruri sends product codes and languages to enabled providers such as DLsite as needed and requests selected images from image hosts. It sends no media, paths or site passwords. Server library results are shared within the library. Local library results stay on the device. Manual edits are preserved. Check progress on the source card and use **Source settings** to stop or retry unfinished works.

### Choose files from ASMRMoon

1. Go to **Home → Online sources → ASMRMoon** or **Folders → ASMRMoon → Browse online folders**. Members can also browse public folders. Submitting a search sends the keywords and current folder to ASMRMoon. Choose **Test connection** on the source card to check the public folders without signing in.
2. Server administrators and Android local library owners can open **Sign-in and connection**. You can sign in over HTTP on your local network. Use HTTPS outside it. The server or the phone hosting your local library verifies your email address and password with ASMRMoon. Ruri does not save your password. Only email and password sign-in is supported. The connection is private to this Ruri session. If a folder requires a higher level, go back and choose another folder. You can stay signed in.
3. You can select a top-level folder. Selecting a parent replaces its selected children in the confirmation. Choose up to 100 items at a time, covering at most 200 folders and 5,000 total entries. For larger folders, open them and select smaller batches of subfolders.
4. Select files or folders, review who can see your selection and choose **Add to media library** or **Add and play**. Folders include public content only. Select restricted files individually. Library users can see the details, folder paths and file names. Each listener needs their own access to stream. Adding items leaves the originals online. You can download ordinary public files. Segmented video is available for streaming only.
5. To refresh a selection, open **In library**, select the items again and choose **Add to media library**. Adding a parent after a subfolder keeps one entry per path, local copies and listening progress. Only the parent appears in the refresh list. Individually selected restricted files and segmented videos still appear separately. Disconnecting keeps the library entries and local files.

ASMRMoon may restrict access to the main site from Chinese IP addresses. If asked for browser verification, set a working proxy under **Source actions → Set proxy for this source** and retry. To try direct connections for audio and video first, enable ASMRMoon in **Settings and management → Smart routing**. Browsing, sign-in and playback address requests still use the source proxy. If a media connection fails, Ruri tries the available proxy. If the site denies access, check your permissions.

### Find a work on ASMR.one

Open **Home → Online sources → ASMR.one**, or in **Folders** choose **Browse source works** on the ASMR.one card. Browse **All works**, **My favorites** or **Playlists**, or find works by circle, tag or voice actor. Server administrators and Android local library owners can open **Download tasks** at the top right and return with **Works**.

- Open **View mode** and choose **Cards**, **Large covers** or **Compact list**. Your account uses the same view for ASMR.one search results, categories, favorites and playlists. Your local library keeps its own layout. On older servers, your choice applies only to the current screen.
- Tap a cover, then double-tap or pinch to zoom. Use the arrows to see other covers on the page. Choose **View work** or tap a card title to check the cast and files. Tap the tag row to see all tags. If a cover fails to load, tap the retry icon or select the title to continue.
- Choose **In library** to open the saved work. Select a copy if you have several. Adding a work without starting playback keeps your place in the results. Previewing covers does not add works or download audio.

In **All works**, choose **Filters**. Select or exclude voice actors, circles, tags and edition languages. You can also choose an age rating, site-reported subtitles, a minimum rating, price or sales count, and a duration range. Choose Show results to send your choices to ASMR.one. Remove a condition or retry with the same selection. Administrators can import from the results. Open an imported work to see subtitles identified in your library.

When viewing a work on ASMR.one or another compatible source, server administrators and Android local library owners can select folders or individual files. To select by extension, choose **Clear selection** and then select extensions such as mp3 and vtt. All files are checked the first time. When you reopen a work, the online files already in your library are checked. Adding files preserves the folder structure without downloading them. Others with access to the shared library can see the work details and file names.

- **To add files without playing them**, select at least one file and choose **Add to media library**. You can add just subtitles or images and select audio later.
- **To listen right away**, select 1 to 5,000 audio tracks and choose **Add and play**. Ruri adds the checked files, including attachments, and plays only the selected audio in folder order. Previously added files stay in your library.
- **To play just one track**, select its play icon and confirm **Add and play this track**. This adds only that track and any matching VTT subtitles in the same folder, regardless of other checkboxes. Previously added files stay in your library.
- **To change which online files are in your library**, adjust the selection and choose **Refresh this work**. Ruri keeps only the checked online files. Local files remain unchanged.

If the file list changes, reopen the work and review your selection. If playback fails after import, open the work in your library and try again.

After adding a work from ASMR.one, basic details such as the title, age rating, and edition are locked automatically so future refreshes will not overwrite them. Price, rating, and sales still update on refresh unless you edit and lock them.

Administrators can choose **Delete files** from a file or folder menu, or **Select items** to delete several. Files from local sources are permanently deleted, including everything in selected folders. Check the file count, folder count and size before confirming. This includes files outside the library in the selected folders. If anything changes, refresh and select the remaining items again. Files already deleted cannot be restored.

For ASMR.one and other online sources, confirming removes the selected entries from the library and leaves the originals on the website. Matching local files and folders are kept by default. To permanently delete them too, check **Also delete local files** before confirming. This includes files in selected download folders even if they were never added to the library. In a mixed selection, the checkbox applies only to downloads from online sources.

You can select online files again when importing the work. If the work is still in your library, refreshing local files can bring back files you kept. If checking or deleting fails, check the download folder and access permissions, then try again.

## Connecting ASMR.one and DLsite

With default source settings and metadata fetching enabled, Ruri fills in work details and artwork after you add a work from either built-in source or save a package to the built-in DLsite source. As needed, Ruri sends the product code and language to enabled metadata providers and requests images from image hosts. It sends no media files or site passwords to those providers. Library permissions apply to the results. Your files stay in the library if this fails. Check progress or retry in **Background tasks**.

Open the built-in source from **Home → Online sources** or find its card in **Folders**. Administrators, members and Android local library owners can choose **My favorites** on the ASMR.one card or open **ASMR.one · My favorites** from **My collections**. Public ASMR.one works are available without signing in to the site. Only server administrators and Android local library owners can open **My purchases** on DLsite and connect a DLsite account. Guests cannot connect either account.

- **Before signing in**, make sure you trust the Ruri server. You can sign in over HTTP on your local network. Use HTTPS outside it. Enter your ASMR.one username or your DLsite viviON ID (email or login ID) and the corresponding password. When you sign in, the current server forwards these credentials to the selected official site. An Android local library sends them directly from your phone. Ruri does not save site passwords.
- **After reopening the app or restarting the server**, you can keep using the site if both your Ruri and site sign-ins are still valid. When you connect from the web, Windows or Android, the server saves the site connection for your current Ruri session. An Android local library saves it only on that phone. Sign in separately on other devices or browsers. Migration packages exclude site connections. Ruri fetches the list again when you open **My purchases**.
- **If you can’t sign in to DLsite**, choose **Test connection** on the DLsite source card or sign-in screen. Ruri checks only the public DLsite sign-in page. It sends no account details or password and leaves your sign-in status unchanged. A successful test confirms access to the page. DLsite still checks your purchase when you access a work. If access is denied, check the source proxy or try opening the sign-in page on the official site.
- **If DLsite asks you to verify you’re human**, continue on its official website in a browser. Ruri can’t complete that step or use your browser’s sign-in session.
- **Opening or refreshing a list** requests lists, work details and covers from the site. DLsite and ASMR.one each have their own Smart routing setting. ASMR.one audio uses the usual network settings.
- **To configure a proxy**, open the source card’s menu and choose **Set proxy for this source**. ASMR.one uses the built-in source’s proxy. DLsite uses the proxy you set on its card. Leave it blank to use the proxy for fetching work details. Disconnect and sign in again after changing the proxy.
- **Added a work but can’t play it?** If the proxy connection failed, ask your administrator for help. Server administrators and Android local library owners can check the source proxy in **Folders** and the system proxy on the host, then select **Retry** in the player. Smart routing does not cover ASMR.one audio. ASMRMoon first gets a playback link from its main site. The DLsite sign-in page may open even when the playback service is unreachable.
- **Disconnect** clears the saved connection to that site for this Ruri session. Streaming and downloads may stop. Site favorites and imported files are kept. If you sign out of Ruri or your session expires or is revoked, the server clears all site connections for that session. If the site signs you out, sign in again. If it requires extra verification, complete it on the official site and retry in Ruri.

### Viewing ASMR.one favorites and managing playlists

**My favorites** shows works that the connected account has marked as favorites on the ASMR.one website. This view is read-only and does not automatically add works to your library. Add or remove favorites on ASMR.one, then refresh in Ruri. If a work is missing, check that you are using the same account in both places.

1. Open **Playlists** and choose **Liked**, **Marked** or a custom playlist. Create new playlists on ASMR.one, then refresh in Ruri.
2. Select the list button beside a work or choose **Manage ASMR.one playlists** in its details. Check a playlist to add the work or uncheck it to remove the work. You can edit only your own playlists.
3. Check who can see the playlist before confirming. The options are **Only you**, **Anyone with the link** and **Public**. When you confirm, Ruri sends the work ID, playlist ID and requested change to ASMR.one. Only the selected playlist changes. Your website favorites, Ruri collections, ratings and listening history stay unchanged. Editing is unavailable if visibility is unknown. If visibility changes or the outcome is unclear, refresh and check before trying again.

### Streaming DLsite Play purchases

**My purchases** and your site connection are private to your current session. Search by title, circle or work ID. A text search may request details for additional work IDs from DLsite. The list only includes works returned by DLsite Play and may omit some orders.

1. Select a work to view its tracks. When you open the details or confirm a selection, Ruri sends the work ID to DLsite to verify your purchase and get the list of available files. To see an existing copy, choose **Open library work** and select a copy if several match. On the library page for a work from the built-in DLsite source, choose **DLsite · My purchases** to search by its ID.
2. All files are selected the first time. Choose tracks and any VTT subtitles by folder, extension or individual file. Choose **Add to media library** to add them without downloading the package. You can add more files later. Clearing a checkbox leaves previously added files in place. If the files have changed, refresh and review your choices.
3. Select 1 to 5,000 audio tracks and choose **Add and play** to play just those tracks in folder order. To play a single track, choose its play icon and confirm **Add and play this track**. This adds only the track and any matching VTT subtitles in the same folder. If playback fails after import, open the work in your library and try again.

**Who can see and play these files**

Anyone with access to the server library can see the selected folders, file names and work details. To stream or read online subtitles, Ruri checks the work ID and your purchase with DLsite and requests the playback-optimized file or subtitles as needed. Each listener must connect their own DLsite account that owns the work. Members and guests cannot use an administrator’s connection. Ask an administrator to download the package for local playback.

### Downloading DLsite Play purchases

1. In **My purchases**, choose **Download package** or the download icon beside a work. You can also choose **Download package** in the work details. The package includes the original files supplied by DLsite regardless of which tracks you selected for streaming. You can try downloading even if no tracks are available to stream. If a supported package is unavailable, check the official site.
2. The built-in DLsite source is the default destination. The Android local library uses app storage on your phone. Server administrators can also use **Choose another local source**, select an existing folder in an enabled local source, then choose **Download and import**. Earlier tasks keep their original local destinations. Existing files stay where they are.
3. When you confirm, Ruri checks your purchase with DLsite and requests the original package for the selected work ID. Ruri extracts and imports the files without overwriting existing files. Check progress in **Download tasks** on the DLsite card or under **Background tasks → DLsite downloads**. When finished, choose **Open work** or check the destination folder if no button appears.

**Who can see your downloads**

All server administrators can manage the selected downloads, destinations and retained packages. Check library access before downloading. Imported local files follow existing permissions, including guest access and WebDAV where enabled. The DLsite source plays a local file first when its path matches. Downloaded files remain playable after you disconnect from DLsite.

**Resuming and clearing tasks**

Pause or cancel a download in progress. After an interruption or restart, choose **Continue** or **Retry**. If prompted, sign in with the account you used to buy the work. Ruri resumes a partial transfer only when it can verify the same version and downloaded portion within the same connection. After the server or local library restarts, incomplete packages download from the beginning. If organizing fails after the files have moved, retrying only updates the library. If the upload area is busy, wait and retry. For a password-protected package on the server, use **Upload and import** to extract it manually. For an Android local library, download and extract the package on a computer, then add the files to your phone.

Once the task stops, choose **Clear record** to remove its record and temporary files. On a server, this clears the record for all administrators. Complete packages in the server upload area and imported files are kept. An Android local library automatically removes the temporary package after moving the files.

## Finding works and choosing versions

To find a track on a phone, open the work and tap **Search and filter** under **Included content**. Choose a file type or enter part of a filename and press Search on the keyboard. Clearing the search keeps the file type.

On a phone, tap the search icon in the top bar. On a wider screen, use the conditions button in the search box. Choose **Audio works** or **ASMR**, then all fields or titles only. Searching replaces the current filters. Cancel to keep them or adjust them on the results page.

Open People and tags from the library. Select an initial to browse names across the library. Use Combine filters to select people and circles together; tap a tag once to include it and again to exclude it. Results show each included and excluded tag separately. Select a condition’s cross to remove only that item and keep the others. After removing the last tag, you can continue browsing with the remaining credit or other conditions. In the library, sort by release date or filter by writer and composer. Open a work to browse its subtitles or documents separately. For staff filters, choose a production role and select a name from the existing suggestions, or enter a name that is not listed. Results keep the role and name together as one condition, such as “Voice actor: 藤村莉央”. Removing it clears both while keeping the other conditions.

Open Tags and select the details languages to browse. Simplified Chinese, Traditional Chinese, Japanese, English, and Unknown language are selected when you open the page. Select a tag to see works with that tag in the selected languages. Each work counts once per tag.

In directories and a work’s Included content, click audio or video to play it, or click an image, text, subtitle or PDF to open it. Work files support directory and flat views, search, format filtering, sorting and selection. Use Select items for batch queue, playlist, collection or administrator delete actions.

Search titles, voice actors, circles, or RJ numbers. A partial number such as `RJ12` finds prefixes. After at least two characters, wait for suggestions; source and path distinguish duplicate copies. Enter or Search opens all results. Title-only search covers saved titles in all languages. Temporary library search and filters clear when leaving; work type, sorting, and view are retained.

Admins and members can select **All details** in the top bar, enter part of an original or translated filename, relative path or media title, then press Enter or select Search. Under **Files · All sources**, use the work, source and path to distinguish files with the same name. Work categories and filters apply only to work results. **Titles only** searches works only.

To search within a source or folder, open it in the directory browser and submit a search. Turn off **Include subfolders** to search just the current folder. Select a file to play or open it. Choose **Locate file** to jump to its page and highlight it. Use **Back to filtered results** for a folder search or the back button for a top bar search. Only imported or scanned files are searchable.

On a work card, select **All tags** to view all tags for the work. Find authors alongside voice actors.

Linked originals and translations share a library card. Open the work and select a language below its title. If your library has one copy, it opens immediately. If it has several, choose by source and folder, then select **Open selected copy**. Use **Switch source** for other copies of the same product.

Archived copies with the same product code share saved titles, descriptions, credits, tags and translations. Translated file and folder names carry over when their paths within the work match. Switching or removing a source leaves shared changes on the remaining copies. Files, playback groups and progress stay separate. Editions with different codes keep separate edits.

When an administrator saves a change, copies with matching or unedited fields update together. To resolve different edits, open **Edit work details → Compare copies**, select the values to keep, choose **Use selected values**, review and save. In **Edit translated name**, select another copy’s name and save. Clearing a name also clears identical translations on matching copies. Deleting an entire language affects only the current copy.

On the destination track, open **Edit subtitles** and select a source under **Copy subtitles or a script from another copy**. In the group editor, open **Choose a subtitle or draft** first. Candidates must match the path and media type, with compatible sizes and durations when known. Check the content and timing, select a subtitle or script, then choose **Copy as draft**. Adjust timing before saving for playback. The original stays intact.

If the connection drops while creating a subtitle draft, stay in the editor and choose **Retry** when reconnected. Continuing to edit also retries the save. If another device changed the draft, choose **Save as a new draft** to keep both versions.

In **Versions and formats**, you can choose an edition, source and playback format separately.

1. Selecting a copy keeps the window open. **Open now** marks the copy you are viewing. **Open selected copy** switches copies for this visit only.
2. Select **Set as preferred edition** to open the selected copy first on your next visit. Once you see **Preferred edition set**, close the window or open the copy. Only your account is affected. If the copy is unavailable, the library opens a playable copy first.
3. Select **Follow global preference again** to clear your choice. In **My library > Appearance and browsing preferences**, choose the original first or rank editions by language.
4. Under **Playback format**, choose a format available for the open copy, such as WAV or MP3. To change formats for a different copy, open it first.

**View all editions** also lists editions with product details only. **Details language** changes the text you see. Browsing another edition or setting a preference leaves playback unchanged. Exact-number searches, files and listening history still open your specific selection.

### Filter and inspect works in your library

Open the library filters to choose an age rating or a range of public ratings, current prices, sales counts or advertised durations. Enter durations in minutes. Both bounds are inclusive. Works with missing values are excluded from that range. Set the maximum price to zero to find free works. A card shows the selected edition’s known age rating and subtitle availability. One subtitled track is enough; a standalone TXT attachment does not count. Open the work for its advertised duration and the track count and known duration for the selected playback group and format.

## Fetching and editing work details

### Fetching from DLsite

With an active license, server administrators and Android local library owners can open **My library > Settings and management > Smart routing**. Check whether the page applies to the connected server or this device’s library. Turn on each site you need. Changes are saved immediately. DLsite covers the main site, sign-in, Play and images. ASMR.one covers the catalog, work details and account. Its audio uses the usual network settings. ASMRMoon is off by default. Enable it to try direct audio and video connections first, then the proxy if the connection fails. Upgrading preserves your DLsite and ASMR.one choices. Older servers show only the switches they support.

Ruri periodically sends preset domains for enabled sites to the external DNS services listed in settings to look up available addresses. Domains and results may be public. Lookups include no account details, work information or signed links.

- **Check connection** visits only the sites you enabled. It checks the DLsite main site, the public ASMR.one catalog and both ASMRMoon media hosts. Use **Test connection** on the ASMRMoon source card to check the main site. To test the DLsite sign-in page separately, go to **Folders → DLsite** and choose **Test connection**. These checks do not sign you in. Sign-in and playback may give different results.
- **Refresh status** reads the existing records without contacting either site. Under **Recent access results**, find the domain and check the time, connection method (**Direct** or **Via proxy**) and result of the last attempt. The IP address and any error status code from the website appear when available.
- If route updates fail for some domains, Ruri can still try existing addresses. **Site rejected request** means the site declined that attempt. Check your network and the source proxy, then retry manually. If Ruri shows a time for the next check, wait until then before choosing **Check connection** again.

Turning off Smart routing keeps saved information and earlier access records. **Recent changes** shows up to three entries. They remain when you refresh the page and clear when the server or local library restarts.

Use websites and proxies reachable over IPv4 when fetching work information.

Enable Fetch work details in work details fetching settings and test the DLsite connection. RJ-numbered audio works can receive titles, covers, and descriptions.

For a single work, open its menu and select **Choose fields to refresh → Update work details** to fill in missing details and cover art. The open work page refreshes when the task finishes. Choose **Fetch missing images** for images alone. If no image addresses are available, Ruri can use the product code to request them from enabled providers. When refreshing a folder, fetch images separately.

Refresh the details of a work to fill in voice actors, scriptwriters and tags. Some details may also be available for upcoming works and those no longer on sale. If a role is missing from the result, Ruri keeps its existing credits. An announcement date is never used as the release date.

### Refreshing a directory

Administrators can choose Refresh individual parts from a root folder card menu, the current folder menu, or a subfolder menu. The eight operations match those for a single work: cache-first or forced product details updates, missing or redownloaded images, missing or forced media information, rescanning files, and re-archiving. Existing scan and re-archive shortcuts remain available.

The scope includes the selected folder and all subfolders, regardless of list filters. Details and image operations process imported works only, once per work; changes also appear wherever that work belongs to another source. Forced details updates offer language and manual-edit handling choices. Image redownloads let you include sample images. If details are edited elsewhere while overwriting, that part stops so newer edits are not lost; review the task results and retry if needed.

Use Background tasks to follow progress, cancel, or open child tasks to retry failed items. Choose one operation at a time; enabled source automation continues independently. Compatible sources support details, images and re-archiving. To update downloaded files and their local media information, choose **Refresh local files** on the source.

When product details or images run out of retries, open Background tasks and choose Retry failed items. You can also choose Force refresh product details or Redownload images from the work menu. Previously retrieved details and images remain usable.

### Viewing, editing, and refreshing languages

New installations fetch Simplified Chinese and Japanese by default. Enable Traditional Chinese or English in work details fetching settings if available from the source.

- When a work has details in multiple languages, use **Details language** at the top of the work page to switch its title, description, credits, tags, and price. Choose **Follow account** to use your account’s preference again. Long or illustrated introductions show an opening preview; choose **Show full introduction** to view the complete text, inline images, and listed tracks.
- To edit text for a language, select that language in **Edit work details** before saving. **Description** edits the full introduction in one text box; when inline images or a listed track table exist, keep **Keep introduction images and track list** turned on or turn it off before saving to remove them.
- Administrators can choose **Set language for all unknown details** at the top of Edit work details. This assigns the whole unknown record to one language. If the target exists, Merge keeps its existing content and fills gaps; Overwrite replaces the full target-language record. Protected details require a second confirmation before continuing, or you can cancel. Protection remains after assignment, and you can edit or unlock the fields in the target language.
- To update one language, choose Refresh individual parts → Force refresh product details and choose languages for this run. Other languages stay intact. Retry failed items from task results.
- Fill missing images, download images again, extract media information, scan, or re-archive from the same refresh menu.

Select and copy titles, paths, details, and messages with Ctrl+C (Command+C on macOS); long-press text on mobile.

## AI translation

An administrator with an active server license can translate in a server library. The Android local library uses the phone's license. In **AI configuration → Text translation**, choose a default model and add alternatives if needed. Work details, transcripts and names share this selection. Choose a configured alternative for one run; failures never switch models automatically.

For a compatible HY-MT model, open **Text translation → Call limits and requirements** and choose **HY-MT structured translation** for that model.

On a server, choose the built-in or external AI service. Each mode keeps its model choices. Enter an external AI service address that Ruri can reach, using HTTP or HTTPS, and its access token, then choose **Test and save**. If an update asks you to confirm the connection again, complete this step first. Saved addresses, choices and existing texts are kept. If asked to update Ruri or the AI service, update the indicated application and retry.

In the Android local library, add a provider, enter its key, fetch and test models, save, then select the model in **Text translation**. When connected to a server, open **Manage built-in AI service** as an administrator. The Android local library uses **Manage local AI service**. Tests may consume provider credits. If the desired model is not listed, enter the model ID supplied by the provider. An empty alias uses the model name.

Each provider can use the system proxy, connect directly, or use a custom proxy. Enter an address reachable from the AI service device. Saved proxy addresses, including usernames and passwords, are visible to the administrator. For a server library, `127.0.0.1` means the server. Model discovery and tests use the current proxy draft. If a model requires Responses, choose **Retry with Responses**, then save a successful test.

In **AI configuration → Translation glossary**, enter terms in at least two languages and optional usage notes. **Use in translation** starts selected; clear it to keep an entry without using it. The glossary includes built-in audio/ASMR terms; choose **Add missing built-in terms** to add any newer built-in entries without overwriting your edits, disabled entries, or prior deletions.

**Export CSV** saves the four languages, notes and enabled state. Use it as a template, save as UTF-8 CSV, then **Import CSV**, review and confirm. Exact duplicates of terms, notes and enabled state are skipped by default. Existing rows are kept; the limit is 256 entries.

**Send matching terms** starts selected in translation dialogs. Start without opening the preview, or expand **View batches and terms** to inspect each batch's text and matching terms. Select or clear terms for this run, including temporarily enabling a disabled entry. These choices do not change the saved table. Each batch sends up to 24 matching terms; entries beyond its limit are marked as not sent. Overlapping terms and different meanings remain available for the model to interpret using their notes. Review the translation before saving.

When translating work details, expand **View batches and terms** to check the text before sending it. 〔…〕 marks a link or name that stays out of that segment and is restored after translation. If you select credits for translation, the model receives the names with detected links removed.

When you start, the selected source text, enabled instructions for this run and selected matching terms are sent to the chosen AI service and stored while waiting. For an online model, the AI service sends them to the provider when processing begins, which may incur charges. Only the calling application can retrieve its own results. The AI service administrator can manage requests and inspect failure details retained by its settings. Previewing does not start model translation.

As an administrator, open **Translate work** from the work menu, choose the target language and start. Ruri fills missing titles, descriptions, tags and series names. Credits and existing translations are preserved. Select file and folder display names to translate both in one go. You can also translate individual fields or the whole record from **Edit work details**.

Use **More options** to choose fields, a model, glossary terms, instructions or **Review before saving**. Replacing existing translations requires review. Automatic additions are unlocked. To undo, open **Translate work**, select the same language and choose **View or undo recent translations**, or open the task in background tasks. Undo preserves later edits and is available until the record expires or is deleted.

After starting, choose **Run in background**. Reopen translation from the work or **Background tasks** to see progress, waiting or pause reasons, and child requests. Closing the dialog does not cancel work. **Prioritize remaining translation** moves the unfinished part ahead after the current request finishes. When several tasks are prioritized, the last selected task goes first. Canceling stops the remaining work; saved results are kept.

Cancel a work or name translation in **Background tasks** to stop Ruri from submitting more text. If the AI service does not confirm cancellation, it may still process text already sent. Check progress before retrying to avoid duplicate submissions.

Waiting requests return to the queue after an AI service restart. Requests that were processing may be interrupted and need a manual retry. Return later after a temporary network failure. If a request is missing, its result was cleared, or processing was interrupted, review any existing results before starting again. Ruri does not automatically create another paid attempt. Each work can retain one running or unreviewed details translation.

When reviewing, in **Confirm translation**, compare and edit each result, select the parts to keep, then **Confirm save and protect**. Expand existing target text for comparison. Usable parts can be saved despite other failures. Problem parts start unselected; edit and select them if appropriate. Unselected parts keep the existing translation or the source when none exists. Choose **Review later**, or discard the result before starting over. **Model call details** beside a failure can help you decide whether to change the model or instructions.

Administrators can also choose Translate script from work details, select an audio or video file, then choose existing subtitles or a draft in Edit subtitles. Create or import manual content there, then choose translation in the editor and review its target language and sending notice.

In the subtitle editor, select the lines you want and choose **Translate / view translations**. Leave all lines unchecked to work on the entire draft. Choose a target language and check the count. By default, only missing translations and entries marked for review are included. Locked entries are skipped. Choose **Retranslate existing translations** to replace existing text. You can check matching terms in the batch preview. **Start translation** sends the source text to translate and the selected matching terms to the chosen AI service. Online model providers also receive this content and may charge for the request.

**Results** opens after submission. Check the target language and text, then choose **Accept these translations**. The original text and timing stay intact. If progress stops updating, choose **Reload**. You can resume an unfinished translation or accept only complete entries. After accepting, use **New translation** for the rest. Results from older draft revisions are read-only. You can export translated or bilingual subtitles.

### Live subtitles

Administrators can open **AI settings → Manage speech profiles**, select a speech model, input language and subtitle language, then add the profile and save. For an external AI service, manage profiles there and refresh the list in Ruri. Use `JA → ZH` with a model that produces Chinese directly from Japanese speech. Choose `AUTO` to let the model detect the spoken language. Select the language the model actually produces. This setting does not translate text.

Administrators and members can open **Player settings → Live subtitles**, turn on **Generate while listening**, choose a profile with Chinese or Japanese output and save. The setting stays on across queues. Guests can use existing subtitles only.

- **Wait for subtitles** waits for the current passage before playing, including after seeking. If playback stops after a failure, press **Play** to retry. For an unreliable remote source, download the file to the library first. **Play audio first** starts immediately and shows subtitles at the current position as they become available.
- Ruri uses available or manually selected subtitles. Selecting a track during playback hides generated lines. Ruri skips recognition when an explicit audio track language conflicts with the chosen input. An unlabeled track uses the selected profile. Ruri never switches profiles automatically.
- When the entire recording is covered and contains lines, Ruri adds shared subtitles unless the file already has its own subtitles in that language. Skipped sections stay unfinished until you play them. Clips use the corresponding part of the original subtitles when available. Live results for clips are temporary.
- ASMR.one audio can stay online. Once subtitles are saved, replay the same track on its own or as part of the work in the same library to use them again.
- In server mode, Ruri processes the server file even when your phone plays a local copy. Different versions can cause timing differences. A device library uses its own AI settings. External services or online speech providers receive the necessary audio during generation. Sent audio cannot be recalled.

### Background subtitle generation

Administrators can choose **Generate subtitles** from a file menu, selected files or a work. Works use the current playback group and format. The speech profile determines the draft language. Under **Translate captions to**, choose **Keep model output** or a translation language. You can include the original alongside a translation. Later runs reuse the most recent translation and bilingual choices in your task history.

Check the file list and processing destination, then choose **Start generation**. Ruri skips matching subtitles and can translate existing timed text or a complete recognition draft without uploading audio for recognition. Other files need recognition. Configure a default translation model before requesting translation. External AI services receive the necessary audio or subtitle text and context. Online providers also receive the relevant audio segments or text and may charge for processing. Sent data cannot be recalled.

With multiple files, Ruri may transcribe several tracks before translating. Check each file’s progress in Background tasks. The selected AI service temporarily stores audio for previews and retries. It normally clears the audio 10 minutes after splitting or transcribing each track, or sooner if you stop the track. Keep the original files available so Ruri can read them again.

If you edited a full transcript, open the latest edited draft under the file. Check the opening lines and select **Use these subtitles**. Ruri works on a copy and skips recognition. For simplified or traditional Chinese, select **Check existing Chinese subtitles** to review a track with no script specified. Keeping it preserves both the text and the original language label.

For a job with multiple drafts, open the subtitle job in **Background tasks** and select **Translate drafts**. Choose the drafts, verify the target language, model and service, then select **Start translation**. The selected service receives only unlocked lines needing translation and adjacent context from your selection. An online model provider also receives that text. Once submitted, work continues after you close the page. **Retry submissions** covers only drafts that were not accepted. Use **Translate / view translations** for each file to check progress, stop or resume. Look under **Needs attention** for incomplete translations or results awaiting review. Review and apply the translations, then save the subtitles for playback.

Ruri saves new SRT subtitles for everyone who can play the file. Review existing targets and possible conversion losses before confirming. **More settings** lets you disable automatic saving or reuse, change models or split and preview first. Close the window and follow progress in Background tasks. If translation or saving fails, retry that step without repeating recognition.

Choose Generate subtitles from the original file or work menu for audio and video from ASMR.one and compatible sources. You do not need to download the media first or add another local source. Ruri uses a complete download when available. If online reading fails, retry from Background tasks.

Choose a default speech profile and voice detection settings for the built-in service and each external service in **AI settings**. You can override these for a background job. Live subtitles use the default detection settings. If a model is unavailable, install it or choose another.

Closing the window keeps the task running. Reopen the active task from the same file or work, or use **Background tasks**. Segments are available to inspect, audition and select before the whole task finishes. Each row represents the audio actually used for recognition. Expand it to see the original ranges that were combined, and listen to either the recognition input or an original range.

Choose **Split & preview only** to inspect the audio before recognizing it; this also works with speech detection off. Once splitting finishes, adjust ranges, merge adjacent segments, split them, add missed ranges, or skip and restore segments. Changed ranges mark old text as needing recognition; other results remain. Retry only selected failed or interrupted segments, or recognize successful ones again with your chosen model. Stop a running segment before changing it.

Save the available results as an independent incomplete draft before the task finishes. You can edit it immediately; later recognition and retries do not overwrite that copy. Completion creates a separate complete draft.

Open your subtitle task in **Background tasks**. Choose **Stop and keep progress** to resume within 48 hours. To keep recognized text longer, save it as a draft.

Choose **Discard and clean up** when you no longer need the progress, or **Clean up task** for a completed task. Confirming stops unfinished work and removes the task record, segments, recognition results and temporary audio for all tracks in this task. You cannot resume it. Original media, saved drafts including partial drafts, and published subtitles are kept.

**Clean up ended** and automatic cleanup 48 hours after a task ends also remove these temporary files and results. For remote AI tasks, Ruri sends the library and task IDs to the original service to request deletion. Audio is not uploaded again. If you see **Cleanup incomplete**, check that the original service is online and up to date, then select **Retry cleanup**.

For an older draft without a known language, select the language of the text before saving or translating.

Open finished drafts in **Background tasks**, or select several drafts to request translation. You can retry unfinished files and keep working on the drafts that are ready. Review the original or translated text before saving it as a subtitle. Ruri first tries to save beside the media. If the folder cannot be written to, Ruri stores the subtitle in the library so you can select it during playback of that file. If a folder selected through Android’s folder picker already has a subtitle with that name, Ruri keeps the original file and saves your new subtitle in the library. With an external AI service, Ruri sends the audio to that AI service when generation starts and sends the text when you request translation.

Choose **Translate names in bulk** in the folder menu. Check the language and scope and start. Folders include indexed descendants. A work includes only its own files and folders. Ruri skips numbers, common format labels, existing translations and unchanged results. Only display names change. Undo additions in the results or background tasks. If you chose to review, edit the results and apply selected names. Single names still require saving.

Use the original/translated names button to change display mode. Missing translations fall back to original names. Use **Edit translated name** to edit or clear a name. Physical file names and paths stay unchanged.

For online recognition, open AI service management in **AI settings**, add an OpenAI or compatible provider with its address and key, then add a model with **Speech recognition** as its purpose. Fetch the model list or enter the model ID from your provider. Choose timed subtitles or text as the result format; text uses each short input segment as one subtitle cue. Testing sends one second of synthetic audio, without using library media. Save and add the model and language pair in **Manage speech profiles**; no local recognition download is required. Starting, retrying, or switching to online recognition sends the selected segments to the named provider and may incur charges. Splitting alone does not upload audio to the recognition provider. Stopping cannot recall audio already sent.

As an administrator, open **Manage AI service** (**Manage built-in AI service** on the web) in **AI settings**, then **Local models**. Open the separate text translation, speech recognition or voice detection page, then choose a model. Linux and Windows offer Hy-MT3 1.8B and 7B in Q4_K_M. Android ARM64 offers Hy-MT2 1.8B 1.25Bit (at least 2 GiB of available memory recommended) for offline translation without sending your text outside the device. Other Android architectures do not support this model; audio model descriptions explain suitable audio and draft languages. Before installing, check download size and recommended memory for CPU or GPU inference. Automatic installation supports Linux and Windows x86-64/ARM64. Android offers only models marked as supported on the current device. After installation, select it as the default or an alternative model in Text translation. Online providers or external AI services remain available.

Windows x64, Linux x64/ARM64 and Android ARM64 support Whisper base Q5, Whisper Turbo Q5, Silero VAD, ASMR VAD and FireRedVAD. Try ASMR VAD for quiet Japanese speech and whispers. Silero VAD works well for ordinary dialogue and devices with limited memory. Choose FireRedVAD for a small model that keeps brief pauses within a sentence. Local recognition and speech detection run on the device hosting the models. Audio is never sent to the model download site.

The installation page shows whether models run on the phone or server. Ruri checks free space and tests the runtime before downloading model files. It may fetch required components first. If available memory is low, close other apps or choose a smaller model. Models are ready to use after the download and file check. Choose **Test model** to try one on its current device. If the CPU or GPU queue has pending or running requests, wait until it is idle and try again. Resuming installation reuses verified files. Voice detection only locates speech. To create subtitles, select a ready speech recognition model.

Choose ChickenRice v2 Q4 to generate Chinese subtitles directly from Japanese audio. No dedicated GPU or text translation model is required. For Japanese subtitles, try Whisper base Q5. Android ARM64 also offers Whisper JA 51M Q4 for quick drafts and JA 760M Q4. The first JA 51M download is about 45 MB. Check the [author’s terms](https://huggingface.co/efwkjn/whisper-ja-51M) before use. Whisper Turbo Q5 can transcribe Chinese, Japanese and English.

Expand **Deprecated** to find Kotoba Q5, the NVIDIA-only Windows versions of ChickenRice v2 and Whisper Turbo (including the timing adjustment version), and both Hy-MT3 Q8 models. Maintenance has ended. You can still use, download, repair or remove these models. Updates preserve installed models and saved choices.

During downloads, check downloaded/total bytes, percentage, speed per second and the actual proxy address. Direct connections are labeled, and proxy credentials are hidden. Choose **Stop**, then **Continue download and installation** later to reuse downloaded data. If a download fails, check the network or proxy as prompted and continue. After stopping an incomplete installation, choose **Clear download cache** to free space. Starting again will download cleared content again; other models and installed shared components are preserved. Installed models can be uninstalled.

In **Local models**, open **Model download proxy**, choose the system proxy, a direct connection, or a custom proxy, then save. For a custom proxy, enter an HTTP, HTTPS, or SOCKS5 address reachable from the AI service device. The system proxy is the default; for a server library, `127.0.0.1` means the server. This setting applies to model and runtime downloads; provider connections keep their own proxy settings. Saved proxy credentials are hidden; leave the address blank to keep it. Start installation after saving. For a download already in progress, stop it and continue installation to change connections.

Open **View download sites** before installing, repairing or switching GPUs. When several sites offer the same file, Ruri compares speeds or reuses a recent fast site. If the transfer stays slow or stops, Ruri tries another available site. During a download you can check the current site and speed. Components hosted on GitHub come only from the official release page or API. Sites used for speed checks and downloads receive public file requests and your IP address. They do not receive audio, subtitles or text for translation.

On Windows and Linux x64, Whisper, ChickenRice Q4 and Hy-MT3 support Vulkan. Hy-MT3 also supports Vulkan on ARM64 versions of both systems. After installation, select a GPU for each model, including AMD GPUs. Integrated GPUs require manual selection. Only successful tests change your saved device. If a GPU is missing, update the graphics driver on the device running the AI service and choose **Scan for GPUs again**. Docker containers need access to the GPU and driver. Hy-MT3 on Windows x64 also offers NVIDIA CUDA.

To cancel pending requests, open **Local model status** and choose **Clear queue** for CPU, GPU or Online. Confirm to cancel requests from all users still waiting in that queue. Each requester can see the reason and retry. Running requests, saved results and other queues are unaffected.

In the Android device library, open **AI configuration → Built-in AI service → Manage local AI service**. **Local model status** shows the current model, memory use, speech detection and waiting tasks. When the model is idle, choose **Stop and release** to free memory without uninstalling it. If a model is loading or processing a request, confirm the interruption first. Stopping also stops speech detection and pauses the local queue. Choose **Resume processing** to continue waiting tasks. Restart interrupted tasks separately. Online requests continue.

When connected to a server, administrators can open **Manage built-in AI service** to check its CPU and GPU queues. **Pause queue** holds later tasks. **Stop current task** interrupts processing and releases the model. **Resume processing** continues waiting tasks. Stopping CPU processing also stops speech detection. The other device and online requests continue.

**Release after 10 minutes idle** is on by default and applies only when no local requests are waiting or processing. The next translation loads the model again. For a slow model, increase **Request timeout (seconds)** in AI service management and retry. Waiting in a queue does not consume the processing timeout.

Request record management defaults to **Clear retrieved records**. **Clear all finished records** needs an additional confirmation because it also deletes uncollected results, which may require starting those translations again. Waiting or running requests, models, media and cumulative usage are kept.

Open **Model usage and call history** to view totals, filter details by UTC date and change the retention limit. The default is the latest 1,000 calls. Successful calls retain summaries; failures or partial failures may retain the request, response and validation details according to settings. Administrators can view, copy or export them. Details may contain source text, so check the recipient before sharing. Old details may expire with history or storage cleanup.

To share the built-in AI service on your LAN, open **AI configuration → Share AI service**, enable the service, and create a separate token for each application. Valid tokens can use all currently available text, speech recognition, and voice detection models on the built-in AI service, and newly added or installed models become available automatically. You can also enable the service before adding or installing models. On another Ruri, enter the copied server address and token under **AI configuration → External AI service** and select **Test and save** to choose models for translation or subtitle generation. If another application asks for an API base URL, expand **Connect other clients** for the address format. Turn off sharing or revoke tokens at any time; waiting calls are checked again before execution. Online calls share online capacity. Local models process in order on their selected device; CPU and GPU can work at the same time.

## Collections and playlists

**My collections** opens on **Custom**. Switch to **Smart discovery** for automatically grouped works. The first time you add something to a collection or playlist, enter a name and save.

Add a whole work to an existing or new collection from its menu. Browse collection cover cards or a list just like the library, then open details and files. References show current work details after updates.

Individual audio/video files and clips appear under **Sound drawer**. Search, filter, sort or switch between list and grid, then click a file to play it. Use **Select items** to choose across pages and play, queue or add the selection to another playlist or collection. Custom collections support removing selected items, including unavailable files.

Smart discovery uses works and Sound drawer too, and updates with your library. Save as collection makes an editable collection using the currently included scope, while referenced works continue to update. If only part of the content was included, only that part is saved.

Playlists retain exact tracks, clip ranges, duplicates, and order. Save as playlist preserves the queue; adding to a collection gathers works and individual media. Old custom collections become playlists during upgrade, splitting long lists in order. Works without saved tracks expand using their contents at upgrade time. Unrecoverable entries show a note; temporarily missing saved files show as unavailable.

Open a playlist and select **Play all** to start at the beginning. Tap an audio or video item to start there and continue through the full list in order; earlier items remain available with **Previous**. Open **More playback options** to shuffle the full list or add it to the queue. After searching, you can also play only the results. Tapping a search result still plays the full list from that item.

Open a playlist, choose **Rename playlist**, enter a new name and save. Drag tracks or groups to change their order, or use **Move up** and **Move down** in a track’s menu. Each completed action is saved automatically. Track menus offer playback and removal; **Select items** lets you remove several entries, including unavailable tracks. You can also remove a selection from the current queue.

Use the arrow on a group’s header to expand or collapse its tracks. The group’s menu can play it or remove the whole group from the playlist, including unavailable tracks. Duplicate tracks elsewhere and other groups remain. Renaming, reordering and removing entries leave the current queue and original media files unchanged. Retry a failed save; if the playlist has changed elsewhere, refresh and check it before trying again.

## Playback and resuming

Use the work and track titles in **Listening history** to find a track. Select it to resume from your last position or play from the start if you finished it.

Open **Current playback queue** and drag a track by its left handle or move it up or down in its menu. Drag the handle beside a group title to move the entire group. Choose **Save as playlist**, enter a name and save. Select **View** in the confirmation to open the new playlist.

Playback order, repeat mode, and shuffle are saved separately for your account on this device. Clearing or replacing the queue keeps these choices, as does signing out and signing back into the same account. Web, Windows, and Android automatically save this device’s queue, track order, current item, and position. Reopening restores playback paused; press Play to continue. Signing out clears the local queue recovery record without affecting playlists or showing the queue to another account. A temporary loss of connection keeps your queue intact. If your saved queue is damaged, Ruri clears it when you reopen the player. Choose a track to start again. Your saved playlists and playback settings stay intact.

Audio and video use matching subtitles in their own folder first. Otherwise, Ruri chooses the first matching subtitle in a stable order from other folders in the same work and source. Subtitles can be kept in a separate folder; scan and archive the files first. Use the transcript subtitle menu to switch candidates, including when local subtitles are available. Your manual subtitle selection or Off choice is saved to your account for that file and restored when you play it again. Automatic choices do not replace saved choices. If a saved subtitle is unavailable, playback falls back to the first available candidate while retaining your choice. Guest choices are not saved to an account; offline playback keeps using the choices on your phone. Subtitles retain their original timing; adjust transcript timing if needed. Editing a shared subtitle saves a new file beside the current media without changing the original in another folder.

Click an audio or video file to play it. **Play now** replaces the queue; **Play next** inserts after the current item; **Add to queue** appends at the end. An empty queue starts playing immediately. Choose the work’s playback group and format before playing, or use Listening history to resume.

Audio pages, bottom controls, transcript windows, and local playback have Back 10 seconds and Forward 10 seconds. Seeking while paused stays paused. Wait if duration is unknown or media is loading. Drag the progress bar to see target time and available previews; Playback options select subtitles, tracks, and chapters. Extract media information if tracks/chapters are missing.

Ruri skips missing, damaged or unsupported tracks and keeps them in their original queue positions. If none of the tracks play, tap **Retry** or choose another playlist.

On Android, if three tracks in a row fail to decode for the same reason, playback stops on the third track. Tap **Retry**, or change the output format in **Player settings** and tap **Play**.

If the connection drops while streaming audio or video from your server, Ruri tries to reconnect and resume where you left off. You can tap the play button to pause while it shows a loading indicator. Playback will stay paused when the connection returns. If playback stops, check your connection. Tap **Retry** beside the message or the circular arrow in place of the play button to continue without switching tracks.

Tap a work name on the player page to open its details; returning keeps the current queue. Screen readers announce the current time and total duration on the progress bar.

While dragging an audio progress bar, the time beside it shows the target position. Release to seek. Changing tracks or starting a load cancels an unfinished drag. Tap the volume button to view and adjust the percentage.

Open **Sound** on the player. **Standard Stereo** lets you swap left and right and adjust their balance; tap **Center** to reset the balance. When wearing one earbud, choose **Merge Channels**, then **Left Ear**, **Right Ear**, or **Both ears, same sound** to keep the content from both sides. **Single Channel** keeps only the left or right content and sends it to your chosen earbud or both ears. Left and right refer to the sound before swapping. Balance is unavailable for one-ear output and is restored when you return to both ears. **Reset Sound** restores these settings.

Open **Sleep Mode** with the moon button. Enabling it automatically softens sudden loud sounds without boosting quiet passages. Select **Keep playing** to listen without a timer. Choosing 15 minutes, 30 minutes, 1 hour or **After current track** also turns on Sleep Mode. **Longer / Custom…** offers 2, 4, or 8 hours and custom times from 1 minute to 24 hours. The panel shows the remaining time and expected stop time. Pausing or buffering does not extend a duration timer. Sound fades during approximately the last 30 seconds, then playback pauses without changing your chosen volume. Stopping after the current track takes priority over repeat; an unknown-length track pauses when it ends.

**Turn Off Timer** removes only the stop schedule and keeps loud-sound reduction enabled. **Exit Sleep Mode** turns off both. Your channel settings remain after exiting or a scheduled stop so you can resume listening. Sound and sleep settings last for the current playback session, including Android background playback, and reset after signing out or starting a new app session. They also work with **Original Format**, leave media files unchanged, and do not automatically enable **Volume Normalization**.

Timed transcripts show the current line. In portrait, the full transcript gives more room to reading and uses compact cover and track information. Drag its horizontal handle to resize, or tap to switch between the current line and the full transcript. Volume and queue buttons are beside the track information or in the bottom controls. In landscape, drag the vertical handle to resize or tap to hide. On larger web windows, audio opens a transcript window at the lower right. Drag its top handle to resize, tap to hide, and reopen using Transcripts & subtitles in bottom controls. It stays open while browsing; adjust timing there or open the full player with cover and transcript.

The transcript list follows the app theme and enlarges and highlights the current line. Scroll to read other lines; manual browsing pauses following, and Return to current line resumes it. Open Floating subtitle settings to choose Ruri Violet, Crisp White, or Warm Gold. The choice applies only to floating subtitles for the current account on this device. To cover less of your screen, turn off Show next line in floating captions in the same menu.

Windows and Android floating subtitles show their background, border and controls only during interaction. When the controls hide, only the subtitles remain. Text is pale purple, white or warm gold with dark outlines. Browser floating windows retain a reading background.

In the Windows desktop app, open floating subtitles from the transcript panel. They remain visible when you switch apps, minimize Ruri, or hide its main window in the system tray. Drag the top to move them, drag either side to change the width, and use the wheel or scrollbar to read long lines. Locking lets mouse clicks pass through to the app below; unlock from the player’s transcript toolbar or the system tray, or close floating subtitles from the tray. Subtitles hide during audio without subtitles and return for the next audio with subtitles. Signing out, turning on privacy mode, or exiting Ruri closes them. Supported browsers can show subtitles in a separate floating window, which closes when its source page closes. When Windows subtitles are unlocked, move the pointer into their area to show the background and controls; move it away to leave only the subtitles.

On Android, open a timed transcript and choose Floating subtitles. On first use, allow Ruri to display over other apps, return, and press the button again. Subtitles remain visible inside Ruri and over other apps. They hide while the device is locked and return after unlocking. The current line is larger than the next line. Scroll within the text to read long lines, and drag the top handle to move the window. Tap the subtitles to restore the background and controls. After three seconds without interaction, both hide and only the subtitles remain. To close the subtitles, reveal the controls and tap ×.

In Floating subtitle settings, preview text sizes from 60% to 200%. Settings apply to floating subtitles for your account on this device. Restore defaults resets text size, colors and the next line. On Windows and Android, open the floating window to reset its position and width separately.

On Android, tap the subtitles to show the controls. The overlay hides while settings are open and returns when you dismiss them or switch apps. Drag the top handle to move the window. Drag either side of the text or use the width slider to resize it. Portrait and landscape layouts are saved separately. Pinch or tap A− and A+ to resize the text. On Windows, use A− and A+ or hold Ctrl and scroll the mouse wheel.

Select the lock to interact with the app underneath. Long lines scroll with playback while locked. The next line hides if space runs out. Unlock from the transcript toolbar or the player’s More menu. On Android, you can also tap the subtitle icon in the playback notification if your system shows it. Reopening the window clears the lock. Browser pop-outs support text resizing only, without click-through.

Full-screen video supports Space to pause/resume, arrow keys to seek, and Esc to leave on the web. On Android, tap for controls and double-tap either side to seek 10 seconds. Open Sleep Mode in the player before sleep.

Open **More actions → Import subtitles** on a work. Server administrators and Android local library owners can select one ZIP, LRC, SRT, VTT, ASS, SSA or TXT file up to 2 MiB. Extract encrypted archives first. When connected to a server, your current library receives the selected file for matching. You can also choose an existing upload. Anyone with access to the work can read the saved subtitles.

Check the language and track suggestions. A unique track number on both sides can match titles in different languages. Select a track to change it or search by filename or folder. Unmatched files are skipped. Preview the filenames and destinations. Subtitles are saved beside the audio, or in Ruri for read-only folders. Existing subtitles are skipped by default. Choose **Overwrite** for individual files or **Overwrite all** and adjust your choices. Replacing a shared file affects all tracks using it. Check the count and confirm. If a file changes, preview it again.

Under **Included content → Subtitles**, administrators can select **Edit subtitles** beside a file or in its preview. This list can include files from other groups. For a shared file, choose a track to listen to. Overwriting affects every track using the file. For an unmatched subtitle, select a track in the same work. Saving uses the track name and keeps the original file.

Select the playback group and format, then **Edit group subtitles**. Switch tracks in the list or use **Save & next**. Choose between subtitles and drafts when several are available. Switching tracks saves valid edits as drafts. Choose **Save group changes**, check the filenames and overwrite notices, and select the subtitles to use for playback. Skipped edits and failed saves remain in drafts. Resume on the same device to return to your last position.

Select a line to edit it. Press Ctrl+F to find text or jump to a line such as `#22` or a time such as `01:05`. Use Alt+↑ and Alt+↓ to move between lines and Alt+Enter to replay. Moving the boundary of two adjoining lines adjusts the end of one and the start of the next together. Locked lines stay in place.

Administrators can open **Edit subtitles** from a file or the player. Open existing subtitles, resume edits, create subtitles or import text. Valid edits are saved in the background. Choose **Save subtitles** for playback. Review overwrites or conversion losses before confirming. Ruri can store subtitles internally if the folder is unwritable. Original media is preserved.

Open **Timeline** on a cue to listen without selecting a recognition model. Short adjacent lines play together without changing the cues. Tap the waveform to seek. Pinch or scroll to zoom. Drag a block or its edges to move or trim a cue. Loop, adjust playback speed, fine-tune by 0.1 seconds or snap to nearby pauses. Shift all cues, checked cues or cues from this point on. To correct drift, set independent start and end offsets. Locked cues stay in place. Choose **Finish timing** to return.

To recognize one cue again, check its range and destination first. Each request covers up to 30 seconds. Compare the texts and choose **Apply** to replace the cue. Timing changes alone do not trigger translation.

Every draft requires a language (Japanese by default; drafts that already have a language keep it, and you can change it at any time). Creating, importing, editing, and saving subtitles manually does not require an AI license. Speech-recognition drafts open in the same editor, while AI translation still requires a license and confirmation before sending text.

Switch between original, translated and bilingual views. Use draft actions to preview, choose another format or export. Remote subtitles can be saved in the work download folder without downloading the audio first.

### Preparing media tools

Linux, Windows, Docker, and Android releases include FFmpeg/FFprobe for compatible transcoding, loudness normalization, previews, audio track selection, and embedded subtitles for supported local files. Availability depends on format and extracted information. Readable compatible-source videos also offer supported transcoding qualities. Keep Linux's `media-tools` beside the program and extract the complete archive.

Administrators can check availability under **Parsing tools**. To use your own FFmpeg and FFprobe, enter both executable paths, run the test, and save. Clear both paths and save to restore the built-in tools. Automatic download requires internet access and about 500 MB of free space on the server.

### Connecting another player or file manager

Create a WebDAV connection using `http://SERVER:PORT/dav/`, or `https://CERTIFICATE-SERVER-NAME:PORT/dav/`. Use your current Ruri account/password and do not append `/dav/` twice. For example `http://192.168.1.20:18080/dav/`, or `https://ruri.example.com/dav/` through Nginx. Use an account with access to the server.

Browse folders and play original files. WebDAV is read-only, with no upload, delete, rename, conversion, or third-party progress sync. Scan newly added files in Ruri before they appear. Playback formats depend on the other player.

In Windows Explorer, use This PC → Add a network location → custom location, enter the complete URL, and supply credentials. Pasting a URL in a browser/address bar does not create a network location.

Windows WebClient normally permits password authentication only over HTTPS. Repeated password prompts, network-name errors, or error 67 over HTTP may be this restriction. Use a client that supports HTTP WebDAV, or configure HTTPS with a trusted certificate and its matching name. Ignoring a browser warning does not establish Windows trust.

Only on a trusted home network, you may allow HTTP credentials. Confirm WebClient exists in `services.msc`, then run as administrator:

```powershell
New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\WebClient\Parameters' -Name BasicAuthLevel -PropertyType DWord -Value 2 -Force
Restart-Service WebClient
```

This affects Windows WebDAV connections system-wide. HTTP passwords are unencrypted, and restarting disconnects current mounts. Use `-Value 1` to restore HTTPS-only. If WebClient is absent or managed by policy, use a dedicated client. See [Microsoft's guide](https://learn.microsoft.com/en-us/iis/publish/using-webdav/using-the-webdav-redirector).

| Symptom | Action |
| --- | --- |
| Website also fails | Check address, Docker external port, firewall, and LAN ranges |
| Wrong password after changing it | Disconnect the location, remove old entries in Credential Manager → Windows Credentials, and reconnect |
| Browser says unsupported method at `/dav/` | Add the address in a WebDAV client; it is not a web directory page |
| Large transfers fail or `0x800700DF` | Windows WebClient limits single-file size even over HTTPS; use a dedicated client or consult `FileSizeLimitInBytes` in Microsoft's guide |
| Very large directories fail | WebClient limits directory property size; use another client without moving media |
| Upload/delete/rename unavailable | Ruri WebDAV is read-only |

## Saved clips

Give a clip a name when saving or editing it. Leave the name blank to use the source track name. Renaming a clip keeps its saved range.

The crown marks licensed features. Open a playable file with a known duration first; contact the administrator if activation/renewal is needed. In Now playing, open **More playback actions** and choose **Saved clips**. In full-screen video, use **Playback options**. Drag two handles to choose a range; the default is 30 seconds after the current position, or the final 30 seconds near the end. Zoom the selection to fine-tune. Preview stops at the end; save or cancel to return to the previous position.

Select **Stop preview** or drag either handle to stop early. If transcoding is busy, wait a moment and select **Preview selection** again. Your selected range stays in place.

To keep what you just heard, choose **Select the last 15 seconds** or, earlier in the track, **Select from start to here**. Select **View** after saving or open **Saved clips** from the navigation menu.

While playing a clip, choose **Edit saved clip** and then **Update clip** to replace the original. Renaming keeps your position. Changing the range restarts the clip at its new start point.

Open Saved clips in My library to replay, queue, add to playlists/collections, or adjust ranges. Deleting a clip removes list references but keeps media. Missing sources or expired licenses keep clips for later use after recovery/renewal.

## Listening on Android

Download the APK for your device from the [official release page](https://github.com/rurimecha/rurimecha/releases/latest). Choose `arm64-v8a` for most phones, `armeabi-v7a` for 32-bit ARM devices, or `x86_64` for x86-64 devices. If an older app cannot download the update, get the matching APK from the release page and install it over the existing app to keep your local data.

From the Android home page, choose **Library on this device** or **Connect to a server**. To organize files on your phone, add a folder in the local library and grant access in the system picker. After scanning, browse by folder or work and play your files. Adding or removing a folder keeps its original files. If access is lost, select the folder again to grant access.

Open **Background tasks** in the local library to track scanning, organizing, and reading media information. If the app closes during a scan, reopen the local library to continue. To refresh one work or folder, choose **Refresh options** from its menu. In **Folders**, you can browse ASMR.one or add a Kikoeru-compatible source, then choose files from an online work to download to your phone. In **Folders → DLsite → My purchases**, select tracks to stream or download the package to app storage.

In local playback settings, open **Output format** to choose Original, Opus, or MP3 for audio. Use **Video quality** to choose Original or an available compatible quality for video. Changing format or turning on **Loudness normalization** resumes from the current position after buffering. **Play a compatible copy** prepares a copy on your phone before playback. You can switch back to the original format at any time. To save an embedded subtitle, choose **Extract embedded subtitles**, select a text track, then save the WebVTT file in the system picker.

If a file can’t be read, grant access to its folder again from the source and retry. If processing fails, try the original format or a different file. If an embedded subtitle is turned off after updating, select it again from the subtitles menu. Ruri reads and processes local media on your phone. To view third-party licenses or download the matching FFmpeg source, open **Version and updates → Third-party licenses**.

To listen to a server library, choose **Connect to a server**, discover a LAN server or enter its address, and sign in. Your phone keeps this sign-in when you close the app, lose the connection, the server is temporarily unavailable, or you switch to the local library. Once connected again, you can continue without entering your password. If a connection fails, retry or return to server selection; selecting the same address keeps a sign-in that is still valid. Sign in again after you explicitly sign out, the server confirms that your sign-in is no longer valid, or you change to a different server address. If discovery finds nothing, check that both devices share a LAN and discovery is enabled.

When connected to a server, open **My library → Player settings** and turn on **Connect directly to source**. You can also open these settings from the player. Your phone requests media directly, so the source can see your phone’s IP address. Turn this off if you need the server’s source proxy or your phone cannot reach the source. On Android, output format, loudness normalization, direct source connection, audio quality, video quality, and player volume are saved independently and kept when edited with an empty queue or after clearing the queue.

If sounds in binaural recordings seem to come from the wrong direction or distance, try **Reduce system audio effects** in **Player settings** on Android 8.0 or later. Results vary by phone and headphones. Turn it off if audio cuts out. The setting stays on this phone and applies to both server playback and the local library. Channel controls and Sleep Mode remain available.

Start playing an online ASMR.one track that hasn’t been saved to the server. Open **Player settings** from the playback screen. **Audio quality** appears when a supported track is playing. **Smooth playback first** uses a smaller version when available. **Quality first** plays the original. Switching keeps your position. Update both the Android app and server for direct playback at either quality. Older servers still relay the smooth version. Files saved on the server and tracks without an eligible direct link play through the server.

### Downloading for offline listening

1. From a server work, folder, or file menu, choose **Download to this device**, expand the file list, and select the files you want. Work downloads include all editions and formats of that work; folder downloads include that folder and all its subfolders, regardless of file type. You must stay signed in to that server while downloading.
2. If files already exist at the same paths, review the conflict list and choose **Overwrite** or **Skip**. Server downloads are always saved to default app storage; choosing a custom phone folder applies only to online sources in the local library, not server downloads.
3. Open **Background tasks → Download tasks** to check progress, pause, resume, cancel, or delete task records. When finished, open the matching download folder under **Library on this device → Folders** to listen offline. Each download folder is added as its own local source, and remains playable after signing out or switching servers.

Server downloads are stored by server and source in app storage, keeping original filenames and folder structure. Only the original files you select are downloaded—work descriptions, cached covers, and generated transcripts are not exported, though existing image, text, and subtitle files in the folder can be selected. Older downloads are not migrated or deleted automatically. Downloads use Wi-Fi or wired connections by default; turning that off may use mobile data. Your phone must support the original file format.

Server mode continues to use the server's work and directory relationships. Files on your phone are preferred when opened. If versions differ or a manually placed file cannot be verified, the notice lets you open the server version once; the next open still prefers local. A confirmed server disconnection or expired session returns you to the sign-in page and keeps the selected server address; cached server browsing is unavailable. Manually switching to the local library keeps your server address and sign-in session. Switch back to continue using that session while it remains valid.

Delete a real file or folder from its menu and confirm again. Folder deletion removes all actual contents, including files not yet indexed. Only administrators may delete server files. Compatible sources delete local downloads and their local index, never upstream contents. Deleting a work still excludes it and keeps original files. Uninstalling Ruri or clearing app data removes downloads in default app storage; files in chosen folders remain accessible through your file manager.

## Privacy mode and listening history

Use the eye button in the app/player. It hides covers, images, and video, and masks titles, tags, filenames, and subtitles. The small eye reveals an item for 3 seconds. Navigation and progress controls remain usable; the setting stays on this device.

On Android, confirm before speaker playback in privacy mode. Disconnecting headphones/Bluetooth pauses playback; reconnect and resume manually. Open the app if a notification/media-key action needs confirmation. Lock-screen/notification text and covers are masked too.

Progress is still saved. In Listening history, delete one record or clear your history to remove related resume positions and completion status. Collections, playlists, clips, and media remain. Deleting a currently playing record lets playback continue; selecting content again creates a new record.

## Server license and accounts

Open **Settings and management > Server license** on the server to activate treasured clips, AI, and smart routing. When Android is connected to a server, those features use the server license. Open **Settings and management > Device license** in the Android local library to activate local treasured clips, work details translation, and smart routing. The same license key works on both. Each activation uses one slot. Members can check the server license in **My library > Account and signed-in devices > License status**. Ask an administrator to activate or renew it.

While the device is online, choose **Activate license** and enter your license key for a first activation; after renewing or receiving a new trial key on an already activated device, choose **Update license** and enter the key. You can keep the default device name or change it to something easy to recognize, such as “Living room PC.” After activation, the page shows the device name, expiry date, and enabled features. Activation, updates, and binding release require internet access. An active license works offline until expiry. If the provider revokes a license, the change takes effect when the current authorization expires or you next manage the license online.

During activation or an update, Ruri sends the server hostname or Android device model, when available, to the license service so its administrators can verify the device. When you look up your license on the website, you’ll see the name you chose on the license page and the device type.

Before changing devices, choose **Release binding** to free the slot and keep your media and library data. If the release is pending, connect to the internet and retry. Keep the data volume and host identifier when changing a container image.

If you cannot use the old device, look up your license on the [official website](https://rurimecha.top/en/). Open the first email and select **View licenses**. Check the device name and type. Request a release for the old device, then open the second email and confirm it. Each link is valid for 15 minutes. Once the slot is free, you can use the same key to activate a new device while the license is valid. The old device's existing offline authorization can remain valid until it expires. If you cannot access the original mailbox, contact the license provider with your purchase information.

If your provider gives you a different address, open **Advanced settings**, enter the HTTPS address, and save. Save a blank value to restore the default service. Your current license remains usable after the change.

Activate the server license, then create accounts in **Settings and management > User management**. If the license expires, the built-in administrator can still sign in. Other accounts lose access until the license is reactivated, and their data is kept. Ask those users to sign in again after reactivation. Users share media and keep separate collections, playlists, preferences, and progress. Disabling an account under **Access permissions** ends its active sign-ins and WebDAV access. If prompted to sign in after updating, sign in again.

Open **My library > Account and signed-in devices > Signed-in devices and WebDAV** to see current device names, client types, sign-in IPs, and login/expiry times. Sign out devices you no longer use. IPs reflect sign-in and do not track later network changes. Browsers show browser/OS names, Android device models, and desktop clients computer names. Signed-out/expired history is not retained here.

## Connection and network

### Access from other devices

Linux service defaults to `http://SERVER-LAN-IP:8080/`; allow that port in the firewall. New Windows desktop installations are local-only. To connect a phone, keep `127.0.0.1` and add the computer’s LAN address in **Settings and management > Network and access**, then allow `rurimecha-core.exe` in the installation folder through the Windows private-network firewall. Use the computer’s LAN address and the port shown in settings. Other devices cannot play while the computer sleeps, is off, or Ruri has exited. Docker uses the host IP and external port, not the container address.

Blank LAN ranges detect directly attached private networks. Enter one range per line, e.g. `192.168.1.0/24`, retaining current ranges when adding Docker/VPN/routed-home networks. For remote access, turn on **Allow remote access** in **Settings and management > Network and access** and allow it for the account in **Settings and management > User management > Access permissions**. Use HTTPS or a trusted VPN outside home; HTTP login/media are unencrypted. For Nginx follow the next section.

### Open a damaged library or reset the database

If you reach the sign-in limit, wait for the countdown before retrying. If the connection drops while saving settings, check the saved result before submitting again. If conversion fails and the original is playable, choose Play original file to continue the track. This is unavailable for clips and explicitly selected audio streams.

If some features are paused, you can still browse and play accessible files. Administrators and local library owners can check startup notices in Settings and management. Check interrupted jobs under Background tasks. Repeated interruptions pause automatic resumption. Retry the affected source, or start a new scan if the job is missing. If folder access expired, grant access to the same folder again.

Reopen the app or visit your usual address. You can also open Library maintenance in Settings and management. On Android, local maintenance affects only this phone. In server mode the link opens server maintenance. Members should contact the administrator. If the database is busy, storage is full or read-only, or the version is incompatible, close the other instance, free space, restore write access or use a compatible version first.

1. **Try repair** interrupts playback and background tasks, rebuilds indexes, removes unreadable organization task records and restores invalid scan concurrency and diagnostic settings to their defaults. A failed repair will not replace the database with an empty one.
2. **Force reset database** is also available directly. Check the target before confirming. This clears sources, library records, favorites, playlists, progress, manual edits, scripts stored only in Ruri, database settings and built-in AI settings. On a server it also clears all accounts and sessions. **Audio files, original downloads, pending uploads and device license files remain.** Do not clear the entire app storage.
3. **Add files again.** Set up the administrator again on a reset server. In Directories and sources, add the original media folders and scan. For downloads managed by Ruri, choose Reconnect downloads, check the sample folder names and choose Add and scan. Shared library users can browse files added on the server. For a custom location, use Add source.

On Windows desktop and Android local libraries, follow the on-screen prompts. In a browser, expand **I manage this server**, run the matching command on the host, then choose Continue. Approval is valid once for five minutes. For manual installations substitute the actual executable and data directory. Only approve operations you initiated.

### Can’t open the library after changing network settings

**Windows:** Choose **Exit Ruri** from the system tray and reopen it from Start. If another program is using the original port, the local window chooses an available port. If the sharing address is unavailable, other devices may temporarily lose access; confirm the address and port in **Settings and management > Network and access**. Startup adjustments do not overwrite saved settings; confirm and save them in settings for continued use.

If the window still says it cannot open the library, choose **More actions (⋯) → Open data folder** in the upper-right corner and check `desktop-startup.log`, free space, and folder write permissions. You can also press `Win+R` and enter `%LOCALAPPDATA%\Rurimecha\data`. The log contains the latest startup; keep the failed startup’s record before reporting a problem.

If network settings are the cause and you cannot open settings, exit Ruri and rename only `network.json` in that folder to `network.json.bak` (choose another name if it exists). Reopen Ruri for local-only access and set up other devices again.

**Linux service:** Run the following on the server to keep the old network settings and restart. Substitute your data path if customized. For a manual installation, stop the program, rename the same file in its data directory, then use the original startup command.

```sh
sudo systemctl stop rurimecha
sudo mv /var/lib/rurimecha/network.json "/var/lib/rurimecha/network.json.$(date +%Y%m%d-%H%M%S).bak"
sudo systemctl start rurimecha
```

Reconnect at `http://SERVER-LAN-IP:8080/`. If 8080 is occupied, stop the service, run `sudo -u rurimecha /opt/rurimecha/rurimecha-core -data-dir /var/lib/rurimecha -configure-listen 0.0.0.0:18080`, and start the service after it succeeds. Connect on 18080, or choose another available port and allow it in the firewall.

**Docker:** Run in the original Compose directory:

```sh
docker compose stop core
docker compose run --rm --no-deps --entrypoint sh core -c 'mv /data/network.json "/data/network.json.$(date +%Y%m%d-%H%M%S).bak"'
docker compose up -d core
```

Ruri’s internal port returns to 8080. Keep the data volume and make the last number in the Compose port mapping 8080. If the host port is occupied, change only the external port. Do not run `docker compose down -v`.

Renaming this file resets only network connections, HTTPS, trusted proxies, and access ranges. Accounts, library data, and original media remain. Linux/Docker return to all IPv4 addresses on 8080 with remote access disabled. After signing in, confirm LAN ranges and other-device connections as needed.

### Enabling HTTPS

Keep HTTP and/or enable HTTPS on a different port (default `8443`). Select a PEM certificate and matching unencrypted private key; reselect both to replace them. Use a name/IP covered by the certificate and trust it on the device. Submit over HTTP only on a trusted LAN. Force HTTPS redirects HTTP access from other devices; the Windows desktop window can still open the local library directly. Players/WebDAV should use HTTPS directly. Address, port, and certificate changes disconnect you: note the new address before saving.

Docker also needs a mapping such as `"192.168.1.20:8443:8443"` and `docker compose up -d`. For redirects, keep HTTPS's external and internal port equal. With Nginx, follow below instead.

## Access through Nginx

Use this section if you already have Nginx, a domain, and certificates; LAN-only access can connect directly. Nginx can terminate HTTPS and connect to Ruri over HTTP without uploading that certificate to Ruri. Same-host Nginx needs no Trusted proxies entry, including default Docker bridge deployment. Access rules use the visitor IP. Use a dedicated domain root, e.g. `https://ruri.example.com/`; subpaths such as `/ruri/` are unsupported. HTTP upstream is allowed on trusted networks; HTTPS upstream needs certificate verification.

### Example: HTTPS with Nginx on the same host

1. Point `ruri.example.com` to Nginx and prepare a matching certificate trusted by your devices, for example `/etc/nginx/certs/ruri-fullchain.pem` and `/etc/nginx/certs/ruri-key.pem`.
2. Leave Trusted proxies empty for same-host Nginx. If only Nginx connects, Ruri can listen on `127.0.0.1:8080`. Retain current LAN ranges and add your home range, e.g. `192.168.1.0/24`.
3. Create `/etc/nginx/conf.d/ruri.conf` on Debian/Ubuntu, substituting your domain and paths:

```nginx
server {
    listen 80;
    server_name ruri.example.com;
    return 308 https://ruri.example.com$request_uri;
}

server {
    listen 443 ssl;
    server_name ruri.example.com;
    ssl_certificate     /etc/nginx/certs/ruri-fullchain.pem;
    ssl_certificate_key /etc/nginx/certs/ruri-key.pem;

    client_max_body_size 257m;
    client_body_timeout 600s;
    send_timeout 600s;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host $http_host;
        proxy_set_header X-Forwarded-Host $http_host;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header Connection "";

        proxy_buffering off;
        proxy_request_buffering off;
        proxy_cache off;
        proxy_read_timeout 600s;
        proxy_send_timeout 600s;
        proxy_redirect off;
        gzip off;
    }
}
```

4. Run `sudo nginx -t` and `sudo systemctl reload nginx`.
5. Sign in at `https://ruri.example.com/`, save a setting, play and seek. Use `https://ruri.example.com/dav/` for WebDAV and the same entry for migration uploads.

This example assumes one Nginx receiving visitors directly. If a CDN/proxy precedes it, restrict trusted ingress and restore visitor addresses there; never trust user-supplied headers. Trust only controlled proxy addresses or dedicated subnets. External access still requires both server and account permissions. For home-only use, keep remote access off and optionally add `allow 192.168.1.0/24; deny all;` to the HTTPS server. Use HTTPS upstream or a trusted tunnel over untrusted networks.

Preserve authentication, cookies, Origin, and Referer. Do not forge origins, rewrite cookies unnecessarily, or add Nginx Basic authentication that occupies Authorization and conflicts with Ruri/WebDAV. Allow PROPFIND for directory listing. Never publicly cache media, images, or login responses.

### Docker and HTTPS upstream

- Only Ruri in Docker: use bridge networking and `127.0.0.1:8080:8080`; host Nginx connects to `http://127.0.0.1:8080`, without Trusted proxies changes after recreating containers. Set home LAN ranges in Ruri.
- Both in Docker: use one dedicated network and `http://core:8080`. Localhost is the Nginx container itself. Trust the fixed Nginx IP or dedicated proxy subnet, not a network shared with unrelated containers. No Ruri host port is needed; users connect to Nginx.
- HTTPS upstream: enable Ruri HTTPS, use `https://127.0.0.1:8443` or `https://core:8443`, and add:

```nginx
proxy_ssl_server_name on;
proxy_ssl_name ruri.example.com;
proxy_ssl_verify on;
proxy_ssl_trusted_certificate /etc/ssl/certs/ca-certificates.crt;
proxy_ssl_verify_depth 3;
```

The name must match Ruri's certificate. For a private CA, use its root certificate instead; keep verification enabled.

### Troubleshooting

| Symptom | Check |
| --- | --- |
| 403 on sign-in/save | Visitor LAN/remote permissions, proxy configuration, trusted addresses for remote/container proxies |
| Redirect loop or unexpected 8443 | Proxy configuration/trust; disable Ruri's forced redirect when only Nginx provides HTTPS |
| 502 | Ruri running, upstream address/port; HTTPS certificate name and root |
| Page loads but media stalls or cannot seek | Preserve Range; disable media cache/buffering; test direct playback |
| Migration upload 413 | `client_max_body_size` and Ruri's own package limit |
| WebDAV cannot list | `/dav/`, credentials, and PROPFIND |

## Moving and restoring

As administrator on the old server, open **Settings and management > Migration and restore**. Export all work details, system data, or both; system data includes accounts, settings, collections, and progress and requires a password. Keep the package and password safe. Move/copy media separately, install Ruri on the new device, then open **Settings and management > Migration and restore** to select the package and new media path, and preview restoration. Check missing files before restoring. Missing media can retain details, favorites, and progress; return files to their original relative locations and scan again. After system restoration, restart and sign in with the old account/password.

After moving to a new server, reopen AI settings to add providers or install local models. To keep sharing the AI service, enable the service as needed on the new server, create new access tokens, and update the server address and tokens in your apps.

For one work, export from Migrate this work. With matching relative paths, restore from the target work's same action to replace its details/manual organization. If absent, import the single-work package through **Settings and management > Migration and restore**. Packages keep details, original sources, edits, and images, and retain update settings. Move media, logs, task records, server licensing, and phone downloads separately.

## Reset the administrator password

- Linux service: `sudo /opt/rurimecha/reset-admin-password.sh --service`; it restarts an active service. For a manual installation, stop Ruri, run `./reset-admin-password.sh` from the extracted folder (append the data path if different), then restart.
- Windows: Exit Ruri from the tray, open the installation folder (default `%LOCALAPPDATA%\Programs\Rurimecha`), run `reset-admin-password.cmd`, then reopen. For another data folder, run `reset-admin-password.cmd "DATA-PATH"` in Command Prompt opened in that folder.
- Docker: run `./reset-admin-password.sh` beside the release Compose file. It temporarily stops and restarts an active container.

Sign in with the displayed username and new password. Names and data are kept; devices using that account must sign in again.

## Guest experience

With an active server license, administrators can enable Guest experience in **Settings and management > User management**. Guests enter from the login page without a password to browse/play, but cannot edit works or save collections/progress. Turning it off ends access; it can be enabled again. Public demos should use a dedicated library with permission to stream the works.

## Choosing the interface language

Use the language button on the connection or sign-in page to select 简体中文, 繁體中文, 日本語, English, or Follow system. Once signed in, choose your language in **My library > Appearance and browsing preferences**. Ruri saves the choice with your account for other devices. Signed-out choices stay on this device and return after signing out. Offline local playback uses the most recently used language.

Follow system uses a supported device language, choosing Traditional Chinese for Traditional Chinese regions and Simplified Chinese for other Chinese regions, or English if none match. In translated names mode, file and folder translations follow the interface language. Choose details, audio, and subtitle languages in their own menus. Installers currently use Simplified Chinese. Management and command-line tools primarily use English. Historical release notes are in Chinese and English.

## Circles, voice actors and illustrators

Open **Ruri catalog** from Home or Browse. You need a valid license for the current server or Android local library. Guests cannot use the catalog. Select **How it works** at the top right to see what information is shared. Browse works, performers, circles, illustrators, writers, tags or ASMR creators. Search by name, alias, translation or RJ code. Use Filters to change the order or language. Missing translations fall back to the original. Use the language menu on a detail page to switch temporarily.

Open a person in your library to see local works, voice traits, average work ratings and reviews. Use **Switch match** to compare aliases and credits. Your choice lasts for this visit and leaves library credits unchanged. For a library work with an RJ code, select **Ruri catalog** at the top of its details to see credits, tags and related titles. Pick a library copy or search ASMR.one or DLsite. Viewing a record never imports it. Playback remains available during outages. Retry later.

In a work, select a performer, circle, illustrator or tag to filter your library. Expand **More credits and work information** for writers and other credits. Go back to return to the work with your previous library filters intact. To look up the work itself, select **ASMR.one** or **Ruri catalog** in its details to use the RJ code.

Choose a destination next to the active filter, or enter a name in **People and tags** and choose a destination there. If prompted, pick one name. ASMR.one searches by performer, circle or tag and uses a keyword search for other credits. Only choosing an ASMR.one search sends the selected name or code to that site. In the catalog, open a matching performer, circle, illustrator, writer or tag and select **Browse works**. Check the credits and titles to distinguish namesakes.

In an ASMR.one work, select a circle, performer or tag to choose **Library works**, **ASMR.one** or **Ruri catalog**. In the catalog, choose **Library works** to search by name or open a local copy from a work’s details.

Follow a performer or circle and open **Follows and releases** to check now, review results or unfollow. The first successful check records existing titles. Catalog updates can lag. Optionally send the name to DLsite daily to check all-ages and adult audio. Results can include namesakes. Turning off daily DLsite checks keeps the follow. Unfollowing removes the follow and its release history. Android background restrictions may delay checks.

**Voice traits** opens automatically on a voice actor’s profile. Select the heading to collapse it. Each axis shows a trait and its score. Hover over a label or press and hold it to see the full name. If fewer than eight scores are available, only those traits are listed. Long biographies are divided into paragraphs. Choose **Other roles** to see another credit for the same person.

On the catalog home page, choose a category next to the search box and enter a name or alias. Enter a complete RJ code to open a work directly. Under **Works → Filters**, combine performers, circles and tags. Under **Library status**, choose **In my library** or **Not in my library**. On performer, circle, illustrator, writer and tag pages, choose **All works** or **In my library**. Use the language menu at the top right to switch languages. Returning from a detail page keeps your filters and scroll position.

**For you** uses your manual collections, ratings and listening history to suggest works outside your library. It shows one language edition per work. Preparing the list for recommendations or library filters may take longer the first time. Your current server or Android local library saves downloaded indexes for reuse after a restart.

The license center sees the license, device, public IP and time and retains seven days of requests. Cloudflare sees which records, indexes and avatars are requested, your public IP and the time. These requests may reveal what you searched for. Search terms, personal ratings, listening history and follows stay on your current server or device. ASMR creator profiles automatically show a profile image when one is available. If it fails to load, select the refresh button in its place. Opening catalog work details loads the cover automatically. When Ruri requests the image from DLsite, the site sees the work code and public IP. If the image fails to load, select **Retry cover**. External searches share the name or code and public IP with the selected site.

Circles and Illustrators retain library browsing and discovery through DLsite floors or compatible sources. DLsite search results here open product information. To stream or download purchases, go to **Folders → DLsite → My purchases**.

## Automatic checks without changes

A periodic check that finds no changes does not repeat organization, details fetching or media information extraction. Existing pending work and scheduled retries continue.

## Send problems and suggestions to Ruri

Open “Feedback” from “Me”, choose a type, and describe the problem or suggestion. A contact email is optional. Feedback is also available from sign-in, connection-failure and guest screens, without an account or product license. After an operation fails, use “Report issue” to report that operation.

“Attach related logs” is off by default. Enable it to let Ruri prepare records for the selected operation. From the general feedback entry, choose a recent failure by its time and description. Preview the final content before sending, or remove the logs. If server records are unavailable or have expired, you can include the available local records or send text alone. Your description and logs share a 5,000-character limit. Logs are shortened automatically when necessary, with a notice, while your description is preserved. Shorten the description yourself if it exceeds the limit. The software does not upload screenshots or log files.

Only submitting sends the description and selected logs to the Ruri maintainers for investigation and replies. Maintainers and anyone holding the private feedback link can view the feedback. Check for passwords, license keys and information you do not want to share. Failed submissions keep the input on the current page for retry. A timeout means receipt has not been confirmed. Leaving an unsubmitted form discards its input.

After submitting, copy and keep the private link to read replies and add details. Do not share it publicly. If you close the page without saving the link, you cannot recover it yourself. Replies do not trigger email notifications. Wait before retrying frequent submissions; if the daily reception limit is reached, retry after the next 00:00 UTC reset. Existing feedback remains available through its link.

## Problems and detailed diagnostics

Open Settings and management > Background tasks to filter by Active, Needs attention, and task type. Status groups filter loaded records; change pages to see other records. Wide screens show details beside the list. On a phone, open a task and use Back to tasks to return. Details show recorded start and finish times and elapsed time. Expand Time by step to compare processing times. AI batches show waiting and processing time; more batches may be added while running. Server downloads show individual files and preparation, connection, transfer, and saving times. Unknown totals show transferred bytes without a percentage. Phone downloads show the progress available on that device. Continuing a download keeps the original task and its completed files. Cancellation follows the returned task state. Review generated translations before saving or discarding them.

Logs show operation results, relevant counts, and elapsed time first. Open View related logs from a task, or use View task on a linked record. Clear filters to see other records. Administrators can expand Technical diagnostics and copy a record when investigating a problem. Model call details show model, outcome, duration, and reported usage before request, response, or validation content. Check for private source text before sharing.

Administrators can manage all entries in **Settings and management > Server logs**. Members can manage their own entries in **My library > Server logs**. Only administrators can see system entries and older records with no owner.

- In **Needs attention**, choose **Ignore** on one entry or check several and choose **Ignore selected**. To include other pages, apply your filters and choose **Select this page** on the first page. If more pages are available, choose **Ignore all matches** and confirm the count. To undo, open **Advanced filters > Ignored** and choose **Mark for attention**.
- In **Background tasks > Needs attention**, administrators can open a finished task and choose **Ignore**, or select several on the current page. To undo, open the ignored task in **All** and choose **Mark for attention**. Results awaiting review still need to be saved or discarded.

Changes apply to everyone who can already see the selected records. Manage tasks and logs separately. On refresh, entries for scans, work organization and media information extraction are marked **Resolved** when a later run succeeds. A task leaves **Needs attention** only after all outstanding items succeed. A missing file or partial success keeps the issue open. Resolved and ignored entries stay out of the attention list. View original results in **All records** or **All** during the retention period. New failures appear separately.

On failure, follow the brief error notice to retry or choose View details to open the matching operation or task logs. Administrators can see global logs; members can see only their own operations and tasks. Unowned historical and system records are administrator only. Failures are recorded without enabling diagnostics. Task details contain progress, unfinished items and retry options.

Regular background task records and runtime logs are kept for up to 48 hours. Clear DLsite download records manually in **DLsite downloads**. Work translations and translated names awaiting confirmation are kept until you save or discard them. Open a task to retry unfinished items. After the record expires, start again from the work or source.

To investigate a problem, open Detailed diagnostics in Management, enable and save it, reproduce the problem, then disable and save it. The setting applies to the whole server and survives restarts. Disabling stops new diagnostic records; existing records remain within the storage limit. Choose Diagnostics in the log filter to view them. Leave it off for everyday use.

## Listening statistics and recommendations

Open Listening & recommendations from the sidebar or My library. Listening statistics shows your time, calendar, monthly trends, and leading works, voices, circles and tags. Choose 30 days, 12 months, a year or all time. The phone’s local library keeps its own listening statistics. Connect to a server to view that server’s statistics.

In work details, select My rating and choose one to five stars. Open it again to change or remove your rating. Your account rates the whole archived work across its formats and playback groups. Cards show your rating separately from the public rating.

For you offers You might like, Try something different and Listen again. Open a work or play it directly, and use Refresh picks to change the selection. Select a tag, circle, or voice actor on a recommendation card to see matching works in your library. Choose All tags to see more tags. Select Back to return to the same recommendations. Deleting a resume record keeps your statistics and ratings.

### Playing audio from a server

Open **Player settings → Output format**. To keep the original audio quality when playing a full file, choose **Original format** and turn off **Volume normalization**. Try **Compatibility mode** if the file will not play, or **Save data** on a mobile connection. Playing a saved clip, normalizing volume or converting audio may take a moment to buffer. The original file stays unchanged. If playback does not resume automatically, check your connection and select **Retry** to continue where you left off.

### Video quality and transcoding limits

While watching a video, open **Player settings → Video quality**. Supported videos offer resolution and bitrate options; after switching, playback buffers and resumes at your current position. Videos that cannot be transcoded show only **Original format**, and playback depends on your device. This applies to local sources and readable Kikoeru-compatible videos. **Compatible · Auto** uses a preset quality and does not automatically adjust to network speed; if your connection slows down, pick a lower quality manually.

Administrators can set maximum transcoded height, video bitrate and worker threads per task in Media tool settings. Use 0 for no height/bitrate limit. Threads accept 1–64; 0 uses one worker. Limits apply to new transcoding tasks and do not restrict original-format direct playback. Transcoding preserves source files, does not upscale the picture and retains the source frame rate.

## Deleting works and managing exclusions

Administrators can open a work’s **More actions → Delete work** to remove it. This clears its details, manual edits, and whole-work entries in all users’ collections and playlists. Individually added tracks and saved clips remain, along with the original media and downloaded files. Its files and ordinary subfolders are ignored and will not join another work; independent works in subfolders remain. Product codes such as RJ prevent re-adding across all sources until the exclusion is lifted. Without a code, only the original folder is ignored; moving or renaming it may allow it to appear again.

Open **Settings and management → Exclusion management** to review deleted works and ignored folders and lift exclusions. Afterwards, re-archive a local source or add a compatible-source work again. Cleared details, ratings, and collection references are not restored, and other exclusions remain in effect. Wait for related running tasks to finish, or stop them, before deleting.

### Online audio and connection checks

For a Kikoeru-compatible source, enter its address and optional proxy, then select Test connection before saving. Existing sources also offer this check. Success means the library can be browsed; it does not measure audio download speed.

For ASMR.one and Kikoeru-compatible audio, open Player settings to select an output format or turn on Volume normalization. Online audio can play and transcode without downloading the full file first; complete local downloads take priority. Changing format, normalization or position resumes at the selected time after buffering. Selecting Direct on a phone retains source playback and its quality choices. Downloads keep the original file; the next track preloads only after the current one is fully buffered.

## Upload, extract and import works

Open **Folder browser** (**Folders** on a phone), then choose **Upload and import** from the top-level source list. Choose **Upload files** or **New folder**. Only server administrators can see the upload area. Android users can access it when connected to a server. The local Android library has no upload area.

- Open **⋮** next to a file or folder and choose **Rename**, **Move within uploads** or **Delete**. Deleting a folder permanently removes its contents too.
- To move several items together, check files and folders on the same page and choose **Move within uploads**. Use the up arrow to go to the parent folder. Open a destination or use the new folder icon, then choose **Move here**. The items stay in the upload area. You cannot move them to their current location or inside a selected folder. If a name is taken, rename the item or choose another folder. Existing items are never overwritten.
- After moving or deleting a folder on the server, choose **Refresh folder**. If the folder you’re viewing or trying to open is gone, Ruri returns to the nearest existing parent folder. If the whole upload area was moved, you can upload again. Previous contents are not restored automatically.

Each uploaded file can be up to 512 GiB. Each archive can expand to at most 100,000 files or folders and 1 TiB in total. Keep the page open while uploading; you can leave after extraction starts.

You can extract ZIP/ZIP64 (including common password protection), RAR4/5, 7z and TAR, plus gzip, bzip2, XZ, Zstandard and LZ4 streams or compressed TAR files. Common numeric and RAR volumes are supported. Multi-disk ZIP `.z01/.zip` is unsupported; extract it with another application before uploading. Unusual compression methods, unreadable filenames or damaged content may fail, leaving the original files intact. EPUB, Office and OpenDocument files are kept intact.

Filenames are read automatically by default. If names from an older archive are garbled, choose the encoding used when it was created under Filename encoding, such as Japanese 932, Simplified Chinese 936 or Traditional Chinese 950, and extract again. The list shows encodings supported by the server; filenames explicitly stored as Unicode stay unchanged. This does not rename existing extracted files. Choose another output location or rename the existing folder to avoid a name conflict.

Select an archive and choose Extract. Select an output location within the upload area, with options to create a folder from the archive name and delete the original afterwards. Multi-level extraction supports up to five levels. Entering a subfolder or opening another archive adds one level; deeper content is retained unchanged. Upload all volumes of a split archive, then select any volume; recognized volumes are processed together once.

Only one extraction task can run at a time. Closing the page does not stop the server; reopen the upload area or use the tasks page to check progress. When a password is needed, enter it, skip the current archive or cancel. Passwords can be reused within this task and are not stored for future tasks. While extracting or waiting for a password, you can browse the upload area; wait for completion or cancel before changing files. Server restarts do not resume unfinished extraction.

Successfully extracted intermediate archives are deleted automatically. If deletion is selected, the outer archive is deleted when processing ends, including when the depth limit is reached or some inner archives are skipped. Unopened or failed inner archives remain. Results list skipped, failed and undeleted items.

When ready, select files or folders and choose Move into library. Select an existing folder in a local source. Moved items leave the upload area, and the library is then refreshed; other accounts with shared-library access can see imported content. The destination picker does not create folders. A name conflict stops the operation: rename the upload first. Nothing is overwritten or merged. Moving across disks can take time. Failed items remain in the upload area; earlier successful moves are not rolled back.

## Complete or delete a metadata language

Administrators can open “More actions → Edit work metadata” from a work, choose the metadata language, and enter missing ratings, rating counts, age rating, prices and sales under “Product information”. Leave unknown values blank; enter 0 only when the value is known to be zero. Rating distribution records the number of people giving each of 1–5 stars. The average, total count and distribution are saved separately.

Saving reviewed translations also fills missing product facts, release information, languages and cover from the source language. Existing target values and manual edits are preserved.

To remove a complete language version, select it in the editor, choose “Delete this language’s metadata” and confirm its language and scope. This shared-library action affects all users. It removes that work’s titles, introductions, credits, tags, language cover and product information, while keeping other languages, the shared default cover, media files and personal records. Automatic organization will not restore the deleted data. You can enter new information, translate again, or restore previously fetched information when available. Save or discard unsaved edits before deleting.

## Managing drafts and task records

In Edit subtitles, the draft picker and editor show the original audio or video filename. Use the language, update time and opening text to distinguish drafts. Choose Delete draft in the list or from Draft actions in the editor. Confirmation removes that draft and unsaved changes while keeping the original media and saved subtitles. Export names include the full media filename and language, for example `01.wav.zh-Hans.srt`. Original text uses its original language; translated and bilingual exports use the target language and can share the same filename. Unsupported filename characters are replaced; overly long names are shortened while retaining the language and extensions.

In Background tasks, choose **Clean up ended** and check the count to clear accessible ended records across every page. Running, queued, awaiting-review, awaiting-recognition and paused download tasks remain. For a pending result, choose Discard & delete record for that task. Clearing records keeps media, downloaded files, saved information, subtitle drafts and subtitle files. The result reports actual cleared, skipped and failed counts; you can run cleanup again after a failure. Existing tasks can still be viewed, canceled, discarded or cleared without an active AI license. Starting or retrying AI tasks still requires an active license.

## Changing work covers and player backgrounds

Administrators can open a work, choose “Change cover” below its cover, select an existing work image or downloaded image, preview it and choose “Save cover”. This updates both the shared default cover and the cover for the metadata language currently displayed. Individual covers for other languages are kept; languages without their own cover use the new default. The metadata language is separate from the app interface language. If no metadata language is active, only the default cover changes.

The displayed cover and its page tint refresh after saving. Failed saves keep your selection for retry. If the work changed elsewhere, reload its latest information, review your selection and save again. If no images are available, use the existing work refresh menu to fetch missing images, or add images to the work folder and scan it again.

Use the previous and next background image buttons on either side of the full audio player. Track-specific pictures come first. You can also browse covers, samples and description images already downloaded for the same work. Paging does not download new product images. You can switch while the first image loads, during playback or while paused. The buttons wrap around and disappear when only one image is available. Changing tracks starts with the first readable picture for the new track.

The player shows the entire picture without covering it with the track title or subtitles. Tap the picture to view it full screen while audio keeps playing. Double-tap or use the magnifying glass to zoom in. Repeat to reset. You can also pinch to zoom and drag to see details. When you zoom in or enlarge the window, the player loads a sharper image if available. If it fails to load, the current image stays visible.

Use the left and right arrows on screen or on your keyboard to switch pictures. You can also swipe left or right when the picture is at its original scale. Use the close button, Esc or your phone’s Back button to return to the player with the last picture you viewed.

If a picture is damaged, the transfer stops or loading takes longer than 15 seconds, the player skips it in the direction you selected. Audio keeps playing. If all pictures fail, choose “Retry image” to reload the list. Tracks without pictures show the default artwork.

## Automatic collection and blacklist

Open Automatic collection rules in a custom collection to choose inclusion and exclusion conditions. All inclusion conditions must match; any exclusion match prevents collection. Count matches shows only the number matching the rule, including already collected and blacklisted works. You can also save the current library filters as an automatic collection. Saving checks existing works; new works and updated metadata are checked automatically. Changing or disabling a rule keeps existing members.

Collections have no 5,000-work limit and are browsed in pages. Select a page or keep selections across pages for batch operations. A failed batch stops further processing and reports completed and remaining items; retry the remaining selection after checking the error. Removing works adds them to this collection’s blacklist without deleting media. Copies with the same product code are excluded together; works without a product code use their local identity. The separate blacklist uses the same cards and list. Unblocking one or many entries, or clearing the blacklist, directly restores available works regardless of the rule. Missing works are only unblocked. These actions run without confirmation dialogs. Copying a collection copies its members, rules and blacklist into an independent collection.


## Subtitle splitting, model choices and task recovery

External AI model choices use the last successfully fetched list. Default models and splitting preferences are saved in Ruri without changing the external service’s defaults. Use **Refresh model list** to fetch a new list. Saved choices are kept. If the service removes a model or changes access, the next use reports a failure; check the service or choose another model.

Administrators can choose **Generate subtitles** in the player’s transcript area or the **Select transcript** menu. When you generate subtitles directly for one full track of known duration using a local model on the built-in service, recognition starts near your playback position and then covers the rest of the track. You can pause and resume playback on the task page. The current line appears as soon as it has been recognized. Seeking later does not change the processing order.

Choose **Review** to find long or repeated lines and lines that span a gap in the recording. Use **Preview recognition segment** to listen first. You can keep genuine repetitions or select **Re-recognize** under **Segment actions** to redo just that segment. Review hints leave the text unchanged.

If unsure, choose **Split & preview only**. For whispers, choose **Split by speech (VAD)** and leave **Skip parts without speech** unchecked. Ruri keeps the entire recording and tries to split at pauses. With skipping enabled, Ruri keeps short pauses and the audio around speech. It shortens longer pauses or splits the audio there. Quiet voices may be missed. If you use online recognition, the selected provider also receives the retained audio. **Split every 30 seconds** works without a detection model but may cut a sentence in two. Check the splitting method and model, then choose **Split and preview**. To generate subtitles right away, choose **Start generation**.

After a failed or interrupted run, choose **Open previous job** to keep your progress, or start a separate job with different settings. Retrying a mixed selection processes only the failed or interrupted segments.

In task details, use **Open download** or **Open subtitle task** to return to that task’s operation page. Items can open their work or folder. Retrying continues the original task and keeps completed items. Stop or retry an individual file, work or source. For a running batch, stop it or wait for it to finish before retrying failed items. Subtitle segments can still be previewed, adjusted and recognized separately on the subtitle task page.
