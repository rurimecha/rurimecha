# 音视频串流、队列和字幕

所有路径相对于 `/api/v1`。同源网页使用 HttpOnly/SameSite Cookie，写请求验证 Origin/Referer；原生和外部客户端使用 `Authorization: Bearer <token>`。不接受 URL 令牌、媒体路径或工具参数。

## 开始播放

1. `GET /playback/status` 查询本实例的处理能力。`original=true` 表示提供原文件接口；`transcode` 表示当前平台和配置能启动外部媒体处理，具体编码器仍取决于部署环境。`processes` 是共享处理上限，`active_processes` 是当前占用；`startup_seconds`、`stream_seconds` 是启动和单次串流上限。
2. `POST /playback/resolve` 生成队列，或直接使用已知媒体节点 ID。
3. `GET /nodes/{node}/stream` 默认返回原文件。媒体元素及其后续 Range 请求都需要会话。同源网页由浏览器携带 Cookie；原生和外部客户端应在播放器网络数据源设置 Bearer 请求头。
4. 字幕通过独立接口读取；转码不烧录字幕。`start` 跳转后，字幕仍使用原始媒体时间轴，需要客户端将响应中的起始秒数加到输出时间。

内置 DLsite 来源的在线播放使用[站点授权](sites.md#dlsite-play-在线选轨)。`mode=original` 在仅在线时提供可播放版本，以实际 Content-Type 为准。读取音轨或字幕、Range 跳转和请求转码时须有自己的有效站点连接。失效返回 409 `site_expired`，不能以其他管理员的连接代替。整包发布后优先读取同路径本地文件，按共享库权限访问。作品资源摘要的 `source_id` 为作品根节点所属来源，没有来源时为空。

### ASMRMoon 原始播放

[在线目录](sites.md#asmrmoon-在线目录)的普通媒体通过当前会话请求 `stream?mode=original`，支持字节范围。播放受限文件需要当前会话有站点权限，不返回外部临时地址。媒体 HEAD 的站点错误可读响应头 `X-Ruri-Error-Code`，值为对应的 `site_*` 错误码。

在线播放遇到明确的代理连接失败时，GET 返回 `502 site_proxy_unavailable`，HEAD 返回 502 和 `X-Ruri-Error-Code: site_proxy_unavailable`。沿用原重试策略。重试耗尽后保留曲目和进度，提示检查代理。仅凭超时或普通 502 无法判断代理故障。

处理模式失败时，媒体 HEAD 可在同一头中返回 `playback_unavailable`、`unsupported_profile`、`media_information_required` 或 `media_decode_failed`。例如 `503` 与 `X-Ruri-Error-Code: playback_unavailable` 表示处理工具不可用，播放完整文件时可由用户选择原始格式。片段不能按完整原文件处理。不要根据普通 503 推断转换失败。

对该来源的 `.m3u8` 视频，直接请求 `GET /nodes/{node}/hls/index.m3u8?mode=original`，无需转码能力。按清单内的同源相对地址请求 `{序号}.ts?rev={修订}`，沿用当前 Ruri 身份。只支持有限时长、未加密的 MPEG-TS 点播清单。跳转使用播放器时间轴，不能附加转码、裁剪或响度参数。修订变化后重新获取清单。站点拒绝访问时保留登录，明确失效时重新连接。

### 按需分段播放

当 `GET /playback/status` 返回 `hls=true` 且客户端支持 HLS 时，服务器上的珍藏、音量标准化和转码播放可用 `GET /nodes/{node}/hls/index.m3u8`。普通原件仍用 `stream` 和字节 Range。旧服务缺少此字段，客户端可沿用原接口。分段播放需要可读的时长和可用的媒体工具，输入没有当前观察时会临时探测。字幕编辑、声道试听和指定结束时间的预览仍使用原来的接口。

1. 请求索引，例如 `GET /api/v1/nodes/<node>/hls/index.m3u8?mode=mp3&normalize=true`。索引使用下文的串流参数，排除 `channel` 和 `end`。每个参数只出现一次，值非空且最多 32 字节，索引规范化后的查询串最多 400 字节，原始查询串最多 512 字节。珍藏应带上 `clip_revision`。可用 `start` 裁掉前段，默认从 0 开始。播放器通常直接在完整点播时间轴内跳转。珍藏以片段起点为零。
2. 200 返回 `application/vnd.apple.mpegurl` 的单档点播索引。根据它的相对地址读取同目录的 `init.mp4` 和从 0 开始编号的 `.m4s`，原样保留查询串中的播放参数和 `rev`。每个请求都验证账号、来源和适用的珍藏权限。禁止把账号凭据放在地址里。初始段和媒体段返回 `audio/mp4` 或 `video/mp4`，支持段内 Range 和 206，越界为 416。响应禁用共享缓存。
3. 在这个接口中，`mp3` 和 `opus` 分别选择默认 192 和 96 kbps 的 AAC-LC 音频档。视频 `mp4` 使用 H.264 和可选 AAC-LC，默认音频为 128 kbps。音频为 48 kHz 双声道。仅珍藏或标准化可选 `original`，按音频兼容档或视频自动档输出。普通原始格式直传与旧 `stream` 的编码语义不变。
4. 段号越界返回 404。资源或选项修订过期返回 412，重新获取资源及索引。会话或权限失效时停止请求。临时网络错误仅重试失败的段。分段请求在探测媒体或开始转码前，每次最多等待 2 秒获取处理名额。等待期间断开请求即取消，超时返回 503 `playback_busy` 和 `Retry-After: 2`。处理失败的段不写入缓存。

每个请求按需处理一段视频或至多四段音频。音频约每 6.4 秒、视频约每 3.2 秒分段，准确时长以索引为准。处理进程完成即释放，中断请求会取消处理。服务器只短时保留已完成的分段供重试，进程内最多 128 项、16 MiB，有效期两分钟。停止播放无需单独发送结束或心跳。收听统计和进度上报不改变分段生命周期。

### 串流模式

`GET` 和 `HEAD /nodes/{node}/stream` 使用相同查询参数；不允许未知参数、重复参数和空参数值。

| 参数 | 默认值 | 语义 |
| --- | --- | --- |
| `mode` | `original` | `original`、`mp3`、`opus`、`mp4` |
| `video_quality` | `auto` | 仅 `mode=mp4`；`auto` 或节点 `video_qualities` 中的 id。显式请求不再允许的档位返回 400，不静默越过管理员限制 |
| `normalize` | `false` | 只能是 `true` 或 `false`；对有音轨的输出做单遍响度标准化 |
| `start` | `0` | 原始媒体时间轴秒数，有限数且在 0..604800 内；已知正时长时必须小于时长 |
| `end` | 不指定 | 原始媒体时间轴结束秒数，必须大于 start；已知时长时不能超出音轨；逐字节原文件直传不接受 |
| `channel` | 不指定 | 仅 `mode=mp3` 可选 `left` 或 `right`，从已探测的至少双声道音轨试听对应声道；必须同时传 end，范围最多30秒，不与 normalize 同用。单声道返回 `audio_channel_unavailable`，缺少当前媒体信息返回 `media_information_required` |
| `audio_stream` | 首个音频流 | 容器的绝对流 index，需要当前媒体信息 |
| `video_stream` | 首个非封面视频流 | 容器的绝对流 index，需要当前媒体信息；MP3 不接受此参数 |

`original&normalize=false` 是逐字节直传，不启动处理进程，不要求媒体信息提取成功。仅接受 `start=0`，不接受显式流选择；使用 Range 跳转。来源必须启用，节点必须是当前索引中的可用音视频文件，实际文件也必须可读。无探测结果时通过支持的音视频扩展名识别；有当前探测结果时以流描述为准。封面图片不算视频流。被替换为目录、特殊文件或根外符号链接的资源不可读取。

kikoeru 兼容来源的音频与本地音频使用相同的 original、mp3、opus 输出及 normalize、start/end、声道试听和音轨选择规则。完整保存的副本优先读取，否则从来源按需读取，不要求先保存整个音频。纯在线输入经过来源既有的代理、选路与目标地址校验，再提供给媒体工具；不把外部 URL 或来源凭据直接传给工具。按需提取的媒体信息仅用于当前播放，不写入来源观察。可读取、可探测且工具支持的视频也提供 mp4 画质。远程转码跳转效率取决于来源 Range 和媒体索引；来源不可用且没有本地副本时正常报告失败。

该来源的同目录外置字幕按普通目录规则列出；读取正文时优先使用完整保存的字幕文件，否则从来源读取。图片和文本附件也保留原目录路径，可由只读 WebDAV 访问。远端音轨的内嵌字幕提取不提供。

直传支持 `HEAD`、字节 Range（含后缀和多段）、`If-None-Match`、`If-Modified-Since`、`If-Unmodified-Since`、`If-Match` 和 `If-Range`。响应为 200、206、304、412 或 416。`ETag` 是基于当前文件大小/修改时间的弱校验标识，不是内容摘要；不能用弱 ETag 校验 `If-Range`，可使用 `Last-Modified`。多段 Range 返回 `multipart/byteranges`，416 返回 `Content-Range: bytes */<size>`。直传条件/范围错误可返回标准纯文本，不能假设所有错误都有 JSON 正文。

`opus` 默认输出 96 kbps Ogg Opus；`mp3` 默认输出 192 kbps、48 kHz、双声道 MP3，也可从视频提取音频；已知无音轨的视频返回 400。`mp4` 需要画面，输出分片 MP4、H.264 视频及可选 AAC 音频；画面按所选档位和管理员上限等比例缩小至偶数尺寸，不放大原画面，保留源帧率，音频为 128 kbps、48 kHz、双声道。纯音频不能请求兼容 MP4，静音视频可正常输出。不会把内嵌封面转成视频。

`original&normalize=true` 有音轨时重新编码音频，保留支持的容器及原音频编码；有画面时复制所选视频流。采样率、声道数尽量保持观察值，Opus 使用 48 kHz；重编码不保证逐字节、无损或保留全部标签、流、章节。支持 MP3、WAV、FLAC、M4A/M4B/ALAC、AAC、Ogg/Opus、MP4/MOV/M4V、MKV、WebM、AVI、WMA/WMV；音频编码限部署环境可用的 MP3/AAC/ALAC/FLAC/Opus/Vorbis/AC3/EAC3、部分 PCM/ADPCM、WMAv2。容器与编码组合也须可封装。AIFF、APE 等不支持的组合返回 422，可改用兼容转码。标准化目标为 -18 LUFS、真峰值 -1.5 dBTP、响度范围 11 LU；单遍处理不保证任意短片段达到精确目标。已知无音轨的视频请求原格式标准化时仍是直传，只允许字节跳转。

所有需要处理的响应为 200，`Accept-Ranges: none`，忽略 Range，且返回 `X-Media-Start`（秒，六位小数）。音视频起点使用 `start`，需要重新发起请求跳转；复制视频的标准化起点还受关键帧影响。输出不提供完整 `Content-Length`。HEAD 验证资源、参数与配置，不启动进程、不占用处理名额，也不保证实际解码一定成功。

示例：

```http
GET /api/v1/nodes/<node>/stream?mode=mp4&start=12.5&normalize=true&audio_stream=2
Authorization: Bearer <token>
```

处理需要 FFmpeg，缺失时其他接口和原文件直传仍可用。外部处理支持 Linux 和 Windows x64。Linux 要求 `/proc/self/fd` 可用，Windows 要求 FFmpeg 支持 `fd` 输入协议。音视频转码与内嵌字幕提取共享名额，默认 4 个。分段播放允许短暂等待，其他转码满额返回 503 `playback_busy` 和 `Retry-After: 2`。原文件直传和 HEAD 不占名额。默认等待首字节最多 20 秒，处理过程无输出限制为 30 秒，媒体响应单次写入时限为 5 分钟，单次串流最长 24 小时。断开或取消 HTTP 请求会回收对应子进程；重启后重新请求，不存在持久转码任务；完整零起点音频可写入容量有界缓存，详见 listening.md。

处理成功前才发送媒体正文；此前失败返回 JSON 错误。媒体正文开始后失败会中止连接/HTTP 流，客户端须将截断视为失败，再按原始时间位置重试。关闭响应体即可停止播放请求。挂载文件系统的阻塞读取不承诺立即中断。

## 队列解析

`POST /playback/resolve` 接受以下选择器之一，恰好一个必填：

```json
{"node_ids":["node-a","node-b","node-a"]}
```

```json
{"work_id":"work-id","group_id":"optional-group-id","format":"mp3"}
```

```json
{"directory_node_id":"indexed-directory-node-id"}
```

```json
{"playlist_id":"saved-playlist-id"}
```

`node_ids` 为 1..5000 项，每个 ID 非空且不超过 128 字节，保持输入顺序和重复项。单项请求仍要求资源可用。批量解析时，失效资源保留在原位置，客户端按 `available=false` 跳过。例如 `{"node_ids":["lost","node-b","node-b"]}` 中只有第一项缺失时，返回三项，可用状态依次为 false、true、true。直接向播放列表新增 ID 时仍须全部可用。目录递归展开，不受作品边界影响；按完整相对名称自然排序（2 在 10 前）。作品按成员 `play_order`、自然路径、ID 排序；默认仅使用作品默认组，未设置默认组时包含各组。`group_id`、`format` 只可用于作品选择，组必须属于该作品；格式优先使用归纳或人工成员中的 `media_format`；为空时使用支持的文件扩展名，仍无法判断的可使用 `__unclassified`。已绑定显式视角的成员仅默认视角参与作品展开，直接 `node_ids` 可选择其他视角。未绑定成员正常参与。作品/目录仅包含当前可用音视频，最多展开 5000 个候选文件，空队列返回 `items: []`。过多时须缩小目录或指定组/格式，不静默截断。

`prefer_account_defaults: true` 让作品选择使用账户偏好的播放组和源格式。收藏集或条目请求中，它同样作用于尚未固定文件的作品条目。显式播放组、格式和文件优先。解析结果的作品名与封面按当前账号的资料语言显示。

解析不保存队列，也不修改播放列表。响应 `items` 中每项包含：节点/来源/作品 ID、原始 `name`、显示别名 `alias`（无别名为空）、原始名字节 `name_base64`、`available`、`kind`、`has_audio`、`has_video`、可空时长和尺寸、观察标题/作者、作品原语言标题、`cover_ref`，以及 `information_state`（`absent/unprobed/current/stale/unavailable`）。非法 UTF-8 名称的 `name=null`，客户端可显示 alias 或自行替换不可显示字符。别名不参与格式判断、资源访问、搜索和排序。没有当前探测时的音视频类型是扩展名线索，不能据此保证文件有效或视频有音轨。队列可用性来自索引，实际开始播放会重新核对文件。

已有多语显示名的播放条目另返回 `localized_aliases`。客户端可按界面语言选择别名，使用[节点显示名规则](scanning.md)。

## 播放列表

播放列表只属于当前认证账户。每账户最多 100 个，每个最多 5000 项，名称为去除首尾空白后 1..100 个 Unicode 字符。

| 方法与路径 | 行为 |
| --- | --- |
| `GET /playlists?limit=50&offset=0` | 分页预设，按创建时间和 ID 排序；limit=1..500 |
| `POST /playlists` | `{"name":"夜間","node_ids":["node-a"]}`；省略 node_ids 创建空列表；201、Location、ETag |
| `GET /playlists/{playlist}` | 预设及实时索引解析后的 `items`，返回 ETag |
| `PUT /playlists/{playlist}` | 完整替换 `name`、`node_ids` 和 `groups`，省略 node_ids 表示清空 |
| `POST /playlists/{playlist}/items` | 正文为队列选择器，将展开结果追加到末尾 |
| `DELETE /playlists/{playlist}` | 删除预设，204；不修改文件、作品或索引 |

所有已有列表的写入必须携带该列表的 `If-Match: "<playlist-id>:<revision>"`。缺失返回 428，过期返回 412；更新成功 revision 增加并返回新 ETag。操作在同一快照下校验和保存，失败整体回滚，无 `force` 绕过。

保留顺序和重复节点。已有资源失效后仍保留其 ID 和占位条目，`available=false`，不再返回原名/来源/作品信息；可以重排或移除，新增节点须可用。通过已保存列表解析或追加时也保留不可用占位。列表重启持久化，解析与播放不会隐式修改列表或修订。

## 字幕

`GET /nodes/{node}/subtitles` 返回 `tracks` 和 `truncated`；`GET /nodes/{node}/subtitles/{track}` 返回对应正文。track 是服务返回的原样 ID，例如 `external:<node-id>`、`embedded:2`、`lyrics`，不能借此访问未关联节点。

外部字幕自动发现限定同来源、同直接父目录、区分大小写精确主体匹配；支持追加式 `track.mp3.srt`、替换式 `track.srt`，以及简繁日英后缀，如 `track.cht.srt`、`track.mp3.ja.vtt`；后缀及冲突规则见 [字幕关联](media-associations.md)。完整主体优先于剥离语言后缀，追加式对应媒体优先于同主体其他格式；同目录同时存在 `01.wav`、`01.wav.mp3` 时，`01.wav.srt` 不会出现在后者的自动轨道列表。有效人工关系可显式指定仍满足命名约束的配对。追加式轨道先排列。作品中现存、有效且纳入的人工字幕关联可跨目录；撤回/排除关联不继续提供正文。同名目录播放无需先归纳为作品。不按模糊前缀匹配。

已归档音视频提供同作品、同来源内其他目录的同名字幕候选，不再要求其他目录存在音频或播放组，不按类别或音效版本限制。同目录候选优先；作品候选按现有名称匹配优先级（完整媒体文件名优先于替换扩展名，字面名称优先于语言后缀解释）、来源内相对路径、节点 ID 稳定排序。支持现有 SRT/VTT/LRC/ASS/SSA/TXT，不规范化大小写、空格、全半角或轨号。完整音频文件名式字幕也保留在同主体名的其他音频格式间共用，不把 track.wav.mp3 当作 track.wav。不同候选不再因同优先级而隐藏，客户端默认选择首个可用轨道，也可手动切换。本目录字幕、应用内台本、内嵌字幕或歌词不隐藏作品内候选。跨来源候选不自动发现；已有合法显式关联保留。结果仍为 source=external、id=external:{字幕节点}；跨目录 label 包含来源内相对路径以区分同名文件，计入原有 32 轨道上限，超出时 truncated=true。读取正文时重新校验当前可用范围。推断不新增 subtitle-links，已有具体配对排除继续生效。编辑自动共享的字幕时在当前媒体目录另存，保留共享原件。

字幕列表新增 `selection`：null 表示没有账户手动选择，空字符串表示关闭，其他字符串为已保存轨道 ID。`GET /nodes/{node}/subtitles` 返回当前账户选择的 ETag。`PUT /nodes/{node}/subtitle-selection` 接收 `{"track":"external:..."}` 或 `{"track":""}`，必须提供该列表或上次成功更新的 ETag；返回更新后的字幕列表及 ETag。仅登录用户可写，普通成员可保存自己的选择，游客不可写。只接受当前列表内可用轨道或空字符串；不允许客户端指定文件路径。选择按账户与原媒体节点保存，珍藏片段共用其原媒体选择。修订过期返回 412，不自动重试覆盖。已保存轨道不可用时返回原 selection，客户端使用首个可用候选但不自动改写记录；轨道恢复后再次加载可恢复选择。自动选择不调用 PUT。节点或账户删除时选择记录级联删除。

支持 SRT、WebVTT、LRC、ASS/SSA 及同名 TXT 纯文本。读取上限 2 MiB、5000 cues、32 轨，截断通过 `truncated=true` 明示。UTF-8、带 BOM 的 UTF-16LE/BE 可确定解码，非 UTF-8 兼容推测 GB18030，响应 `encoding` 明示推测；不自动猜测其他日文编码。字幕语言优先使用有效人工/AI 关联中的 locale（包括显式 und）；自动发现从受支持文件名后缀推导，内嵌轨使用流标签。没有信息为 `und` 或空值，不用界面语言推断。简繁日英的 UTF-8/UTF-16 正文均可读取；不提供 Big5、Shift-JIS 等编码的手动选择；请先将文件转为 UTF-8。

内嵌文本字幕通过外部工具按需提取；图形字幕列为 `unsupported`。歌词使用当前节点媒体标签中的 lyrics/unsyncedlyrics/lyrics-*，既可返回带时间歌词也可返回普通文本。没有当前媒体观察时不提供内嵌轨和歌词；已有可用的外部字幕不依赖媒体探测或 FFmpeg。

列表不读取正文，`state=indexed`、`cue_count=0` 和 `timed=false` 不代表已解析为空；读取单轨后 `state=ready/unavailable`，返回 `cues`、`cue_count`、`timed`、可选 `text`。cues 使用 `start/end` 秒和纯文本 `text`。移除常见字幕标记与 ASS 样式指令，保留重叠和多时间戳 LRC，LRC 正 offset 表示提前、负值表示延后；零时长歌词延续到下一个更晚时间戳，最后一行用已知媒体时长或 5 秒兜底。客户端始终按纯文本渲染，不将字幕内容当作 HTML。ASS 复杂排版、动画和绘图不在此纯文本接口中重现。

台本编辑、格式转换与确认覆盖见 [台本编辑接口](subtitle-editing.md)。

## 错误及跨域

除通用错误外：`503 playback_unavailable` 为外部处理不可用，`503 playback_busy` 为名额占满，`422 media_decode_failed` 为处理未产生有效输出，`422 unsupported_profile` 为不支持的编码/容器/字幕类型，`409 media_information_required` 为选择流或保留编码处理需要当前媒体观察。文件变化后原文件仍可直传；需要技术信息的请求须重新扫描并提取。来源停用、删除、索引缺失或单个文件无法打开返回 404。

本地来源根目录打不开时，媒体请求返回 `409 source_unavailable`。例如 `HEAD /nodes/{node}/stream` 返回 `X-Ruri-Error-Code: source_unavailable`，不返回路径。保留当前曲目、队列和进度，恢复后可从原处重试。`409 site_expired` 表示站点登录过期，需重新登录对应站点。

允许的浏览器 Origin 沿用全局配置。预检支持 HEAD、Range、If-Range 和条件请求头；暴露 `ETag, X-Request-ID, Location, Accept-Ranges, Content-Range, Content-Length, Last-Modified, X-Media-Start, Retry-After`。媒体响应与其他接口一样不允许共享缓存。播放器需要显式处理代理、浏览器及自身超时，不能把网络重试等同于后台任务恢复。


媒体信息字段编辑会反映到播放解析的标题、作者、时长及流描述；没有成功观察时 information_state=unprobed。写事件失效后，播放只继续使用扩展名线索与人工补充，自动技术观察不再作为显式选流/处理依据；普通原始直传仍可用。编辑与重置见 media-probe.md。

同源网页的播放接口、图片、字幕和媒体流统一使用登录返回的 HttpOnly 会话 Cookie，HTTP/HTTPS 均保留 Range/流式响应；原生与外部 API 客户端继续使用 Bearer。无需 Service Worker 或 URL 令牌。详见 [账户与会话](accounts.md)。

### 有序收藏集与作品块

Selection 另外接受 collection_id 或 entries，与 node_ids/work_id/directory_node_id/playlist_id 互斥。收藏集条目、展开与限制见 presentation.md。Item 的 selection_* 字段携带作品/单曲的出现身份；相同作品多次加入队列不能合并身份，显式加入的单曲不会因其属于某个作品就自动合并到作品块。

## 当前音频配置与缓存

当前新增 Opus、可选码率、完整音频缓存及逐节点配置协商，见 [收听与协商](listening.md)。播放列表仅属于当前账户，解析任意其他账户列表或收藏集被拒绝；归档收藏集共享且只读。缓存失效、容量及生成输出的跳转差异均以该契约为准。


## 加入时分组与平铺媒体（当前格式）

作品、目录和整个收藏集解析后都返回普通媒体项，可选 `queue_group` 描述这次加入的组合：`{id,kind,source_id,title}`。kind为work/directory/collection；id标识本次出现（最多160字节），source_id标识来源（最多160字节），title为加入时名称（非空，最多1000字符）。它不改变媒体的work_id、作品播放版本/格式，也不是媒体项或播放占位。未分组的曲目省略该对象。

同一解析中的组必须连续，重复组ID的其他字段必须完全一致。作品或目录每次解析产生新组；collection_id解析把全部所选曲目放入一个新的外层收藏集组，不创建嵌套组。Playlist解析保留已经保存的分组。客户端把同一结果多次加入当前队列时，必须为每次加入重新分配独立组ID，不能按来源ID合并。

Playlist / PlaylistDetail新增 `groups` 数组，与 `node_ids` 逐项对应，每项为QueueGroup或null；重复node_id仍是独立出现。创建/完整替换可提交groups，省略或空数组表示全部不分组；非空时必须与node_ids等长。完整替换同时替换名称、曲目顺序和分组；412保留草稿，不能丢弃groups后盲目重试。追加作品、目录或收藏集时保留来源分组；追加另一个列表时保留其平铺组合，并为追加的组分配新ID，重复追加不会合并。

组内重排不改变所属组，拖出则清除该项分组并把它移至组外；最后一项移出后组自然消失。组只由成员描述，没有单独的空组记录。来源移除时按同一出现位置同步裁剪node_ids/groups；不修改其他来源的曲目和组。分组描述不作为授权依据，真实媒体仍按当前账户和节点可用性校验。失效媒体不返回其当前文件资料，但账户自己保存的queue_group标题和来源摘要仍保留。

## 按目录筛选结果播放

`POST /playback/resolve` 和 `POST /playlists/{playlist}/items` 的 Selection 增加 `node_query`，与 node_ids、work_id、directory_node_id、playlist_id、collection_id、entries 互斥：

```json
{
  "node_query": {
    "source_id": "source-id",
    "filter": {
      "parent_id": "directory-id",
      "recursive": "true",
      "formats": "wav,flac",
      "sort": "name",
      "sort_order": "asc"
    },
    "start_node_id": "optional-matching-playable-node-id"
  }
}
```

filter 接收[目录节点查询](scanning.md)的全部非分页字段，值均为字符串；不接受 limit/offset 或未知条件。必须提供 parent_id，source_id 指定时必须与目录一致。解析在同一读取/写入快照内使用完整筛选和显示顺序，仅选当前可用、可播放的文件，不依赖客户端当前页。只选目录或非音视频条件时不会扩大成整个文件夹播放。

start_node_id 省略时选择全部；提供时必须是筛选内可播放文件，结果从该文件开始并保留之后的顺序，否则 404。完整匹配可播放文件超过 5000 时整体返回 400，不静默截取；列表追加失败不更改原列表。每次按 node_query 解析标记一个新的目录组合，标题取所选目录；重复追加保留独立出现项。该操作不修改浏览条件、媒体或当前设备队列。

收藏集追加仍使用现有有序条目契约；客户端可以将解析后的完整播放快照转为单曲条目保存，不把 node_query 作为持久目录订阅。

## 视频进度预览

`GET /nodes/{node}/video-preview?second=42` 返回 JPEG，画面按原比例缩小至最多 320×180 像素。请求使用媒体源时间，按 5 秒间隔向下取样。已有缩略图缓存设置也控制预览图缓存，成功响应支持 ETag。缓存命中前仍检查该文件是否可访问。取图需要 FFmpeg 并受播放进程额度限制。遇到忙碌、预览不可用或未安装 FFmpeg 时，客户端仍可用时间和章节定位。


## 虚拟播放条目

node_ids 和自定义收藏集的单曲 node_id 保存不透明的播放资源 ID。解析结果可附 resource_kind、source_node_id 和 resource_revision。原文件省略这些字段。虚拟资源的时长、字幕及跳转均采用该资源的时间轴。可用输出以 playback 能力响应为准，客户端保留虚拟 ID 保存队列和列表。明确单项请求失败会报告错误，混合显式选择和保存列表可返回 unavailable 占位，客户端跳过不可用项。

普通文件的直传和转码协议继续按本文定义。虚拟资源的创建与授权专用契约由产品另行提供。


应用内台本以application:轨道出现在同一字幕列表，source=application。它绑定媒体节点，优先列出，仍计入32轨道上限。列表不读取正文；选中后通过同一GET subtitles/{track}获取文字和时间，和文件台本一样参与播放器高亮与珍藏片段裁剪。

## 收藏集升级后的播放列表

数据库 v5 将旧自定义收藏集迁移为所属账号的持久播放列表。保留成员顺序、已有的作品曲目清单与删减、分组、重复出现和已保存的失效资源 ID。没有曲目清单的作品按升级时的默认播放组、原有格式限制与默认视角展开；已知缺失文件保留为不可用项。无法还原曲目清单的作品记入 `migration_notes`，不伪造媒体。每个列表最多 5000 首，过长结果按顺序拆为带编号的多个列表；迁移允许保留超过日常新建数量上限的已有内容，日常新建限制仍为每账号 100 个。

Playlist/PlaylistDetail 返回只读 `migration_notes: string[]`，普通列表为空数组，编辑时由服务端保留。名称上限为 300 个 Unicode 字符，以保存旧收藏集名称及拆分编号。当前设备队列由用户从已保存列表载入，数据库升级不替换设备队列。


### 视频画质与管理员限制

`GET /nodes/{node}/playback` 增加 `video_qualities`。每档包括 `id`、`max_height`、`bitrate_kbps`（音视频总预算）和 `video_bitrate_kbps`。档位参考 Jellyfin 的分辨率与码率预算交互，按源尺寸与管理员上限筛选/收窄并去重。视频保持 H.264/AAC 兼容输出；原格式直传须由客户端确认可播放。`auto` 在可用档位中选择不超过 10 Mbps 的首档，不能理解为连续网速自适应。手动选择兼容档位会转码；不自动做无损换封装。

能力检查采用媒体探测与当前 FFmpeg 编解码能力；缺少工具、无法读取/探测、无画面或缺少所需编解码器时，普通视频只返回原格式。探测与工具检查受超时、输出量和共享进程上限约束；繁忙或暂时不可读时可重新查询。能力检查不保证后续损坏数据或上游断线仍能播放。切换档位按源时间重开输出，会重新缓冲；不创建持久转码任务。

管理员 `PUT /settings/processing` 增加 `max_video_height`（0 或 144..4320）、`max_video_bitrate_kbps`（0 或 128..120000）和 `transcode_threads`（0..64，0 保留单工作线程默认值）。分辨率/视频码率 0 表示不设额外上限。保存后对新任务生效，已启动的任务不强制中断；原格式直放不受限制。线程配置限制各编解码/滤镜工作池，最多使用可用 CPU 数，不代表整个 FFmpeg 进程的 OS 线程总数。已有设置缺省为 0，使用原有版本化设置文档存储，无数据库结构变更。编码码率是码率控制预算，不是 HTTP 每秒传输字节的硬限速。

### ASMR Online 音质选择

队列项 `audio_quality_selectable` 为 true 时，客户端可为原始播放请求附加 `audio_quality=smooth|quality`。省略时保持原音频；官方客户端的常规播放沿用本地输出设置，仅手机直连保留此来源音质选择。smooth 使用该曲目当前的 `streamLowQualityUrl`，未提供时使用原音频；已完整下载到服务器时始终使用本地原文件。不同音质的字节长度、Content-Type 和 ETag 可不同，Range 相对于所选音频；切换时重新打开流并恢复秒数，不复用旧文件的字节偏移。源站请求失败正常报告，不静默切换为更大的文件。此选项不启用服务器转码，也不改变保存到服务器的文件。网页与 Desktop 仅在当前曲目完整缓冲后预加载下一首；浏览器没有完整缓冲时不提前抢占下载带宽。

## 自动收藏集与分页成员

自定义收藏集不设作品总量上限。`GET /collections` 和自定义集的 `GET /collections/{collection}` 返回元信息、`work_count`、`node_count`、`blacklist_count`、`rule`、`rule_state`，`items` 为空。通过 `GET /collections/{collection}/entries?kind=work&limit=50&offset=0` 分页读取成员，省略 kind 可读取作品和文件；响应含 items/total/limit/offset/collection。归档集继续由整理结果管理。

规则为 `{enabled, include, exclude}`，include/exclude 都是作品筛选参数名到字符串值的对象。包含条件全部满足；每项排除条件命中即排除。数值上下界、发布日期起止、制作人员和职责、关键词和范围分别作为完整条件。排除标签中任一标签命中即排除；可以仅设置排除条件。规则不接受排序、分页、work_ids、group_by、node_id。标题/标签/商品字段按当前账户所选资料匹配，时长使用秒。`POST /collections/rule-count` 接收规则，返回 matched_count；计数包含已经收录和被黑名单排除的作品，不表示本次新增数。

创建时可附 rule；`PUT /collections/{collection}/rule` 保存启用规则后开始分批检查现有作品，停用保留现有成员。新增作品和相关资料变化会触发后台增量检查，只添加、不反向删除。rule_state 为 idle/checking/failed；失败停止该规则，用户重新保存规则可重新检查，未完成不伪装为成功。修改规则或黑名单与自动追加互不覆盖；后台追加不推进用户编辑 revision。

`PATCH /collections/{collection}` 仅重命名。`POST /collections/{collection}/items` 每次追加最多 200 条；`POST /collections/{collection}/items/remove` 接收 entry_ids，最多 200 条。作品移除同时保存本集黑名单，商品号使用平台及标准化编号，无商品号使用作品 ID；同商品号其他本地副本也从本集移除。文件成员只移除引用，不加入作品黑名单。批次事务失败整批回滚，客户端停止后续批次，保留之前已完成批次并报告剩余数量。

`GET /collections/{collection}/blacklist` 分页返回 key/work_id/name/available/work，已不存在的作品保留身份及名称且仍可解除。`POST .../blacklist/remove` 接收 keys（最多 200）；`POST .../blacklist/clear` 接收空对象，每次由服务端选择至多 200 条。解除直接把当前可用的同号作品加回，不要求命中规则；作品不存在则只解除。响应为 removed_count/restored_work_count/unavailable_count/collection。清空操作使用返回的 ETag 继续调用，直到 blacklist_count 为零；遇错停止，不下载全量 ID。所有修改沿用 If-Match，412 不自动覆盖。

复制同时复制成员、规则、启用状态和黑名单，副本独立。个人成员、规则、黑名单按账户隔离，其他账户访问返回 404。现有整份 PUT 为显式替换接口；新版客户端使用分页和按条增删，不以整份 PUT 更新局部成员。收藏集容量与单次播放队列 5000 首曲目限制互相独立。
