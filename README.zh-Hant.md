**[▶ 嗶哩嗶哩｜專為 ASMR 和同人音聲打造！Ruri 音聲管理與播放工具介紹](https://www.bilibili.com/video/BV1xSC2zqEv4/)**

# Rurimecha · 你的私人 ASMR 與同人音聲作品庫

[简体中文](README.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [English](README.en.md)

> *「主人，音聲庫我已經整理好了。今晚想從哪一部接著聽？」*

**Rurimecha（簡稱 Ruri）** 幫你整理和收聽自己收藏的 ASMR、同人音聲與影片。加入既有媒體資料夾即可依封面、聲優、社團、標籤或 RJ 編號找作品，選好音效版或格式後邊看台本邊聽，下次從上次的位置繼續。

[線上示範](https://asmr.rurimecha.top/) · [下載正式版](https://github.com/rurimecha/rurimecha/releases/latest) · [官網與使用指南](https://rurimecha.top/zh-hant/) · [安裝與使用手冊](docs/i18n/zh-Hant/USAGE.md) · [功能一覽](docs/i18n/zh-Hant/FEATURES.md)

> **目前正式版** [v0.3.6](https://github.com/rurimecha/rurimecha/releases/tag/v0.3.6) · `0.3.6+68`
>
> 使用 Android 連線至伺服器時，請將手機應用程式和伺服器更新至相同版本。

想先體驗介面與播放，可開啟[線上示範站](https://asmr.rurimecha.top/)並在登入頁選擇「訪客體驗」（訪客不會儲存收藏與收聽進度）。Ruri 不提供音聲作品，請加入自己擁有的媒體檔案。

![Ruri 作品庫範例，顯示封面、聲優、標籤與底部播放列](docs/screenshots/library.webp)

**快速入口：** [Windows 安裝](docs/i18n/zh-Hant/USAGE.md) · [Linux / Docker 安裝](docs/i18n/zh-Hant/USAGE.md) · [Android 收聽](docs/i18n/zh-Hant/USAGE.md)

---

## 為什麼用 Ruri 整理你的音聲收藏

- **保留原目錄，兩種方式瀏覽：** 直接加入硬碟、NAS 或手機裡的資料夾，原檔留在原地不移動。想依原資料夾找就看「目錄」，想依封面逛就看「作品庫」。
- **多版本與多格式，聽你想聽的那一份：** 音效版、無音效版、特典與 MP3 / WAV / FLAC 清楚分開，播放前隨手切換。支援儲存多語作品資料，邊聽原版音訊邊看中文介紹。
- **記得什麼，就能用什麼找：** 用標題、部分 RJ 編號、聲優、社團或標籤組合就能快速定位作品，也能依分級、評分與是否有字幕篩選。可為 RJ 作品取得 DLsite 資料或手動編輯，也支援瀏覽內建 ASMR.one 與 Kikoeru 相容音聲庫。
- **台本字幕與續聽，睡前更省心：** 播放時同步跟隨時間軸台本與字幕（網頁支援台本浮窗，Android 支援懸浮字幕），搭配睡眠定時與 ±10 秒跳轉。隨時暫停，下次自動接上進度。
- **電腦、網頁與手機，線上離線都能聽：** 裝在 Windows、Linux 或 NAS 上即可用瀏覽器或唯讀 WebDAV 播放器收聽。Android 既可獨立整理手機本機檔案，也能連伺服器把選中的作品版本、目錄或單檔下載離線聽。
- **收藏、推薦與隱私保護：** 用收藏集整理作品、用播放清單記住曲目順序；在「收聽與推薦」查看統計與推薦，在作品詳情裡打私人評分。身邊有人時一鍵開啟隱私模式遮住封面與文字，點小眼睛可暫時看 3 秒。

完整能力清單見 [功能一覽](docs/i18n/zh-Hant/FEATURES.md)。

---

## 無需授權與授權增強

Ruri 僅供個人非商業使用，基礎整理與日常收聽無需產品授權；進階功能依所用媒體庫啟用授權：

| 使用範圍 | 說明 |
| --- | --- |
| **無需授權即可使用** | Android 本機媒體庫的整理與播放；內建管理員（`admin`）透過網頁、Android 或唯讀 WebDAV 使用伺服器媒體庫的日常整理、搜尋篩選、多版本與台本播放、收藏統計、隱私模式、上傳解壓、離線下載及備份遷移。 |
| **需要授權增強** | **多使用者帳號**與**訪客體驗**（伺服器授權）、**珍藏片段**（儲存喜愛的音影片片段以便重聽，播放需原檔案可用）、**AI 能力**（翻譯作品資料/台本/顯示名稱，語音辨識產生字幕草稿）、**智慧選路**（輔助存取 DLsite 與 ASMR Online）。 |

> **測試授權與費用：** 測試期間可在 [Ruri 官網](https://rurimecha.top/zh-hant/) 憑電子信箱免費領取測試授權（發放後 7 天內啟用，啟用後可用 31 天，到期後可用同一信箱再申），每份含 **2 個裝置名額**（伺服器與 Android 本機各占 1 個）。預計正式收費為每台裝置人民幣 5 元/月或 30 元永久授權，最終以正式公布為準。

---

## 從這裡開始：安裝並完成第一次播放

### 1. 選擇適合你裝置的安裝方式

| 使用裝置 | 安裝方式 | 參考文件 |
| --- | --- | --- |
| **Windows x64 電腦** | 下載 `.msi` 安裝檔連按兩下安裝（無需命令列），從開始功能表開啟 **Rurimecha** | [使用手冊](docs/i18n/zh-Hant/USAGE.md) |
| **Linux x86-64 / ARM64 電腦或 NAS** | x86-64 選 `amd64`，ARM64 選 `arm64`，解壓後執行 `sudo ./install.sh`（需 systemd 與 glibc 2.35+） | [使用手冊](docs/i18n/zh-Hant/USAGE.md) |
| **Docker（x86-64 / ARM64 NAS 或主機）** | 下載 [`compose.yaml`](https://raw.githubusercontent.com/rurimecha/rurimecha/main/packaging/docker/compose.yaml)，於 `.env` 填寫映像版本與媒體路徑後執行 `docker compose up -d` | [使用手冊](docs/i18n/zh-Hant/USAGE.md) |
| **Android 手機** | 安裝對應架構 `.apk`（主流手機選 `arm64-v8a`），可直接使用「本機媒體庫」或「連線伺服器」 | [使用手冊](docs/i18n/zh-Hant/USAGE.md) |

### 2. 首次設定管理員密碼（僅伺服器）

- **Windows / Linux / Docker 伺服器：** 首次開啟需為 `admin` 設定自己的密碼。Windows 桌面視窗會自動填入預設管理密碼，直接輸入新密碼即可；Linux 與 Docker 先依頁面提示讀取 `default-admin-password.txt`（Linux 執行 `sudo cat /var/lib/rurimecha/default-admin-password.txt`，Docker 執行 `docker compose exec core cat /data/default-admin-password.txt`），再設定新密碼登入。
- **Android 手機：** 選擇「本機媒體庫」**無需設定伺服器密碼**，直接進入下一步加入手機資料夾；選擇「連線伺服器」時，填寫已執行伺服器的網址並用既有帳號登入。

### 3. 加入你的媒體資料夾

1. 在首頁點選「新增媒體資料夾」（伺服器選存放音聲或影片的目錄，Docker 選容器內對應路徑 `/media/library`；Android 本機庫直接選擇手機中的資料夾）。
2. 依需要勾選自動掃描、歸檔、資料取得等選項並儲存。

### 4. 查看背景工作並開始播放

- Ruri 會在背景掃描並整理目錄，可在「背景工作」查看進度與結果；若出現異常，檢查目錄路徑或讀取權限後可再次執行。
- 完成後，從「目錄」或「作品庫」開啟任一作品即可播放。

**區域網路存取**  Docker 範例預設僅允許主機本機存取。若要從手機或其他電腦連線，請同時設定連接埠對應和 Ruri 的「區域網路範圍」。手機上的 `127.0.0.1` 指手機本身。

**檢查更新**  Android 啟動時會檢查應用程式更新。Windows 和網頁版會在管理員登入或恢復登入後檢查更新。發現新版時，按「查看更新」選擇安裝方式，安裝套件不會自動下載。若使用舊版或已關閉自動檢查，可在「我的 → 版本與更新」中按「檢查更新」。

---

## 介面預覽

以下截圖使用虛構作品、自製封面、靜音音訊和範例台本。

### 目錄瀏覽：保留音效版、無音效版與特典原有層級

![目錄瀏覽保留無音效版、特典和音效版的原有資料夾層級](docs/screenshots/folders.webp)

### 作品詳情：資料、標籤、多版本與檔案一目了然

![作品詳情顯示封面、標籤、播放組切換與收錄檔案](docs/screenshots/work.webp)

### 播放與台本：同步跟隨時間軸台本與底部播放控制

![播放頁顯示封面、右側時間軸台本與底部播放控制列](docs/screenshots/player.webp)

### 背景工作：查看掃描記錄、狀態、耗時與日誌入口

![背景工作顯示目錄掃描工作清單、完成狀態、耗時統計與日誌入口](docs/screenshots/jobs.webp)

---

需要串接其他用戶端或開發自己的工具，請查看 [公開 API 文件](docs/api/README.md)（日常安裝與使用無需閱讀）。

## 免責聲明與使用限制

Rurimecha 僅供個人非商業使用，不提供、託管、銷售或分發音聲作品。媒體檔案由使用者自行加入，或來自使用者自行設定的第三方來源。請遵守內容著作權、來源服務條款及適用法律，向他人開放媒體庫前請確認你有權分享其中內容。

上述個人使用條款僅適用於 Rurimecha 自有軟體。隨安裝套件提供的 FFmpeg 與 FFprobe 依 GPLv3 或更新版本提供，可依該授權使用、修改與再分發。請至安裝套件所在的發行頁附件下載對應原始碼，或在 Android 開啟「版本與更新 → 第三方授權條款」查看授權並下載原始碼。其他第三方元件依各自授權使用。[發行下載](https://github.com/rurimecha/rurimecha/releases) · [完整條款](README.md#免责声明)
