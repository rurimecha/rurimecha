# 用户界面配套接口

以下路径省略 `/api/v1`。全部要求已登录账户；管理操作另需管理员角色。同源 Web 使用 Cookie，原生接口保留 Bearer。ID、修订和 ETag 均按字符串处理。Cookie 写入仍验证同源；个人偏好、收藏集和列表按账户隔离，共享媒体库供各账户浏览。

## 外观与浏览偏好

`GET /account/preferences` 返回 ETag 和 `{theme,cover_tint,compact,work_grid,work_sort,filter,directory_browse,resource_browse}`。默认 system、封面取色开启、非紧凑、网格、newest、空筛选。`PUT` 携带该 ETag 完整替换；保存已应用筛选，不保存表单草稿。filter 支持 `library_type=doujin|asmr` 和已应用的 `search_scope=all|title`；省略时网页默认同人音声，API 本身不限制分类。`work_sort` 可保存 newest、title、code 或 released。分类与最近入库等排序并行，切换重置分页；ASMR 隐藏作品编号排序和编号搜索提示。可选 smart_path、prefer_effects 控制智能目录与效果音偏好；audio_format_order、video_format_order 分别为音频、视频的不重复小写字母数字格式优先列表；未指定时使用客户端默认排序。偏好独立持久化，不改变媒体资料。过期修订为 412，不自动覆盖。

`GET /info` 包含 `remote.cover_cards` 时，完整偏好对象中可带 `"asmr_view": "large"`。该字段仅控制 ASMR.one 全部作品、搜索结果、收藏及播放列表的作品显示。可选值为 `grid`（标准卡片）、`large`（大图卡片）和 `list`（紧凑列表），缺省或空字符串按 `grid` 处理。不影响本地 `work_grid`，其他值返回 400。与其他账号偏好使用同一修订和完整替换规则。

目录和作品资源使用独立的偏好，不互相改变作品库网格与筛选：

```json
{
  "directory_browse": {
    "grid": false,
    "sort": "name",
    "sort_order": "asc",
    "filter": {},
    "saved_filters": [
      {"id":"preset-id","name":"无损音频","source_id":"source-id","parent_id":"folder-id","filter":{"formats":"wav,flac","recursive":"true"}}
    ]
  },
  "resource_browse": {"view":"media","mode":"directories"}
}
```

目录默认列表、名称自然升序和空条件。directory_browse.filter 和 saved_filters[].filter 保存节点查询的已应用非空字符串条件，允许 q、sort、sort_order，禁止 parent_id、limit、offset；真实范围使用已保存条件外层的 source_id、parent_id。saved_filters 每项含独立 id、名称和原来源/目录范围，重新打开时按当前节点查询校验，不把失效目录替换成全库。resource_browse.view 为 media/all/audio/video/image/text/subtitle/document，mode 为 directories/categories；默认 media/directories。目录和资源两个对象在当前偏好格式中均为必需。每个账户最多保存 100 条；id 为 1..64 个 UTF-8 字节且在数组内唯一，name 必须非空白且至多 120 个 Unicode 字符，source_id、parent_id 和字符串映射 filter 均为必需。保存仍使用完整偏好对象和当前 ETag，不保存未应用草稿。

GET 读取到不符合当前格式的已保存偏好时，返回 HTTP 200、当前默认偏好、只读字段 `needs_resave: true` 和原记录的 ETag。浏览和播放继续使用默认值。旧值保留至本人主动保存，客户端提交完整 PUT 前移除只读字段。保存成功后不再返回该标记。未保存过偏好的账户正常返回默认对象，不带标记。

## 资料语言和播放选择

`metadata_locale_order` 是按账户保存的语言顺序，默认简体中文、繁体中文、日语、英语。每项为不重复的具体 BCP 47 代码，最多 32 项。该顺序用于浏览资料，刮削语言由管理设置控制。

`GET /account/works/{work}/metadata-language` 读取个人选择。`PUT` 提交 `{"locale":"ja"}` 保存，空字符串恢复跟随账号。当前作品没有指定语言时返回 404。单作品选择只影响这个账户的展示和统计。后续资料删去该语言时按账号顺序显示其他可用资料。

## 归档与自定义收藏集

收藏集保存整部作品引用和单独收录的音视频引用，用于资料浏览，不保存曲目编排。`GET /collections` 返回 `items`；每项包含 id、revision（字符串）、name、alias、origin、items、truncated、updated_at。`origin=archive` 为智能发现，带 source_id、node_id、source_name、path，alias 为目录显示别名；`origin=custom` 为账号私有收藏集。名称可相同，身份不由名称决定。自定义集在列表与详情中仅返回元信息、`work_count`、`node_count`、`blacklist_count`、`rule`、`rule_state`，`items` 为空；通过 `GET /collections/{collection}/entries?kind=work&limit=50&offset=0` 分页读取成员，省略 kind 可同时读取作品和文件。响应为 `{items,total,limit,offset,collection}`，ETag 使用收藏集当前修订。

已保存多语展示名的归档目录和直接收录的文件条目可返回 `localized_aliases`，使用[节点显示名规则](scanning.md)。

`POST /collections` 接收 `{name,items:[...],rule?}`，初始成员最多 200 条。成员为 `{id?,kind:"work",work_id}` 或 `{id?,kind:"node",node_id}`，作品和直接资源分别按身份去重。所有直接资源在客户端的内置「单曲」虚拟目录中浏览；不创建索引目录或作品，也不改写原作品归属。作品成员是完整真实作品引用，资料和内容跟随当前作品。存储接口拒绝 node_ids、group_id、format、queue_group；这些仍可用于独立的播放选择器 entries。自定义集不设已保存成员总量上限；规则、按条移除及黑名单操作见[自动收藏集与分页成员](playback.md#自动收藏集与分页成员)。

自定义集的 `/entries` 分页结果和归档集的 `GET /collections/{collection}` 详情中，成员增加 name、alias、available 及可选 work_revision、cover_ref。已知作品附加 `work`，结构与作品库的 WorkDisplay 相同，使用相同账号资料语言策略。详情不展开作品曲目。客户端按作品库的卡片/列表展示作品，「单曲」使用目录式文件列表或网格，并复用搜索、筛选、排序、多选和文件菜单。`PATCH /collections/{collection}` 仅重命名；`PUT` 显式完整替换名称和成员；`POST /collections/{collection}/items` 每次原子追加最多 200 条；`DELETE` 删除账号自己的收藏集。写入要求 If-Match，过期为 412。新引用须有效，已保存失效引用允许保留或移除。成员数组的顺序只用于稳定展示，不承担播放顺序承诺。

`GET /collections/{collection}/files` 仅查询直接 `kind=node` 成员，不展开作品、不投影目录或加入未收录资源。支持节点查询的文件和所属作品条件，但拒绝 `parent_id`、`recursive`、`matching_directories`、`kind`；省略可用性时默认 `availability=all`。`q` 搜索收录资源的名称、别名、相对路径和当前标题。普通文件使用当前文件属性；片段使用自己的名称、时长和账户收听状态，其大小为 null，有大小上下限时不匹配片段。其他属性及所属作品条件依据来源文件，修改时间也使用来源文件。排序 `name/modified/size/duration` 和 `sort_order` 默认规则同节点查询，未知值在两个方向均后置。全部筛选和排序先于分页，`limit` 默认 50、范围 1..500，`offset` 默认 0。

响应为 `{items,total,limit,offset,playable_node_ids}`，ETag 使用收藏集当前修订。items 使用节点属性并增加 `collection_entry_id`、`node_id`、`available`，片段附加 `resource_kind=clip`、已知时的 `source_node_id`；`id` 和 `node_id` 都是资源身份，`collection_entry_id` 仅用于移出收藏。不可用引用仍可返回，未知来源字段为空，不能从中绕过片段所属账户或专属权益。`playable_node_ids` 是同一读取快照的完整匹配可播放顺序，包含其他页，可作为现有显式 node_ids 选择器的输入，读取不受自定义集成员总量限制；用于单次播放或播放列表选择时仍须遵守最多 5000 首曲目的独立限制；不包含不可用或不可播放的收录。读取不改写成员顺序。自定义收藏集仍按账户隔离，越权返回 404；智能发现只读。移出使用 `POST /collections/{collection}/items/remove` 提交最多 200 个 entry_ids，要求 If-Match；412 后刷新并核对，不覆盖并发新成员。

`POST /collections/{collection}/copy` 接收 `{name}`，要求源收藏集当前 If-Match，原子另存为当前账号的自定义收藏集；返回 201、新身份和 ETag。保存当时的成员范围，保留不可用引用及 truncated 提示，后续智能发现更新不改变副本。引用作品的资料和内容仍跟随原作品。归档收藏集禁止直接修改/删除，可以使用此接口另存。其他账号的自定义收藏集不可读取、复制或修改。

目录 `collection=true` 在完整归档发布时更新对应智能发现合集：后代作品作为真实作品引用，其余音视频作为「单曲」文件；排除/忽略子树不纳入。不完整输入保留上一份发现结果，完整结果撤回失效合集。最多收录 5000 项，截取时 truncated=true，另存也只保存这些已列出的成员。移除来源会删除其智能发现合集，并只清理自定义收藏集中属于该来源的引用。

显式 `POST /playback/resolve` 的 collection_id 选择器仍能将当前成员展开为临时播放结果（最多 5000 首，超限失败），但收藏集不保存该结果。用户界面通过作品或「单曲」文件发起播放，队列编排使用播放列表。自动收录使用独立的 rule 字段；旧 filter/work_ids 正文及 works 的 collection 查询参数继续拒绝。

作品资料语言选择和标签/人物目录在写入侧维护。人工修改资料或账户偏好成功后，相关浏览结果立即生效；后台处理任务发布结果时也同步更新。

`GET /works` 与分面支持 sort=newest/title/code/released/relevance、tags（全部满足）、exclude_tags（任意命中即排除）、kind=audio/video/image/text、has_subtitle、source_id。分面 credit_roles 与 tag_categories 含 value/count 和 role/category，最多 500 组，超限标记 truncated。

## 目录、资源和文件信息

- `GET /filesystem?path=/&q=&limit=50&offset=0`：服务器目录选择器，返回 path/parent/items/total；不列文件或符号链接，不读取文件内容。Linux 默认从 `/` 浏览；Windows 未指定路径或传 `/` 时返回可用盘符，`path` 和 `parent` 均为空字符串。进入盘符根目录后，`parent` 为空字符串，表示返回盘符列表。普通目录仅接受服务器上的绝对路径。
- 节点查询支持 sort=name/modified/size/duration 和 sort_order=asc/desc，默认名称自然升序，修改时间/大小未指定方向时默认降序；目录始终优先，未知资料后置。指定 parent_id 时 q 搜索名称，其他查询搜索路径及有效媒体标题。完整筛选及计数先于分页，见 [目录查询契约](scanning.md)。
- `GET /works/{work}/resources?parent_id=&view=media&flat=false&limit=50&offset=0`：仅浏览当前作品 included 文件。默认投影其真实祖先目录；手工组合从真实来源根进入。`flat=true` 直接列出文件。`view=media/all/audio/video/image/text/subtitle/document`；`q`、`formats`、`media_kinds`、大小、时长、修改时间、字幕、语言、收听状态及关联作品筛选沿用节点浏览词汇，筛选在目录投影和分页前执行。`sort=name/modified/size/duration/play_order`，支持 `sort_order=asc/desc`；平铺音视频默认按成员播放顺序，其余默认自然名称顺序。返回完整 Node 条目和 `items/total/offset/file_total/directory_total/parent_id/root_node_id`；不再要求客户端逐个查询节点补齐来源、可播状态、译名和时长。
- `GET /works/{work}/resources?parent_id={folder}&view=all&focus_node={file}&limit=50` 在当前作品内按筛选和排序定位文件。省略 `offset` 或传 0，响应中的 `offset` 为目标页起点。传空 ID 或非零偏移返回 400。目标不属于该作品、不是文件或不在当前结果内时返回 404。继续翻页时移除 `focus_node`。
- `GET /nodes/{node}/file-information?force=false`：独立、按需读取文本预览或图片/PDF 属性。文本最多读取 2 MiB、预览 64 KiB；UTF-8/UTF-16，GB18030 回退标注推测。失败保留说明。缓存校验实际文件属性、内容失效代次和当前工具配置，不更改扫描或归属。工具可用性以接口返回为准。
  此辅助接口读取本地实际文件；兼容来源在客户端使用 `GET /nodes/{node}` 的基本文件资料及 remote-download 状态。文件详情应先取得节点的权威 source_kind、kind、present、大小与完整相对路径。`GET /nodes/{node}/media-info` 是可选媒体观察，存在的普通文件没有观察记录时也可返回404；非音视频也不保证有字幕。不得把这些可选资源的404解释为真实文件不存在、离线或不可用。

### 文件内容预览

`GET/HEAD /nodes/{node}/preview` 读取当前可用的已索引文件。支持本地媒体目录和已入库的 Kikoeru 兼容来源。接受同源会话 Cookie 或 Bearer，不接受原始文件路径和查询参数。文本（TXT、MD、MARKDOWN、SRT、VTT、LRC、ASS、SSA）原文件上限为 2 MiB，返回 `text/plain; charset=utf-8`。支持 UTF-8（含 BOM）、有 BOM 的 UTF-16，旧编码按 Shift-JIS 和 GB18030（含 GBK）推断。PDF 上限为 32 MiB，校验文件头后以 `application/pdf` 和 `Content-Disposition: attachment` 返回原始字节，客户端可加载其内容用于预览。响应使用私有缓存，并支持字节范围。

文件不可用返回 404，超出预览上限返回 413 `file_preview_too_large`，不支持的扩展名返回 415 `file_preview_unsupported`，PDF 文件头无效返回 422 `file_preview_invalid`。JPEG、PNG、GIF 和 WebP 图片继续通过 `GET/HEAD /nodes/{node}/image` 读取，文件上限为 16 MiB。

## 图片与播放背景

`GET/HEAD /works/{work}/cover` 优先显示当前资料语言的封面引用，缺少时沿用作品默认封面。默认封面取作品共享 `cover_ref`，未设置时使用原资料语言已有封面。所选封面与已入库兼容来源的封面地址相同时读取该来源，限 15 秒、16 MiB。其他所选引用先尝试节点图片或已下载的商品图片，再尝试作品图片。未缓存的商品图片不会在读取时联网下载。无封面或作品不存在时返回 404。接受 `size=thumbnail`（最长边 512 像素 JPEG）、`size=display`（最长边 2048 像素展示图，需要 `GET /info` 包含 `media.display_images`，省略取原图）及 `metadata_locale`（省略遵循账户资料显示偏好）。`scope=work` 直接读取默认封面，可用于编辑预览，不与 `metadata_locale` 同用。保留认证、根限制、Range、ETag 和私有缓存。明确的 node 封面引用仍可直接读取节点图片或内嵌封面。

`GET /works/{work}/artwork` 返回作品图片文件。传 `include_cached=true` 另返回 `cached_images`，包含同一部作品所有资料语言中仍有引用的已下载图片，结构同作品图片列表中的 `WorkImage`；`GET /nodes/{node}/artwork` 返回当前音视频的播放图片。响应 items 的 path 是相对 `/api/v1/` 的认证读取地址。专属图片要求同来源、同直接父目录，匹配完整媒体文件名或不含扩展名的前缀，后续必须是明确分隔符；01 不匹配 010。RJ 作品优先展示候选中匹配的作品封面；没有专属图时，首张作品图片排在内嵌图前。其余情况同名专属图优先。没有专属图时，存在已提取图且当前轨道有可读取的内嵌附图，若为 RJ 作品或有可用 FFmpeg 则返回 `embedded-artwork`，否则返回已有提取图，接着列出本作品的图片文件，未归档时只查同目录。对归属明确的本地和已导入作品，在上述结果后追加同一作品各资料语言仍引用的已下载完整图片，按来源地址去重；仅含 `*_thumbnail` 角色的已下载缩略图只在没有其他候选时作为兜底。即使目录图片存在也保留这些候选。列表只核对缓存文件是否存在和大小，不能保证每张都能解码。没有其他候选时可返回已观察到的内嵌封面。获取列表不下载图片，不抽取视频帧。

例如 `GET /nodes/{node}/artwork` 的 `items` 可以同时包含 `{"node_id":"n1","path":"nodes/n1/image","alias":""}` 和 `{"path":"works/w1/images/i1","alias":""}`。用同一会话按需读取相对路径。某张图片无法读取时，可沿原方向继续切换。会话失效时停止请求。

已有翻译的本地图片条目可返回 `localized_aliases`，图片匹配使用原名。

`GET /nodes/{node}/image-roles` 返回 ETag 与 roles；`PUT` 带 ETag 和 `{roles:[cover,track,other],reset:false}`。分类可重叠；reset 恢复自动分类。人工分类独立存储，重扫不删除。使用元数据编辑接口中的 `cover_ref` 修改作品默认封面，使用 `localized/{locale}/cover_ref` 单独修改某种资料语言的封面。

`GET/HEAD /nodes/{node}/image` 提供不超过 16 MiB 的 JPEG/PNG/GIF/WebP；兼容来源优先读取本地副本，指定 `version=server` 时只读取上游。按实际选中的文件校验大小和 ETag，各版本的缩略图和展示图分别缓存。上游已知大小超过上限时不发起下载。上游缩放请求读取限时 15 秒，原图流式读取限时 65 秒。`GET/HEAD /nodes/{node}/embedded-artwork` 有界提取已观察附图。已有提取图时，高清提取繁忙、失败或超过 10 秒会尝试返回已有的 JPEG，使用独立 ETag，不替换高清缓存。根限制、来源状态和会话每次重查；支持 Range/条件请求，缓存 private。内嵌附图按节点文件快照和内容失效代次缓存到独立存储，单图最多 8 MiB；提取共享已有播放处理上限；工具缺失不阻止浏览和原文件播放。

## 人工文件组合

`POST /manual-files` 携带所选来源的 attributes ETag：

```json
{"source_id":"source-id","node_ids":["file-id"],"mode":"combined","title":"作品标题","allow_reassign":false}
```

mode 为 combined/separate/existing；existing 增加 work_id、字符串 work_revision。最多 500 个不重复、可用的索引文件，必须全部同来源。separate 只接受音视频，并收纳同直接目录、完整媒体名追加扩展名的字幕。已有作品选择可用 `/works?source_id=...&q=...` 分页。

操作整批生效。相同目标下已经归属的文件也会保存人工指定；默认归属冲突整体失败；allow_reassign=true 明确允许转移，锁定仍保护。来源输入代次和已有目标修订必须有效；失败/取消不留下部分作品。返回 work_ids/file_count。不支持跨根目录组合，不触发扫描或刮削。完整归档会统一处理人工文件作品的 active 状态，全部文件被忽略时可停用，解除忽略后按原 ID 恢复；不完整输入保留受影响作品。

## 解析设置与耗时

`GET /settings/processing` 返回 ETag、settings/active/pending/active_jobs/validation/revision。设置为 metadata_workers（1..32）、ffmpeg_path、ffprobe_path、exiftool_path，以及 max_video_height、max_video_bitrate_kbps、transcode_threads（范围及默认值见 playback.md）。`POST /settings/processing/test` 测试候选、不保存；`PUT` 携带 ETag，验证成功才持久保存。留空查找 PATH，也可填目录；FFprobe 留空优先使用指定 FFmpeg 同目录工具。媒体工具和解析并发配置等待相关消费者空闲后自动应用；视频转码上限保存后对新任务生效，运行中的任务保持原参数；保存失败保留旧配置。启动选项只为尚无保存设置时提供初值。

`POST /settings/processing/prepare-tools` 携带当前设置的 If-Match，管理员显式启动固定版本 Linux/Windows x64 LGPL FFmpeg/FFprobe 下载。服务器验证归档及程序哈希、许可证文本、所需编码器和安全文件输入后，在应用数据目录保存程序并替换 ffmpeg_path/ffprobe_path；活动任务结束后按现有空闲规则生效。失败不改当前设置或媒体，重试由管理员再次发起。并发请求返回 409 media_tools_busy；不支持的平台返回 422 media_tools_platform_unavailable；下载或工具检查失败分别返回 503 media_tools_download_failed、422 media_tools_unusable。发行包已随附 FFmpeg/FFprobe；本接口供管理员按需重新准备工具。ExifTool 是独立可选工具，缺失时文件详细信息返回提示，不阻止 FFmpeg/FFprobe 设置。

`GET /task-metrics/{kind}/{job}` 查询采集的并发、工具快照、elapsed_ms、phases_ms、steps 和 finished。kind 为任务接口名称（如 scan-jobs/media-probe-jobs）；运行中的采集通过内存读取；scan-jobs、organize-jobs、metadata-scrape-jobs、media-probe-jobs 结束后的汇总随原任务保留（最多 48 小时）；library-jobs 的阶段耗时保留在任务本身，删除任务记录时一同移除。保留的汇总不包含工具配置或路径。未采集的历史返回 available=false，不伪造。步骤包含 calls/failures/total_ms/average_ms/max_ms；并行与包含关系下不得将它们相加作为墙钟耗时。


`DELETE /library-jobs/{job}` 仅删除终态流程历史；活动任务拒绝，不删除索引、媒体或子任务记录。其他任务沿用既有取消、分页、结果、删除及重试接口；重试创建新任务，不改写旧记录。

## 迁移与恢复

管理员可使用[迁移接口](migration.md)导出与恢复系统数据、全部作品或单部作品。

作品资源平铺与目录模式均使用 `/works/{work}/resources`，通过 `flat` 切换；原 `/members` 仍用于成员关系管理。subtitle 匹配 SRT、VTT、LRC、ASS、SSA，document 匹配 TXT、MD、MARKDOWN、PDF，text 匹配两类；扩展名不区分大小写。分类与计数在服务端分页前应用，不通过丢弃当前页条目实现。

`GET /works/{work}/resource-summary` 另返回作品根来源的 `source_kind`（local、kikoeru_compatible 或无根作品的空字符串），供客户端决定是否展示作品服务器保存入口。

`GET /works/{work}/resource-summary` 返回所有当前可用音视频的 files/bytes/duration_seconds，以及按真实来源和直接父目录分组的 items（最多 200 组，另有 truncated）。总计不受分组展示上限影响，字节数为字符串；不同格式分别累计，不标为去重作品时长。人工时长优先，失效自动观察不计入。

媒体探测任务详情的可选 input 字段表示创建时的范围，可用于按原范围重试；未提供该字段时，不推测原请求。

新来源创建会拒绝媒体目录与应用数据目录的父子/相同重叠（media_data_overlap），避免将程序自己的数据库、日志和缓存纳入媒体自动监听。离线的其他路径仍允许登记。

根目录操作现为“移除”：先自动停止相关后台任务，再永久清理该路径的媒体元数据及列表引用；无停用/恢复退役入口。子目录 exclude/ignore 仍仅影响归档，扫描枚举和目录访问沿用原语义。


## 播放组与收录内容

`GET /works/{work}/resources` 与 `GET /works/{work}/resource-summary` 支持可选 `playback_group_id`。资源的 media/audio/video 视图及播放汇总使用该组 included 成员；附件和全部文件视图不受播放组限制。目录树先过滤成员再投影其真实祖先，分页和总数基于过滤结果。汇总的文件数、字节数、时长及分目录明细使用相同播放组条件。组必须属于URL中的作品，不存在或跨作品的组返回404；本作品空组返回空资源和零汇总。省略/空字符串保留全作品范围，不改变既有目录和成员归属。

平铺视图使用 `/resources?flat=true`。客户端在仅显示音视频、音频或视频时将当前播放组用于目录和平铺列表；浏览全部文件、图片或文本/PDF 时省略播放组，以便读取整个作品的附件。播放汇总与作品级播放、加入队列和添加到播放列表仍按所选播放组执行。切换播放组时，音视频列表重置目录路径、选择和资源页码，附件列表保持当前位置；保留视图类型与页面滚动位置，不自动开始播放，也不保存或修改作品默认组。

资源汇总也返回 `preferred_playback`，包含推荐播放组、格式、初始目录和按账号顺序排列的可用格式。显式播放组优先。原汇总仍按请求的播放组统计。

资源汇总的 `playback_formats` 按格式和直接父目录返回可播放文件数，使用作品播放的可用性及默认版本筛选，不受目录汇总 200 项限制。未标注格式时按已支持的文件扩展名回退；仍无法判断时为 `__unclassified`。

`has_subtitle=true` 按作品最近保存的字幕标记筛选：有效关联的外置字幕、应用内字幕、内嵌字幕流或非空歌词均可计入。扫描、归档、媒体探测完成及人工字幕编辑更新标记，查询不重新匹配文件。软件外增删文件在下一次扫描/归档后反映；标记不保证字幕可以解码。`false` 为相反集合，作品查询与分面共用此条件，total 精确统计当前保存的标记。


### 封面缩略图

`GET/HEAD /nodes/{node}/image`、`/nodes/{node}/embedded-artwork` 和 `/works/{work}/images/{image}` 接受 `size=thumbnail`（最长边不超过 512 像素 JPEG）和 `size=display`（`GET /info` 包含 `media.display_images` 时可用，最长边不超过 2048 像素的展示图）；省略参数返回原图（内嵌封面返回提取图）。本地、已缓存和内嵌来源在 `size=display` 下，若为动图（多帧 GIF、动态 WebP 或 APNG），或原图长边不超过 2048 像素且体积不超过 1.5 MiB，则直接返回原图并携带响应头 `X-Ruri-Image-Variant: original`，否则等比缩放并编码为 JPEG（响应头 `X-Ruri-Image-Variant: display`）；远程来源 `size=display` 对动图及已符合条件且体积不超过 1.5 MiB 的 JPEG 原样返回（`X-Ruri-Image-Variant: original`），其余返回最长边不超过 2048 像素的 JPEG（`X-Ruri-Image-Variant: display`）。缩略图与缩放图保持比例、按 EXIF Orientation 旋转像素方向，透明区域合成白色。超出 4000 万像素的图片拒绝解码。各尺寸使用独立 ETag 和私有缓存重新验证；兼容来源已知版本信息时，原图也返回 ETag 并支持 `If-None-Match` 条件校验。

当 `GET /info` 返回 `media.player_artwork_sizes` 时，上述三种图片、`/nodes/{node}/picture` 和 `/works/{work}/cover` 均支持 `size=small`（最长边 128 像素的 JPEG）、`player-1024`、`player-1536` 和 `player-2560`。例如 `GET /api/v1/nodes/{node}/image?size=player-1024` 用 1024 像素替代 2048 像素上限，沿用 `display` 的动图、原图直通、方向、权限和缓存规则。2048 档继续使用 `size=display`。未声明新能力时只请求已有档位。未列出的尺寸返回 400。

`GET /settings/thumbnails` 返回 `max_bytes` 和 ETag，默认 20971520 字节；`PUT` 携带 If-Match 完整替换，取值 0..1073741824，0 禁用缓存。配置立即生效，缩容按最近最少使用淘汰；高清展示派生图与常规缩略图使用独立的生成并发池，且在内存缓存中至多占用总上限的一半，避免挤占列表缩略图，并在启用缓存时复用进程私有磁盘预览缓存。

## 账户范围

偏好、自定义收藏集及播放列表仅属于当前认证账户；归档收藏集共享只读。只有管理员可使用加密系统迁移包导出和恢复所有账户的个人记录。媒体来源/作品/图片角色等共享资料仅管理员可修改，普通用户只读。

## 商品版本选择

`version_mode=language|original` 控制默认商品版本，默认 language；`edition_language_order` 为独立于资料语言的版本语言顺序，默认空数组（优先已收录原作），最多 32 个不重复的具体语言，不接受 und。两个字段是当前偏好格式的必需项；完整 PUT 仍校验 ETag。网页和 Android 共用当前账号的服务器偏好，不影响设备下载和当前播放队列。

`GET /account/works/{work}/preferred-version` 返回当前作品的 product_code、edition_language、original、playable、version_count、local_work_count、同商品 copy_count，以及显式指定的 work_id（未指定为空）和当前推荐 preferred_work_id。响应 ETag 为 `"version-choice:<revision>"`，修订按账号保存。

`PUT` 同一路径，携带该 ETag，正文 `{"work_id":"目标作品 ID"}`；目标必须为当前同家族的有效服务器作品。空字符串恢复自动选择。不能通过请求体指定其他账号。显式选择可以保留暂不可播放的作品，但自动推荐优先可播放副本；删除作品会撤销其关联选择。过期修订 412、无 If-Match 428、跨家族目标 400、无有效锚点 404。查看其他版本和播放不会隐式改写偏好。

资源汇总 source_name 是作品根的媒体来源名称。playback_formats[] 和 preferred_playback.formats[] 提供 duration_seconds（已知时长总和）及 duration_known_files（有时长的文件数），仅统计对应播放组、格式与目录。作品与文件的字幕标记不计单独的 TXT 文件，即使播放器可打开该文本；任一现存曲目有字幕即标记整部作品。

作品文件浏览的格式筛选直接使用 `formats`，不通过自动跳入某个目录间接选择格式。批量移出文件按来源合并属性 edits，并仅创建一次整理任务；普通成员不能修改共享作品或删除媒体。

## 音视频缩略图和 ASMR 作品文件

管理员和成员可用当前会话读取 `GET /nodes/{node}/picture?size=small`，也支持 HEAD。能力标识为 `media.pictures`。`small` 用于列表，`thumbnail` 用于预览，`display` 用于大尺寸展示（需 `media.display_images`），长边上限分别为 128、512 和 2048 像素。省略尺寸可取已有图片，提取图长边至多 960 像素。RJ 作品优先尝试作品封面。未找到或没有 RJ 号时，查找顺序为同名专属图、已提取图、目录封面和作品封面。远程作品可用已有来源封面。无图或节点不可用返回 404，尺寸无效返回 400。图片只读，不触发媒体下载、探测或截帧。

`GET /works/{work}/resources?view=asmr&flat=true` 支持[音轨筛选](scanning.md)的 `author`、`topic`、`group_id`、`content_tags` 和常规分页，可返回 `topic_counts`。分组使用目录 ID，不能同时传 `playback_group_id`。不传格式时，同曲平行格式只展示首选项。编号作品沿用原有资源视图。

ASMR 作品封面优先使用已指定封面，自动选择根目录封面或最多四张成员图片。无图时客户端可用作品名展示。选择封面时 `GET /works/{work}/artwork?include_cached=true` 还返回已缓存的音视频图片，使用条目的 `path` 获取预览。此类条目的 `node_id` 仍是媒体节点，不作为图片文件编辑角色。

作品资源的平铺 ASMR 视图也接受 `any_content_tags` 和 `exclude_content_tags`，与 `content_tags` 同时应用。用 `GET /works/{work}/resources?view=asmr&flat=true&content_tags=雨声&selection=true` 一次取得当前筛选和排序的完整 `{total,node_ids}`，不传 limit、offset 或 focus_node。没有结果或超过 5,000 条时 node_ids 为 null。无效组合返回 400。
