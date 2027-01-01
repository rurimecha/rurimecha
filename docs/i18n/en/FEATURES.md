# Rurimecha features

Rurimecha (Ruri) organizes and plays your own audio, ASMR, and video collection. Run a server on Linux or Docker (x86-64 or ARM64) or Windows x64, then connect with a browser or the separately installed Android app.

## Interface languages

- Administrators and members can wait for live subtitles or play audio first. Ruri uses existing subtitles when available and automatically saves completed tracks. Live and background subtitles share speech profiles.
- Inspect and audition actual recognition inputs and their original ranges while subtitles are being generated. Retry selected segments, recognize again with another model, adjust/merge/split/add ranges, skip/restore, split before recognizing, and save independent incomplete drafts. Save recognition/detection defaults per AI service, choose supported devices per local model, and pause, stop or resume CPU/GPU independently.
- Stop subtitle generation and keep progress, or confirm removal of the entire task, segments, recognition results and temporary audio. Original media, saved drafts and published subtitles are kept.
- Software and website support Simplified Chinese, Traditional Chinese, Japanese, and English, with manual selection or system language matching. Account choices sync after sign-in; anonymous choices stay on the device. Details, audio, and subtitle languages remain independent.
- Installers currently use Simplified Chinese. Management and CLI tools primarily use English. Historical release notes are maintained in Chinese and English.

## Organizing your library

- Import subtitles from a ZIP, a file or an existing upload. Match translated filenames by track number, adjust matches and decide which existing subtitles to replace.
- Administrators can select a playback group under Included content and choose Edit group subtitles to review tracks in order. Edit directly from the Subtitles list or preview and adjust timing on the waveform. Manual editing requires no AI license.
- Try repairing an unavailable library or confirm a database reset. Audio originals and device license files remain, and existing downloads can be reconnected. Check the device before installing a local model and reuse verified files.

- In **Works → ASMR**, find unnumbered audio and video by creator, title or tags. Open a work to filter and play tracks. Organize folders, edit track tags and extract stills from local videos.
- Browse ASMR by work or track, combine required and excluded tags, play matches across works and open the original folder.
- Exclude a folder and its subfolders or include them again from the folder menu. Restore automatic name detection and tags independently. Original files stay in place.

- Open People and tags from the library. Select an initial to browse names across the library. Use Combine filters to select people and circles together; tap a tag once to include it and again to exclude it. In the library, sort by release date or filter by writer and composer. Open a work to browse its subtitles or documents separately. For staff filters, choose a production role and select a name from the existing suggestions, or enter a name that is not listed. Results keep the role and name together as one condition, such as “Voice actor: 藤村莉央”. Removing it clears both while keeping the other conditions.

- Use the refresh menu on a folder or work to update details or images, read media information, scan, or organize files separately. You can choose the language and keep manual edits when updating details. Scanning and media inspection are available for local sources. If a work has no folder of its own and draws files from multiple local sources, choose the source to inspect.
- File-type filters stay during continuous browsing and temporary page changes within one source; another source or work starts with default file types. Filters can be cleared or saved explicitly.
- Choose All files in a work to browse every playback group’s files and attachments. Select a filename to read text, zoom in on an image, or page through a PDF.
- Delete individual works while keeping originals and ignoring their own files and ordinary subfolders; independent child works remain. Review and lift deleted-work and folder exclusions in Settings. Cleared information and references are not restored.
- With a valid license, open Ruri catalog from Home, a person or a work. Browse multilingual profiles, reviews, similar performers and notable works. Choose a local copy or search ASMR.one or DLsite. Each account can follow performers and circles and enable daily release checks.
- Open an ASMR creator profile to see the available profile image and overview. Switch the profile language at the top right.
- Search from the catalog home page or enter a full RJ code to open a work. Combine performers, circles and tags, hide works in your library and find recommendations based on collections, ratings and listening history.
- Look up a name or RJ code from a work, filtered results or **People and tags**. Move between your library, ASMR.one and Ruri catalog without retyping your search.
- Administrators can generate original, translated or bilingual subtitles, reuse existing captions and automatically save new SRT files. Edit subtitles from the player or file menu to adjust timing on a waveform, preview groups of cues, undo changes, recognize one cue again or translate selected lines.
- Administrators can review and reuse edited full transcripts and Chinese subtitles with no script specified. Submit several drafts from one job, close the window and review or retry translations by file.
- Administrators can generate subtitles from the player. Local recognition of one track prioritizes the current playback position. Follow recognized lines on the task page and select **Review** to listen to flagged segments and redo them individually.
- The download dialog and background tasks show transfer speed and the current direct connection or proxy without credentials. Stop and continue unfinished files from either entry. Audio and video from ASMR.one and compatible sources can generate subtitles without a prior download or another local source. Drafts offer original, translated, or bilingual editing and cue previews. Save subtitles to the matching download work folder or in Ruri.
- Filter the library by age rating, public rating, price, sales and advertised duration. Combine ASMR.one filters by touch and import directly from the results.
- Choose a card size or compact list for ASMR.one search results, favorites and playlists. Tap a cover to zoom and browse, a title to select files, or **In library** to open a saved work.
- Administrators, members and Android local library owners can view website favorites under **Folders → ASMR.one → My favorites**. Add or remove favorites on the ASMR.one website. In **Playlists**, manage **Liked**, **Marked** and your own playlists. Only the playlist you confirm changes.
- From **Home → Online sources → DLsite** or **Folders → DLsite → My purchases**, server administrators and Android local library owners can add tracks and VTT subtitles without downloading the package, or add and play a single track. Your purchase list stays private.
- People with library access can see the folders, file names and work details you add. Streaming requires your own DLsite account that owns the work. Downloaded files play after you disconnect from DLsite and take priority at matching paths.
- **Download package** extracts the original files into the built-in DLsite source by default. Server administrators can choose a different local source and share management of download tasks and retained packages. The Android local library uses app storage.
- Select folders, extensions or individual files when adding a work from ASMR.one or another compatible source. **Add and play** plays only the selected tracks and keeps files you added earlier. Use the play icon next to a track to add and play just that track.
- Search public files from **Home → Online sources → ASMRMoon** or **Folders → ASMRMoon → Browse online folders**. Server administrators and Android local library owners can sign in by email, add files or folders and start playback. Select restricted files individually. Your sign-in stays private.
- Server administrators and Android local library owners can open **Download tasks** on the ASMR.one, DLsite and ASMRMoon source cards. Choose **Test connection** on the DLsite card or sign-in screen to check the public sign-in page without sending an account name or password.
- When removing files or folders from ASMR.one or another online source, choose whether to delete the local files too. Local files are kept by default. Originals stay on the website.
- With an active license, server administrators and Android local library owners can enable DLsite, ASMR.one and ASMRMoon separately under **My library > Settings and management > Smart routing**. ASMR.one audio uses the usual network settings.
- Ruri periodically sends preset domains for enabled sites to the external DNS services listed in settings to look up available addresses. Domains and results may be public. Lookups include no account details, work information or signed links.
- **Check connection** checks public addresses for enabled sites. For ASMRMoon it checks both media hosts. Choose **Test connection** on the corresponding source card to check the ASMRMoon catalog or the DLsite sign-in page.
- **Refresh status** reads existing records. Check each domain’s last direct or proxied attempt, time and result, including the IP address and error status code when available. Turning the feature off keeps prior records. Ruri can still try existing addresses after a partial update. If the site rejects a request, check the network and proxy before retrying.
- Browse original media folders or organize files into works. Enable scanning, archiving, details fetching, and media information extraction independently, and adjust work membership manually.
- **Online sources** on **Home** opens the built-in ASMR.one, DLsite and ASMRMoon online views directly (members see ASMR.one and ASMRMoon). **Folders** includes permanent source cards for all three, each with its own proxy and server download folder settings. DLsite uses the work details proxy when its source proxy is blank. ASMRMoon uses the source proxy for browsing and sign-in. With Smart routing on, audio and video try a direct connection first and use the available proxy if the connection fails. ASMR.one sources added separately stay independent. The voice actor page opens the built-in source. Browse server folders or enter a path. Ruri checks write access when you save.
- Connect a read-only OpenList source, choose works or import automatically, stream, refresh folders, schedule scans, cache tracks and download files.
- Update an OpenList password on the source card, fetch details and images per remote source, fill in existing works and retry unfinished items.
- Add kikoeru-compatible libraries, search works, browse/filter circles, tags, and voice actors, and save selected works or files to your server as needed.
- Refresh local files in the download folders of imported online works, including local subtitles absent from the online source. Local files take precedence at matching paths, without adding another local source.
- Save compatible-source works to the server by selecting folders, files or file types in a tree. Keep folder structure, ask whether to overwrite or skip existing paths, and check progress, stop or retry unfinished files.
- Search by title, voice actor, circle, tag or product code. Enter part of an RJ code for suggestions. In the top bar, select **Audio works** or **ASMR** and optionally search titles only.
- Fetch RJ work details from DLsite or edit titles, descriptions, and images yourself. Keep Simplified Chinese, Traditional Chinese, Japanese, and English details together, viewing/updating each independently.
- Open other language editions from the work page. Choose a copy by source and folder for this visit or make it your preferred copy. Select playback format and description language independently.
- Search by original or translated filename, path or media title from the top bar or a folder. Play or open a result, or choose **Locate file** to highlight it on its page.
- Archived copies with the same product code share saved titles, descriptions, credits, tags and translations.
- Select and copy titles, paths, and work details.
- For a Kikoeru-compatible source, enter its address and optional proxy, then select Test connection before saving. Existing sources also offer this check. Success means the library can be browsed; it does not measure audio download speed.
- For online ASMR.one tracks, **Smooth playback first** uses a smaller version when available and **Quality first** plays the original. Switching keeps your position. When connected to a server on Android, turn on **Connect directly to source** to stream directly at either quality. Downloads always save the original. Once saved, the local copy takes priority. The next track preloads only after the current one is fully buffered.

## AI translation

- Choose a shared default and alternative models for work details, transcripts and display names. Select a model per run; failures do not switch automatically. Built-in and external AI services keep separate choices. After changing an external connection, select **Test and save**.
- Translate details and display names together. Keep credits and existing translations, with optional review before saving.
- The glossary includes 76 built-in entries that can be turned on or off individually. Edit, disable, delete, or add new built-in entries while keeping your prior choices. UTF-8 CSV import previews and export are supported. Matching terms are sent by default; expand the batch preview to make one-time adjustments without changing the saved glossary.
- Work, name and transcript translations run in the background with progress for each part and waiting or pause reasons. Cancel or prioritize remaining work. The last prioritized task goes first after current processing; closing a dialog keeps work running. Waiting requests survive restarts; interrupted processing needs a manual retry.
- Translate folder and file display names in bulk without changing files or paths. Undo automatic details or names separately while the task record exists. Later edits are kept.
- Import, edit and translate scripts, then export the original, translation or both. Scripts, subtitles, drafts and history are kept.
- Administrators can create timed subtitle drafts from audio, video, or a work. Choose transcription in the spoken language or Japanese audio to Chinese by the model description, then review, translate, and save. If the media folder cannot be written to, select the saved subtitle in Ruri during playback.
- Administrators configure providers, test models and choose proxies. Share the built-in AI service with LAN applications using separate revocable tokens; valid tokens can use all available text, speech recognition, and voice detection models, and permissions are checked again before queued work runs. Selected text and terms are sent to the AI service when started, and to online providers when processed, which may incur charges; when generating subtitles with an external AI service, the selected file's audio track is sent to the connected AI service after starting the task for recognition.
- Generate subtitles using local models or online OpenAI/compatible recognition models. Choose timed subtitles or text results. Recognition and retries send selected audio segments; tests use synthetic audio, while saving settings and splitting alone do not upload to the recognition provider.
- Manage local speech recognition, voice detection and translation models separately. Generate Chinese subtitles directly from Japanese with ChickenRice Q4 or transcribe Japanese with JA 51M or JA 760M on Android ARM64. Translate text with Hy-MT3 1.8B or 7B Q4 on desktop and Hy-MT2 1.8B on Android ARM64. Use models after download and verification, or run a manual test. Supported models can use a Vulkan GPU. Check size, progress, speed and proxy settings, pause and resume downloads or clear incomplete files. Choose ASMR VAD, Silero VAD or FireRedVAD for speech detection. View candidate sites before installation. Ruri selects the download site for each model and component automatically. Use **Deprecated** to keep using, downloading and managing older models.
- To cancel pending requests, open **Local model status** and choose **Clear queue** for CPU, GPU or Online. Confirm to cancel requests from all users still waiting in that queue. Each requester can see the reason and retry. Running requests, saved results and other queues are unaffected.
- In the Android device library, open **Manage local AI service** to check model status and memory use, release the model and resume waiting tasks. By default, the model is released after ten idle minutes with no waiting tasks. Server administrators can manage CPU and GPU queues separately.
- Request cleanup defaults to retrieved records. Clearing all finished records requires confirmation because uncollected results are lost; models, media and running work remain. Usage totals and date-filtered call history remain available, with retained failure details viewable and exportable by administrators.

## Playback, resuming, and collecting

- Play from works/folders, choosing available editions and formats such as sound effects, MP3, or WAV.
- Audio and video prefer matching subtitles in their own folder and also offer matches from other folders in the same work and source. Manual subtitle selections and Off choices are saved per file to your account.
- Follow subtitles and transcripts, set a sleep timer, resume progress, and organize collections/playlists. Administrators can create, edit, and convert transcripts.
- Web, Windows, and Android save and restore the current queue paused. Playback order, repeat, and shuffle are saved independently and kept when you clear or replace the queue. On Android, output format, loudness normalization, direct source connection, audio quality, video quality, and player volume are also saved independently.
- Swap channels, adjust balance, merge both sides, or keep one side and choose the output ear. Sleep Mode softens sudden loud sounds and stops after 1 minute–24 hours or the current track, with an approximately 30-second fade. The timer can be canceled separately. On Android, try **Reduce system audio effects** in **Player settings** to preserve the direction of sounds in binaural recordings. Results vary by device.
- Browse collections by work cards or lists. Individual audio/video files and clips in Sound drawer support search, filters, sorting, list/grid views, and selection across pages for playback, queueing, and adding to other lists. Smart discovery uses the same organization and saves directly as a collection.
- Playlists preserve exact tracks, duplicates, and order. Start at any item and continue through the full list, play one item or search results, or shuffle. Rename, reorder, and remove individual tracks, selections or whole groups with automatic saving; the current queue and original files are kept. Older custom collections become playlists on upgrade.
- Server playback of saved clips, normalized audio and converted media buffers in segments. For both original files and segmented streams, Ruri tries to reconnect and resume playback after a brief interruption.
- Audio pages, bottom controls, transcript windows, and local playback provide 10-second back/forward buttons; seeking while paused keeps playback paused.
- Pause while media loads or buffers. Open work details from a work name on the player page; screen readers announce the current time and total duration on the progress bar.
- Resize the transcript on audio pages. On larger web windows, keep the transcript open while browsing elsewhere. Android floating subtitles stay visible inside Ruri and over other apps, return after unlocking, and reveal the background and controls when tapped; these hide together after three seconds without interaction.
- The transcript list follows the app theme. Both the list and floating subtitles enlarge the current line; floating subtitles offer Ruri Violet, Crisp White, and Warm Gold styles. Windows floating subtitles stay on top, support dragging, long-line scrolling, and click-through locking, and can be unlocked or closed from the tray. Android floating subtitles allow complete reading of long lines. Windows and Android show the background and controls only during interaction; when they hide, only outlined subtitles remain.
- Move, resize and lock floating subtitles on Windows and Android. Long lines scroll automatically while locked. Unlock from the player. Browser pop-outs also support text resizing.
- Open Rurimecha from Start or add a desktop shortcut during installation. Windows needs no network input and new installations are local-only; an occupied port automatically uses an available one. Startup failure records are available in the data folder. See [connection recovery](USAGE.md#cant-open-the-library-after-changing-network-settings). Linux installation lets you choose and check the listen IP and port. Windows keeps your data and models by default on uninstall. Optional cleanup removes the entire `data` folder, including downloads and originals waiting to be imported. Move files you want to keep elsewhere first.
- View versions and download and install updates under **My library → Version and updates**. Server versions and updates require an administrator; Android users can update their own phone app. Windows installs and reopens automatically after confirmation. Android asks you to confirm installation in the system screen; app updates are also available from the connection screen. Update Linux and Docker through their host installation method.
- With an active license on the current server or phone, preview and save favorite ranges for replay or lists. Clips reference originals and need them to remain available.
- Linux, Windows, and Docker include media tools for loudness normalization, compatible transcoding, and embedded subtitles. See [media tools](USAGE.md#preparing-media-tools).
- Other WebDAV players can browse folders and play originals using Ruri credentials. Access is read-only. Configure certificates, separate HTTP/HTTPS ports, and optional HTTPS redirects.

### Video quality and transcoding limits

Open Player settings → Video quality while watching a video. Supported videos offer resolution and bitrate choices. When you switch, playback buffers and resumes at the current position. This applies to local sources and readable kikoeru-compatible videos. Videos that offer only Original format play if your device supports that format. Compatible playback in Auto uses a preset quality. If your connection slows down, choose a lower quality manually.

## Mobile listening and privacy

- On Android, the home page opens **Library on this device** or **Connect to a server** directly. Add a folder on the phone to browse and play files by folder or work. Server sign-ins have no fixed expiry and are kept when you close the app, lose the connection, the server is temporarily unavailable, or you switch to the local library. Retry once connected again. Sign in again after you explicitly sign out, the server confirms your sign-in is invalid, or you change to a different server address. Use background playback, media keys, full-screen video, and queue restoration.
- In the Android local library, refresh folders and works, read media information, and view background tasks. Browse ASMR.one or add a Kikoeru-compatible source and choose files to download to your phone.
- Android local playback supports original and compatible audio formats, video quality and audio track selection, and loudness normalization. You can prepare a compatible copy and export embedded text subtitles as WebVTT.
- Server downloads save selected original files of any type, all work editions/formats or a complete directory, to default Android app storage. No work descriptions, cached covers or generated transcripts are exported. Existing paths require Overwrite or Skip. View and delete all download records in **Background tasks > Download tasks**.
- Privacy mode hides covers, videos, and text, with a 3-second reveal. Android asks before speaker playback and pauses when headphones/Bluetooth disconnect.
- Delete individual history records or clear your own history, including resume positions.

## Shared use and moving devices

- Initial setup requires a random default administrator password. Windows desktop fills it in automatically; browsers show Windows, Linux, and Docker instructions. Choose your own password to enter the library; the default then expires.
- Enter your name and email on the [Ruri website](https://rurimecha.top/en/#application-form) and select **Get trial license**. Your key will arrive by email. Apply again with the same address whenever your trial expires. Activate within 7 days and use it for 31 days after first activation. Retry later or look up an existing license if the email does not arrive. A trial license provides two device slots. Activate the server and the Android local library separately, using one slot each.
- With an active server license, administrators can add accounts in **Settings and management > User management** and other accounts can sign in. Users share media and keep separate collections, playlists, preferences, and progress.
- Configure LAN ranges and per-user remote access. Nginx can provide HTTPS over an HTTP server; same-host Nginx and default Docker bridge deployment need no Trusted proxies entry.
- Inspect active device names, client types, sign-in IPs/times, and revoke unused sessions.
- Export system data, all work details, or one work; restore with new media paths. Missing media can retain details until files return and are scanned again.
- With an active server license, enable guests for password-free demo browsing and playback. Guests cannot save personal content; disabling ends guest access.
- Administrators can review problems and operation results, and enable detailed diagnostics in Settings while investigating an issue.
- Filter background tasks by status, view details beside the list on wide screens, and open and return on phones. AI batches report waiting and processing time; server downloads report file and phase progress. Recorded step timings and readable logs link tasks and results, with diagnostics available to administrators.
- Later successful scans, work organization and media information extraction clear the corresponding issues from **Needs attention**. Administrators can ignore log entries and finished tasks with failures individually or in batches. Members can ignore their own entries. Ignored records can be marked for attention again.
- Regular background task records and runtime logs are kept for up to 48 hours. Clear DLsite download records manually in **DLsite downloads**. After completion, details show unfinished items for retry; successes remain in the totals. Once a record expires, start again from its work or source. Library details, favorites, listening progress and subtitle drafts remain available.

## Listening statistics and recommendations

- Open Listening & recommendations from the sidebar or My library. Listening statistics shows your time, calendar, monthly trends, and leading works, voices, circles and tags. Choose 30 days, 12 months, a year or all time. The phone’s local library keeps its own listening statistics. Connect to a server to view that server’s statistics.
- In work details, select My rating and choose one to five stars. Open it again to change or remove your rating. Your account rates the whole archived work across its formats and playback groups. Cards show your rating separately from the public rating.
- For you offers You might like, Try something different and Listen again. Open a work or play it directly, and use Refresh picks to change the selection. Select a tag, circle, or voice actor on a recommendation card to see matching works in your library. Choose All tags to see more tags. Select Back to return to the same recommendations. Deleting a resume record keeps your statistics and ratings.

## Scope and limits

- Linux packages and Docker images are available for x86-64 and ARM64. The Windows installer is for x64.
- Compatible sources can play files provided by the source. Available video quality, transcoding, embedded subtitle and volume normalization options depend on the file and the media tools available to the server.
- WebDAV has no upload, rename, delete, or progress sync. Reverse proxies need a dedicated domain root; subpaths are unsupported.
- Web sessions show the browser and operating system. Use these alongside the sign-in time to recognize your sessions.

[Installation and user guide](USAGE.md)

- Each actual download directory becomes a local source with normal local organization. Real file/directory deletion requires confirmation; server deletion requires an administrator and never deletes upstream content.
- Local files are preferred, with a notice for different or unverified versions and a one-time server option. Connection failures, timeouts, or expired sessions return you to the sign-in page and keep the selected server address; cached server browsing is unavailable. Failure details open matching logs; members see only their own operations and administrators see global logs.

## Feedback to Ruri

- Send problems and suggestions to Ruri from the app, optionally previewing related logs. Logs share the description limit and are shortened without changing your description. Read replies through a private link, without an account or product license.

## Uploads and background extraction

- Administrators can upload, create folders, rename items, move files and folders in batches, delete items and extract archives in the server upload area, then move them into existing local-source folders to update the shared library. Available to Android clients connected to a server, not the local Android library.
- Single-step or multi-level extraction up to five levels, optional outer folder naming and original-archive deletion. Recognized split volumes are processed together; unsupported items are retained and reported.
- Archive filenames are read automatically; choose a supported filename encoding and extract again when an older archive has garbled names.
- One background extraction task at a time, continuing after the page closes. Enter a requested password, skip the archive or cancel. Name conflicts stop the operation without overwriting or merging files.

- ASMR.one and compatible-source audio offers the same output formats, normalization and seeking as local audio without a full download first. Complete local copies take priority. Direct playback on a phone retains the source playback method.

## Complete or delete a metadata language

- Administrators can open “More actions → Edit work metadata” from a work, choose the metadata language, and enter missing ratings, rating counts, age rating, prices and sales under “Product information”. Leave unknown values blank; enter 0 only when the value is known to be zero. Rating distribution records the number of people giving each of 1–5 stars. The average, total count and distribution are saved separately.
- Choose **Set language for all unknown details** at the top of the editor to assign the whole unknown record to one language; confirm again when protected details are involved, and protection remains after assignment.
- Saving reviewed translations also fills missing product facts, release information, languages and cover from the source language. Existing target values and manual edits are preserved.
- To remove a complete language version, select it in the editor, choose “Delete this language’s metadata” and confirm its language and scope. This shared-library action affects all users. It removes that work’s titles, introductions, credits, tags, language cover and product information, while keeping other languages, the shared default cover, media files and personal records. Automatic organization will not restore the deleted data. You can enter new information, translate again, or restore previously fetched information when available. Save or discard unsaved edits before deleting.

- Drafts show their original media filename and can be deleted from the picker or editor. Exports retain the complete media filename and language. Clear ended task records across all pages or explicitly discard and delete a pending result, while keeping media, downloads, saved information and subtitle drafts.

## Changing work covers and player backgrounds

- Administrators can change a work cover directly below the image, updating the default and active metadata-language covers together while preserving other language covers. The full audio player lets you browse folder images and pictures already downloaded for the same work. It skips unreadable images and stalled transfers and lets you retry if all images fail.
- Tap the picture to view it full screen, zoom, pan and switch pictures. Audio keeps playing, and the last picture you viewed stays on screen when you return to the player.

- Open Automatic collection rules in a custom collection to choose inclusion and exclusion conditions. All inclusion conditions must match; any exclusion match prevents collection. Count matches shows only the number matching the rule, including already collected and blacklisted works. You can also save the current library filters as an automatic collection. Saving checks existing works; new works and updated metadata are checked automatically. Changing or disabling a rule keeps existing members.

- Task details open the corresponding download or subtitle page and each item’s location. Retries continue the same task, preserve completed items and can target one file, work or source. Split and preview offers an explicit speech/30-second choice. External model lists are saved locally; manual refresh preserves selected models.
