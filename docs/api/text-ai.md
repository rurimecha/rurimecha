# 文字生成与确认保存

除明确标明服务器根路径的 `/v1/...` 外，以下路径相对 `/api/v1`。文字推理、网关管理和设置需管理员会话及有效服务器授权；手工草稿与保留历史的读取、编辑、采用和导出按各接口的管理员规则提供，不要求连接模型。授权状态见 `GET /license` 的 `capabilities.ai`。浏览器的写请求使用同源会话与 Origin/Referer。可通过 `GET /info` 的 `agent.text_gateway` 能力识别支持文字网关的 Core。机器可读定义见 [OpenAPI](openapi.json)。

通过 `GET /info` 的 `agent.external_gateway` 判断服务器是否支持外部网关设置，`agent.managed_local_models` 判断是否支持托管本地模型和按模型选择翻译格式，`agent.translation_glossary` 判断是否支持术语表和 `use_glossary` 请求选项。内置和外部网关分别保存用途配置。

## 连接和模型设置

- `GET /agent/settings` 读取连接模式、模型配置和 ETag。`gateway_mode` 为 `local`（内置）或 `remote`（外部），`profiles` 表示当前模式，`profiles_by_mode` 保留两种模式各自的配置。`base_url` 和 `has_token` 表示已保存的外部网关连接；响应不返回令牌内容。`requires_connection_test` 为只读布尔值；为 true 时不得自动用保存地址读取模型目录或提交文字。旧连接的模式、地址、模型选择及令牌保留，须由管理员显式「测试并保存」完成 API v2 验证。服务端验证绑定地址、令牌和协议版本，指纹不出现在请求或响应中。
- `POST /agent/settings/test` 和 `GET /agent/models` 读取所选网关的模型。测试和保存外部模式时必须显式提交 `gateway_mode: remote` 和 HTTP 或 HTTPS 根地址 `base_url`，并可提交 `token`。内置模式可省略 `gateway_mode`，也可提交 `local`。省略令牌且地址与已保存值相同时沿用已保存令牌。读取列表只用于检查连接和可用模型。
- `PUT /agent/settings` 使用当前 ETag 作为 `If-Match` 保存当前模式的完整 `profiles`。作品资料、字幕及目录与文件名统一使用 `text_translation`，其中 `model` 是默认模型，`models` 是至多 32 个不重复的备选模型，不包含默认模型。先选择默认模型再添加备选模型。文本翻译没有开关，忽略全局 `enabled`，不接受 `fallback_model` 或非空 `language_models`。外部模式配置默认模型时须提供地址和有效令牌。新选模型必须在当前目录可用，未安装的本地模型不可选。保留的旧选择可随其他设置提交，便于更换或移除下线模型。
- 每次翻译可传可选 `model`，必须是当前默认或备选模型；省略时用默认模型。未配置默认模型返回 `409 text_translation_unconfigured`，未配置的指定模型返回 `400 invalid_input`。不自动切换模型。修改设置不改变已开始任务的模型。请求提交时把所选原文、提示词及本批勾选命中术语送给所选网关排队保存；在线执行时网关再交给模型供应商。只有相同调用身份能取回结果，管理员可管理请求并查看按保留设置留下的失败详情。
- 原翻译用途和音频用途不再使用，也不把已存旧选择自动转换为新配置。当前仅有 `text_translation` 与 `archive_suggestions`；更新后重新确认连接及默认模型。已有译文、台本、草稿、历史和媒体保留。

Ruri 仅使用当前 `ai-gateway` 的 API 2，发送 `Ruri-Gateway-API-Version: 2`。模型读取与任务响应必须声明相同版本；无版本、旧版本或更高版本均不会静默降级。需更新网关时返回 `409 gateway_upgrade_required`，需更新 Ruri 时返回 `409 ruri_upgrade_required`。尚未完成新连接确认返回 `409 gateway_connection_test_required`。服务关闭返回 `503 gateway_disabled`，令牌被拒绝返回 `422 gateway_token_rejected`。失败保留原设置；后台任务也保留相应错误码。不会调用旧音频网关或同步旧翻译客户端。

## 对外提供 AI 服务

通过 `GET /info` 的 `agent.gateway_service` 能力识别支持此项服务的服务器。管理员在 AI 授权有效时可随时读取设置、选择共享模型和管理令牌。默认关闭模型服务。开启后，共享模型来自本服务器的内置网关，与本机为翻译选择的网关无关。

- `GET /ai-gateway/service` 返回 `enabled`、服务器根地址 `address`、当前可用的 `models`、令牌摘要信息 `tokens` 和 ETag。没有可提供给其他设备的地址时，`address` 为空字符串。每个模型含 `id`、`label`、`selected` 和 `local`，令牌列表仅含 `id`、`name` 和 RFC3339 `created_at`。
- `PUT /ai-gateway/service` 使用当前 `If-Match` 提交 `enabled` 和完整 `model_ids`，成功返回更新后的设置与 ETag。开启时至少选择一个可用模型。缺少修订返回 `428`，修订已更改返回 `412`。创建或撤销令牌不会改变设置修订。
- `POST /ai-gateway/service/tokens` 接收 `name`，去除首尾空白后须为 1 至 80 个字符。返回 `201` 和令牌资料，仅在此响应提供 `token` 原值。上限为 128 个，达到上限返回 `409 gateway_token_limit`。
- `DELETE /ai-gateway/service/tokens/{id}` 撤销令牌并返回 `204`。令牌不存在时返回 `404`。撤销后新请求无法继续使用该令牌。

应用通过 Ruri 的同一服务器地址和端口访问 `GET /v1/models` 和 `POST /v1/chat/completions`，以及 `POST /v1/tasks`、`/v1/tasks/poll`、`/v1/tasks/cancel`、`/v1/tasks/prioritize`。这些路径直接挂在服务器根地址下，认证使用 `Authorization: Bearer <访问令牌>`，且仅接受 Ruri 判定为局域网的请求。地址填入另一台 Ruri 的「外部网关」。应用明确要求 API 基础地址时，在服务器地址末尾加 `/v1`。

模型列表只返回当前可调用的共享模型；兼容生成接口接受非流式文字请求，使用与异步任务相同的调度器，不绕过排队。异步任务详见下节。未提供有效令牌返回 `401 unauthorized`，不在允许的网络范围返回 `403 remote_access_denied`。有效令牌在模型服务关闭时收到 `503 gateway_disabled`，再次开启后仍可使用。未共享或已不可用的模型返回 `404 model_not_found`。服务器授权校验失败时返回相应授权错误。调用在线模型时，请求内容会发给相应供应商，并可能消耗其额度。

只需对同一数据目录更新程序时，共享设置和令牌继续可用。使用系统迁移包换机时，请在新服务器配置内置网关、重新选择共享模型，并为各应用创建新令牌。

## 统一异步任务协议

内置调用与远程 `/v1/tasks...` 使用同一组 DTO；HTTP 认证仍是访问令牌，内置调用的 owner 由受信任宿主绑定，JSON 不接受 owner。服务器按令牌 ID 隔离任务，同一令牌才能取回、确认、取消和置顶自己的记录；其他调用者的 ID 与不存在的 ID 均返回 not_found。执行排队请求前会再次核对许可、服务开关、令牌和共享模型权限。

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

`GET /ai-gateway/local-models` 返回四种固定模型及安装状态。每项必有只读整数 `recommended_memory_bytes`（CPU 推理推荐的可用系统内存）和 `recommended_gpu_memory_bytes`（GPU 推理推荐的可用显存），单位为字节，1 GiB = 1,073,741,824 字节。客户端用这两项显示模型资源建议，旧 `description` 字段保留为空。建议值用于选择模型，不作为启动检查门槛；安装状态载入时更新建议值，无需重新下载模型。

| 模型 | 固定 ID | CPU 推荐可用内存 | GPU 推荐可用显存 | 模型文件字节数 |
| --- | --- | --- | --- | --- |
| Hy-MT3 1.8B Q4_K_M | 本地-hy-mt3-1.8b-q4 | 4 GiB | 4 GiB | 1,348,432,160 |
| Hy-MT3 1.8B Q8_0 | 本地-hy-mt3-1.8b-q8 | 6 GiB | 6 GiB | 1,908,528,448 |
| Hy-MT3 7B Q4_K_M | 本地-hy-mt3-7b-q4 | 10 GiB | 8 GiB | 5,145,531,232 |
| Hy-MT3 7B Q8_0 | 本地-hy-mt3-7b-q8 | 16 GiB | 12 GiB | 8,725,748,608 |

表中下载大小只计模型文件；`total_bytes` 还包含当前平台所需的运行组件，安装前以返回值为准。Android 本机桥 `ai.gateway.local-models` 返回相同资源建议字段。

Linux、Windows 的 amd64/arm64 支持自动安装，Android 不运行受管 GGUF 模型。`state`、`stage`、已下载/总字节数、`supported` 和错误码描述安装结果；只有已安装且可用的模型进入可选目录。

- `POST /ai-gateway/local-models/{model}/install` 开始或继续下载和安装；`repair` 重新检查失败的下载，并在运行组件失败时重建固定组件；`cancel` 停止当前操作。操作异步执行并返回 `202`，随后轮询目录。
- `DELETE /ai-gateway/local-models/{model}` 卸载所选模型，不删除其他模型、供应商设置或共享的已验证下载。正在安装时返回 `409 model_busy`。

以下推理管理接口仅向网关管理员开放。硬件数据来自当前网关设备，只返回给当前管理会话。

- `GET /ai-gateway/local-models/devices` 返回可用系统内存。仅 Windows x64 网关检测 NVIDIA GPU，其他平台返回空显卡列表。
- `GET /ai-gateway/local-models/inference` 返回已保存设备、模型驻留状态、CUDA 下载量和设备测试进度，以及管理员专属的 `process` 和 `queue`。`process` 含模型、量化、设备、PID、`state` 和该推理进程的 `memory_bytes` / `gpu_memory_bytes`；无法读取时是 JSON null，不以系统总内存或整卡用量替代。状态为 loading/running/idle/stopping/released/failed。`queue` 含本地 waiting/running、online_waiting/online_running、paused/stopping、retained/acknowledged/unacknowledged 和 save_failed；普通调用令牌看不到进程、硬件或他人队列内容。`nvidia_supported` 为 `true` 表示网关运行在 Windows x64，显卡是否可用由设备检测和实际测试确认。
- `PUT /ai-gateway/local-models/inference/device` 接收 `mode`（`cpu` 或 `nvidia`）。选 NVIDIA 时提供设备检测返回的 `gpu`，选 CPU 时省略。非 Windows x64 网关收到 NVIDIA 选择时返回 `409 gpu_unsupported`。已安装模型才可测试。响应为 `202`，之后轮询推理状态。新选择只在实际翻译测试成功后保存。并行安装、卸载或设备测试返回 `409 model_busy`。
- `POST /ai-gateway/local-models/inference/cancel` 停止正在进行的设备测试或下载，保留已保存的选择及可续传资料。
- `PUT /ai-gateway/local-models/inference/idle` 接收布尔值 `enabled`。默认开启，仅本地队列为空且未执行请求时，连续空闲 10 分钟后停止推理进程。下一次请求会重新加载，模型仍为已安装。
- `POST /ai-gateway/local-models/inference/stop` 必须提交 `{"force":false}`。加载中或处理中返回 `409 local_inference_busy`，客户端可再次明确确认后提交 `force:true`；当前本地请求变为 interrupted，等待请求保留并持久暂停。停止真正完成前为 stopping，重复停止或恢复返回 `409 local_inference_stopping`。不会中断在线队列。
- `POST /ai-gateway/local-models/inference/resume` 无正文，恢复本地等待请求；已 interrupted 的请求不会自动重付费，需调用者主动重试。暂停状态跨网关重启保留。
- `POST /ai-gateway/tasks/clear` 提交 `{"include_unacknowledged":false}`，默认只删已确认记录。只有在用户另行确认丢弃未取回结果后才可传 true，删除所有已结束记录；等待、运行和仍在物理退出的请求保留。响应 `{"removed":整数}`，不删除模型、媒体或累计用量。已清理 ID 再查询为 not_found，去重保证也到此结束。
- 模型文件和固定运行组件发行包使用清单中的 HTTPS 地址、大小和 SHA-256 校验。运行组件固定为 llama.cpp `b12751`，不会解析最新版；网关会直接安装当前平台的官方发行包，无需编译工具。

- 供应商用唯一 `id` 标识，填写 `kind` 与 `enabled`，可指定 `base_url`。`openai_compatible` 必须填写服务地址。远端使用 HTTPS，本机回环地址可使用 HTTP。`key_env` 表示启动时配置的环境变量引用，管理页可以沿用该引用。若需要换用新的环境变量，请在服务器启动配置处理。
- 返回的 `has_key` 表示已配置可用密钥，缺省为 `false`。密钥用只写字段 `key` 提交。同一供应商类型和服务地址下，省略 `key` 保留密钥，空字符串清除密钥及其环境变量引用。更换带有密钥的供应商类型或服务地址时，需明确设置新密钥或清除旧密钥。
- 每个供应商独立选择 `proxy_mode`。`system` 使用网关宿主的代理设置，`direct` 不在应用内选择代理，`custom` 使用指定的 `proxy_url`。新供应商省略模式时使用 `system`，已有供应商省略模式时沿用该 ID 的设置。
- OpenAI、DeepSeek、OpenRouter 和 OpenAI 兼容供应商可用 `text_protocol` 设置默认文字请求方式，取值为 `chat_completions`（省略时使用）或 `responses`。服务地址为 API 根地址。其他类型使用各自的固定请求方式。
- `proxy_url` 适用于 `custom`，支持 HTTP、HTTPS、SOCKS5、SOCKS5H 及可选的 URL 用户名和密码。管理员读取和保存响应提供完整地址，响应禁止缓存。已有供应商继续使用 `custom` 时，省略 `proxy_url` 保留保存的地址，提供新地址则完整替换。保存其他模式会清除原自定义地址。兼容字段 `proxy_address` 只含协议、主机和端口，`has_proxy_credentials` 表示地址带有凭据。
- 模型使用所选供应商的 `provider` ID、供应商的 `model` ID、`json_mode`（`json_schema` 或 `json_object`）及 `enabled`。可选的 `alias` 留空时按模型名生成，重名时附加数字后缀。显式填写的别名须唯一，可使用 1 至 256 个非空格可见 ASCII 字符。响应返回保存后的别名，供应商和模型都已启用时才可在本地 AI 功能中选择。
- 模型可用 `text_protocol` 覆盖供应商设置，省略或传空字符串时继承。`json_mode` 独立选择模型支持的输出格式。

保存成功后，新请求使用保存的配置。缺少当前修订返回 `428`，修订过期返回 `412`，请重新读取配置。保存或验证失败时原配置保留。内置网关不可用时返回 `503`。

网关设置另有独立的 `download_proxy:{mode,url?}`，只控制模型权重和 CPU/GPU 运行组件下载，不影响供应商请求。`mode` 为 `system`（旧配置和未设置时默认）、`direct` 或 `custom`，URL 支持与供应商代理相同的协议。更新省略整个 `download_proxy` 时保留原设置；在 `custom` 下省略 `url` 保留原地址，改为其他模式会清除原地址。读取提供不含登录信息的 `address` 与 `has_credentials`；地址包含凭据时不返回 `url`，不含凭据时可原样回显。凭据只保存在网关私有设置中，不进入错误或调用详情，响应禁止缓存。无效输入返回 `400 download_proxy_invalid`，失败不更新修订或原设置。设置对新开始的下载生效；正在下载的文件需停止并继续安装，才会切换连接。

`POST /ai-gateway/provider-models` 接收当前供应商的 `id`、`kind`，可选 `base_url`、`key`、`proxy_mode` 和 `proxy_url`。省略模式或地址时按保存设置的规则沿用。供应商 ID、类型和有效服务地址都相同时，省略 `key` 可用已保存的密钥。空字符串表示本次查询不带密钥。返回 `{"models":["供应商模型 ID"]}`，可以为空，不保存此次输入。代理模式或地址不合法时返回 `400 provider_proxy_invalid`，供应商没有提供列表时返回 `422 provider_models_unsupported`，可手动填写模型 ID。

`POST /ai-gateway/test` 接收 `{"model":"已保存的模型别名"}` 或 `{"draft":{"provider":{...},"model":"供应商模型 ID","json_mode":"json_schema","text_protocol":"responses"}}`。两种方式任选其一，向供应商发送一次合成的结构化请求。草稿的 `provider` 与获取模型列表使用同一凭据沿用规则，可另附 `text_protocol`。草稿以模型覆盖优先，未覆盖时使用草稿提供的供应商默认值。测试可能消耗供应商额度。草稿测试不保存设置或调用记录。成功返回 `{"ok":true,"model":"测试的模型"}`，`model` 为已保存的别名或草稿中的供应商模型 ID。

测试错误通过 `error.code` 区分。`responses_required` 表示已有证据表明应使用 Responses，`protocol_unsupported` 仅确认当前方式不适用。`upstream_model_unavailable` 应检查服务地址、模型 ID 和访问权限，`upstream_auth_failed` 表示供应商拒绝了密钥，与返回 401 的管理会话错误不同。`output_format_unsupported` 表示应调整输出格式。限流、超时、拒答、截断、未完成以及无效输出分别使用 `upstream_rate_limited`、`upstream_timeout`、`model_refused`、`model_output_truncated`、`upstream_response_incomplete` 和 `invalid_model_output`。测试和正式请求都只按所选方式发送。

`GET /ai-gateway/activity` 需要 Ruri 管理员会话及有效服务器 AI 授权。可传 `from` 和 `to`（UTC 日期，`YYYY-MM-DD`，含当天），分别省略时无该端范围限制。返回 `models`（所选日期的累计用量）、`calls`（该范围内保留的明细）、`retention_limit`、`max_retention_limit` 和 `save_failed`。默认返回至多 50 条最新明细，返回 `next_offset` 时可传该值请求下一页。每条明细包含 RFC3339 时间、模型别名、耗时、结果和供应商提供的用量。通过已保存别名发起的测试计入用量。用量缺失时省略 `usage`。累计用量包含升级时仍保有的旧记录和之后的新调用。

`GET /ai-gateway/activity/calls/{id}` 需要相同管理员权限，返回保留的调用摘要及可选 `details`，响应禁止缓存。列表只返回 `id` 和 `has_details`，不附正文。默认仅在失败或部分失败时保存详细信息，包括实际序列化请求、原始返回、HTTP 状态及结果检查原因；成功调用只留摘要。已知调用凭据会遮盖，HTTP 头不入库。每份请求与返回各限 256 KiB，超出时标记 `truncated`；全部详情容量限 32 MiB，最旧详情先过期。过期或不存在的调用返回 `404 call_not_found`；旧记录不补录。调用经过 Core 结果校验后再计入成功或失败，HTTP 成功但翻译不完整计入失败。Android 本机桥接对应 `ai.gateway.activity.call`，参数 `id`。

`PUT /ai-gateway/activity/retention` 需要同一管理员权限，传入 `limit` 和上次读取的 `expected_limit`。设置范围为 0–10,000，默认为 1,000。减少上限立即删除超出的旧明细，设 0 时仅保留累计用量。成功返回 204。上限已被其他客户端更改时返回 `409 retention_changed`，应刷新后再操作。

## 翻译术语表

`GET /agent/translation-glossary` 返回当前库的 `revision`、`entries` 和 ETag。`PUT` 用 `If-Match` 完整替换 entries；每条有稳定 `id`、至少两种语言的 `terms`、可选 context 和 disabled。新条目可省略 ID，由服务端分配；修改时保留 ID。disabled=false 表示启用，界面使用正向启用勾选。最多256条，单术语192个UTF-8字节，说明512字节。保存不调用模型，过期412。builtin_seen 是只读合并目录，不作为界面内容或编辑字段。

新表含76条内置术语（原26条加50条补充）。`POST /agent/translation-glossary/builtin` 用术语表 ETag 补充未见过的内置条目，返回更新表和 ETag；保留用户修改、停用和已删除的原26条，不重置整表。CSV 导入导出仍由客户端提供，保留译法、说明和启用状态。

作品、名称、台本创建请求均可显式传 `use_glossary:true`；API省略为false，Ruri界面默认勾选「发送匹配术语」。`glossary_selection:{条目ID:布尔值}` 只调整本次选择，允许临时使用全局停用的条目。Core 自己按本批原文及源/目标语言配对筛选，保留重叠词与多义条目交给模型结合说明判断，不做硬替换。按表顺序每批最多24条、原词/译词/说明合计2 KiB，越界及其后条目不发送。

`POST /agent/jobs/preview` 接受与创建相同的输入；台本预览为 `POST /transcript-drafts/{draft}/translations/preview` 并带草稿 If-Match；名称使用已有 `/agent/node-name-jobs/preview`。返回 `preview_revision`、`glossary_revision`、`batches`，名称另有范围计数及默认 prompt。每批含 id/work_id/source_locale/target_locale/segments 与命中 glossary；术语含 id/source/target/context/enabled/selected/sent，未发送原因为 glossary_off/not_selected/limit。预览不提交推理、不向供应商发原文；客户端仅在展开预览时加载，可不展开直接翻译。执行与预览使用相同切批和筛选。可随创建提交 preview_revision；源、选择、模型设置或术语修订变化时412，重新预览后确认。台本 request_key 只表示重试身份，不参与内容预览修订。各批独立附带本次提示词及命中勾选术语。

统一的 `text_translation` 配置可用 `translation_formats` 按模型别名指定 `hy_mt_structured`，未指定时使用通用格式。HY-MT 采用官方结构化翻译示例：仅发用户消息，使用完整目标语言名称，保留输入的 JSON 结构、id、type 和占位符，只翻译 text 值。背景与术语独立放在参考资料中。返回按 ID 对应到原文，忽略额外 ID 与完全一致的重复译文；缺失、冲突、空译文、超限或占位符变化仅影响对应段落。

## 作品资料翻译

`GET /agent/metadata-translation-prompt` 返回 `{"prompt":"默认翻译提示词"}`，不调用模型。`POST /agent/jobs` 使用 `work_ids`、`target_locale` 及可选 `source_locale`、`fields`（`title`、`description`）、`expected_revisions`、`prompt`、`model`。每项任务可指定一个目标语言，支持简体中文、繁体中文、日语和英语。省略源语言时使用每部作品的原始语言。结果为 `202` 与任务 `Location`。

省略 `prompt` 或传空字符串时，不发送系统提示词。要使用中文默认提示词，先读出内容，再随创建请求提交。可传至多 4,000 个 Unicode 码点的本次提示词，非空值若全文为空白或包含空字符则返回 `400`。固定的翻译要求、资料范围和输出校验仍适用。可编辑提示词仅随本次任务发送，不写入任务历史或 AI 设置。HY-MT 结构化模式将本次要求附在 user 消息的补充要求中，不创建 system 消息；失败详情中仍可查看本次实际发送内容。

`GET /agent/jobs` 返回近期任务。`GET /agent/jobs/{job}` 返回逐部作品状态、生成的 `candidate_ids`、可选 `description_parts` 和 `work_revision`。选定简介时，详细介绍的译文保留图片地址、顺序和曲目时长。`POST /agent/jobs/{job}/cancel` 请求停止生成。生成文字是待选内容，已发布的资料保持原值。

读取候选和最新的 [元数据编辑快照](metadata-scraping.md)，核对项目 `work_revision`。用户确认后，在同一次 `PATCH /works/{work}/metadata-editor` 用快照的 `If-Match` 提交选中的目标语言字段，可分别选择标题、简介和详细介绍。变更后的作品需重新核对，过期的确认返回 `412`。

从元数据编辑器发起翻译时，`GET /works/{work}/metadata-editor` 的 `translation_fields` 列出含文字的可选字段。创建任务传入其中属于 `source_locale` 的 `editor_fields`，与旧的 `fields` 互斥。提供方的年龄分类和原始介绍数据不在可选范围，详细介绍使用 `texts/{locale}/description_parts`。`skip_existing` 默认为 true，会跳过目标语言已有文字的整个字段。设置为 false 可重新生成。

对应任务项的 `editor_values` 按目标语言字段返回 `value` 和可核对的文本位置 `paths`，可选 `issues` 用零起始位置索引标明问题。可用结果保留，项状态为 `partial`，`issues` 报告问题，`ignored` 统计额外/相同重复段落，`call_ids` 关联失败详情。全部段落不可用时为 `failed`，不会进入确认。确认时提交 `PATCH /works/{work}/metadata-editor`，传 `translation_job` 与 `translated_fields`，后者按目标字段列出与 `paths` 顺序一致的核对文字。沿用 `If-Match`，与手动 `values`、`unlock` 互斥。可传 `selected_translation_paths` 按字段列出要写入的零起始位置索引，必须与 `translated_fields` 中的键一致，每组非空、不可重复。未选段落保留当前目标文字，没有时使用原文；省略索引则跳过问题段落。确认会保存并保护所选目标字段，文本以外的数据按草稿保留。

`POST /agent/jobs` 可为一个作品的 `editor_fields` 任务传 `review_required: true`。同一作品已有此类进行中或待确认的翻译时，创建请求返回 `409 translation_review_pending`。此时调用 `GET /works/{work}/translation-job` 继续查看，响应为 `{"job":{…}}`，无此类任务时为 `{"job":null}`。此查询和任务列表沿用 AI 任务的授权规则。

此类任务在运行时的 `review_state` 为 `waiting`，已生成的结果为 `pending`。待确认结果保留至确认、放弃或作品被移除。确认沿用元数据编辑接口，在同一事务中写入选中的目标字段并把结果标记为 `applied`。`POST /agent/jobs/{job}/discard` 可将待确认结果标记为 `discarded`，该操作不改动作品。以已处理结果再次确认会收到 `409 translation_review_closed`。任务中断或失败时没有待确认结果，可重新创建任务。

作品元数据每批最多12段、2400 UTF-8源字节。完整文本放不下时移到下一批，只有单段自身超限才沿自然边界拆分；不同字段和用途类型可在同批。名称沿用24名/2048源字节，台本沿用24单元/8192源字节，不机械统一三者上限。

作品 Job.items[].tasks、名称 Job.tasks 和台本 Proposal.tasks 返回 TranslationTask 概要：id、group_id、state、queue_reason、model、segment_count、source_bytes、可选 error/call_id。`POST /agent/jobs/{job}/prioritize`、`POST /agent/node-name-jobs/{job}/prioritize`、`POST /transcript-proposals/{proposal}/prioritize` 无正文，作用于该父任务的当前及后续批次；取消同样覆盖剩余批次。关闭页面不取消任务，最近点击置顶优先，不中断当前请求。父历史仍使用现有查询接口。

## 台本翻译

`POST /nodes/{node}/transcript-drafts` 接受现有轨道 `track` 和读取编辑器时取得的 `revision`，返回独立草稿、`201`、`Location` 和草稿 ETag。保留原文与现有时间，轨道修订变化返回 `412`。已有草稿可直接翻译。

`POST /transcript-drafts/{draft}/translations` 使用草稿 `If-Match` 和目标语言 `target_language`，可选 `cue_ids`、`replace`、`request_key`、`model`、`use_glossary`、`glossary_selection` 和 `preview_revision`。默认处理未锁定、尚无目标译文的内容。响应 `202`、提案和 `Location`。通过 `GET /transcript-drafts/{draft}/proposals` 查询历史，使用 `GET /transcript-proposals/{proposal}` 轮询提案。可发出 `POST .../cancel` 请求停止，或 `POST .../resume` 在草稿和原模型设置仍匹配时继续剩余批次；不会改用新默认模型。需要其他模型时，创建新翻译提案。

用户核对后调用 `POST /transcript-proposals/{proposal}/apply`，提交目标草稿 `If-Match`。原文、时间和其他语言保留。采用后的稿件可按 [台本编辑和保存](subtitle-editing.md) 导出或另存译文、双语版本。

## 目录和作品名称批量翻译

`GET /info` 发布 `agent.node_name_jobs` 能力。管理员可用 [名称接口](scanning.md) 分语言编辑或生成单项译名，也可创建一个后台任务批量保存。

- `POST /agent/node-name-jobs/preview` 与 `POST /agent/node-name-jobs` 都接受 `{"directory_id":"节点 ID","target_locale":"en","skip_existing":true}`。`directory_id`、`work_id`、`node_id` 三选一。单节点必须附 `draft_only:true` 和当前 `node_revision`；可指定 `source_locale`，省略或 und 由模型判断。支持 `zh-Hans`、`zh-Hant`、`ja` 和 `en`。省略 `skip_existing` 时为 true，仅计算所选语言的已有译名。
- 目录范围为选中目录和已索引的子树，包括可用文件和目录。媒体来源的显示名称独立于目录节点。作品范围为当前归属该作品的可用文件和目录，分组、类型筛选和分页不影响范围。独立子作品使用自己的范围。预览返回 `total`、`existing`、`eligible`、目标语言默认提示词 prompt，另有与作品预览一致的分批和术语选择，不调用模型。
- 创建可传 `model` 选择本次模型，也可传 `prompt` 临时覆盖名称翻译提示词，最多 4,000 个字符，不得全为空白或包含空字符。省略或传空字符串时，Ruri 不发送系统提示词。要使用默认提示词，请将预览返回的 `prompt` 随创建请求提交。名称翻译提示词随该任务发给模型，不写入 AI 设置或任务历史。创建返回 `202`、任务对象与 `Location`。使用 `GET /agent/node-name-jobs` 读取近期任务，`GET /agent/node-name-jobs/{job}` 读取一项，`POST /agent/node-name-jobs/{job}/cancel` 请求取消。任务包含实际使用的 `model`、`input`、`state`、`total`、`processed`、`translated`、`skipped`、`conflicted`、`failed`，以及时间和可选 `error_code`。同一库已有进行中的任务时返回 `409 agent_busy`。
- Start时冻结原名、类型、别名修订及选中范围，不在排队期间按新名字重新装箱。每批发送目录名称和文件名主体。结果校验成功后仅保存指定语言，保存时复核节点范围、原名和别名修订。`skip_existing=false` 允许替换任务开始时已有的目标译名。任务进行中的手工修改保留并计入冲突。已保存的译名在任务失败、取消或中断后保留。任务结束的状态包括 `succeeded`、`partial`、`failed`、`canceled` 和 `interrupted`。

单节点使用同一个持久名称任务；成功后的 `alias` 是草稿，不自动写显示名。用户核对修改后，仍用原节点的别名 ETag 调用正常别名保存接口；保存前修订变化时重新读取。原 `/nodes/{node}/alias/translation` 和 Android `nodes.translate` 已移除。名称父任务允许游标、批大小等服务端恢复标记，客户端不提交或展示它们；截断后缩小批次仍保留稳定请求身份，避免重启重复调用。

## 保留资料与旧音频能力

当前不提供旧网关识别、对齐、重识别、识别复核、分离、降噪、新音频批量任务或自动识别策略。既有台本、字幕、草稿、译文与历史不删除。`GET /transcript-jobs[/{job}]`、`GET /transcript-batches[/{batch}]`、`GET /audio-processing-jobs[/{job}]`、`GET /audio-processing-results` 与 `GET /transcript-proposals/{proposal}/review-units` 仅查询保留历史；列表沿用 limit/offset。音频历史没有创建、继续或远程输出下载路径。已完成历史提案仍可通过现有 apply 在本地采用，校验草稿修订、锁定和媒体观察；resume 只支持文字 translation 类型。

手工导入、读取、编辑、撤销、字幕发布及原文/译文/双语导出不要求旧网关。详见[台本编辑](subtitle-editing.md)。

## 归档建议兼容接口

对已完成完整扫描且归档输入就绪的来源，`POST /sources/{source}/archive-suggestions` 接受目录 `scope_node_id` 与可选 `instruction`。响应包含最多 12 项候选编辑、完整影响计数和最多 50 条影响明细。影响说明包括节点归属、字幕和视角关联。候选仅包含指定作品、作品根边界、标为非独立作品、排除及恢复收录。模型只能引用当前范围中提供的可用候选。范围过大时，可从更小的目录生成。

预览保留已保存的归属和决定。非空候选附带 ETag。用户确认后，向 `POST /sources/{source}/archive-suggestions/apply` 提交原目录与完整 `edits` 数组，以及该预览的 `If-Match`。Core 重新检查范围、基准和实际影响，在同一事务中保存决定并更新归属。返回 `edit_count` 与 `summary`。过期返回 `412`，来源不完整、锁定或范围外影响返回 `409`。

字幕翻译方案可包含按 unit ID 索引的 `issues` 和失败 `call_ids`。`partial` 保留可用结果；继续任务仅重试未完成单元。可采用完整字幕条目，有缺失单元的条目保留现有内容。失败、中断或取消的翻译已有结果时也可采用完整条目，最终仍校验草稿修订。名称翻译按 ID 对应并保留扩展名，未获得译文的名称计为失败，不影响其他名称。
