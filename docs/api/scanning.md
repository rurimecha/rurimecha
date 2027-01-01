# 来源、扫描任务与节点

扫描仅发布索引；作品归属通过目录边界和归纳计算。

本地扫描只枚举目录/文件并保存目录元数据，不读取媒体标签、运行 ffprobe、刮削外部站点或在枚举内部判断作品归属。kikoeru 兼容来源按选定作品读取来源 API；其音轨时长来自来源接口；来源未给出大小的文件在入库时读取远端文件头补齐，不运行 ffprobe。节点返回 size（字节数字符串或 null）和 modified_at（RFC3339 或 null）；远端音轨时长可来自来源资料，编码资料不推测。

## 接口

| 方法 | 路径 | 行为 |
| --- | --- | --- |
| GET / POST | /sources | 来源分页/创建 |
| GET / PUT / DELETE | /sources/{source} | 详情/修改名称/移除根目录并删除其媒体元数据 |
| GET | /sources/{source}/access | 仅检查已登记的本地来源根目录能否打开 |
| GET | /sources/{source}/nodes | 节点分页及子目录浏览 |
| GET | /nodes/{node} | 单个节点，包括保留的缺失记录 |
| GET | /sources/{source}/remote-works | 浏览来源作品；支持 page、page_size、q、search_field 和 sort |
| GET | /sources/{source}/remote-facets | 读取来源已有的社团、声优或标签；使用 field= circle、voice 或 tag |
| GET | /sources/{source}/remote-works/{code} | 查看在线作品资料和音轨树 |
| GET | /sources/{source}/remote-works/{code}/cover | 查看来源原始封面，或用 `?size=thumbnail` 和 `?size=card` 分别读取列表和卡片缩略图 |
| GET | /works/{work}/remote-cover | 读取已入库作品的来源封面 |
| POST | /sources/{source}/remote-works/{code}/import | 收录所选在线作品文件 |
| GET | /works/{work}/remote-download | 管理员查看作品可选目录树、完整副本状态及最近一次保存任务 |
| POST | /works/{work}/remote-download | 管理员按选中的文件批量保存作品，保留目录结构 |
| GET | /nodes/{node}/remote-download | 查看远端文件在服务器上的实际保存状态及最近一次任务 |
| POST | /nodes/{node}/remote-download | 将远端文件保存到来源的下载目录 |
| GET | /remote-download-jobs | 管理员分页查看保存任务，可用 `source_id` 限定 ASMR.one、ASMRMoon 或自建兼容来源 |
| GET | /remote-download-jobs/{job} | 查看保存进度 |
| POST | /remote-download-jobs/{job}/cancel | 停止保存并保留已下载内容 |
| POST | /remote-download-jobs/{job}/resume | 沿用原任务 ID 继续失败或中断任务的未完成文件，复用可续传内容 |
| GET / POST | /scan-jobs | 任务分页/启动异步扫描 |
| GET / DELETE | /scan-jobs/{job} | 任务详情/删除终态历史 |
| POST | /scan-jobs/{job}/cancel | 请求取消，无请求体 |
| GET | /scan-jobs/{job}/issues | 扫描问题分页 |

来源作品列表中的 `cover_url` 默认返回原图。紧凑列表使用 `?size=thumbnail`，最长边 192 像素。`GET /info` 包含 `remote.cover_cards` 时，卡片可用 `GET /sources/builtin-asmr-one/remote-works/RJ123456/cover?size=card`，最长边 512 像素。两个尺寸都返回等比 JPEG，不放大较小的原图。客户端仅在用户查看大图时请求原图。原图和两档缩略图分别使用独立 ETag。未知尺寸返回 400。三种尺寸沿用来源封面的读取权限。

## 来源

支持 `sources.access` 的服务器允许已登录的管理员和成员调用 `GET /sources/{source}/access`。访客无权调用。只接受来源 ID，无请求体、查询参数、分页或写入。返回 200 和 `{"state":"available"}`（此刻可以打开本地根目录）、`{"state":"unavailable"}`（打不开）或 `{"state":"unknown"}`（在线来源等不适用的来源）。来源不存在返回 404。不会列出文件、访问在线站点、重扫、变更修订或返回路径。检查在读取来源配置后进行，不保证单个文件存在，不能据此删除索引。

作品列表和详情的 `WorkDisplay` 可带 `local_source_id`，表示作品根目录所属的本地来源。客户端先展示索引，再按来源合并检查请求。Android 本机文档库不声明此能力，按系统文件夹权限处理。

```json
{"name":"睡眠","path":"/mnt/data/睡眠","enabled":true}
```

本地来源创建时 name 和服务器上的绝对 path 必填；kind 可省略或设为 `local`。根目录不提供停用状态：enabled 省略或 true 均创建正常根目录，false 返回 400。离线目录仍可登记，任务会报告访问问题。重复或父子重叠路径返回 409。

内置 ASMR.one 来源使用固定 ID `builtin-asmr-one`，`kind=kikoeru_compatible`、`builtin=true`，站点为`https://asmr.one`、接口为`https://api.asmr.one`、契约为`one`。Core启动时只补建缺失记录，不联网探测、不覆盖已有名称、代理、下载目录或修订，不自动浏览、入库或下载。它与用户添加的同网址来源独立共存；自行添加的来源`builtin=false`，站点与接口地址不要求唯一。声优页面的兼容来源入口固定使用内置来源；社团和画师仍可选择已配置来源。

内置 DLsite 来源使用固定 ID `builtin-dlsite`、`kind=kikoeru_compatible`、`builtin=true` 和保留的 `remote_dialect=dlsite_play`。启动不登录站点，不移动同名本地来源及其文件。已购列表、选择追加和整包操作见[站点账号](sites.md)。下载目录留空恢复默认目录，代理留空沿用资料获取的设置。自建来源不能使用此契约。

内置 ASMRMoon 使用固定 ID `builtin-asmrmoon`，`builtin=true`、`kind=kikoeru_compatible` 和专用的 `remote_dialect=asmrmoon`。仅通过[在线目录](sites.md#asmrmoon-在线目录)浏览和选取条目。列出来源、启动或刷新本地文件均不抓取远端目录。

内置来源允许按既有ETag修改名称、代理和下载目录；不能停用或移除。DELETE返回409 `builtin_source`，在停任务或清理任何资料前拒绝。普通来源仍沿用原移除流程。返回DTO的`builtin`为只读标记，不能在POST/PUT中赋值。ASMR.one 作品继续通过该来源的既有`remote-works`接口浏览和显式入库，已入库作品保持原有来源身份，不迁移或合并至内置来源。

kikoeru 兼容来源使用 `{"name":"远端音声","kind":"kikoeru_compatible","remote_site_url":"https://asmr.one","path":"","download_path":"/media/remote","proxy_url":"http://127.0.0.1:7890"}`。创建时先访问填写的网站，再验证 One 或 Number178 的作品契约；仅已识别的 `asmr.one` 网站可解析到独立的接口域名。验证成功后保存 `remote_site_url`、`remote_api_url` 和 `remote_dialect`（`one` 或 `number178`）。两种契约都不符合返回 422 `remote_source_unsupported`，站点拒绝匿名访问返回 422 `remote_source_access_denied`，网络失败返回 502；不创建来源。`download_path` 可省略；配置后必须是服务器可写绝对目录。`proxy_url` 可省略或留空，留空时使用服务器默认网络；指定后探测、浏览、入库、封面、附件、播放转发和服务器下载都使用此代理，支持不含凭据的 HTTP、HTTPS、SOCKS5 地址。外部媒体通过代理时要求 HTTPS，拒绝私网 IP 字面地址与本地主机名；主机名可由代理解析，TLS 仍验证目标主机身份。与所配置接口地址同主机的媒体不受此限制。Android 直连绕过服务器代理，需代理时选择服务端播放。该来源只手动选择作品入库或刷新，不接受本地扫描、监听、自动探测策略。虚拟根下按 RJ 号平铺作品目录，每个来源单独管理，相同 RJ 号不跨来源合并。入库快照包含来源的作品资料、封面地址和所选文件的目录树；音频、视频、图片、字幕、文本和其他普通文件保持来源中的目录层级。归纳按普通作品边界建立作品，人工描述仍可覆盖来源资料。若来源不可访问，已入库资料保留，远端未保存的文件暂不可播放。

### 选择在线文件入库

本节的整部导入、替换或追加选择和按文件下载适用于 One 与 Number178。DLsite 使用[已购在线选轨](sites.md#dlsite-play-在线选轨)，只追加已确认的选择，整包独立下载。

管理员和成员均可用 `GET /sources/{source}/remote-works/{code}` 读取整棵树，无分页。返回 `selection_revision`，文件带 `file_id`，目录没有该字段。`included=true` 表示已收录的在线文件，缺省为 false，与本地副本无关。首次可默认全选，重新打开时以 `work.imported` 和各文件的 `included` 为准。

仅管理员可向同一路径的 `/import` 发送 POST。空请求体沿用整部入库或刷新。也可提交 JSON，例如 `{"selection_revision":"<详情中的修订>","file_ids":["<音频 ID>","<字幕 ID>"]}`。正文上限 2 MiB，选择 1 至 20000 个不重复的文件，文件夹需展开成文件 ID。空选择、重复项或格式错误返回 400。服务重新读取来源，按当前作品核对文件和修订，写事务内复核已入库状态。文件不存在、跨作品、目录 ID 或修订失效返回 412 `stale_revision`，须重新获取详情并确认选择。来源读取失败返回 502，校验和读取失败均保留原有选择。

默认只替换该来源、该作品的在线收录范围。服务器管理员和 Android 本机库所有者可在 `GET /info` 确认 `remote.import_audio_nodes` 后，发送 `{"selection_revision":"<详情中的修订>","file_ids":["<音频 ID>"],"keep_existing":true}`，追加选中的文件并保留此前的在线条目。该选项必须是布尔值，省略或传 `false` 仍为替换。旧服务不支持追加时，不得移除该选项后自动重试。DLsite 始终追加。两种操作均保留所选文件的上级目录、本地文件和其他作品，不下载媒体。

未单独设置时，内置 ASMR.one 和 DLsite 在完成入库后，按资料获取设置提交单作品资料与图片任务。成功提交时，响应附加可选的字符串 `metadata_job_id`，例如 `{"work_id":"w1","root_node_id":"n1","audio_node_ids":["n2"],"first_audio_id":"n2","metadata_job_id":"j1"}`。用 [资料任务接口](metadata-scraping.md) 查询、取消或重试。关闭获取、同作品正在处理或缺少可用商品编号时可省略此字段。任务失败不回滚入库。按需向资料来源发送作品编号和语言，不传站点会话。单独设置后由[来源资料设置](automation.md#远程来源资料)控制，异步批次不返回 metadata_job_id。

同步写入并归档后返回 `work_id`、`root_node_id`、`audio_node_ids` 和 `first_audio_id`。音轨数组仅包含本次提交的音频节点，按来源文件树顺序排列，不重复，也不混入此前收录但这次未选的音轨。空请求体按整部作品计算。未选音频时数组为 `[]`，首个音轨为 `""`。入库本身不开始播放。要播放本次选择，须将 1 至 5000 个返回的音轨 ID 按原顺序作为 `node_ids` 提交给 [`POST /playback/resolve`](playback.md#队列解析)。播放失败不撤销入库。入库没有独立任务取消入口。请求中断或后续归档失败时，已提交的选择可能已生效，请先重读详情。

浏览 q 是普通文本，`search_field` 可为 `text`（默认）、`circle`、`voice` 或 `tag`。One 适配器将分类搜索转换为该站语法；Number178 适配器用已有名称找到对应分类，再读取该分类的作品。One 与 Number178 分类列表均可通过 `/remote-facets?field=tag` 等接口读取。sort 支持 `recent`、`downloads`、`release`、`rating`；`page_size` 返回来源实际页大小。浏览不自动入库。封面通过本服务的认证接口读取。入库/刷新需要管理员；文件和目录的移除使用 /nodes/{node}/media；按作品删除仍是排除。

管理员可通过 `GET /works/{work}/remote-download` 读取已入库作品的目录树，返回 `root_node_id`、`download_configured`、平铺的 `items` 和最近一次 `job`。节点包含 `id/parent_id/name/kind/size_bytes/saved`，根节点的 `parent_id` 为空，未知大小为 null。目录与文件保持来源中的层级；独立子作品和不属于本作品的文件不纳入选择。`saved` 会检查当前完整副本，检查文件时不持有数据库快照。

`POST /works/{work}/remote-download` 和 `POST /nodes/{node}/remote-download` 接收 `{"node_ids":["file-id"],"conflict_policy":"overwrite"}`。node_ids 为树内 1..20000 个唯一文件；单文件节点可省略。conflict_policy 可为 overwrite/skip，省略且同路径已存在时返回 409 download_conflicts，error.details.conflicts 含 node_id/relative_path，内容相同也须确认。文件保存到下载根的 src-<来源ID>/<来源根完整相对路径>。先完成临时文件再替换，失败不先破坏旧文件；不兼容名称及目录冲突逐项失败。items 状态 pending/succeeded/failed/skipped，skip_reason=file_exists；files_skipped 单独计数，files_done 包含跳过项。取消保留完整文件。

单文件与作品任务共用最多两个同时保存名额，选中文件有重叠或名额已满时返回 409 `download_busy`；没有配置目录返回 `download_folder_required`，已有文件均仍须确认覆盖或跳过。任务由服务端执行，关闭窗口不会取消；原取消接口也可停止作品任务。停止或服务重启后标为 interrupted，再次提交原选择时重新确认冲突，未完成文件可尝试续传。任务详情与选择记录保留 48 小时，文件不随记录清理。作品树与批量开始均要求管理员，匿名返回 401，普通成员和游客返回 403。

配置下载目录后，可对已入库文件启动服务器保存。下载使用来源支持的 Range 续传；未完成文件不进入播放和本地扫描。Number178 来源若只返回播放列表而没有原文件，该作品入库返回 422，不把播放列表当作音频保存。按实际新目录路径找到的文件默认优先用于播放和 WebDAV；不同或未知版本保留本地优先并向客户端提供状态，可单次指定服务器版本；找不到本地文件才从来源读取。来源移除不删除下载目录中的文件。完整本地文件的持久媒体信息通过本地探测取得，未下载文件使用来源 API 提供的信息；播放时的临时探测不写回媒体资料，详见 playback.md。

`GET /nodes/{node}/remote-download` 返回与作品相同的树结构；目录含完整实际子树，不按作品归属过滤。树节点还提供 source_id、relative_path、version_status(same/different/unknown)。saved 按真实目录文件检查，独立于任务历史；手动放入的文件仍优先本地，但无版本标记时为 unknown。普通节点与播放项提供 instance_id/source_id/relative_path/version/saved/version_status；读取 stream/image/preview/字幕可传 version=server，仅当前读取跳过本地副本。

响应保留 id/name/path/kind/remote_site_url/remote_api_url/remote_dialect/download_path/proxy_url/revision/root_node_id/created_at/updated_at；本地来源的远端字段为空，enabled 在移除流程之外为 true。PUT 修改 name，须 If-Match；enabled 可省略或 true，false 拒绝。kikoeru 来源还可通过 PUT 修改 `download_path` 和 `proxy_url`；未提交的字段保持原值。除 DLsite 外，`download_path` 留空表示停止新的服务器保存；更换目录不移动旧文件，旧文件仍留在原位置，播放从来源读取直到在新目录重新保存。正在保存时更换目录返回 409。除 DLsite 外，`proxy_url` 留空时恢复使用服务器默认网络，修改只影响新的请求，正在进行的下载使用开始时的代理。来源地址、根路径与类型不可直接修改。

DELETE /sources/{source} 表示永久移除媒体根目录，须该来源 ETag：

- 先阻止这个根目录接收新任务，自动取消并等待相关扫描、归档、探测、刮削任务的最终写入，再执行元数据清理。独立的其他根目录任务继续运行；包含多个根目录的同一个任务是整体取消单位。
- 在同一事务删除该路径的索引、作品（包括人工资料和历史作品）、归属/规则、媒体观察、字幕/播放关联、辅助文件信息、附图及相关任务记录。混合任务历史只清除该根目录部分；播放列表与自定义收藏集移除对应成员，归档收藏集随来源移除。
- 仅该路径使用的商品/图片缓存清理；仍被其他作品引用的共享缓存保留。账号、全局设置、全局词典及服务运行日志保留。
- 不修改或删除媒体原文件。成功 204；来源、旧节点及旧作品随后均为 404。再次添加同一路径会重新索引，不恢复旧人工整理。

取消挂载文件系统上的阻塞调用可能需要等待。取消/超时不等于已删除；取消收尾或事务失败时恢复根目录使用状态，已取消任务不会恢复执行，元数据删除失败整体回滚。客户端只有收到成功才从界面移除该根目录。

## 启动、观察与取消

```http
POST /api/v1/scan-jobs
Authorization: Bearer <token>
Content-Type: application/json

{"source_ids":["source-a","source-b"],"mark_missing":false}
```

source_ids 为 1..64 个不重复且启用的来源 ID。一次任务可以扫描多个根，任务内按顺序处理。不同来源的任务可并行运行，同时执行数量由扫描队列设置决定（默认 2）；最多接纳 64 项活动任务。同一来源已有活动扫描或已达到限制时返回 409 / busy，已接纳但未取得执行名额的任务保持 queued。

返回 202、Location 和任务详情。HTTP 客户端连接结束不取消已经接受的任务。request_id 保存启动请求 ID；可据此查任务日志。建议客户端每 1–2 秒轮询任务详情，并在长时间无变化时降低频率；状态不是百分比，不能据状态推算完成时间。

状态流转：

```text
queued → running → succeeded / partial / failed
       ↘ canceling → canceled
重启时未结束的任务 → interrupted
```

| 状态 | 语义 |
| --- | --- |
| queued | 已接受，准备开始 |
| running | 正在枚举或发布结果 |
| canceling | 已请求取消，等待正在进行的操作返回 |
| succeeded | 所有根完整扫描并发布 |
| partial | 正常结束，但至少一个根有问题或不完整；可用部分仍发布 |
| canceled | 取消完成，本次观察未发布 |
| failed | 任务或保存过程整体失败，本次观察未发布 |
| interrupted | 服务在任务完成前退出，不能自动续跑；可新建任务 |

终态为 succeeded、partial、canceled、failed、interrupted。对终态调用 cancel 幂等返回当前任务；删除仅允许终态且 worker 已释放，删除的是历史与问题，不删除节点。

任务公共字段：id、state、phase、source_ids、mark_missing、request_id、observed_nodes、issue_count、error、created_at、started_at、finished_at。时间尚未发生为 null，error 正常为 null，failed/interrupted 时提供 code 和 message。列表返回摘要；详情及启动/取消响应还提供 roots 数组，每项 source_id、complete、observed_nodes、issue_count。

失败时 `error.code` 可为 `folder_permission`（重新授权原文件夹）、`folder_read`（文件夹读取失败）、`scan_save_failed`（未能写入扫描结果）或 `scan_failed`（其他原因）。例如 `{"code":"folder_permission","message":"Choose the same folder again and allow Ruri to read it."}`。中断仍为 `interrupted`。不要向用户显示原始错误。多来源任务仅在某个来源明确关联错误时才对该来源发起授权。按来源继续使用 `POST /scan-jobs/{job}/items/{source}/retry`，已完成来源不重扫。

phase 为 queued/enumerating/publishing/finished。详情查询在枚举批次间更新 observed_nodes/issue_count（含根），无需等待数据库写连接；发布后返回最终精确计数。枚举没有预知总数，不提供虚假百分比；roots 仍在发布结束后提供。活动取消信号同样不等待写连接，取消或失败保留已统计计数，不发布部分索引。进程异常中止可能丢失最后一段内存进度。

日志记录扫描开始、阶段/批次进度、取消请求和结束；可通过认证日志接口按 job_id 或 request_id 检索。普通扫描不启动媒体读取；音视频信息提取是独立可取消任务，参见 media-probe.md。问题接口按分页返回 id、source_id、path、path_base64、operation、message。partial 的单项错误在此查询，不能只看 error 是否为空。

Android 本机一次扫描多个文件夹时，单个文件夹授权失效或无法读取会使任务部分完成。问题项按 `source_id` 指明具体来源，`operation` 为 `folder_permission` 或 `folder_read`。其余来源继续扫描，未读取来源不标记文件缺失。

挂载文件系统的阻塞调用可能延迟取消：canceling 不等于 canceled。前端应持续展示当前状态，不把关闭页面、停止轮询或网络超时当作任务已停止。

## 重扫与缺失

默认 mark_missing=false，只更新本次看到的节点，不推断未见节点已删除。人工的作品文本、成员、排除与锁定不会被扫描改写。

mark_missing=true 明确要求核对缺失；只有某个根完整成功时，才把该来源未见节点标记 present=false。发生子项错误、部分目录读取、根离线或取消时，不根据未访问节点推断缺失。部分成功根会发布已观察节点；完整成功根可独立核对缺失。本次所有结果一起发布，保存过程失败整体回滚。

同来源同相对路径重扫保留节点 ID；删除后又出现会重新标记 present=true。用户直接移动或改名目录/文件后统一重扫：新路径视为新节点，不猜测移动，不根据实体证据、内容哈希、作品编号或名称相似度合并，也不自动迁移原路径的人工属性或归属。旧路径只有在完整扫描且 mark_missing=true 时按范围确认缺失；否则沿用保守保留规则。对网盘挂载使用相同本地文件 API，不依赖底层文件系统类型。挂载若静默返回一个完整空目录，服务不能分辨真实删除与挂载内容切换；需由调用方明确决定是否启用 mark_missing。

## 目录浏览与原始路径

`GET /sources/{source}/nodes` 默认列出该来源已知 present 节点，包括根；`GET /nodes` 使用同一契约并允许跨来源。浏览根的直接子项用 `parent_id=<root_node_id>`。显式指定启用的在线来源时，其自身的根目录在首次入库前也可浏览，返回 200、空 `items` 和零计数，不创建节点或访问站点。除此之外，parent_id 必须是已知目录，指定来源时必须同属该来源，否则 404。kind 可为 directory、file、symlink、other、unknown。

两种列表都支持以下当前查询字段；未知字段或无效值返回 400。所有条件、准确计数、排序和当前页在同一只读快照中计算，不读取媒体正文、不触发扫描或信息提取。

| 条件 | 取值与语义 |
| --- | --- |
| `recursive` | 默认 false；true 必须指定 parent_id，仅返回该目录后代文件，不包含范围外节点或目录 |
| `media_kinds` | audio、video、image、text、other 的逗号分隔多选；组内任一满足 |
| `formats` | 不含点的小写扩展名逗号分隔，如 wav,flac；按文件格式，不按内部编码 |
| `archive_state` | archived / unarchived；省略不限，按当前有效作品归属 |
| `availability` | present（默认）/ missing / all；是索引可用标记，不推断挂载当前在线状态 |
| `min_size`, `max_size` | 十进制字节字符串，含边界，仅已知文件大小 |
| `modified_from`, `modified_to` | RFC3339 时间，含边界，仅已知文件修改时间 |
| `min_duration`, `max_duration` | 非负有限秒数，含边界；使用有效已有资料，人工时长优先，自动时长必须来自当前有效观察 |
| `include_unknown_duration` | 默认 false；有时长范围时可同时包含未知时长，不将未知视为 0 |
| `has_subtitle` | yes / no / unknown；筛选最近保存的字幕状态。扫描、归档、媒体探测完成或人工编辑后更新；软件外增删文件要等重新扫描/归档。yes 表示已知外置、应用内或内嵌字幕/歌词；资料不完整且没有已知字幕为 unknown，资料完整且没有字幕为 no。查询不重新匹配或验证文件 |
| `language` | 音视频流的 BCP-47 语言，归一化 ISO 语言代码；und 表示未知；不使用字幕、界面或作品资料语言推断 |
| `listening_state` | unstarted / in_progress / completed，仅当前账户的个人进度 |
| `credit`, `role`, `tags`, `exclude_tags`, `released_from`, `released_to` | 按所属作品过滤；署名/角色、全部包含标签、任一排除标签和发行日期沿用作品查询语义；标签为逗号分隔，日期为 YYYY-MM-DD |
| `q` | 字面子串匹配原名、各语言译名和有效媒体标题（含人工标题），英文字母忽略大小写。跨目录搜索文件时还匹配相对路径和上级目录的译名。路径相对于选定目录，未指定目录时相对于来源根 |
| `focus_node` | 指定要查看的文件 ID，须提供 `parent_id`，省略 `offset` 或传 0，不能启用 `recursive` 或 `matching_directories`。按相同筛选和排序返回包含目标的整页，响应 `offset` 为该页起点。参数冲突返回 400，目标不在结果内或不是文件返回 404 |
| `sort` | name（默认自然升序）/ modified（默认降序）/ size（默认降序）/ duration（默认升序） |
| `sort_order` | asc / desc；目录始终优先，未知时长/未知文件属性始终后置；等值按自然名称、原名、路径和身份稳定排序 |
| `matching_directories` | 默认 false；非递归时只保留有符合上述文件条件的后代文件夹，matched_file_count 返回真实命中文件数 |

目录按其后代文件（含子目录）的已有资料排序：modified 取已知修改时间的最大值，size 合计已知文件大小，duration 合计有效已知时长。后代文件遵守 availability，其他筛选不缩小目录统计范围；没有已知值时为未知，不当作 0。只影响排序，不把合计值写回节点或触发扫描/探测。

递归范围和目录后代关系在索引发布时维护，查询直接读取，不现场遍历目录树。人工索引操作在成功返回前更新相关范围；扫描任务发布结果时同步更新。任意组合筛选仍在分页前执行，total/file_total/directory_total 和 matched_file_count 精确统计本次读取的数据。

不同条件组同时满足。非递归查询中的文件属性和所属作品条件保留导航目录；kind=file 可隐藏目录，kind=directory 只显示目录。q 默认也匹配当前层目录名；matching_directories=true 时按后代文件命中决定目录是否显示。递归条件不受目录名称影响。unarchived 视图仍保持其仅可用未归档媒体的既有语义。

分页响应在 `{items,total,limit,offset}` 外增加 `file_total`、`directory_total`，分别是本次完整结果的文件/导航目录数；total 还可能包含符号链接等其他节点类型。两项计数不是当前页数量。

节点字段包括：

```json
{
  "id":"opaque-node-id","source_id":"source-a","parent_id":"opaque-root-id",
  "path":"MP3/01.mp3","path_base64":"TVAzLzAxLm1wMw==",
  "name":"01.mp3","alias":"曲目一","localized_aliases":{"en":"Track One"},"name_base64":"MDEubXAz",
  "kind":"file","read_complete":false,"present":true,"order":2,
  "seen_job_id":"opaque-job-id","created_at":"2026-10-29T12:00:00Z","updated_at":"2026-10-29T12:00:00Z",
  "media_kind":"audio","format":"mp3","playable":true,"duration_seconds":null,
  "subtitle_state":"unknown","languages":["und"],"listening_state":"unstarted","matched_file_count":0
}
```

path 相对来源根，目录分隔符统一为 `/`。根为 `.`，根 parent_id 为 null。path/name 只在原始字节是合法 UTF-8 时提供字符串，否则为 null；相应 Base64 始终保留服务端文件系统的原始字节和路径分隔符，标准 Base64 带填充。客户端显示异常名字时可自行替换不可显示字符，但不能以替换结果反推身份或修改路径。操作关系应使用 id。

节点的 `localized_aliases` 以 `zh-Hans`、`zh-Hant`、`ja`、`en` 为键。客户端在译名模式使用与界面语言完全匹配的显示名，缺省回退原名。原名模式直接使用原名。普通节点投影中历史 `alias` 字段仅用于兼容，客户端忽略该字段。排序、文件访问和归纳使用原始名称及路径。同一路径重扫保留译名。移动或改名形成新节点身份，译名留在原节点。

同编号有效副本中，已纳入、存在且类型与作品内原始相对路径完全一致的节点共享显示译名。作品根名称可以不同。管理员 GET 别名时可见 `shared_copies:true` 和按语言列出的 `copy_aliases`，如 `{"copy_aliases":{"en":["Rain.wav"]}}`。普通成员只读取当前名称。保存和清除按语言更新缺少译名或仍与旧译名一致的匹配节点，分别递增别名修订。不同译名各自保留，仍用目标节点的 If-Match 保存所选译名。

`GET /nodes/{node}/alias` 返回 `{node_id,alias,localized_aliases,revision}` 和 ETag。历史 `alias` 字段返回空字符串。尚未编辑的节点返回空对象及修订 1。管理员使用 `PUT /nodes/{node}/alias` 携带该 ETag，提交 `{"locale":"en","alias":"Track One"}` 修改单个语言，两个字段均必填。空字符串清除所选语言的显示名。其他语言和已存的历史数据保留。非空名称为 1–255 个 Unicode 字符、最多 1024 字节，不含首尾空白、控制字符和路径分隔符。可编辑已扫描节点或已登记的草稿成员。节点不存在返回 404，缺少 If-Match 返回 428，过期返回 412。所有译名共用独立的节点别名修订，作品与扫描修订保持原值。

管理员通过 `POST /agent/node-name-jobs` 创建单节点译名草稿，传 `node_id`、当前 `node_revision`、`draft_only:true`、`target_locale`，可选 `source_locale`、`model`、术语选择和本次提示词。查询返回的名称父任务直到终态，成功 `alias` 供核对修改，不自动保存显示名。保存仍用上述 PUT 及当前别名 ETag。原同步 `/nodes/{node}/alias/translation` 不再提供。预览、批量范围、任务取消与置顶见[名称翻译](text-ai.md#目录和作品名称批量翻译)。

media_kind 为文件类型线索；目录为空字符串。playable 是与 node_query 共用的索引播放资格：文件须 present、来源启用，且当前观察/人工音视频声明或支持的扩展名允许播放；缺失、来源停用、非文件或明确否认音视频时为 false。它不保证现场文件可读、浏览器原生解码或所需编码器已安装；客户端播放动作使用该布尔值，不能仅凭 media_kind 判断。format 为小写文件扩展名，目录或无扩展名时为空。duration_seconds 未知时为 null；人工时长独立有效，失效自动观察不参与时长/语言/字幕否定判断。languages 是去重后的音视频流语言，未知音视频为 ["und"]，不适用时为空数组。listening_state 按当前账户读取；无进度为 unstarted，有进度且未完成为 in_progress，完成为 completed。matched_file_count 只在 matching_directories 查询的目录项提供命中数，其他项为 0。单节点详情同样返回这些汇总字段。

read_complete 只表示该目录名字已读到末尾，不代表其所有后代成功；文件该值为 false。present 表示上次观察或明确核对后的缓存状态，不是一次实时文件存在性检查。order 是返回目录树按子项枚举顺序深度优先展开的序号；文件系统重扫次序可能变化，部分扫描混合保留旧节点时也不保证一个完整新顺序。

符号链接会被记录，不主动遍历其后代；管理员配置的来源根按服务器系统路径规则解析。该 API 不提供任意文件下载或写媒体功能。

节点不再返回 manual_ref_count；通过 GET /works?node_id 查询当前唯一作品归属。作品成员 availability 与 present 由同一索引状态派生；人工关系不因资源缺失自动删除。完整扫描但仍有未核对的旧 present 节点时，后续作品整理拒绝应用，需要按调用方意图启用 mark_missing=true 核对缺失。

## 目录子树扫描

POST /scan-jobs 可增加 scope_node_id，必须是单一来源中已登记且 present 的目录。省略/空值仍全量扫描；子树扫描需要已有已确认完整基线，否则 400。实际只枚举指定目录，并与基线中的未变化区域合成新快照；同来源同相对路径的节点 ID 不变。调用方负责选对变化范围，未扫描区域的外部变化不会被自动发现。

mark_missing=true 只核对被扫描子树的缺失，兄弟节点不改变 present 或实际 seen_job_id/观察时间。任务 observed_nodes 是本次实际枚举数量，完整性表示请求范围的读取结果。子树读取失败使来源快照不完整，不能应用归纳；需完整扫描恢复可信基线。被删除的子树根不能被失败打开推断为删除，应扫描其父目录。旧未核对缺失节点仍阻止整理应用。

来源创建会拒绝与现有根目录相同、父级或子级的规范化路径（409 conflict），包括正在移除但尚未完成的根目录。仅做路径边界检查，不推断符号链接或重复挂载指向同一实体。

显式开启 [来源自动化](automation.md) 后，完整扫描可接续已启用的归纳；HTTP 新来源默认开启，也可独立关闭。来源登记还会尽力拒绝操作系统已确认的同实体或符号链接解析重叠，但这不是所有挂载的全局实体身份保证。按需查询操作系统实体证据使用 [实体比较](entities.md)，不读取媒体正文。

节点响应包含 attributes，为带来源前缀的本地语义字段；并非实时继承结果。扫描更新 auto 字段，manual/ai 字段保留，见 [节点属性](node-attributes.md)。

## 前端媒体与未归档视图

管理员和成员使用 `GET /nodes?view=all&kind=file&q=night&limit=20` 搜索已登记文件，每个文件一项。结果可带 `source_name` 和所属作品的 `work_title`。按 `source_id`、`work_id` 和文件 `id` 区分同名副本。指定目录搜索可用 `GET /sources/{source}/nodes?parent_id={folder}&recursive=true&kind=file&q=night`。从结果读取 `parent_id` 后，请求 `GET /sources/{source}/nodes?parent_id={parent_id}&focus_node={id}&limit=50` 打开所在页。继续翻页时去掉 `focus_node`。定位与页内容使用同一读快照，文件归属变化后可重新搜索。`GET /nodes/{node}` 对有播放组的文件另返回 `playback_group_id`。

`GET /nodes` 跨来源分页，参数与 `/sources/{source}/nodes` 相同。两者提供 `view=all|media|unarchived|asmr`（默认 all）和上述完整筛选。media 保留目录和音视频文件；unarchived 仅返回 present 音视频文件，并排除已移除或正在移除的来源、拥有 active 作品 included 归属的文件、任一祖先或自身 ignored=true / boundary=exclude 的节点。被假删除作品的直属文件及普通子目录同样排除，独立子作品不受父作品假删除影响。该视图不创建作品、不触发探测，以有效已有观察及节点属性/扩展名作为类型线索，不保证媒体可解码。过滤在分页前执行，total/items 在同一只读快照取得。已归档展示仍使用 `/works`，不以 identification_state 区分归档。

### 无编号音轨

管理员和成员可使用 `GET /nodes?view=asmr&limit=30&offset=0`。只返回已启用来源中有已发布无编号归属、当前存在且可播放的文件，按原有节点分页和排序。来源限定版、收藏集文件子集和播放查询沿用各自范围。可叠加原有筛选和以下精确条件，参数均要做 URL 编码。其他 view 传以下任一参数返回 400。

| 查询参数 | 作用 |
| --- | --- |
| author | 作者名。目录作者可跨来源和已知别名检索，也可匹配音频作者 |
| topic | 内容标签、栏目、日期、合集或音频专辑 |
| content_tags | 逗号分隔的内容标签，归一去重后 1 到 24 项。每条音轨须同时符合所有标签 |
| any_content_tags | 与 content_tags 相同的格式，每条音轨至少包含一个所选标签 |
| exclude_content_tags | 与 content_tags 相同的格式，排除包含任意所选标签的音轨 |
| group_id | 最近的作品、合集、栏目或日期目录 ID |

`q` 搜索文件名、音轨标题、作者、分组与标签。限定某个作品根可用 `parent_id=根节点ID&recursive=true`。列表和计数在同一读快照计算。全库或递归浏览时，同一播放组、同一目录或平行格式目录下同名的不同音频格式默认只列首选可用文件。显式传 `formats` 可查找其他格式。原始目录仍列出全部文件。

节点可选的 `asmr` 对象包含 `role`，按需附带 `title`、`authors`、`tags`、`group`、`group_id` 和 `alternative_of`（另一个格式的首选节点 ID）。其中作者和标签为字符串数组。可另有 `collections`、`sections`、`dates`、`album`、`tags_fixed`。返回的可选 `topic_counts` 按分页前的匹配音轨计数，相同标签每条只计一次，不按标签数截断。父类条件包含子项，例如「按摩」包含「精油按摩」。父类计数按音轨去重。自动标签按展示优先级排序，界面折叠不影响检索。示例为 `{"name":"掏耳","kind":"trigger","count":2}`，已知标签可附 `labels` 语言映射。媒体信息缺失时仍使用归档结果。点播使用 `POST /playback/resolve` 和有序 `node_ids`。

验收时可在两个来源分别放入 `夏栀/雨夜.mp3` 与 `旧包/茶室/01.mp3`，另放入 `夏栀/RJ123456/01.wav`。把旧包的名称含义保存为作者夏栀并归档，按作者查询应得到两首，分页每页一首无重复。成员能播放，写属性返回 403。旧 ETag 写入返回 412，不应覆盖新值。

## 新增路径的默认自动处理

`POST /sources` 使用 `automation` 对象分别设置 `auto_scan`、`auto_organize`、`auto_scrape`、`auto_probe`；提供对象时，省略的项目为 false。省略整个对象时，新来源默认开启这四项。另有独立的 `video_pictures`，省略为 true，仅在提取媒体信息时使用。来源和策略在同一事务保存，不会先按默认策略运行再更新；已有来源的策略不受影响。指定对象时默认使用 600 秒核对、3 秒合并等待及完整成功后的缺失核对，并在自动扫描或媒体信息提取开启时监听目录变化。后续可通过自动化策略接口分别调整。

例如只自动归档和提取已有文件：

```json
{"name":"媒体目录","path":"/media","automation":{"auto_scan":false,"auto_organize":true,"auto_scrape":false,"auto_probe":true,"video_pictures":true}}
```

关闭自动扫描后，可由手动扫描提供数据；没有可处理内容时不创建后续自动任务。未知字段明确拒绝。

全局刮削开关仍受尊重；新安装默认开启，旧数据库关闭值不被覆盖。缺失核对仍只在完整成功的对应扫描范围确认，离线、不完整或取消不推断删除。来源可先离线登记，状态页显示失败及重试情况。

节点只读投影增加 work_id（当前有效作品归属，无归属为空）和 work_root（是否为活跃作品根）。与节点列表在同一读取快照查询，用于归档目录标识和打开关联作品；不会改变扫描、归属或节点语义输入。

扫描服务可接纳至多 64 项不重叠来源的任务，按 settings/queues/scan 的持久并发预算执行。单任务多个来源顺序枚举；同来源已有活动或等待任务时返回 busy。


## 无变化复扫

扫描任务仍记录本次完整性、问题与结束时间，并刷新观察 checkpoint。`index_revision` 表示可观察目录输入或可信覆盖的变化，不再按每次扫描固定递增；无变化全量或子树复扫保留输入版本和未变节点的 `updated_at`。`seen_job_id` / `snapshot_job_id` 仍指向相应观察，不能把任务 ID 变化当作媒体变化。文件枚举顺序不构成输入变化。

节点新增、实际属性改变、确认缺失/恢复、读取完整性或有效覆盖变化仍推进输入。`mark_missing=false` 时，未确认消失的节点继续保留，但其可信覆盖变化仍会使索引版本前进。发布失败整体回滚，不发送成功完成通知。

## 记录保留

已结束任务及其重试输入最多保留 48 小时；过期详情返回不存在。待确认的作品翻译和批量名称结果在确认或放弃前不受此期限清理。刮削／媒体探测任务结束后，明细仅保留未完成项，成功与复用项计入任务汇总；明细分页 total 为实际保留的明细数。性能指标仅在任务执行期间可用。日志同时受 48 小时与总容量限制。作品资料、人工修改、字幕草稿和收听记录不受影响。

### 兼容来源连接测试

`POST /sources/test-connection`（管理员）接受 `{remote_site_url, proxy_url?}`，测试尚未保存的网站地址和可选代理。成功返回 `{connected:true,elapsed_ms}`；30 秒超时，输入错误 400，未知站点 422/remote_source_unsupported，访问受限 422/remote_source_access_denied，代理连接失败 502/site_proxy_unavailable，其他网络故障 502/remote_source_unavailable。与创建来源共用兼容性探测，不修改数据库，不导入作品；成功仅说明可浏览，不保证所有音频文件可播放或下载速度。

`POST /sources/test-download-directory`（管理员）接受 `{"download_path":"/media/downloads"}`，可在保存来源前检查服务器绝对目录。服务器按需创建目标与下载暂存目录，以运行服务的身份实际创建、写入、完成保存并清理专用测试文件。成功返回 204。无效路径返回 400 `download_folder_invalid`，目标与应用数据重叠返回 400 `media_data_overlap`。无法写入返回 422 `download_folder_unwritable`，无法完成硬链接发布返回 422 `download_folder_publish_failed`。创建或更新来源时，每次显式提交非空下载目录都重新测试，失败时不保存配置。清空目录不做写入测试。开始单文件或作品下载时再次检查当前目录。

## 真实删除与任务记录

管理员删除本地文件或目录前必须调用 `POST /nodes/media-delete-preview`，例如 `{"node_ids":["n1","n2"]}`。仅检查实际存储，不停止任务、不写入、不访问上游。一次 1 至 20000 个不同 ID，正文上限 2 MiB，不分页。按请求顺序返回 `{"items":[{"node_id":"n1","source_kind":"kikoeru_compatible","local_revision":"<修订>"},{"node_id":"n2","source_kind":"kikoeru_compatible"}]}`。在线来源有对应本地文件或目录时才带 `local_revision`，包括尚未入库的本地内容。在线来源下载目录按整体检查，修订不枚举或锁定每个后代。目标缺失或无法检查时整次预览失败，重新核对后再试。

管理员确认后逐项调用 `DELETE /nodes/{node}/media`。本地来源传 `?target_revision=<当前节点的预览修订>`，缺少修订返回 428，目标变化返回 412，须重新检查。旧客户端需要更新。本地预览示例为 `{"node_id":"n3","source_kind":"local","target_revision":"<64位十六进制>","file_count":3,"directory_count":1,"size_bytes":1024,"unindexed_files":1}`。目录数包含选中目录。Android 文档提供方无法提供完整大小时为 -1，不提供未入库数。普通磁盘核对名称、类型、大小、修改时间和可用的文件身份，按清单逐项删除，不递归清理后续新增内容。链接、特殊文件或无法完整读取的目录不允许直接确认。文档提供方按可见的文档标识和属性复核。检查与外部程序写入不具备跨进程原子性。在线来源默认保留本地文件，等同于 `?delete_local=false`。只有明确同意同时删除时才对预览中有本地内容的目标传 `?delete_local=true&local_revision=<该节点的修订>`，递归删除包含未入库文件的对应目录或删除对应文件。停止相关任务后重新检查目标，修订不一致返回 412，须重新预览并确认。参数组合错误返回 400，存储类型冲突返回 409。

操作同步完成，成功返回 `{"deleted":true}`，移除索引子树、在线读取地址及相关任务记录。删除作品根也移除作品和入库快照。不删除网站原件、不移除来源、不新增排除。重新入库可重新选择上游文件，刷新仍在库作品的本地文件可再次发现保留的内容。作品删除接口仍为排除。文件系统部分删除失败时保留索引供重试，已删除的文件不会自动恢复。多项删除逐项生效，取消请求不回滚已完成项。

`DELETE /remote-download-jobs/{job}` 仅删已停止任务和输入记录，不删除文件；运行任务先取消。 Android 本机文档删除缺少文件夹读写授权时返回 403 `folder_permission`，重新选择该文件夹并授予读写权限后可重试；失败不移除索引。

`GET /remote-download-jobs?limit=50&offset=0` 默认跨来源返回作品、目录和单文件的保存任务。服务器仅管理员可查询和管理，Android 本机库所有者管理本机任务。查询无需登录外部站点或配置下载目录。服务可用时，`GET /info` 为这些角色提供 `remote.download_jobs_by_source`，客户端确认支持后可传 `source_id`。

- `GET /remote-download-jobs?source_id=builtin-asmr-one` 仅列出内置 ASMR.one 的任务。查询自建兼容来源时，传入 `GET /sources` 返回的对应 ID。同站点的不同来源分别查询。按任务 `node_id` 对应的作品根、目录或单文件所属来源筛选，包含仍保留的历史任务，即使没有文件明细。
- 响应为 `{items:[RemoteDownloadJob],total}`，按 `created_at` 降序、相同时按 `id` 降序排列。先筛选再分页，`limit` 为 1..500（默认 50），`offset` 非负（默认 0）。筛选后的总数与当前页取自同一只读快照。有效来源没有记录时返回 200 和 `{"items":[],"total":0}`。每项与单任务 GET 使用相同字段，`items[].items[].name` 是原文件的完整来源相对路径。
- `source_id` 只能传一次，须为非空 UTF-8 字符串，不含空白或控制字符。格式或分页无效返回 400 `invalid_argument`。未知、已移除、停用、本地来源及 `builtin-dlsite` 返回 404 `not_found`。未登录 Ruri 返回 401，成员和游客返回 403，来源服务不可用返回 503。
- DLsite 整包任务使用 [`GET /sites/dlsite/downloads`](sites.md#dlsite-play-下载并导入)，包括改存到其他本地来源的任务。该接口中任务的 `source_id` 表示保存目标。Android 从服务器下载到手机的离线任务由手机单独管理。

源的 `asmr_one_search` 标明能否使用 `POST /sources/{source}/remote-works/search`。该只读操作仅向登录的管理员及成员开放，要求 One 契约和 ASMR.one 官方 HTTPS API 地址。支持 page/page_size、q、terms、low_vote_tags、subtitle_only、min_rating/min_price/min_sales、min_minutes/max_minutes、sort 和 0–99 的随机 seed。terms 为 {field,value,exclude?}，field 可为 voice、circle、tag、age 或 language；年龄值为 general/r15/adult，版本语言为站方代码（如 JPN、CHI_HANS）。随机翻页沿用同一 seed。站方决定筛选、总数、排序和页大小；仅查询不入库，站点字幕状态独立于本地文件。非法条件返回 400，其他来源返回 409 remote_search_unsupported，连接失败返回 502。可选站方字段及排序枚举见 OpenAPI；local_work_id 指向当前来源内已归档的作品。

保存任务返回 `download_bytes_per_second`（近期实际传输字节/秒，停止或无数据时为 0）、`download_route_known`（当前请求已确定路线）及 `download_proxy`（实际代理的 scheme://host:port，隐藏凭据；直连或尚未连接时为空）。这些字段为实时状态，不持久化。`resume` 保留原任务的冲突处理选择和原文件选择，仅重试未完成文件。可选请求体 `{ "conflict_policy": "skip" }` 或 `overwrite` 处理新出现的同路径冲突。成功返回 202 和更新后的原任务，任务 ID 和创建时间不变。

保存任务的 `items` 含每个文件的 `state`（pending/running/succeeded/failed/interrupted/skipped）、`bytes_done`，以及可选 `started_at`、`finished_at`、`duration_ms`、`phase`、`phase_started_at` 和 `phases_ms`。阶段依次为 preparing、connecting、transferring、saving。阶段耗时是本次尝试的毫秒数，运行阶段包含读取时已耗时，结束后随该任务保存。未采集的旧记录省略阶段及时间字段。续传时，重试文件记录本次尝试的耗时，不累加旧尝试耗时。`bytes_total` 为 null 或有文件大小未知时，客户端不得将已知部分作为整批下载总量计算百分比。


## Compatible-source local refresh

`POST /sources/{source}/local-refresh` is an administrator-only operation without a request body. It returns `202` with a `LibraryJob` and its normal `Location`; existing `/library-jobs/{job}` and `/cancel` routes provide progress and cancellation. `sources.local_refresh` advertises the operation. Missing server download configuration returns `409 download_folder_required`.

The operation enumerates the configured download directories of already imported works and combines their local observations with saved remote observations, using one stable source-relative node identity. Same-path local files take precedence; same-path directories merge. A local file shadows a remote directory and its subtree. Complete local enumeration can withdraw only local observations; upstream refresh withdraws only remote observations. Partial enumeration, cancellation and permission errors do not prove missing files. Local refresh does not contact the remote site.

Real local subtitle and attachment files appear in work resources and read-only DAV. Application-only subtitle tracks are not DAV files. Temporary internal files and symlinks are excluded. File access and visibility follow the source's existing account rules. Only administrators can refresh. Local media extraction reuses available local observations; unavailable tools or individual file failures do not fail an otherwise successful refresh. Task details retain extraction results.

Finishing a compatible-source download starts the same local-refresh workflow with media extraction enabled, independently of scheduled source automation. This background workflow does not mark other local files missing or fetch upstream metadata. Download success means the selected files have been saved; local duration becomes available after extraction finishes. Media extraction failures do not reverse successful file saves. Clients can follow the source's workflow in `/library-jobs` and resolve playback items again after completion. Existing downloads with stale media information can use `POST /sources/{source}/local-refresh` without downloading again.

Android uses its selected download destination or app download directory without registering a new local source. Existing independently registered download sources remain untouched. Changing destinations withdraws the previous local projection without deleting files.

If Android folder access has been revoked, the scan fails without withdrawing prior observations. The workflow's scan stage reports `folder_permission`; clients can offer download-location settings and retry after the user grants access again.

## 重新关联应用下载目录

仅服务器管理员和 Android 本机媒体库所有者可用，`GET /info` 提供 `sources.download_folders`。成员和游客无权列出或关联。客户端应告知服务器管理员，关联后共享库用户可以查看和播放其中的文件。

- `GET /download-folders` 无参数，不分页。返回 `{"items":[{"id":"src-builtin-dlsite","samples":["RJ123456"]}]}`，每项最多列三个子文件夹名称。仅检查应用管理的下载文件夹，忽略链接、已关联的目录和其他应用数据。用户自选下载位置沿用添加本地来源的入口。
- 选中后提交 `POST /download-folders`，正文如 `{"id":"src-builtin-dlsite","name":"DLsite · 已下载"}`。名称为非空白显示名，最多 256 个 UTF-8 字节。服务端重新核对候选，不接受路径。成功返回 201、来源对象、Location 和 ETag。重复关联、目录已失效或目录冲突返回 409，请刷新列表。不会移动、删除文件或恢复原站点账号。
- 新增的本地来源不启用自动处理。客户端单独调用 `POST /library-jobs`，仅传新来源 ID，保留默认的 `mark_missing=false`、`scrape=false` 和 `probe=false`。扫描进度、取消和重试沿用[串联任务接口](library-jobs.md)。扫描未启动时来源仍保留，先查看已有任务，按需重新发起。

## OpenList

管理员向 `POST /openlist/index` 提交 `{"source":"来源 ID","action":"status"}` 只读取本机扫描状态和所选根目录 root。将 action 换为 test，使用保存的连接信息向原站点验证登录和根目录读取权限。拒绝访问返回 422。两种操作均不会导入作品。

管理员使用 `POST /openlist/check` 测试和逐层选目录。例如 `{"site":"https://files.example.org","root":"/"}` 返回 `{"folders":["音声"]}`。可带 `proxy_url`、`username`、`password`，访客省略登录信息。根路径相对账号可见目录。响应只列直接子目录，不回传登录信息。拒绝访问返回 422，限流返回 429。修改连接信息后重新测试。

管理员使用 `POST /openlist/sources` 保存，例如 `{"name":"Audio","site":"https://files.example.org","root":"/音声","mode":"selected","depth":3,"interval_ms":500,"refresh_seconds":0}`。可附同样的凭据、代理及服务器 `download_path`。模式为 selected 或 all，深度 1–8，请求间隔 0–60000 毫秒，定时扫描 0 关闭或 60–31536000 秒。成功返回 201 Source，复用远程来源类型，remote_dialect 为 openlist。

管理员通过 `POST /openlist/index` 发送 `{"source":"来源 ID","action":"list","path":".","offset":0}`。路径相对所选根，点表示根。list 只读本地，每页 100 项，more 表示还有下一页。filter 按名称在整个索引查找。open 优先读取尚未列出的目录。discover 快速发现，continue 继续，retry 重试失败，refresh 刷新一级，tree 递归刷新或从根重建，stop 停止。confirm 仅在核实挂载正常后明确要求重新读取并接受空目录。每来源一个任务，冲突返回 409。轮询 list 查看 running、done、failed 和 cached，后者表示刷新使用了上游缓存。停止后保留已读取目录。

选择入库时指定已索引目录，例如 `{"source":"来源 ID","path":"作品","action":"import"}`，完成后按现有归档规则加入共享库。查看进度使用 list。

管理员在入库前可通过 `GET /openlist/preview?source=ID&path=track.mp3` 预览已索引文件，支持 HEAD 和 Range。已入库项目沿用节点媒体接口。

对已入库且设置服务器下载目录的单个压缩文件使用 extract。完整保存后解压到同级文件名加 .extracted 的新目录。目标已存在、分卷不全或加密时失败，保留压缩包。此操作不会向网盘写入。

管理员通过 index 的 cache 操作完整设置单来源缓存，例如 `{"source":"ID","action":"cache","cache":{"audio":false,"limit_mib":256}}`。0 关闭，最大 1048576 MiB。clear_cache 清除该来源临时副本，保留主动下载。缩略图仍由现有预览缓存统一管理。播放队列可通过 openlist 标志识别可预读字幕的音轨。

index 的 configure 操作要求当前来源的 If-Match 和 policy 完整对象（mode、depth、interval_ms、refresh_seconds），成功后从根继续扫描，409 等待现有任务结束，412 重新读取再核对。切回 selected 保留已入库文件与作品根。

当 login 为 true，管理员可用 password 操作提交新 password 和来源 If-Match。只验证原站点和原账号，验证失败保留原设置，成功后重试失败目录。
