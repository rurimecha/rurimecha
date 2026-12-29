# 连接 ASMR.one、ASMRMoon 和 DLsite Play

接口路径相对于 `/api/v1`。先按[账号与会话](accounts.md)登录 Ruri。网页使用同源 Cookie，写请求须带匹配的 Origin 或 Referer。原生客户端使用 Ruri Bearer。外部站点认证与 Ruri 登录彼此独立。

## 身份、连接与资料范围

- `GET /info` 中的 `sites.asmr` 和 `sites.asmr_favourites` 供管理员、成员和 Android 本机库所有者使用。`sites.dlsite`、`sites.dlsite_connection_test`、`sites.dlsite_play` 和 `sites.dlsite_download` 仅供管理员和本机库所有者使用。游客不提供上述能力。下载能力只表示安装环境支持任务，具体作品仍需站点授权。
- `{site}` 在连接接口中接受 `asmr`、`dlsite` 或 `asmrmoon`。先读取连接状态。局域网 HTTP、HTTPS、直接通过回环地址或 localhost 访问的本机请求和 Android 本机应用内通道均可使用站点账号。局域网按[网络设置](network.md)的有效范围判断，经过可信代理时使用还原的客户端地址和协议。远程 HTTP 的状态返回 `{"secure":false,"connected":false,"name":""}`。客户端提交密码前须确认当前连接返回 `secure:true`，该字段表示允许使用站点账号，拒绝降级跳转和未验证的证书。
- 用户主动登录时将站点账号和密码交给当前 Ruri 主机，由该主机提交给选择的官方站点。Android 本机库直接在手机处理。ASMR.one 与 ASMRMoon 各自读取对应内置来源的代理，DLsite 优先使用内置来源的代理，留空时使用作品资料代理。DLsite 和 ASMR.one 各自使用实例中对应的智能选路开关。ASMRMoon 浏览、登录和获取播放地址沿用来源代理或默认网络。ASMRMoon 智能选路默认关闭，开启后仅对音视频优先尝试直连，连接失败再使用可用代理。更换代理后断开再连接。不能向自建来源发送凭据。客户端不得把站点密码、上游 Cookie、授权头、完整下载地址写入日志或备份。
- 网页、Windows 桌面版和 Android 连接服务器时，站点登录状态保存在服务器上，按 Ruri 账号、当前 Ruri 会话和站点隔离。其他管理员和同一账号的其他会话无法使用这份登录状态。Android 本机媒体库仅在本机应用内保存和使用。重启服务器或重新打开本机库后，仍有效的连接可以继续使用。
- Ruri 不保存站点密码。已购列表仅在内存中缓存，重启后需重新查询。站点登录状态不随迁移包转移。断开站点会清除该连接，保留站点收藏和已保存媒体。退出 Ruri 账号、会话被撤销或到期时，服务器清除该会话的所有站点连接。检测到站点授权失效时清除对应连接，返回 409 `site_expired`，由用户重新登录。
- 选择下载的作品编号、目标、进度、已完成包由同一实例的管理员共同管理。移入后按现有共享库权限可见，包括已启用的游客播放和账号 WebDAV。选择前确认目标和可见范围。外部登录、整份已购清单、订单资料不进入共享任务或媒体资料。

## 连接和作品查询

| 请求 | 参数与响应 |
|---|---|
| GET `/sites/{site}/account` | 读取当前会话的站点连接状态，包括重启后恢复的连接。不联网，不保证上游授权仍有效。返回 `{connected,name,secure}`。 |
| POST `/sites/dlsite/test-connection` | 要求 `GET /info` 提供 `sites.dlsite_connection_test`。管理员或 Android 本机库所有者主动测试时提交空对象 `{}`，不接受查询参数。返回 `{"connected":true}` 仅表示当前配置可以读取并识别 DLsite 公开登录表单。 |
| POST `/sites/{site}/login` | 提交 `{username,password}`。账号和密码非空，分别最多 512 与 4096 个 UTF-8 字节。新连接替换当前 Ruri 会话同站点的旧连接，核验本人身份后保存并返回连接状态。 |
| POST `/sites/{site}/logout` | 正文 `{}`。清除当前 Ruri 会话保存的该站点登录状态，取消依赖该授权的网络操作，返回断开状态。 |
| GET `/sites/{site}/works` | 仅 `asmr` 和 `dlsite`。`page` 默认 1，范围 1..1000000。`page_size` 默认 20，范围 1..100。返回 `{items,page,page_size,total}`，采用实际页大小。 |
| GET `/sites/dlsite/cover/{code}` | 仅管理员或本机所有者。对本次已购列表中 `cover=true` 的编号读取图片。重启后先重新读取已购列表。仅返回已验证的图片，不接受任意网址。 |

DLsite 测试连接使用与新登录相同的已保存代理及选路设置。每次创建独立的临时会话，只读取公开登录页和必要的站内跳转，不发送站点账号、密码或已有站点会话。成功或失败均不改变当前连接，不查询购买记录、播放或下载权限。登录页读取限时 30 秒。测试失败时由用户手动重试。

ASMR.one 查询网站收藏时传 `collection=favourites`，查询播放列表时传 `list_id`，二选一。DLsite 不接受 `collection` 或非空 `list_id`，可用 `q` 搜索商品编号、标题和社团，最多 1024 个 UTF-8 字节。DLsite 拉取 Play 返回的购买编号和日期，按购买日期倒序、编号升序排列。通常只补所选页的资料，主动按文字搜索时可能批量请求更多编号的资料。缺少标题时保留编号。结果不保证涵盖站点全部订单，列表可见不代表站点允许下载。遇到验证或不支持的页面时应提示前往官网处理，浏览器登录不会自动连接 Ruri。

作品项为 `{id,code,title,circle,cover,purchased_at,local_work_id,local_works,online_work_id,downloaded}`。`id` 为站点标识，`code` 为商品编号，未知时为空。`purchased_at` 为 RFC3339 时间，未知或不适用时为空。每页按 RJ、BJ、VJ 完整编号查找本库有效作品，保留所有同号副本。仅唯一匹配时给出 `local_work_id`。`local_works` 元素为 `{id,title,source_name,media_present}`，媒体标志仅说明索引有音视频，不能证明已有完整本地副本。浏览列表不自动入库。

## ASMRMoon 在线目录

`remote.asmrmoon` 允许成员、管理员和 Android 本机库所有者浏览。游客不能调用该组站点接口。`sites.asmrmoon` 仅向管理员及本机库所有者提供，允许测试连接、连接和断开站点账号、查看选择及入库。成员始终按公开访问处理。管理员未连接或从非安全连接浏览时只使用公开身份。

- 登录时 `username` 为邮箱。仅支持邮箱和密码。断开只撤销当前 Ruri 会话保存的连接，不改变官网其他设备的登录状态。
- `POST /sites/asmrmoon/test-connection` 提交 `{}`，匿名读取公开根目录，成功返回 `{"connected":true}`。未提交账号或密码，不影响登录，不表示对某个目录有权限。
- `POST /sites/asmrmoon/browse` 提交 `{"path":"/","q":"","page":1,"per_page":100}`。示例即默认值，页号最多 10000，每页最多 200。路径以单个斜杠起始，最长 4096 字节、64 层，不允许相对跳转。仅用户主动搜索时发送非空 `q`（最多 512 个 UTF-8 字节），在当前目录内向站点搜索。返回 `{items,page,per_page,total,has_more}`。站点搜索计数可能不完整，按 `has_more` 翻页。
- 每项包含 `path,name,is_dir,size,modified,kind`。时间使用 RFC3339，未知时为空字符串。`node_id` 表示库中已存在对应节点，父目录存在不能推断所有后代都已加入。能搜到名字不能证明可进入或播放。
- `GET /sites/asmrmoon/selections` 只读本库，返回 `{"items":[...]}`，按路径列出之前明确选择的刷新范围。父目录覆盖其中的公开文件和子目录，先后顺序不限。单独确认过的受限文件和分段视频保留独立刷新入口。只合并显示范围，不删除历史选择、文件或收听进度。刷新前重新核对当前状态。
- `POST /sites/asmrmoon/import` 需要确认所选资料、文件名和上级路径将在库内共享。提交 1 至 100 个互不包含、无重复的选择。直接复制每项的 `path,is_dir,size,modified`。可选择站点首页列出的一级目录（例如 `/English`），不能选择站点根 `/`。单选文件时路径至少包含分区、子目录和文件名。先选子项再勾选父目录时客户端只提交父目录。接口仍拒绝在同一请求中提交互相包含的路径。例子为 `{"items":[{"path":"/中文音声/示例/雨声.mp3","is_dir":false,"size":2048,"modified":"2026-12-16T12:00:00Z"}],"confirm_shared":true}`。返回 `{node_ids,work_ids}`，其中节点供 [播放解析](playback.md) 使用。入库不会自动下载或播放。
- 文件按路径追加。目录按完整的公开目录树更新该范围，最多 200 个目录、共 5000 个条目。受限目录需展开后单选有权访问的文件。再次确认时重新核对权限和变更，读取不完整或并发修订过期时不替换原范围。索引发布后再归档。调用中断时先读取已选范围再决定是否重试。保留本地副本，不转移播放权限。仅公开普通文件可按来源下载，受限文件和分段视频仅支持有权限的在线播放。

## ASMR.one 作品卡片

收藏和播放列表里的作品可额外带有 `voice_actors`、`tags`（仅含 `name` 的对象数组）、`duration_seconds`、`rating`（公开评分）、`site_has_subtitle` 和 `age_rating`。站点未提供的可选信息留空或省略。不会为了补齐卡片逐个请求音轨。私有列表不返回站点封面地址，按作品编号使用来源封面接口。示例为某部作品可能包含的部分字段。

```json
{"voice_actors":[{"name":"晴音"}],"tags":[{"name":"雨声"}],"duration_seconds":900,"rating":4.7,"site_has_subtitle":true,"age_rating":"all_ages"}
```

## ASMR.one 收藏

当 `GET /info` 返回 `sites.asmr_favourites` 时，管理员、成员和 Android 本机库所有者可在连接站点后调用 `GET /sites/asmr/works?collection=favourites&page=1&page_size=20`。直接读取当前站点账号的收藏，按站点更新时间倒序分页，包含各种收听状态。无需先读取播放列表。不得同时传 `list_id` 或 `q`，即使为空也会返回 400 `site_invalid`。未提供该能力的服务器只能查看播放列表。

网站收藏在 Ruri 中只读。响应沿用上面的作品字段，不返回个人评分、评论或收听状态，不自动入库。查询仅使用当前 Ruri 会话的站点连接。空收藏返回 200 和空的 `items` 数组。连接过期返回 409 `site_expired`，分页信息或作品数据不完整时返回 502 `site_unavailable`。在网站修改收藏后重新读取即可。

## ASMR.one 播放列表

`GET /sites/asmr/lists` 返回 `{items:[{id,name,kind,owned,contains,count,visibility}]}`。不传 `work_id` 时读取账号可见的播放列表，此时 `contains` 无判断意义。传入作品的 ASMR.one 数字 ID 字符串时查询该作品在本人播放列表中的收录状态。列表通过站点分页读取，缺页、总数变化、缺少成员状态时返回错误，不能据此清空现有选择。`kind` 为 `liked`、`marked` 或 `custom`，均独立于网站收藏。使用 `GET /sites/asmr/works?list_id=example-list` 查看某个播放列表的作品，不支持非空 `q`。关注的他人列表只读，`visibility=unknown` 不允许写入。

用户确认目标播放列表和站点可见范围后，调用 `PUT /sites/asmr/membership`。此操作不改变网站收藏。示例使用合成标识。

```json
{"list_id":"example-list","work_id":"12345","desired":true,"visibility":"private"}
```

`list_id` 最长 256 个 UTF-8 字节。`work_id` 是站点返回的正整数 ID 字符串，不从 RJ 编号推断。`desired=true` 加入，`false` 移出。`visibility` 必须使用用户确认的 `private`、`unlisted` 或 `public`。同一连接内写操作依次执行，先核对列表归属、可见范围和现状。已经符合要求时不重复写入。变更后回读确认，成功返回 `{"contains":true}` 或 `{"contains":false}`。站点不提供 Ruri 编辑修订，使用已确认范围和目标状态校验。遇到并发变化或写入结果不确定时先刷新，不自动重发。不会更新站点评分、评论、收听状态或 Ruri 收藏集。

## DLsite Play 在线选轨

`sites.dlsite_play` 启用内置来源 `builtin-dlsite`。先用 `GET /sites/dlsite/works` 获取本次登录可见的已购作品。每项的 `online_work_id` 对应内置来源的归档作品，缺失为空。`downloaded` 表示该来源的作品已索引到本地音视频，不保证完整原包仍在。其他来源的同号记录仅出现在 `local_works` 中。ASMR.one 的这两个新增字段返回空字符串和 false。

1. 管理员或本机库所有者请求 `GET /sources/builtin-dlsite/remote-works/RJ123456`。允许完整的 RJ、BJ、VJ 编号。校验购买权后返回 `work`、`tracks` 和 `selection_revision`。目录列出可播放的音视频及可读取的 WebVTT 字幕。目录、播放和整包授权相互独立。没有支持的播放文件时返回 422，可保留整包操作。
2. 告知将共享的作品资料和文件名。确认后向 `POST /sources/builtin-dlsite/remote-works/RJ123456/import` 发送 `{"selection_revision":"<本次修订>","file_ids":["<音轨 ID>","<字幕 ID>"]}`。文件 ID 必须取自同一目录，一次 1 至 20000 个，不能重复。服务器重读文件树并核对修订，过期返回 412。操作追加所选文件并保留其他选择、本地文件和已归档身份，不下载媒体。返回 `work_id`、`root_node_id` 、本次选择的音轨节点数组 `audio_node_ids` 和首个音轨节点 `first_audio_id`。数组按文件树顺序排列，仅含本次勾选的音频。未选音频时分别为空数组和空字符串。请求中断时先刷新确认结果。按设置成功提交资料和图片任务时另有 `metadata_job_id`，见[在线入库响应](scanning.md)。保存整包到内置来源也在归档后按设置尝试补充资料，下载响应仍为原下载任务。
3. 用原有 [播放与字幕接口](playback.md) 传入已加入的节点 ID。在线播放要求当前 Ruri 会话连接有购买权的 DLsite 账号。共享播放列表、目录与收藏只保存引用，不传递站点会话。未下载时返回站点提供的播放版本，其编码可能不同于文件名。直连、WebDAV、离线下载和普通来源文件保存不能借用该授权。受保护资源不提供转换或下载。
4. 断开、注销或站点过期后重新登录。连接状态、选轨、读取字幕、播放、跳转和下载沿用站点与实例的代理和智能选路。加载媒体时只向 Play 确认当前作品和文件，分发请求不携带登录 Cookie。网站签发的临时地址不包含在客户端响应、导入记录或错误中。

## DLsite Play 下载并导入

| 请求 | 行为 |
|---|---|
| POST `/sites/dlsite/downloads` | 以 `{code,source_id,destination}` 发起或手动重试。202 返回当前任务，同一编号与实际目标的活动任务由管理员共用。 |
| GET `/sites/dlsite/downloads` | 不访问站点，按最近更新倒序返回全部共享任务 `{items:[...]}`。 |
| POST `/sites/dlsite/downloads/{id}/pause` | 正文 `{}`。暂停本次处理，保留可继续的内容。 |
| POST `/sites/dlsite/downloads/{id}/cancel` | 正文 `{}`。取消处理，不删除已完成的原包或媒体。暂停和取消都需查看响应的实际状态。 |
| DELETE `/sites/dlsite/downloads/{id}` | 仅清除已停止任务的记录和其私有暂存。活动中先暂停或取消。成功 204。不删除上传区已发布的完整包、作品或媒体。 |

服务器和 Android 本机库默认提交 `{"code":"RJ123456","source_id":"builtin-dlsite","destination":""}`。使用来源下载目录下的 `src-builtin-dlsite/RJ123456`，服务器未配置目录时使用应用数据目录下的 `downloads`，本机库使用应用专属目录。首次可直接下载，不要求先在线选轨。下载完成后同一来源下按相对路径匹配媒体，匹配的节点和关联进度不变。重名目标不覆盖，目录设置改变不移动旧文件。

服务器改用其他本地来源的示例为 `{"code":"RJ123456","source_id":"example-source","destination":"Audio"}`。选择已启用的本地来源，`destination` 为已有目录的相对路径，根目录传空字符串，禁止父目录穿越和链接。兼容旧客户端。Android 本机旧版保存使用 `{"code":"RJ123456","source_id":"","destination":""}`，在应用存储建立专属 DLsite 来源。重试沿用任务返回的目标。

任务包含 `id,code,title,source_id,source_name,destination,state,bytes_done,bytes_total,error_code,archive_path,work_id`。`title` 仅记录所选作品的标题，未知时为空。`source_name` 为提交时的来源名称。总大小未知为 -1。状态为 `queued`、`downloading`、`extracting`、`importing`、`scanning`、`paused`、`completed`、`cancelled` 或 `failed`。服务器 `archive_path` 为已保留原包在管理员上传区的相对路径。Android 本机完成移入后清理临时包。`work_id` 仅定位到归档作品时返回非空值，空值时查看目标目录。

下载前重新核对当前登录的已购清单，向 DLsite Play 请求用户选择的商品包。仅接受支持的整包格式和已核对的站点目标，不以在线播放、受保护分段或试看替代。续传须确认同一连接、强版本和范围一致，否则重新取得完整包。未完成内容不进入媒体库。解包和[上传区操作](uploads.md)共用独占处理，遇到占用时手动重试。同名目录不覆盖。发布完成后重新扫描并归档，扫描失败保留已移入内容，原参数重试只继续尚未完成的工作。重启后中断任务等待手动重试。即使恢复了站点登录，未下载完的整包也会从头下载。需要访问站点的步骤必须使用发起操作的管理员本人有效连接，其他管理员可处理无需联网的后续步骤。

任务的 `error_code` 可为下表中的站点错误，或 `download_incomplete`、`storage_full`、`archive_password`、`archive_invalid`、`upload_busy`、`target_conflict`、`import_failed`、`scan_failed`、`interrupted`。检查空间、上传区状态和目标目录后重试。密码保护或不支持的作品包可在官网查看可用方式。

## 失败反馈

| HTTP | code | 客户端操作 |
|---|---|---|
| 400 | site_invalid | 检查站点、编号、选择范围及目标目录。 |
| 403 | site_insecure、site_rejected | 从局域网连接 Ruri、改用 HTTPS，或到站点确认权限。 |
| 400 | moon_too_large | 减少选择项或改选较小的子目录。 |
| 403 | moon_select_files | 打开目录后单独确认文件。 |
| 403 | site_membership_required | 读取 `error.details.required_tier` 显示站点所需等级。保留现有登录，未连接的管理员可以登录重试。 |
| 403 | site_access_verification_required | 网站要求网页验证。更换网络或配置可用的来源代理后重试。保持当前登录。 |
| 412 | stale_revision | 重新读取目录，核对最新内容后再次确认。 |
| 422 | site_login_extra_verification | 当前账号要求额外验证。前往官网，Ruri 不支持该登录方式。 |
| 403 | site_login_verification_required | 公开登录页要求浏览器验证。Ruri 尚未向站点提交账号或密码，无法在应用内完成此步骤。浏览器的登录状态不会传给 Ruri。 |
| 403 | site_login_blocked | DLsite 拒绝访问登录页，账号和密码尚未发给站点。前往官网确认或检查来源代理。 |
| 404 | site_download_missing | 刷新任务列表。 |
| 409 | site_expired | 重新连接当前站点。保持 Ruri 登录。 |
| 409 | site_visibility_changed、site_unconfirmed | 刷新列表和作品状态，重新确认可见范围和结果。 |
| 409 | site_download_conflict | 更换目标目录，或在清除记录前停止任务。 |
| 422 | site_login_failed、site_unsupported | 检查站点账号或前往官网查看支持的操作。 |
| 422 | site_login_unsupported | 无法识别 DLsite 登录表单，尚未向站点提交凭据。前往官网查看是否需要额外验证。 |
| 429 | site_limited | 等待后手动重试。 |
| 502 | site_login_proxy_unavailable | 通过代理打开 DLsite 登录页失败，尚未向站点提交凭据。检查来源代理、作品资料代理或系统代理后重试。 |
| 502 | site_proxy_unavailable | 站点请求或媒体请求的代理连接失败。保留 Ruri 会话和已有资料。管理员检查代理后重试，成员联系管理员。此错误无法说明是否提交过凭据。 |
| 502、504 | site_login_unavailable、site_login_timeout | 无法读取 DLsite 登录页或读取超时，尚未向站点提交凭据。检查网络和来源代理后重试。 |
| 502 | site_play_unavailable | 已提交登录请求，但无法在 DLsite Play 确认登录状态。检查网络和来源代理后重新登录。 |
| 502、503 | site_unavailable | 保留最近结果，稍后重试。 |

其余输入和权限错误沿用[通用协议](protocol.md)。401 只表示 Ruri 认证失败。站点请求失败不撤销 Ruri 会话。客户端应在断开、切换账号或站点后丢弃旧响应。
