# 文字生成与确认保存

除明确标明服务器根路径的 `/v1/...` 外，以下路径相对 `/api/v1`。文字推理、网关管理和设置需管理员会话及有效服务器授权；手工草稿与保留历史的读取、编辑、采用和导出按各接口的管理员规则提供，不要求连接模型。授权状态见 `GET /license` 的 `capabilities.ai`。浏览器的写请求使用同源会话与 Origin/Referer。可通过 `GET /info` 的 `agent.text_gateway` 能力识别支持文字网关的 Core。机器可读定义见 [OpenAPI](openapi.json)。

通过 `GET /info` 的 `agent.external_gateway` 判断服务器是否支持外部网关设置，`agent.managed_local_models` 判断是否支持托管本地模型和按模型选择翻译格式，`agent.translation_glossary` 判断是否支持术语表和 `use_glossary` 请求选项。内置和外部网关分别保存用途配置。

## 连接和模型设置

- `GET /agent/settings` 读取连接模式、模型配置和 ETag。`gateway_mode` 为 `local`（内置）或 `remote`（外部），`profiles` 表示当前模式，`profiles_by_mode` 保留两种模式各自的配置。`base_url` 和 `has_token` 表示已保存的外部网关连接；响应不返回令牌内容。`requires_connection_test` 为只读布尔值；为 true 时不得自动用保存地址读取模型目录或提交文字。旧连接的模式、地址、模型选择及令牌保留，须由管理员显式「测试并保存」完成 API v2 验证。服务端验证绑定地址、令牌和协议版本，指纹不出现在请求或响应中。
- `POST /agent/settings/test` 和 `GET /agent/models` 读取所选网关的模型。测试和保存外部模式时必须显式提交 `gateway_mode: remote` 和 HTTP 或 HTTPS 根地址 `base_url`，并可提交 `token`。内置模式可省略 `gateway_mode`，也可提交 `local`。省略令牌且地址与已保存值相同时沿用已保存令牌。读取列表只用于检查连接和可用模型。
- `PUT /agent/settings` 使用当前 ETag 作为 `If-Match` 保存当前模式的完整 `profiles`。作品资料、字幕及目录与文件名统一使用 `text_translation`，其中 `model` 是默认模型，`models` 是至多 32 个不重复的备选模型，不包含默认模型。先选择默认模型再添加备选模型。文本翻译没有开关，忽略全局 `enabled`，不接受 `fallback_model` 或非空 `language_models`。外部模式配置默认模型时须提供地址和有效令牌。新选模型必须在当前目录可用，未安装的本地模型不可选。保留的旧选择可随其他设置提交，便于更换或移除下线模型。
- 每次翻译可传可选 `model`，必须是当前默认或备选模型；省略时用默认模型。未配置默认模型返回 `409 text_translation_unconfigured`，未配置的指定模型返回 `400 invalid_input`。不自动切换模型。修改设置不改变已开始任务的模型。请求提交时把所选原文、提示词及本批勾选命中术语送给所选网关排队保存；在线执行时网关再交给模型供应商。只有相同调用身份能取回结果，管理员可管理请求并查看按保留设置留下的失败详情。
- 原翻译用途和音频用途不再使用，也不把已存旧选择自动转换为新配置。当前仅有 `text_translation` 与 `archive_suggestions`；更新后重新确认连接及默认模型。已有译文、台本、草稿、历史和媒体保留。

Ruri 自动选择外部网关支持的连接方式。兼容 HTTP 的文字网关必须支持 API 2，发送 `Ruri-Gateway-API-Version: 2`，模型读取与任务响应必须声明相同版本。公开的 HTTP 接口继续接受原有调用。需更新网关时返回 `409 gateway_upgrade_required`，需更新 Ruri 时返回 `409 ruri_upgrade_required`。尚未完成新连接确认返回 `409 gateway_connection_test_required`。服务关闭返回 `503 gateway_disabled`，令牌被拒绝返回 `422 gateway_token_rejected`。失败保留原设置；后台任务也保留相应错误码。

## 对外提供 AI 服务

通过 `GET /info` 的 `agent.gateway_service` 能力识别支持此项服务的服务器。管理员在 AI 授权有效时可随时读取设置、查看当前可用的文字与语音模型目录并管理令牌。默认关闭 AI 服务。开启后，有效令牌可使用本服务器内置网关当前提供的全部可用文字、语音识别和语音检测模型，与本机为翻译选择的网关无关；尚未添加或安装模型时也可先开启服务。

- `GET /ai-gateway/service` 返回 `enabled`、服务器根地址 `address`、当前可用的文字模型 `models`、语音识别模型 `asr_models`、语音检测模型 `vad_models`、令牌摘要信息 `tokens` 和 ETag。没有可提供给其他设备的地址时，`address` 为空字符串。每个文字模型含 `id`、`label` 和 `local`；每个语音识别或语音检测模型含 `id`、`label` 和可选 `description`；线上识别模型另含 `online: true` 与接收音频的供应商显示 ID `provider`；令牌列表仅含 `id`、`name` 和 RFC3339 `created_at`。
- `PUT /ai-gateway/service` 使用当前 `If-Match` 仅提交 `{"enabled": true|false}`，成功返回更新后的设置与 ETag。没有可用模型时也允许开启服务。缺少修订返回 `428`，修订已更改返回 `412`。创建或撤销令牌不会改变设置修订。
- `POST /ai-gateway/service/tokens` 接收 `name`，去除首尾空白后须为 1 至 80 个字符。返回 `201` 和令牌资料，仅在此响应提供 `token` 原值。上限为 128 个，达到上限返回 `409 gateway_token_limit`。
- `DELETE /ai-gateway/service/tokens/{id}` 撤销令牌并返回 `204`。令牌不存在时返回 `404`。撤销后新请求无法继续使用该令牌。

应用通过 Ruri 的同一服务器地址和端口访问 `GET /v1/models` 和 `POST /v1/chat/completions`，以及 `POST /v1/tasks`、`/v1/tasks/poll`、`/v1/tasks/cancel`、`/v1/tasks/prioritize`；另一台 Ruri 也会在同一端口通过网关语音识别通道发现可用语音模型、发送待识别音频片段并取回结果。这些入口认证使用 `Authorization: Bearer <访问令牌>`，且仅接受 Ruri 判定为局域网的请求。地址填入另一台 Ruri 的「外部 AI 服务」。应用明确要求 API 基础地址时，在服务器地址末尾加 `/v1`。

模型列表返回本服务器内置网关当前全部可用的已登记文字模型；兼容生成接口接受非流式文字请求，使用与异步任务相同的调度器，不绕过排队。异步任务详见下节。未提供有效令牌返回 `401 unauthorized`，不在允许的网络范围返回 `403 remote_access_denied`。有效令牌在服务关闭时收到 `503 gateway_disabled`（仍可读取、确认或取消自己已有的文字与语音任务），再次开启后可继续提交新任务。未登记或已不可用的模型返回 `404 model_not_found`（语音模型不可用时返回对应音频模型错误）。服务器授权校验失败时返回相应授权错误。调用在线模型时，请求内容会发给相应供应商，并可能消耗其额度。

只需对同一数据目录更新程序时，服务设置和令牌继续可用；旧版 `service.json` 中遗留的 `model_ids` 字段会被忽略，不会失效已有令牌或重置设置。使用系统迁移包换机时，请在新服务器配置内置网关、按需开启服务，并为各应用创建新令牌。

## 统一异步任务协议

内置调用与远程 `/v1/tasks...` 使用同一组 DTO；HTTP 认证仍是访问令牌，内置调用的 owner 由受信任宿主绑定，JSON 不接受 owner。服务器按令牌 ID 隔离任务（语音任务同时按令牌与发起实例隔离），同一令牌才能取回、确认、取消和置顶自己的记录；其他调用者的 ID 与不存在的 ID 均返回 not_found。执行排队请求前会再次核对许可、服务开关和令牌有效性。

| 根路径 | 请求与结果 |
| --- | --- |
| `POST /v1/tasks` | `{id,group_id,request}`；request 是现有文字请求 DTO；202 返回 TaskStatus。接收时冻结模型映射、参数、超时、凭据及本地设备。相同 owner/ID/相同输入返回同一记录，不再调用；输入不同为409 task_id_conflict。正文至多1 MiB。 |
| `POST /v1/tasks/poll` | `{ids,ack_ids?,observations?}`；200 返回 `{tasks:[...]}`，与 ids 顺序及数量一致。每个列表至多10,000项。输入至多384 MiB，以容纳完整ID、确认和每项最多32 KiB的校验记录；实现按实际输入读取，不预分配该上限。响应可达保留结果总量（默认上限1 GiB）加状态开销。 |
| `POST /v1/tasks/cancel` | 非空 ids 或 group_id 二选一；200返回状态。组取消还覆盖后续提交的同组批次，重新尝试须用新组；单ID取消不影响后续批次。正文至多4 MiB。 |
| `POST /v1/tasks/prioritize` | `{group_id}`；200返回状态。当前及后续提交的该组批次置顶，最近一次置顶优先，组内保持顺序，不抢占运行中的请求。 |

一个网关/认证连接每2秒只做一轮批量 poll，携带其全部未完成与未确认 ID，同时带上已持久保存结果的 ack_ids。网络失败保留 ID，在下一轮重新查询；not_found 是明确失败，停止追踪，不能无限查询或偷偷重新付费。调用方先持久保存取回的完整结果，再提交校验观察并确认；不要求父任务已经最终保存。确认清除网关中的输入、结果、路由凭据和临时捕获，留下身份、时间和用量摘要。未确认终态不自动过期。

`observations` 为 `{id,outcome,validation?}`；outcome 只接受 succeeded、failed、partial_failure、validation_failed。具体业务错误放在 `validation.error`，不能把任意错误码当 outcome。观察先持久保存再确认，重复提交不重复增加用量。失败调用的 call_id 和按保留规则留下的 details 可用于排错。

所有在线模型共享一个等待队列和 `max_concurrent` 执行槽；所有本地模型共享一个串行队列。等待时间不计入执行超时。默认每队最多100个等待请求，最多10,000条保留记录，总存储预算1 GiB；达到数量或存储上限明确拒绝新请求，不静默删除未确认结果。`settings.queue` 可在定义范围内调整，缩小上限保留已有记录。同步 Chat 兼容入口也加入这些队列。

网关重启后恢复 queued；此前 running 变 interrupted，由用户主动重试。Core 重启恢复已保存请求 ID，以同 ID 重放查询或未确认提交，不自动重付费。Core 已把网关完整结果持久保存后，校验观察会允许下一轮确认；父任务未完成时，本地缓存结果、原请求、设置和来源快照仍供重启复用。父任务业务结果保存后，FinishGroup 清理恢复专用请求、结果正文、详情及工作流快照；连接凭据如仍需确认，则保留至确认成功。公共任务历史只保留结果或概要，不返回这些私有快照。

## 本地网关管理

`GET /ai-gateway/manage` 打开内置网关的 HTML 管理页。页面使用 Core 管理员会话，可增改、启用或停用供应商和模型。供应商密钥用于访问对应的模型服务。浏览器打开后收到未登录或需要管理员权限的响应时，可显示 HTML 提示。语言优先使用 `lang`，其次使用 `Accept-Language`。

`GET /ai-gateway/settings` 返回同一内置网关的配置与 ETag。`PUT /ai-gateway/settings` 用该 ETag 作为 `If-Match` 提交完整配置，成功后返回保存结果及新 ETag。`providers` 和 `models` 可用空数组，`timeout_seconds` 可为 1 至 3600，`max_concurrent` 可为 1 至 64。

`GET /ai-gateway/local-models` 返回固定文字翻译、语音识别和语音检测模型及安装状态。每项必有只读整数 `recommended_memory_bytes`（CPU 推理推荐的可用系统内存）和 `recommended_gpu_memory_bytes`（GPU 推理推荐的可用显存），单位为字节，1 GiB = 1,073,741,824 字节。客户端用这两项显示模型资源建议，文字模型的 `description` 字段保留为空；音频模型用它说明适用音频和草稿语言。建议值用于选择模型，不作为启动检查门槛；安装状态载入时更新建议值，无需重新下载模型。

目录中的只读 `environment` 由模型实际运行端采样。只有本机库使用手机数据。连接服务器时使用服务器或容器的可用量。仅授权管理员可访问，沿用原有安装和取消权限。每次打开或刷新均返回 `platform`、扣除已缓存部分的 `remaining_bytes`、包含分段合并、解压和复制的额外空间估计 `estimated_peak_bytes`。当前可用存储 `free_bytes`、可用内存 `available_memory_bytes` 及系统低内存标记 `low_memory` 无法取得时省略，不能按零处理。内存和额外空间估计用于提醒。实际可用存储连剩余下载都放不下时，`blocked_by=storage_full` 并返回下限差额 `short_bytes`。其他不可安装原因包括 `requires_android_arm64`、`requires_nvidia_windows`、`unsupported_platform`、`runtime_missing`。

开始安装和继续安装时，`stage=preflight` 表示在模型运行端检查资源、启动程序和测试依赖。桌面端首次准备组件可能先下载运行文件，模型文件在测试通过后才请求。Android 识别优化程序测试失败后只尝试一次通用程序，成功后沿用并显示 `compatibility_mode=true`。不会因本地错误改用线上模型。文件与组件校验完毕后即为 installed，files_verified=true。安装完成不自动加载模型。继续安装复用校验通过的文件，只下载缺失或损坏的部分。任务取消保留可复用缓存。

`error` 区分预检失败、超时或意外退出（`preflight_failed`、`preflight_timeout`、`preflight_exited`），组件缺失、加载失败、执行权限和启动问题（`runtime_missing`、`audio_dependency_failed`、`runtime_permission_denied`、`runtime_start_failed`），模型加载（`model_load_failed`、`model_load_timeout`、`model_load_exited`），样本运行（`model_test_failed`、`runtime_check_failed`、`model_test_timeout`、`model_test_exited`），以及存储、内存和进度写入（`storage_full`、`storage_permission_denied`、`system_memory_low`、`model_state_write_failed`）。程序意外退出不能据此推断内存不足。

`deprecated:true` 只改变推荐顺序和展示分组。Kotoba Q5、三款 CT2 和两款 Hy-MT3 Q8 仍可手动安装、使用、修复和卸载，已保存的默认项和设备选择保留。模型的 `source` 是上游信息页。`download_sites` 为当前平台安装模型及可选运行组件可能使用的入口主机名。管理员可在安装前查看，实际下载可能跳转到站点的文件服务器。测速和下载站点接收公开文件请求和网络地址，不接收媒体、字幕或服务凭据。GitHub 发行组件只用官方 API 和 Release 入口。

安装、修复和切换设备共用下载代理。多个站点提供同一文件时，`stage: selecting_source` 表示正在比较下载速度，不计入下载进度。小文件和近期选过的站点可能跳过测速。下载过程中 `download_source` 返回当前入口主机名，设备切换在 `change.download_source` 返回该值。字段缺省时隐藏站点信息。下载持续缓慢、无进展、HTTP 或分段错误时可尝试其他来源。支持分段的站点可以续传，测速数据不计入文件。最终核对文件长度和 SHA-256，校验失败不安装。

语音模型以实际返回的支持状态和已安装目录为准。`本地-chickenrice-v2-q4` 固定输入日语、直接输出中文。`本地-whisper-ja-51m-q4` 与 `本地-whisper-ja-760m-q4` 在 Android ARM64 上输出日语原文。51M 直接下载自行量化的 Q4 文件，保留原先在手机生成的版本。`本地-firered-vad` 可在 Windows x64、Linux x64／ARM64 和 Android ARM64 上检测人声。`本地-whisper-turbo-aligned` 在 Windows x64 的 NVIDIA 设备上按原语言转录，附加时间校准。未保存默认值时，已安装的 Whisper Turbo Q5 排在旧版 Kotoba Q5 之前，人声检测按 ASMR VAD、Silero VAD、FireRedVAD 的顺序取首个已安装且可用的模型。显式保存的选择优先，旧模型 ID 可继续使用。

| 模型 | 固定 ID | CPU 推荐可用内存 | GPU 推荐可用显存 | 模型文件字节数 |
| --- | --- | --- | --- | --- |
| Hy-MT2 1.8B 1.25Bit（仅 Android ARM64） | 本地-hy-mt2-1.8b-1.25bit | 2 GiB | 不支持 | 461,860,800 |
| Hy-MT3 1.8B Q4_K_M | 本地-hy-mt3-1.8b-q4 | 4 GiB | 4 GiB | 1,348,432,160 |
| Hy-MT3 1.8B Q8_0（已弃用） | 本地-hy-mt3-1.8b-q8 | 6 GiB | 6 GiB | 1,908,528,448 |
| Hy-MT3 7B Q4_K_M | 本地-hy-mt3-7b-q4 | 10 GiB | 8 GiB | 5,145,531,232 |
| Hy-MT3 7B Q8_0（已弃用） | 本地-hy-mt3-7b-q8 | 16 GiB | 12 GiB | 8,725,748,608 |

表中下载大小只计模型文件；桌面平台的 `total_bytes` 还包含所需运行组件，安装前以返回值为准。Android ARM64 的 Hy-MT2 运行程序随 APK 携带，`total_bytes` 仅包含权重。Android 本机桥 `ai.gateway.local-models` 返回相同资源建议字段。Hy-MT2 1.25Bit 不出现在其他平台的目录中；Android ARMv7、x86-64 不支持该模型。

目录以 `kind` 区分 `text`、`asr`、`vad`，客户端分别提供文字翻译、语音识别和语音检测页面。安装前显示 `total_bytes`；下载时使用 `downloaded_bytes` / `total_bytes` 显示字节与百分比，`download_bytes_per_second` 为每秒下载字节数（无下载时为 0）。每任务在来源支持字节范围时使用 4 连接，否则使用 1 连接，实际值由 `download_threads` 返回。`download_proxy` 是当前下载实际使用的脱敏代理地址（`scheme://host:port`，不含账号、密码、路径或查询）；空字符串表示直连。`has_download_cache` 表示所选模型存在未完成下载缓存；只在未安装、停止后提供清理操作。

状态示例（其余模型元数据省略）：
```json
{"id":"本地-hy-mt3-1.8b-q4","kind":"text","state":"running","stage":"downloading","download_sites":["hf-mirror.com","huggingface.co","modelscope.cn"],"download_source":"modelscope.cn","downloaded_bytes":536870912,"total_bytes":1500000000,"download_bytes_per_second":2097152,"download_proxy":"http://127.0.0.1:7890","download_threads":4,"has_download_cache":true}
```


Linux、Windows 的 amd64/arm64 支持自动安装 Hy-MT3；Android ARM64 支持 Hy-MT2 1.25Bit，且仅在随包程序可用时返回 `supported:true`。`state`、`stage`、已下载/总字节数、`supported` 和错误码描述安装结果；只有已安装且可用的模型进入可选目录。

- `POST /ai-gateway/local-models/{model}/install` 开始或继续下载和安装；`repair` 为「继续下载和安装」，复用已有有效下载、重新检查文件，并在运行组件失败时重新准备组件；`cancel` 停止当前操作。操作异步执行并返回 `202`，随后轮询目录。
- `POST /ai-gateway/local-models/{model}/clear-cache` 同步清理所选未完成安装的下载缓存，返回 `200` 和更新后的模型状态。与其他管理接口一样，要求管理员及有效 AI 授权。已安装模型、任何排队或运行中的安装操作均返回 `409 model_busy`；客户端对未完成安装提示先停止，再重试清理，对已安装模型不提供清理操作。保留其他模型和已安装共享依赖，清理后重新安装需重新下载已清除的内容。
- `DELETE /ai-gateway/local-models/{model}` 卸载所选模型，不删除其他模型、供应商设置或共享的已验证下载。正在安装时返回 `409 model_busy`。

以下推理管理接口仅向网关管理员开放。硬件数据来自当前网关设备，只返回给当前管理会话。

- `GET /ai-gateway/local-models/devices` 在网关所在设备重新检测，返回可用系统内存与 `gpus`。每项包含 `id`、`name`、`driver`、`total_mib`、`free_mib`、`supported`。`backend:vulkan` 表示 Vulkan，省略时为旧版 NVIDIA CUDA。`integrated:true` 表示核显，按共享系统内存检查。Vulkan 的 `free_mib:0` 表示无法获知。显卡选择使用返回的 ID，同一张卡的两种后端 ID 不通用。不要保存枚举序号。可选 `vulkan_error` 提示加载器缺失、驱动不支持或设备不可用。
- `GET /ai-gateway/local-models/inference` 返回按模型保存的 `models`、`change`、`cpu`、`gpu`、`vad` 和兼容字段 `process`、`queue`。`vulkan_supported`、`nvidia_supported` 只表示平台能力，具体可选项取模型的 `supported_devices` 与检测通过的显卡交集。Windows 与 Linux x64 支持 Whisper Vulkan，Hy-MT3 还支持这两个平台的 ARM64 Vulkan。CUDA 仅 Windows x64。进程的 `memory_bytes`、`gpu_memory_bytes` 读不到时为 null。CPU 和 GPU 共享各自的任务队列，Vulkan 和 CUDA 使用同一 GPU 队列。普通调用令牌无法查询进程、硬件或他人队列。
- `vulkan_audio_download_bytes`、`vulkan_text_download_bytes`、`cuda_download_bytes` 分别表示可选运行组件尚需下载的字节数。安装前的 `total_bytes` 只含必需文件。保留已选设备，安装后可手动测试当前设备或切换到其他设备。
- 管理员使用 `POST /ai-gateway/local-models/inference/test` 传入 `{"model_id":"已安装模型 ID"}`，在当前设备上测试。收到 202 后轮询 `change`。当 `test_only=true` 时，`tested` 表示通过，`failed` 和 `canceled` 表示失败和取消，均不改变设备选择。CPU 或 GPU 有请求时返回 409 和 `cpu_inference_busy` 或 `gpu_inference_busy`。队列暂停时先恢复处理。
- 管理员可向 `POST /ai-gateway/local-models/inference/clear` 传入 `{"device":"cpu"}`，也可指定 `nvidia`（GPU）或 `online`。返回 `{"canceled":2}`。仅取消该队列所有账号当时未开始的请求，调用方收到 `queue_cleared`，可手动重试。保留执行中请求、既有结果和暂停状态。
- `PUT /ai-gateway/local-models/inference/device` 接收 `model_id` 与 `mode`（`cpu`、`vulkan`、`nvidia`）。选择显卡时附带对应的 `gpu`，选 CPU 时省略。省略模型 ID 时按原有规则选择已安装的文字模型。仅测试已安装且支持该设备的模型。不支持的组合返回 `409 gpu_unsupported`，与安装、卸载或其他测试冲突返回 `409 model_busy`。收到 `202` 后轮询 `change`，仅 `saved` 表示测试成功并已保存。`failed`、`canceled` 均保留原设置和已提交任务的设备。驱动或设备错误可重新检测，下载失败可重试。
- `POST /ai-gateway/local-models/inference/cancel` 停止正在进行的设备测试或下载，保留已保存的选择及可续传资料。
- `PUT /ai-gateway/local-models/inference/idle` 接收布尔值 `enabled`。默认开启，仅本地队列为空且未执行请求时，连续空闲 10 分钟后停止推理进程。下一次请求会重新加载，模型仍为已安装。
- `POST /ai-gateway/local-models/inference/stop` 必须提交 `{"force":false}`。加载中或处理中返回 `409 local_inference_busy`，客户端可再次明确确认后提交 `force:true`；当前本地请求变为 interrupted，等待请求保留并持久暂停。停止真正完成前为 stopping，重复停止或恢复返回 `409 local_inference_stopping`。不会中断在线队列。
- `POST /ai-gateway/local-models/inference/resume` 无正文，恢复本地等待请求；已 interrupted 的请求不会自动重付费，需调用者主动重试。暂停状态跨网关重启保留。
- `POST /ai-gateway/tasks/clear` 提交 `{"include_unacknowledged":false}`，默认只删已确认记录。只有在用户另行确认丢弃未取回结果后才可传 true，删除所有已结束记录；等待、运行和仍在物理退出的请求保留。响应 `{"removed":整数}`，不删除模型、媒体或累计用量。已清理 ID 再查询为 not_found，去重保证也到此结束。
- 模型文件和桌面运行组件发行包使用清单中的 HTTPS 地址、大小和 SHA-256 校验。桌面运行组件固定为 llama.cpp `b12751`，不会解析最新版。Android ARM64 的 Hy-MT2 使用随 APK 携带的固定 STQ1_0 程序；模型安装、修复与卸载仅处理权重，不下载、编译或删除 APK 内的程序。所有平台使用时均无需编译工具。

- 供应商用唯一 `id` 标识，填写 `kind` 与 `enabled`，可指定 `base_url`。`openai_compatible` 必须填写服务地址。远端使用 HTTPS，本机回环地址可使用 HTTP。`key_env` 表示启动时配置的环境变量引用，管理页可以沿用该引用。若需要换用新的环境变量，请在服务器启动配置处理。
- 返回的 `has_key` 表示已配置可用密钥，缺省为 `false`。密钥用只写字段 `key` 提交。同一供应商类型和服务地址下，省略 `key` 保留密钥，空字符串清除密钥及其环境变量引用。更换带有密钥的供应商类型或服务地址时，需明确设置新密钥或清除旧密钥。
- 每个供应商独立选择 `proxy_mode`。`system` 使用网关宿主的代理设置，`direct` 不在应用内选择代理，`custom` 使用指定的 `proxy_url`。新供应商省略模式时使用 `system`，已有供应商省略模式时沿用该 ID 的设置。
- OpenAI、DeepSeek、OpenRouter 和 OpenAI 兼容供应商可用 `text_protocol` 设置默认文字请求方式，取值为 `chat_completions`（省略时使用）或 `responses`。服务地址为 API 根地址。其他类型使用各自的固定请求方式。
- `proxy_url` 适用于 `custom`，支持 HTTP、HTTPS、SOCKS5、SOCKS5H 及可选的 URL 用户名和密码。管理员读取和保存响应提供完整地址，响应禁止缓存。已有供应商继续使用 `custom` 时，省略 `proxy_url` 保留保存的地址，提供新地址则完整替换。保存其他模式会清除原自定义地址。兼容字段 `proxy_address` 只含协议、主机和端口，`has_proxy_credentials` 表示地址带有凭据。
- 模型使用所选供应商的 `provider` ID、供应商的 `model` ID、`kind`（缺省或 `text` 为文字，`asr` 为线上识别）、文字模型的 `json_mode`（`json_schema` 或 `json_object`）及 `enabled`。可选的 `alias` 留空时按模型名生成，重名时附加数字后缀。显式填写的别名须唯一，可使用 1 至 256 个非空格可见 ASCII 字符。响应返回保存后的别名，供应商和模型都已启用时才可在本地 AI 功能中选择。
- 文字模型可用 `text_protocol` 覆盖供应商设置，省略或传空字符串时继承。`json_mode` 独立选择模型支持的输出格式。

保存成功后，新请求使用保存的配置。缺少当前修订返回 `428`，修订过期返回 `412`，请重新读取配置。保存或验证失败时原配置保留。内置网关不可用时返回 `503`。

网关设置另有独立的 `download_proxy:{mode,url?}`，只控制模型权重和 CPU/GPU 运行组件下载，不影响供应商请求。`mode` 为 `system`（旧配置和未设置时默认）、`direct` 或 `custom`，URL 支持与供应商代理相同的协议。更新省略整个 `download_proxy` 时保留原设置；在 `custom` 下省略 `url` 保留原地址，改为其他模式会清除原地址。读取提供不含登录信息的 `address` 与 `has_credentials`；地址包含凭据时不返回 `url`，不含凭据时可原样回显。凭据只保存在网关私有设置中，不进入错误或调用详情，响应禁止缓存。无效输入返回 `400 download_proxy_invalid`，失败不更新修订或原设置。设置对新开始的下载生效；正在下载的文件需停止并继续安装，才会切换连接。

`POST /ai-gateway/provider-models` 接收当前供应商的 `id`、`kind`，可选 `base_url`、`key`、`proxy_mode` 和 `proxy_url`。省略模式或地址时按保存设置的规则沿用。供应商 ID、类型和有效服务地址都相同时，省略 `key` 可用已保存的密钥。空字符串表示本次查询不带密钥。返回 `{"models":["供应商模型 ID"]}`，可以为空，不保存此次输入。代理模式或地址不合法时返回 `400 provider_proxy_invalid`，供应商没有提供列表时返回 `422 provider_models_unsupported`，可手动填写模型 ID。

线上识别模型使用 `openai` 或 `openai_compatible` 供应商，复用密钥、代理和处理超时，上传到其 `audio/transcriptions`。`asr_response_format` 为 `verbose_json`（默认，带片段时间）或 `json`（纯文字使用实际输入窗口整体时间）；不使用 `text_protocol` 和 `json_mode`。文字目录不列 ASR，字幕目录及默认选择列入已启用的 ASR。保存设置不发起识别，测试和每段识别会外发；不自动重试供应商。失败只返回脱敏稳定错误，例如 `asr_request_unsupported`、`invalid_recognition`、`upstream_auth_failed`、`upstream_rate_limited`、`upstream_timeout`。音频不进入调用详情。

`POST /ai-gateway/test` 接收 `{"model":"已保存的模型别名"}` 或 `{"draft":{"provider":{...},"model":"供应商模型 ID","json_mode":"json_schema","text_protocol":"responses"}}`。两种方式任选其一。文字测试发送一次合成的结构化请求；线上 ASR 测试发送 1 秒合成音频，空语音结果也可通过。ASR 草稿增加 `kind: "asr"` 和可选 `asr_response_format`，不需要文字输出设置。草稿的 `provider` 与获取模型列表使用同一凭据沿用规则，可另附 `text_protocol`。草稿以模型覆盖优先，未覆盖时使用草稿提供的供应商默认值。测试可能消耗供应商额度。草稿测试不保存设置或调用记录。成功返回 `{"ok":true,"model":"测试的模型"}`，`model` 为已保存的别名或草稿中的供应商模型 ID。

测试错误通过 `error.code` 区分。`responses_required` 表示已有证据表明应使用 Responses，`protocol_unsupported` 仅确认当前方式不适用。`upstream_model_unavailable` 应检查服务地址、模型 ID 和访问权限，`upstream_auth_failed` 表示供应商拒绝了密钥，与返回 401 的管理会话错误不同。`output_format_unsupported` 表示应调整输出格式。限流、超时、拒答、截断、未完成以及无效输出分别使用 `upstream_rate_limited`、`upstream_timeout`、`model_refused`、`model_output_truncated`、`upstream_response_incomplete` 和 `invalid_model_output`。测试和正式请求都只按所选方式发送。

`GET /ai-gateway/activity` 需要 Ruri 管理员会话及有效服务器 AI 授权。可传 `from` 和 `to`（UTC 日期，`YYYY-MM-DD`，含当天），分别省略时无该端范围限制。返回 `models`（所选日期的累计用量）、`calls`（该范围内保留的明细）、`retention_limit`、`max_retention_limit` 和 `save_failed`。默认返回至多 50 条最新明细，返回 `next_offset` 时可传该值请求下一页。每条明细包含 RFC3339 时间、模型别名、耗时、结果和供应商提供的用量。通过已保存别名发起的测试计入用量。用量缺失时省略 `usage`。累计用量包含升级时仍保有的旧记录和之后的新调用。

`GET /ai-gateway/activity/calls/{id}` 需要相同管理员权限，返回保留的调用摘要及可选 `details`，响应禁止缓存。列表只返回 `id` 和 `has_details`，不附正文。默认仅在失败或部分失败时保存详细信息，包括实际序列化请求、原始返回、HTTP 状态及结果检查原因；成功调用只留摘要。已知调用凭据会遮盖，HTTP 头不入库。每份请求与返回各限 256 KiB，超出时标记 `truncated`；全部详情容量限 32 MiB，最旧详情先过期。过期或不存在的调用返回 `404 call_not_found`；旧记录不补录。调用经过 Core 结果校验后再计入成功或失败，HTTP 成功但翻译不完整计入失败。Android 本机桥接对应 `ai.gateway.activity.call`，参数 `id`。

`PUT /ai-gateway/activity/retention` 需要同一管理员权限，传入 `limit` 和上次读取的 `expected_limit`。设置范围为 0–10,000，默认为 1,000。减少上限立即删除超出的旧明细，设 0 时仅保留累计用量。成功返回 204。上限已被其他客户端更改时返回 `409 retention_changed`，应刷新后再操作。

## 翻译术语表

`GET /agent/translation-glossary` 返回当前库的 `revision`、`entries` 和 ETag。`PUT` 用 `If-Match` 完整替换 entries；每条有稳定 `id`、至少两种语言的 `terms`、可选 context 和 disabled。新条目可省略 ID，由服务端分配；修改时保留 ID。disabled=false 表示启用，界面使用正向启用勾选。最多256条，单术语192个UTF-8字节，说明512字节。保存不调用模型，过期412。builtin_seen 是只读合并目录，不作为界面内容或编辑字段。

新表含76条内置术语（原26条加50条补充）。`POST /agent/translation-glossary/builtin` 用术语表 ETag 补充未见过的内置条目，返回更新表和 ETag；保留用户修改、停用和已删除的原26条，不重置整表。CSV 导入导出仍由客户端提供，保留译法、说明和启用状态。

作品、名称、台本创建请求均可显式传 `use_glossary:true`；API省略为false，Ruri界面默认勾选「发送匹配术语」。`glossary_selection:{条目ID:布尔值}` 只调整本次选择，允许临时使用全局停用的条目。Core 自己按本批原文及源/目标语言配对筛选，保留重叠词与多义条目交给模型结合说明判断，不做硬替换。按表顺序每批最多24条、原词/译词/说明合计2 KiB，越界及其后条目不发送。

`POST /agent/jobs/preview` 接受与创建相同的输入；台本预览为 `POST /transcript-drafts/{draft}/translations/preview` 并带草稿 If-Match；名称使用已有 `/agent/node-name-jobs/preview`。返回 `preview_revision`、`glossary_revision`、`batches`，名称另有范围计数及默认 prompt。每批含 id/work_id/source_locale/target_locale/segments 与命中 glossary；术语含 id/source/target/context/enabled/selected/sent，未发送原因为 glossary_off/not_selected/limit。预览不提交推理、不向供应商发原文；客户端仅在展开预览时加载，可不展开直接翻译。执行与预览使用相同切批和筛选。可随创建提交 preview_revision；源、选择、模型设置或术语修订变化时412，重新预览后确认。台本 request_key 只表示重试身份，不参与内容预览修订。各批独立附带本次提示词及命中勾选术语。

名称、作品资料和台本的翻译由所选网关按模型适配。内置 Hy-MT2、Hy-MT3 自动使用其官方翻译格式。使用远程 Hy-MT3 时，可用 `text_translation.translation_formats` 按模型别名指定兼容值 `hy_mt_structured`。新翻译需要支持标准翻译请求的网关，外部网关不支持时返回 `gateway_upgrade_required`。译文按 ID 对应到原文，忽略额外 ID 与完全一致的重复译文；缺失、冲突、空译文、超限或占位符变化仅影响对应段落。名称中的曲目编号前缀和文件扩展名由 Ruri 保留。

## 作品资料翻译

`GET /agent/metadata-translation-prompt` 返回 `{"prompt":"默认翻译提示词"}`，不调用模型。`POST /agent/jobs` 使用 `work_ids`、`target_locale` 及可选 `source_locale`、`fields`（`title`、`description`）、`expected_revisions`、`prompt`、`model`。每项任务可指定一个目标语言，支持简体中文、繁体中文、日语和英语。省略源语言时使用每部作品的原始语言。结果为 `202` 与任务 `Location`。

省略 `prompt` 或传空字符串时，使用所选模型的默认翻译说明。客户端可用接口返回的默认文字作为编辑起点。可提供至多 4,000 个 Unicode 码点的附加要求，非空值若全文为空白或包含空字符则返回 `400`。附加要求仅随本次任务使用，不写入任务历史或 AI 设置；保留的失败详情中可查看实际发送内容。

`GET /agent/jobs` 返回近期任务。`GET /agent/jobs/{job}` 返回逐部作品状态、生成的 `candidate_ids`、可选 `description_parts` 和 `work_revision`。选定简介时，详细介绍的译文保留图片地址、顺序和曲目时长。`POST /agent/jobs/{job}/cancel` 请求停止生成。生成文字是待选内容，已发布的资料保持原值。

读取候选和最新的 [元数据编辑快照](metadata-scraping.md)，核对项目 `work_revision`。用户确认后，在同一次 `PATCH /works/{work}/metadata-editor` 用快照的 `If-Match` 提交选中的目标语言字段，可分别选择标题、简介和详细介绍。变更后的作品需重新核对，过期的确认返回 `412`。

`GET /info` 公布 `agent.quick_translation` 后，管理员可以显式使用自动补译。旧客户端省略 `auto_apply` 时沿用原确认流程。自动补译要求 `skip_existing` 为真或省略，已有译文的替换必须交给校对。登录、管理员、任务归属和模型授权要求同原任务。

- 资料示例为 `POST /agent/jobs`，正文 `{"work_ids":["work1"],"expected_revisions":{"work1":"7"},"source_locale":"ja","target_locale":"zh-Hans","editor_fields":["texts/ja/title"],"review_required":true,"auto_apply":true,"use_glossary":true}`。适用于单部作品。仅标题、简介、详情正文、署名、标签、系列名和附注可选。默认客户端不选 `credits`，新资料缺少署名时沿用原名。时长、单位等事实及纯链接不发给模型；正文和署名中识别出的网址（含国际化域名、路径和查询参数）在预览和模型请求中以占位符代替，译文中原样还原。单独选择署名时只翻译姓名。自动保存前复核作品修订，不替换锁定或已有字段。新译文不会产生人工锁，后续来源资料优先。`applied` 为自动新增译文字段数，不含复制的事实，未返回时为零。无异常时 `review_state=applied`，有问题的整个字段留在 `pending` 供校对，部分失败可重试。取消后不应用未完成的资料。
- 名称示例为 `POST /agent/node-name-jobs`，正文 `{"work_id":"work1","target_locale":"zh-Hans","auto_apply":true,"smart_names":true}`。不能同时指定 `draft_only`。`smart_names` 在预览和提交时排除纯编号和格式名，自动应用时隐含开启。逐批按范围、原名和修订复核。结果与原名相同计入 `skipped`。已应用的名称在失败和取消时保留。`results` 中的 `revision` 为应用后的修订。组合入口分别创建两个独立任务。
- 任务历史保留期间，管理员可调用 `POST /agent/jobs/{job}/undo` 或 `POST /agent/node-name-jobs/{job}/undo`，无需请求体或再次调用模型。返回更新的任务，`undone=true`。仅移除仍归本任务的自动填充值，保留后续编辑。名称的 `reverted` 为实际移除数，省略时为零。撤销资料时同时关闭未采用草稿。未结束、无新增和重复撤销返回 409，任务不存在返回 404。已撤销的任务不可重试。删除任务记录不撤销已应用内容。

从元数据编辑器发起翻译时，`GET /works/{work}/metadata-editor` 的 `translation_fields` 列出含文字的可选字段。创建任务传入其中属于 `source_locale` 的 `editor_fields`（当 `source_locale` 为作品 `original_locale` 且缺少该语言的标题或介绍时，可选用 `texts/und/` 下对应的未归属文本），与旧的 `fields` 互斥。提供方的年龄分类和原始介绍数据不在可选范围，详细介绍使用 `texts/{locale}/description_parts`。`skip_existing` 默认为 true，会跳过目标语言已有文字的整个字段。设置为 false 可重新生成。

对应任务项的 `editor_values` 按目标语言字段返回 `value` 和可核对的文本位置 `paths`，可选 `issues` 用零起始位置索引标明问题。可用结果保留，项状态为 `partial`，`issues` 报告问题，`ignored` 统计额外/相同重复段落，`call_ids` 关联失败详情。全部段落不可用时为 `failed`，不会进入确认。确认时提交 `PATCH /works/{work}/metadata-editor`，传 `translation_job` 与 `translated_fields`，后者按目标字段列出与 `paths` 顺序一致的核对文字。沿用 `If-Match`，与手动 `values`、`unlock` 互斥。可传 `selected_translation_paths` 按字段列出要写入的零起始位置索引，必须与 `translated_fields` 中的键一致，每组非空、不可重复。未选段落保留当前目标文字，没有时使用原文；省略索引则跳过问题段落。确认会保存并保护所选目标字段，文本以外的数据按草稿保留。

`POST /agent/jobs` 可为一个作品的 `editor_fields` 任务传 `review_required: true`。同一作品已有此类进行中或待确认的翻译时，创建请求返回 `409 translation_review_pending`。此时调用 `GET /works/{work}/translation-job` 继续查看，响应为 `{"job":{…}}`，无此类任务时 `job` 为 null。可选 `recent` 按目标语言返回最近可撤销的自动资料和名称任务 ID，例如 `{"job":null,"recent":{"zh-Hans":{"details":"a1","names":"b2"}}}`。此查询和任务列表沿用 AI 任务的授权规则。

省略 `auto_apply` 时，此类任务在运行时的 `review_state` 为 `waiting`，已生成的结果为 `pending`。待确认结果保留至确认、放弃或作品被移除。确认沿用元数据编辑接口，在同一事务中写入选中的目标字段并把结果标记为 `applied`。`POST /agent/jobs/{job}/discard` 可将待确认结果标记为 `discarded`，该操作不改动作品。以已处理结果再次确认会收到 `409 translation_review_closed`。任务中断或失败时没有待确认结果，可重新创建任务。

作品元数据每批最多12段、2400 UTF-8源字节。完整文本放不下时移到下一批，只有单段自身超限才沿自然边界拆分；不同字段和用途类型可在同批。名称沿用24名/2048源字节，台本沿用24单元/8192源字节，不机械统一三者上限。

`POST /agent/jobs/{job}/cancel` 和 `POST /agent/node-name-jobs/{job}/cancel` 先请求本地停止，再通知 AI 服务。服务不可用时可返回 `502 ai_provider_unavailable`，客户端应继续查询原任务。已取消表示 Ruri 已停止本地任务，远端仍可能处理已收到的内容。重复取消已结束任务直接返回现有状态。

作品 Job.items[].tasks、名称 Job.tasks 和台本 Proposal.tasks 返回 TranslationTask 概要：id、group_id、state、queue_reason、model、segment_count、source_bytes、可选 error/call_id，以及可选 created_at、started_at、finished_at（RFC3339 时间）。created_at 为网关提交时间；网关尚未提供时使用 Core 提交时间。未开始或未结束的时间字段省略。等待耗时取 started_at - created_at，执行耗时取 finished_at - started_at；进行中可使用当前时间。运行期间还可能提交后续批次，已返回的批次数不等于最终总量。`POST /agent/jobs/{job}/prioritize`、`POST /agent/node-name-jobs/{job}/prioritize`、`POST /transcript-proposals/{proposal}/prioritize` 无正文，作用于该父任务的当前及后续批次；取消同样覆盖剩余批次。关闭页面不取消任务，最近点击置顶优先，不中断当前请求。父历史仍使用现有查询接口。

## 台本翻译

`POST /nodes/{node}/transcript-drafts` 接受现有轨道 `track` 和读取编辑器时取得的 `revision`，返回独立草稿、`201`、`Location` 和草稿 ETag。保留原文与现有时间，轨道修订变化返回 `412`。已有草稿可直接翻译。

`POST /transcript-drafts/{draft}/translations` 使用草稿 `If-Match` 和目标语言 `target_language`，可选 `cue_ids`、`replace`、`request_key`、`model`、`use_glossary`、`glossary_selection` 和 `preview_revision`。预览和创建均拒绝与原文相同的目标语言。默认处理未锁定、尚无目标译文或目标译文待复核的内容。指定的条目必须存在且未锁定，最多 5000 个不同 ID。每批至多 24 个翻译单元、8192 字节原文。仅将本次处理范围内的前一单元作为下一批背景，按字幕语境翻译并核对占位符。响应 `202`、提案和 `Location`。通过 `GET /transcript-drafts/{draft}/proposals` 查询历史，使用 `GET /transcript-proposals/{proposal}` 轮询提案。可发出 `POST .../cancel` 请求停止，或 `POST .../resume` 在草稿和原模型设置仍匹配时继续剩余批次；不会改用新默认模型。需要其他模型时，创建新翻译提案。

内置服务使用本地 Hy-MT 翻译日文字幕到简体或繁体中文时，未提供附加要求且没有匹配术语的批次会按原文字数和条目数限制输出。上限不超过配置值。达到上限时报告 `model_output_truncated`，不写入截断的译文。已完成批次保留，可校对原文后重试。外部网关和线上模型保持原请求预算。

用户核对后调用 `POST /transcript-proposals/{proposal}/apply`，提交目标草稿 `If-Match`。原文、时间和其他语言保留。若一个条目拆成多个单元，仅全部单元都有结果时可采用该条。模型结果无效或被截断时，提案的 `error` 分别为 `invalid_model_output` 或 `model_output_truncated`。例如一条字幕有两个单元而只返回第一个时，可先继续翻译，不能把这半条写入草稿。采用后的稿件可按 [台本编辑和保存](subtitle-editing.md) 导出或另存译文、双语版本。

## 目录和作品名称批量翻译

`GET /info` 发布 `agent.node_name_jobs` 能力。管理员可用 [名称接口](scanning.md) 分语言编辑或生成单项译名，也可创建后台任务批量生成待确认译名。

- `POST /agent/node-name-jobs/preview` 与 `POST /agent/node-name-jobs` 都接受 `{"directory_id":"节点 ID","target_locale":"en","skip_existing":true}`。`directory_id`、`work_id`、`node_id` 三选一。单节点必须附 `draft_only:true` 和当前 `node_revision`；可指定 `source_locale`，省略或 und 由模型判断。支持 `zh-Hans`、`zh-Hant`、`ja` 和 `en`。省略 `skip_existing` 时为 true，仅计算所选语言的已有译名。
- 目录范围为选中目录和已索引的子树，包括可用文件和目录。媒体来源的显示名称独立于目录节点。作品范围为当前归属该作品的可用文件和目录，分组、类型筛选和分页不影响范围。独立子作品使用自己的范围。预览返回 `total`、`existing`、`eligible`、目标语言默认提示词 prompt，另有与作品预览一致的分批和术语选择，不调用模型。
- 创建可传 `model` 选择本次模型，也可通过 `prompt` 添加本次翻译要求，最多 4,000 个字符，不得全为空白或包含空字符。省略或传空字符串时，使用所选模型的默认翻译说明。附加要求仅随本次任务使用，不写入 AI 设置或任务历史。创建返回 `202`、任务对象与 `Location`。使用 `GET /agent/node-name-jobs` 读取近期任务，`GET /agent/node-name-jobs/{job}` 读取一项，`POST /agent/node-name-jobs/{job}/cancel` 请求取消。任务包含实际使用的 `model`、`input`、`state`、`total`、`processed`、`translated`、`skipped`、`conflicted`、`failed`，以及时间和可选 `error_code`。同一库已有进行中的任务时返回 `409 agent_busy`。
- Start时冻结原名、类型、别名修订及选中范围，不在排队期间按新名字重新装箱。每批发送目录名称和文件名主体。未开启 `auto_apply` 时，结果校验成功后保存到任务的 `results`，不会立即改变显示名；每项包含 `node_id`、`original`、`alias`、字符串 `revision`、`is_file` 和可选的 `unchanged`。待确认的批量任务标记 `review_required:true`，结束后 `review_state:pending`，待确认结果不受 48 小时任务清理影响，并在近期列表中优先返回；`translated` 只计算已生成项。`skip_existing=false` 允许替换任务开始时已有的目标译名。任务进行中的手工修改保留并计入冲突。已生成结果在任务失败、取消或中断后仍可确认。历史未带 `review_required` 的任务已保存旧译名，保持既有语义。任务结束的状态包括 `succeeded`、`partial`、`failed`、`canceled` 和 `interrupted`。

使用 `POST /agent/node-name-jobs/{job}/apply` 提交 `{"items":[{"node_id":"节点 ID","alias":"确认后的译名"}]}`，只采用所选项；可在采用前修改译名。服务端在同一事务复核范围、原名及修订，期间的手动修改计入冲突而不覆盖，`applied` 返回实际采用数。重复节点、范围外节点或非法译名整体拒绝。`POST .../{job}/discard` 放弃结果，不改变显示名。两者只处理已结束且待确认的任务，并将 `review_state` 设为 `applied` 或 `discarded`；已处理返回 `409 translation_review_closed`。

单节点使用同一个持久名称任务；成功后的 `alias` 是草稿，不自动写显示名。用户核对修改后，仍用原节点的别名 ETag 调用正常别名保存接口；保存前修订变化时重新读取。原 `/nodes/{node}/alias/translation` 和 Android `nodes.translate` 已移除。名称父任务允许游标、批大小等服务端恢复标记，客户端不提交或展示它们；截断后缩小批次仍保留稳定请求身份，避免重启重复调用。

## 播放时直出字幕

当 `GET /info` 含 `agent.live_captions`，有有效 AI 授权的管理员与成员可用以下两个接口。游客不可调用。无需管理权限，不公开网关凭据或供应商设置。使用服务器或本机媒体库当前启用的连接。在线模型由所选服务处理音频。

- `GET /subtitle-generation/live` 返回 `gateway` 连接标识、`asr_models` 名称、仅含中文和日文输出的 `asr_profiles` 和 `default_asr_profile`。找不到已选配置时需重新选择，不能自动切换。
- `POST /subtitle-generation/live` 请求一个覆盖播放位置的区间。每次打开媒体生成新的 12 至 96 字符 `session`。位置单位为秒，珍藏片段使用片段内的相对时间并携带 `clip_revision`。用 `audio_stream` 指定实际音轨索引，省略或 -1 使用第一条。选择跳过服务器下载、读取源站版本时传 `upstream:true`。手机播放本机副本仍请求服务器对应版本。
- 原样重发同一序号和参数轮询 `pending`。新位置递增 `sequence`，旧位置失效，过期请求返回 412。切换文件、版本、配置或音轨要开新会话。停止时仅传 `session`、递增的 `sequence` 和 `stop:true`，返回 `stopped`。客户端停止轮询后在途工作自动过期。无分页。

```json
{"session":"example-player-1","sequence":1,"node_id":"audio1","gateway":"local","asr_profile":"ja>zh:speech","position":0}
```

```json
{"sequence":1,"state":"ready","end":12,"cues":[{"start":1,"end":2,"text":"你好。"}]}
```

`ready` 表示覆盖 `[start,end)`，缺省起点 0，省略 `cues` 表示该段无台词。`final` 表示到达文件末尾，不代表前面没有缺口。`end` 表示位置已到结尾。`skip` 表示使用已有字幕或音轨语言不匹配，继续正常播放。同步模式只放行已就绪区间，排队超时或失败后停止，等用户再次播放。播放先行模式可继续收听。手选字幕后忽略迟到的结果。

已关联可用字幕的条目不启动推理。完整、非空的识别结果在没有直接绑定该条目的同语言字幕时自动新增共享 SRT，不覆盖已有文件。`saved` 表示本次新增成功，`save_failed` 表示未能写入。部分进度按账号、媒体版本、音轨、网关和配置隔离，跳过的范围不会自动识别。珍藏片段仅在当前会话显示，不保存进度或字幕。

## 生成、复用、翻译和保存字幕

`POST /subtitle-generation/preview` 按所选作品播放组与格式或明确节点返回可用文件。每项的 `origin` 优先取当前第一音频流的语言，其次是作品原始语言，缺失时用日语。可复用的带语言字幕和当前账号未改动的完整识别稿列在 `sources`。本人编辑过的完整识别稿另列在 `edited_drafts`，每种已知语言只提供最近一份。范围识别和仅保存部分片段的草稿不列入。响应的 `preferences` 为该账号仍在保留期内最近一次自动流程的目标语言和双语选择，可能为空。

`GET /subtitle-generation/options` 返回 `automatic_output`、默认 `translation_model`、`asr_profiles` 和 `default_asr_profile`。每项配置包含 `model`、`input`（auto、ja、zh、en）和 `output`（ja、zh、en）。以 `input>output:model` 组成键，作为 `asr_profile` 提交。已知模型拒绝不兼容的语言组合，在线模型按声明使用。配置指定草稿语言，输入为 auto 时不传语言提示。只有实际音轨语言标记与指定输入冲突时才跳过，子项为 succeeded，阶段为 language_skipped。预览的 origin 不作为跳过依据。旧客户端仍可传 `asr_model` 和可选的 `spoken_language`。

管理员可在提供推理的网关上用 `GET /ai-gateway/settings` 读取 `audio_models.asr_profiles`，带 If-Match 完整 PUT 保存修改。首次未设置时为 null，提供已知模型的初始组合，显式空数组清空配置。重复或不支持的配置会被拒绝。外部服务由对应的管理员维护。

例如为一个文件生成简体中文字幕，请将以下值替换为预览和模型选项中的实际值。

```json
{"node_ids":["audio1"],"mode":"full","settings_revision":"7","asr_profile":"ja>ja:speech","output":{"target":"zh-Hans","model":"translation","save":true},"request_key":"subtitles-1"}
```

- `output` 仅用于 full 且须携带 settings_revision。省略目标为原文，译文目标支持 ja、en、zh-Hans、zh-Hant，双语设 bilingual 为 true。翻译须提供已配置的文字模型。save 默认 false，true 表示通过自动位置保存新的 SRT。省略整个 output 沿用下方仅建草稿的流程。
- 对已有内容，将预览返回的单个来源按节点 ID 原样放在 `output.sources`，例如 `{"audio1":{"track":"track1","language":"ja"}}`。指定来源失效时不会改发音频。符合需要的现有轨道会跳过。不同语言只处理文字，原始正文和时间保留。提交前告知处理位置、接收音频或字幕和上下文的服务及可能产生的费用，自动保存的字幕供能播放该文件的用户使用。
- 任务返回 target、spoken_language、bilingual、automatic（自动保存）和 text_model，按需省略空值。子项 phase 包含 recognizing、preparing、translating、saving、saved、existing、review。翻译按 translation_done / translation_total 计数。成功项可带 saved 或 existing_track。需确认覆盖、损失或选择人工校对时返回 review。translation_failed、publish_failed 可手动重试，保留已完成阶段。输入、草稿修订或配置变化时停止并重新核对。取消保留已完成结果，已外发内容不能撤回。
- 只复核单句时传 `"range":{"start":3.2,"end":6}`，单位秒，仅单节点 full，长度 0.05 至 30 秒，不能同时传 output。结果使用原媒体时间，供比较后手动采用。仅播放、拖动调时和手动编辑无需提交识别任务。

- 当 `GET /info` 包含 `agent.subtitle_generation_batch` 时，可在用户核对后将 `edited_drafts` 的单项原样填入对应的 `output.sources`，例如 `{"audio1":{"draft":"d1","revision":"3","language":"ja","edited":true}}`。检查当前账号、文件、版本和语言后复制草稿，原件不变。不可自动选择编辑稿。
- 单语目标为 `zh-Hans` 或 `zh-Hant` 且已有轨道仅标明 `zh` 时，可用 `GET /nodes/{node}/subtitle-editor?track=...` 显示字幕供用户核对。明确沿用时将读取到的 `revision` 加到该 `track` 描述中。匹配后返回 `phase=existing` 和 `language=zh`，原样使用，不转换文字或改标。仅指定 `track` 不表示用户接受未标简繁的译文。来源失效返回 412 或该项 `source_changed`。

### 仅生成字幕草稿

字幕草稿生成需要管理员会话及有效 AI 授权，并要求 `GET /info` 返回 `agent.subtitle_generation`。本地识别模型需先安装并通过加载检查；线上识别模型须在供应商模型中配置并启用。目录为空时引导管理员安装或配置模型。可处理本地音视频和已索引的兼容来源音视频，需有可读取的音轨。选择外部 AI 网关时，选中的媒体音频会发送到该网关；选择线上 ASR 时，所需片段还会发送给所选供应商，包括使用内置网关的情况。提交前显示媒体、网关和线上供应商；在任务内开始识别、重试和换模型时也保留发送说明。仅分割不向 ASR 供应商发送音频。支持缓存验证的网关可暂存本次音频供试听和重试，通常在该轨本轮分割或识别结束 10 分钟后清理。整轨停止或缓存空间不足时可提前清理。再次读取仍需原媒体和有效授权。

- `GET /subtitle-generation/options` 返回当前网关的 `asr_models`、`vad_models` 及 `default_asr`、`default_vad`。模型项含 `id`、`label` 和可选 `description`，说明适用音频和草稿语言。另返回 `gateway_mode`（`local` / `remote`）和 `gateway_label`（外部网关的主机与端口，本机为空），供提交前显示处理位置。返回的字符串 `settings_revision` 应随创建请求回传；设置变化返回 `audio_configuration_changed`，重新读取选项并确认处理位置后再提交，原请求不会发送音频。
- `POST /subtitle-generation/preview` 接受一组 `node_ids`，或一个 `work_id` 及可选的 `group_id`、`format`。作品默认按当前账号的播放选择挑选一组与一种格式。返回 `items`，各项含 `node_id`、`label`、`kind` 及已知的 `duration`（秒）。 包含已索引的本地音视频与兼容来源媒体；远程媒体优先使用完整下载副本，否则通过来源受控读取在线音频，无需额外本地来源。预览只核对节点，不保证后续上游读取成功；来源不可用时该项失败，可手动重试。`job` 返回当前账户与预览文件重叠的最新 queued、running、segmented、interrupted、partial 或 failed 任务或 null。客户端直接打开仍在处理或等待确认的任务，失败、中断或部分完成时可选择继续原任务或重新配置；其他账户的任务不可见。
- 单条音轨完整生成字幕时，可在请求中传入 `priority_seconds`（整数，0–86399），优先识别播放位置附近的内容，再补齐全轨。0 或省略时按原顺序处理。非零值不能与多条音轨、仅分割、指定范围或复用已有文本同时使用。只有内置网关的本机识别模型使用此位置，时长未知或位置超出时按原顺序处理。该值参与请求去重，不传给线上供应商或远程网关。
- `POST /subtitle-generation/jobs` 接受最多 200 个 `node_ids`，可选 `asr_profile` 和 `use_vad`。启用 VAD 时可传 `vad_model` 和 `skip_no_speech`。全部使用已有字幕或识别稿时关闭 `use_vad`，不传检测模型和跳过静音选项。未指定模型时使用已就绪的网关默认值，无需指定音频语言。海南鸡 v2 生成的中文正文直接进入 `zh` 草稿。关闭 VAD 保留全部音频；开启 VAD 且不跳过时优先在停顿切分并保留全部音频；开启跳过时，自动分割保留短停顿与人声边缘原音，较长的无人声区间会缩短或分窗。线上识别收到的片段也包含保留的原音。字幕按原媒体时间排序。线上模型只返回逐词时间时，按句末、停顿和长度组合字幕，使用首尾词原始时间。响应为 `202`，包含任务数据和 `Location`。同一账号、同一 `request_key` 与相同输入返回原任务，使用相同键提交不同输入返回 `409`。
- `GET /subtitle-generation/jobs` 按创建时间倒序返回当前账号的 `items`、`total`、`limit`、`offset`，默认 `limit=50`，上限 500。`GET /subtitle-generation/jobs/{job}` 查询具体任务。其他账号的任务返回 `404`。
- 支持 `agent.subtitle_generation_batch` 时，详情可传 `?segments_node_id=<本任务节点>`，仅展开对应文件的片段，其他文件保留计数。省略时仍展开全部，传入任务外节点返回 400。列表及详情中仍存在的草稿提供当前 `draft_revision`。已完成项的 `draft_translation_state` 表示当前草稿修订最近一次翻译的状态，采用译文或编辑后旧结果不再标记。任务顶层按 running、queued、failed、interrupted、partial、ready 的先后顺序汇总，已取消项仅在文件上显示。生成任务自身状态、结束时间和停止操作仍只针对原生成任务。
- 任务含 `id`、`state`、`created_at` 和子项 `items`。子项状态为 `queued`、`running`、`segmented`、`succeeded`、`no_speech`、`failed`、`partial`、`interrupted` 或 `canceled`，并可含 `draft_id` 或 `error_code`。运行项的 `segments_done` / `segments_total` 在总量已知时报告识别进度，只读已有快照，不发起网关请求。任务另有 `partial`，表示同一批次既有已完成项又有失败项。单个文件识别全部成功且有字幕条目后才生成草稿，成功项可独立打开草稿。所有文件都无字幕条目时任务为 `no_speech`。
- `POST /subtitle-generation/jobs/{job}/retry` 重新处理失败与中断项，返回 `202`，保留已完成项的草稿。媒体或网关设置变化时按错误提示重新发起任务。`POST /subtitle-generation/jobs/{job}/cancel` 返回 `200`，停止未完成项并保留已有分段、可用识别结果和草稿。可继续未完成的工作。
- `POST /subtitle-generation/jobs/{job}/translations` 需管理员、有效 AI 授权和 `agent.subtitle_generation_batch`。从本人生成任务选择 1–200 份不同的草稿，不分页。提交所选草稿的当前修订、目标、模型、确认接收服务时 `GET /agent/settings` 的 `revision` 和请求键。只发送需要翻译且未锁定的原文和相邻上下文给确认的服务及其所选模型供应商。不会重新发送语音、自动采用或发布。
- 例如 `{"items":[{"draft_id":"d1","revision":"3"},{"draft_id":"d2","revision":"2"}],"target_language":"zh-Hans","model":"selected-model","settings_revision":"7","request_key":"drafts-1"}`。其他账号任务返回 404，普通成员返回 403，重复或任务外草稿返回 400，整组选项校验失败时不提交。选项通过后逐份受理，响应 202，例如 `{"items":[{"draft_id":"d1","proposal_id":"p1","state":"queued"},{"draft_id":"d2","error_code":"stale_revision"}]}`。必须按项检查是否有 `proposal_id`。
- 重发原请求时，同一草稿的同一个 `request_key` 返回已存在的翻译。更改目标、修订或模型需新键。遇到 `stale_revision`、`not_found` 或 `audio_configuration_changed` 重新读取并确认。遇到 `unknown_language` 先保存原文语言，`same_language` 跳过，`conflict` 检查请求身份和是否仍有待译内容，`transcript_busy` 稍后手动重试。其他失败沿用台本错误码。只重试未受理项。已排队的翻译在页面关闭后继续，通过 `GET /transcript-proposals/{proposal}` 查看，在同一路径追加 `/cancel`、`/resume` 或 `/apply` 发送 POST 以停止、手动继续或采用。每次采用仍须核对草稿的 If-Match。停止生成任务不会取消之后单独提交的翻译。
- 生成后仍用现有台本草稿入口检查、编辑、发起翻译和保存字幕。未确定片段不覆盖其他片段一致的已知语言；已知语言冲突或全部未确定时，保留 `language=und` 的完整草稿，需在客户端选择原文语言后保存、翻译或导出。本地识别有正文但起止时间相等的条目归入相邻有效条目，保留文字顺序及有效时间；没有任何有效时间的结果仍拒绝，不伪报无语音。见[台本编辑](subtitle-editing.md)。

## 保留资料与旧音频能力

旧网关的识别、对齐、重识别、识别复核、分离、降噪和自动识别策略只保留已有资料。既有台本、字幕、草稿、译文与历史不删除。`GET /transcript-jobs[/{job}]`、`GET /transcript-batches[/{batch}]`、`GET /audio-processing-jobs[/{job}]`、`GET /audio-processing-results` 与 `GET /transcript-proposals/{proposal}/review-units` 仅查询保留历史；列表沿用 limit/offset。音频历史没有创建、继续或远程输出下载路径。已完成历史提案仍可通过现有 apply 在本地采用，校验草稿修订、锁定和媒体观察；resume 只支持文字 translation 类型。

手工导入、读取、编辑、撤销、字幕发布及原文/译文/双语导出不要求旧网关。详见[台本编辑](subtitle-editing.md)。

## 归档建议兼容接口

对已完成完整扫描且归档输入就绪的来源，`POST /sources/{source}/archive-suggestions` 接受目录 `scope_node_id` 与可选 `instruction`。响应包含最多 12 项候选编辑、完整影响计数和最多 50 条影响明细。影响说明包括节点归属、字幕和视角关联。候选仅包含指定作品、作品根边界、标为非独立作品、排除及恢复收录。模型只能引用当前范围中提供的可用候选。范围过大时，可从更小的目录生成。

预览保留已保存的归属和决定。非空候选附带 ETag。用户确认后，向 `POST /sources/{source}/archive-suggestions/apply` 提交原目录与完整 `edits` 数组，以及该预览的 `If-Match`。Core 重新检查范围、基准和实际影响，在同一事务中保存决定并更新归属。返回 `edit_count` 与 `summary`。过期返回 `412`，来源不完整、锁定或范围外影响返回 `409`。

字幕翻译方案可包含按 unit ID 索引的 `issues` 和失败 `call_ids`。`partial` 保留可用结果；继续任务仅重试未完成单元。可采用完整字幕条目，有缺失单元的条目保留现有内容。失败、中断或取消的翻译已有结果时也可采用完整条目，最终仍校验草稿修订。名称翻译按 ID 对应并保留扩展名，未获得译文的名称计为失败，不影响其他名称。


## 已有任务的管理与清理

管理员可在没有有效 AI 授权时查询已有资料翻译、名称翻译和本人字幕生成任务，并取消、放弃或清理记录；新建、重试推理及其他需要授权的 AI 操作仍保留原授权检查，账户角色和任务所属范围不放宽。任务清理契约见 [任务记录清理](task-history.md)。

`DELETE /agent/jobs/{job}` 与 `DELETE /agent/node-name-jobs/{job}` 仅删除已结束记录，成功返回 204。运行中的任务返回 409。尚待确认的结果默认拒绝删除；显式传 `?discard=true` 才会在同一事务中放弃尚未采用的结果并删除记录。若结果已被采用，带 discard=true 的请求返回冲突，不撤销已保存资料。删除普通历史不删除独立保存的资料或候选项。

### 字幕任务清理

有 `agent.subtitle_generation_cleanup` 能力时，管理员可删除自己的字幕生成任务，不要求有效 AI 授权。确认前应提示用户将删除整批音轨的任务记录、分段、识别结果和临时音频，清理后无法继续。原媒体、已保存的完整和不完整草稿、待确认译文和正式字幕保留。

- `DELETE /subtitle-generation/jobs/{job}` 默认只接受已结束任务。排队、执行中或等待识别的任务返回 409。其他账号的任务返回 404。
- 用户明确放弃整个任务时使用 `DELETE /subtitle-generation/jobs/{job}?discard=true`，可同时停止尚未完成的处理。只接受布尔字面值 `true`、`false`。无请求体。清理与同一任务的重试、片段修改互斥。
- 按原连接清理，远程 AI 服务收到媒体库和任务标识以删除临时资料，不重新发送媒体。完成返回 204。未获原服务删除确认时返回 503 `subtitle_cleanup_pending`。列表和详情保留 `{"state":"canceled","cleanup_pending":true}`，不能继续识别。恢复或更新原服务后重复 DELETE 即可，已确认的音轨无需再次清理。已删除的任务再查或再删返回 404。
- 已结束任务按 `finished_at` 保留 48 小时。早期没有结束时间的记录从首次纳入清理起计时。到期或批量清理也删除识别临时资料。无法确认时保留待清理记录，后续维护会重试已过期的任务。
