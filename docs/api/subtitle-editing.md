# 字幕编辑、草稿与格式转换

路径相对 `/api/v1`。编辑与导入要求管理员会话或 Android 本机库所有者，同源写请求沿用 Origin/Referer 验证。编辑原始媒体节点，珍藏片段使用其源音轨的台本。

## 导入外部字幕

支持 `playback.subtitle_import` 的媒体库可调用 `POST /subtitle-import`。一次发送 `{"name":"RJ123456.zip","data":"<base64>"}` 或 `{"upload_path":"收件/RJ123456.zip"}`，二选一。后者仅在服务器上传区可用，不接受父路径、绝对路径或链接。文件选择只把内容交给当前媒体库，不调用模型，不解压到作品目录，不移动或删除原件。

仅接受单个字幕或普通 ZIP，文件最大 2 MiB。ZIP 最多 512 项，读取一层内的各级子目录，不展开内嵌压缩包。解码后的字幕正文合计最多 8 MiB。支持 LRC、SRT、VTT、ASS、SSA 和 TXT。优先读取 ZIP 的明确 Unicode 文件名，旧式文件名尝试 GB18030 和 Shift-JIS。正文按播放规则解码。结果 `items` 的每项含显示名称 `name`、`format` 和解码后的 `content`，`skipped` 列出已跳过的字幕。无可用字幕或文件损坏返回 422。压缩包中的名字不能指定写入路径。

客户端从作品的音频资源选择目标。可先按文件名或两边唯一的轨号提供建议，不要求原字幕和目标音频同名。用户核对后，用 `import_content` 传入所选正文，连同 `language`、`format`、`destination: "auto"` 调用下方同一套预览和保存接口，省略源轨道与编辑文档。保留时间戳、元数据和样式。新文件随选定音轨进入当前作品的资源列表，不修改已存在的排除和归属决定。保存前按每个目标确认覆盖，共享文件还需确认对其他音轨的影响。保存按条目独立完成，失败时保留已保存的条目。目标有变动应重新预览，不能沿用先前的覆盖决定。

## 读取与编辑

`GET /nodes/{node}/subtitle-editor?track=<轨道ID>` 返回完整可编辑正文。省略 track 创建空稿。响应包含 track、revision、language、format、cues、text、warnings。cues 的每句包含 start/end 秒和纯文本 text；纯文本稿使用 text。读取支持 SRT、WebVTT、普通 LRC、ASS/SSA 对话和 TXT。台本最大 2 MiB、5000 句。坏句、超限和无法完整转换的 ASS 绘图或卡拉 OK 返回 422 subtitle_invalid，客户端保留草稿。

从作品的字幕文件手动选择音视频时，`node` 使用目标音视频节点，`track` 传 `work-file:<字幕文件节点 ID>`。例如 `GET /nodes/audio-01/subtitle-editor?track=work-file%3Asubtitle-02` 可以读取同一作品内不同名、未配对的字幕。两端必须是同一有效作品中已纳入且可用的文件，字幕限 SRT、VTT、ASS、SSA 和 LRC。越界、未归档或不支持的文件返回 404。语言取文件名的语言后缀，未识别时返回 `und`。此标识仅用于编辑来源，不能作为播放轨道 ID。已有播放轨道仍使用原 ID。

复制到草稿时，向 `POST /nodes/{node}/transcript-drafts` 发送 `{"track":"work-file:subtitle-02","revision":"<读取时的 revision>","language":"zh-Hans"}`。服务重新核对文件归属和内容，修订不符返回 412，需重新读取。读取和创建草稿不改动原件，也不创建播放关联。保存时按选中音视频的目标位置预览，未配对的不同名原件保留。

`POST /nodes/{node}/subtitle-preview` 输入如下：

```json
{
  "source_track": "external:subtitle-node",
  "source_revision": "read-revision",
  "language": "zh-Hans",
  "format": "srt",
  "document": {
    "cues": [{"start": 0, "end": 2, "text": "台本正文"}],
    "text": "",
    "warnings": []
  }
}
```

新建时 source_track/source_revision 为空。输入仅接受已知字段，JSON 上限 4 MiB。语言支持 und、ja、en、zh、zh-Hans、zh-Hant。zh 表示尚未注明简繁。时间允许重叠，end 必须大于 start。

响应 filename/content 是预计写出的完整 UTF-8 文件，revision 绑定正文、媒体观察和目标当前内容，overwrite 表示目标已存在。warnings 列出样式去除、LRC 元数据丢失、推算结束时间、导出 LRC 丢失结束时间、TXT 去除时间轴、ASS/SSA 默认样式、目标时间精度调整，以及共享字幕文件会影响其他音轨等。客户端展示这些提示并供用户确认。

## 确认保存

`PUT /nodes/{node}/subtitle-editor` 使用同一份输入，并在 `If-Match` 提供带双引号的预览 revision。已存在文件要求 confirm_overwrite=true；存在转换提示时要求 confirm_loss=true。省略前置条件返回428，预览过期或源稿变化返回412，未确认返回409。

自动发现的作品内其他目录字幕可作为编辑输入，但不会被选作覆盖目标；保存时在当前媒体目录创建文件，保留借用原件。同一音轨、语言、格式仅选定一份文件。目标有明确的现有外置台本时使用其实际文件；否则保存至媒体同目录，以“完整媒体文件名.语言.格式”命名。und 省略语言。多个已有匹配文件返回409 subtitle_duplicate，要求先整理重复文件。新建不会覆盖确认后才出现的文件。已存在文件的正文在覆盖前复核；外部软件不参与应用锁，文件系统不提供针对其他任意进程的比较替换事务。

成功响应含 filename、track、indexed。正常保存立即更新文件索引，播放器与 WebDAV 可读取。indexed=false 表示文件已保存但索引待更新，客户端应提示扫描。持久发布记录在启动或下次保存时核对文件后恢复索引。正文是磁盘文件，数据库不保存台本历史。来源删除同步清理待发布记录。

语音正文不因格式转换而发送给模型。纯文本转时间字幕需要用户明确添加和校对时间；LRC 结束时间用下一句或已知媒体末尾推算，未知末尾默认5秒。转换默认保留源格式文件。编辑器输出纯文本，ASS/SSA 采用默认样式与百分之一秒精度，原有格式效果须在预览确认。媒体目录离线、不可写、符号链接目标或文件占用返回 subtitle_write_failed 或现有不可用错误。

## 自动保存和应用内字幕

Ruri 客户端提交 `destination: "auto"`，优先写入媒体目录。确认目录不可写时改存 Core 数据库。预览和保存结果的 `destination` 表示实际位置，自动改存时返回 `fallback_reason: "directory_unwritable"`。如果目录在预览后失去写权限，自动改存可新建应用内字幕。若已存在应用内字幕，则返回 412，由客户端重新预览并要求覆盖确认。文件冲突和过期预览仍各自报错。

`auto` 可以用关联在其他目录的字幕作为编辑来源，文件目标限定在当前媒体目录。Android 系统文件夹支持新建字幕。已有同名字幕时，原文件保留，自动模式改存到 Ruri。

兼容来源的 `auto` 使用该来源的下载位置及媒体虚拟相对路径，将字幕保存到与媒体下载一致的作品子目录，不要求媒体已下载。预览和保存成功返回 `destination: "file"`、`file_location: "download"`。没有下载位置时返回 `fallback_reason: "download_directory_unavailable"`，不可写时为 `directory_unwritable`，并改存应用内。保存前重新检查文件内容和预览修订，未确认覆盖或过期时不改写文件。兼容来源同时保存一份节点关联的应用内轨道，因此 `track` 使用 `application:` 前缀，在线播放可立即选择，不上传字幕到上游；单独文件副本也可随媒体目录使用。若最后写入下载目录失败，返回 `destination: "application"` 与 `fallback_reason: "download_write_failed"`，应用内字幕已保存，客户端必须说明文件未写入下载目录。Android 自选下载目录沿用系统授权，在作品子目录写入，覆盖前核对原文件并保留失败时的原件。删除应用内轨道不删除下载目录中的单独文件。

显式 API 调用还支持 `file` 和 `application`。省略 `destination` 等同于 `file`。`application` 写入 Core 数据库，保留媒体目录里的本地字幕。每个媒体节点、语言和格式保留一个应用内版本。应用内轨道 ID 为 `application:<opaque-id>`，列表中的 `source` 为 `application`。播放器通过现有字幕接口读取，应用内版本保存后立即 `indexed=true`，无需扫描。读取编辑快照时保留格式和正文，也可以作为台本草稿的输入。

管理员可调用DELETE /nodes/{node}/subtitles/{track}删除应用内版本。只接受application:轨道；If-Match使用GET subtitle-editor返回的revision，加双引号。缺失428、过期412、节点/轨道不匹配404，成功204。此接口不删除媒体或外部字幕文件。普通成员可以读取已发布轨道，不能发布、编辑或删除。来源移除时应用内记录随节点清理。


## 统一字幕编辑与草稿

客户端从音视频菜单或播放器的「编辑字幕」统一新建、导入、选择播放字幕或继续草稿。编辑现有字幕时先创建独立草稿，保存草稿不修改播放字幕；校验预览修订后才写入播放字幕，覆盖和格式损失必须确认。手工编辑不需要 AI 授权。

管理员读取 `GET /nodes/{node}/subtitles` 时，可选 `matching_copies` 返回同编号、作品内相对路径及音视频类型相同的其他可用节点，如 `[{"node_id":"n2","source_name":"本地","path":"RJ123456/01.wav"}]`。已知正字节数不同或已知时长相差至少 0.5 秒时不返回。字段不分页，不改变 tracks、播放选择或自动关联。按候选节点读取字幕编辑内容或草稿，管理员确认后复查候选，再以目标 node_id 和所选 content 调用 POST /transcript-drafts。原件和播放字幕不变。沿用草稿语言、时长、修订和发布预览限制。

管理员使用 `POST /transcript-drafts` 创建草稿。请求包含 `node_id`、可选 `request_key`，以及互斥的两种内容之一：`language` + 非空 `text`（最多 2 MiB），或 `content`（与 PUT 相同的结构，可为空白草稿）。结构化内容中的句子 ID 可以省略，由服务生成；新请求不修改调用方输入。返回 201、Location 和草稿 ETag。草稿语言必须为 ja、en、zh、zh-Hans 或 zh-Hant，省略或 und 返回 400。客户端语言顺序仍为日语、英语、中文、简体中文、繁体中文；未提供具体语言时默认选中第一项日语，用户可以更改。历史 und 草稿保留原资料，客户端打开时要求使用具体语言保存。同账号重复相同 request_key 和输入会得到同一草稿，参数冲突返回 409。首次建稿未收到响应时，使用相同键和原始输入重试，已有草稿会返回当前修订。仅在确认仍为原始修订时使用返回的 ETag 更新后续编辑；若已被其他客户端修改，保留编辑并允许用户明确另存。接受实际本地媒体与已导入的兼容来源媒体节点，不要求先下载远程音频；读取和保存草稿无需连接上游媒体。保留正文换行。

`GET /nodes/{node}/transcript-drafts` 按 limit/offset 查询该音轨的草稿摘要。`GET /transcript-drafts/{draft}` 返回完整内容和 ETag。自动识别不能确认整轨语言时，生成服务可保存 `language=und` 的草稿，保留全部有效字幕；客户端显示「请选择语言」，不能自动改为日语。保存、翻译、发布或导出前必须选择具体语言；手工创建和更新接口仍拒绝 und。

`PUT /transcript-drafts/{draft}` 使用当前 If-Match 替换 content，保留已有句子的 ID，锁定句须先解锁再修改。内容为纯文本或带时间的句子。现有人物、声道及内容类别字段仍可读取和原样保存；客户端不再提供这些标注控件。编辑显示可独立选择原文、译文或双语，与发布/导出的内容选择无关。翻译结果仍属于同一份草稿，已有译文时默认显示双语；原文语言不可改成该稿已有译文的语言。`POST /transcript-drafts/{draft}/undo` 按当前修订撤销最近一次保存，修订继续递增。

`POST /transcript-drafts/{draft}/preview` 与 `POST /transcript-drafts/{draft}/publish` 使用草稿 ETag 和选定格式。发布附 preview_revision 及必要的覆盖和格式损失确认。`destination` 与字幕编辑接口使用相同语义。`POST /transcript-drafts/{draft}/export` 使用相同内容选择，返回文件名、UTF-8 正文和提示，无需写入媒体目录。导出与发布可选择原文或已保存的译文，纯文本须先添加时间轴才能保存为时间字幕。

已知媒体长度时按真实长度校验时间；未知长度保持 duration=0，手工时间不超过 24 小时，不把第一次输入的结束时间当成媒体长度。`POST /nodes/{node}/transcript-drafts` 可以额外提供具体 `language` 覆盖来源轨道语言，来源未注明时必须提供。所有字幕编辑器均保留草稿保存、撤销、导出、翻译以及预览并保存字幕能力；翻译沿用既有 AI 授权与发送说明。

历史未注明语言的内容可以读取，但撤销不能恢复未注明语言，发布前也必须先选择具体语言保存；拒绝操作保留当前草稿和历史。


## 草稿识别、导出名称与删除

`TranscriptDraft` 与 `TranscriptDraftSummary` 返回 `media_name`，为索引中的原媒体完整文件名（包括媒体扩展名），不含宿主机绝对路径；原媒体离线时仍可读取。摘要另返回 `preview`，为第一句或纯文本开头的最多 120 字符，用于区分同文件的多份草稿；不提供自定义草稿标题。

导出建议文件名为 `<原媒体完整文件名>.<语言>.<字幕扩展名>`，例如 `01.wav.zh-Hans.srt`。原文使用原文语言，译文和双语使用目标语言，后两者可能同名。不追加 original/translation/bilingual 标记，不要求用户输入文件名；保持现有字幕自动关联规则和离线导出能力。跨平台非法字符会替换，必要时缩短过长名称。

`DELETE /transcript-drafts/{draft}` 要求管理员及当前草稿 `If-Match`，成功为 204。缺少前置条件返回 428，修订过期返回 412，不存在返回 404，草稿仍有运行中的翻译返回 409。删除该草稿、编辑历史及关联提案，不删除原媒体、应用内字幕或字幕文件。客户端不能在删除前自动保存尚未保存的修改。

从本人生成任务为多份草稿请求翻译，见[字幕生成的批量翻译](text-ai.md)。翻译可处于 `queued` 或 `running`，排队时也可取消。已确认的结果会保留，手动继续只处理尚未完成的段落。翻译结果不会自动采用，编辑后必须基于最新修订重新核对。

字幕生成历史中的草稿被删除后，对外返回的对应项省略 `draft_id` 并返回 `draft_deleted=true`，不能继续展示可打开的草稿链接，也不能因其他文件结束而自动重新创建被删除的草稿。生成任务自身仍保留历史，明确重新识别时可产生新草稿。


## 时间轴校对

管理员使用 `GET /nodes/{node}/subtitle-editor?wave_start=0&wave_end=12` 获取一段原音波形，不与 track 同传。不需要 AI 授权。两个参数为秒，起点不小于 0，终点不超过 86400，跨度大于 0 且不超过 31 秒。响应 `peaks` 每 20 毫秒返回一个范围为 0 到 32768 的整数峰值，末尾可不足一帧。超界返回 400。读取失败时仍可编辑字幕。

试听分组不改变字幕正文、句子 ID 或时间。调时采用后沿用草稿 If-Match，纯时间修改不会使译文待复核。客户端在编辑停止后自动保存有效更改。手动保存 SRT 可在无冲突和无损失时自动完成预览与提交，冲突和损失仍须核对。过期修订不会覆盖新编辑。`generated` 标记可供复用的完整识别来源，部分稿和单句复核不作为整轨识别稿复用。
