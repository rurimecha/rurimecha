# Ruri 资料站

检测 `GET /api/v1/info` 的 `catalog.station` 和 `GET /api/v1/license` 的 `capabilities.catalog_access`。需要已授权服务器的管理员或成员，或已授权的 Android 本机库所有者。游客不可用。网页使用同源会话，原生使用 Bearer。写请求遵循[通用协议](protocol.md)。所有路径以下省略 `/api/v1`。

用户打开资料站后，客户端验证权限并直接显示所选页面。用户可点「使用说明」查看资料发送范围。授权中心会收到授权证明并保留七天的授权、设备、出口 IP 和时间。资料站通过 Cloudflare 分发，可见访问的分类、索引、资料编号、头像、访问时间和 IP，可由索引请求推断检索意图。条件检索、书库匹配、关注和个人推荐在当前 Core 内处理。换取的读取凭证不交给 UI。本库作品详情不预取资料站数据。用户点击顶部入口后，客户端按选定的 RJ 编号查询。

## 检索与详情

- `GET /catalog/station?kind=home` 获取精选。其余分类为 `actor work circle illustrator scenario tag author`。每次只请求一个分类。普通检索只加载所需索引与当前页摘要。个人推荐、本库筛选和人物匹配按需读取专用索引，在当前 Core 内计算。索引分片和已访问详情持久化到当前 Core 的数据目录，重启后重新验证权限并按内容摘要复用。使用时最多每五分钟复核一次清单，凭证失效后重新核对，`refresh=true` 立即核对。并发加载合并。分页从 offset=0 开始，limit 默认 24、最多 48。按编号稳定打破排序并列，跨版本翻页可出现变化。
- 例如 `GET /catalog/station?kind=actor&q=雨&resolve=true&code=RJ000001` 返回 items 和 total。q 匹配名称、别名、译名、编号。resolve 按已知标识、署名和名称排序，reference 为已知外部标识，code 可给出一部本库作品。按返回顺序默认打开首位，可切换候选。不得把一次切换保存成人物对应关系。
- sort 可取 name、count、sales、rating、fit、date。作品支持 media、language、from 和 until（YYYY-MM-DD），include、exclude 为逗号分隔的标签名称或 ID，creator 如 `actor/a_17,circle/c_1`，用英文逗号组合最多 8 个署名，需全部符合。media 可填写具体类型或 audio、video、voice_comic、game、other、unknown。owned=true 仅看本库，hide_owned=true 隐藏本库已有，两者互斥。personal=true 依据本人手动收藏集、评分和收听记录推荐未收录作品，同组语言版本只保留一个，不能同时设置 owned=true。minimum 为 0 至 5，votes 为最少样本，声优可用 voice 维度名和 score（0 至 10）。声优详情统一用 scores 返回可用分数。八项齐全时显示图表。人物的 rating 和 votes 为作品均分和样本作品数，fit 为综合适性。
- `GET /catalog/station?kind=work&id=RJ000001` 按完整编号取 detail、copies 和 local。即使缺少部分字段，也可使用已有资料。copies 是独立副本，打开时按返回的本库 ID 重新请求作品。related 是代表作或其他关联作品。locale 临时指定 zh-Hans、zh-Hant、ja、en 或 original，否则使用账号的资料语言顺序。fields 按字段选用有效译文或原文，languages 给出实际语言，original 保留原值。roles 是同一人的其他身份，recent 为近期作品，partners 为常见合作者或关联标签。
- 详情的 cache=true 只读本地缓存，不发起外部请求或计算副本。同一有效授权与清单下可复用本次已验证的详情，refresh=true 主动复核。常规读取断网时可返回已保存详情并标记 cached。明确拒绝或撤下不走断网回退。客户端取消只影响本次请求，可能需要重试共享中的请求。
- 用户打开资料站作品详情后，客户端自动调用 `GET /catalog/station/image?kind=work&id=RJ000001`。未命中缓存时，当前 Core 向 DLsite 请求主图，缺链接时按编号尝试公开缩略图。DLsite 可见作品编号和出口 IP。列表不预取封面或头像，图片加载失败可单独重试。
- 打开 ASMR 作者详情时，仅当 `detail.avatar=true` 才自动请求 `GET /catalog/station/image?kind=author&id=au_1`。未命中缓存时，当前 Core 从资料站读取头像，Cloudflare 可见请求的图片、出口 IP 和时间。头像缺失或加载失败时仍可阅读简介。客户端按主题合并相同段落，保留资料语言菜单，正文不逐段标记语言。
- 用户主动查询第三方时，对方可见名称或编号、出口 IP。创作者检索 `GET /creator-discovery` 同时接受 scenario 和社团专用 maker_id。

## 个人关注

`GET /account/catalog` 返回 follows、最近发现的 100 个不同 RJ（updates）及全部未读编号数 unread。POST 同一路径用 JSON 指定 action，返回更新后列表。无需提交账号 ID 或 ETag。相同关注幂等，检查结果按关注修订核对，移除或改开关后旧请求无法覆盖。

| 操作 | 输入和反馈 |
|---|---|
| follow | 打开人物后发送 `{"action":"follow","kind":"actor","id":"a_17","direct":false}`，仅支持 actor 和 circle |
| direct | 指定 kind、id 和 direct。明确同意后才能开启每日 DLsite 音声按名查询，关闭不取消关注 |
| check | 立即检查本人关注。自动检查每条间隔至少 24 小时，Android 可能延后。资料站按近期署名查询。DLsite 分全年龄与成人，每区最多三页，结果可能同名。各来源首次成功建立基线。断网和未找到重叠页保留上次成功进度并显示 failed。相同 RJ 合并，origin 为 catalog 或 dlsite |
| read、read_all | read 带 RJ 格式的 id，read_all 标记本人全部记录已读 |
| unfollow | 指定 kind 和 id，移除该关注及关联的新作记录 |

错误 400 检查筛选条件，403 检查授权，404 暂无资料，409 正在检查，429 访问过于频繁，502 暂时无法连接。详情按实例每分钟至多 60 次，每个 UTC 自然日至多 1,000 次。失败后允许手动重试。原有本库操作不依赖资料站。

## 旧版在线资料库

下文只适用于仍声明 `catalog.online` 的旧服务器。新版安装不启用该服务。

登录后的管理员、普通成员及已启用的游客可按姓名、别名或编号查找创作者，查看署名作品并定位本库副本。先用 GET /api/v1/info 检查 capabilities 中的 `catalog.online`，画师入口另检查 `catalog.illustrators`。该能力表示服务器支持查询，尚未发布画师资料时列表为空。以下路径以 /api/v1 为前缀，均为只读 GET，返回的 JSON 不在浏览器缓存。旧版 /voice-actors 继续独立运行。

| 路径 | 返回内容 |
|---|---|
| /catalog/actors、/catalog/illustrators、/catalog/works、/catalog/circles、/catalog/tags | 声优、画师、作品、社团或标签列表 |
| /catalog/actors/{id}、/catalog/illustrators/{id}、/catalog/works/{id}、/catalog/circles/{id}、/catalog/tags/{id} | 单条详情 |
| /catalog/actors/{id}/works、/catalog/illustrators/{id}/works、/catalog/circles/{id}/works | 当前目录收录的相关作品 |
| /catalog/works/{id}/target | 使用完整大写 RJ 查询本库副本和可选的远程搜索入口，返回结构见[声优资料的作品去向](voice-catalog.md) |

例如 GET /api/v1/catalog/illustrators?q=青空&locale=zh-Hans&limit=20。名称、别名、编号与标签在 Core 本机检索。若返回的 id 为 `i_17`，用 GET /api/v1/catalog/illustrators/i_17/works 查看该画师的作品，再用作品 id 请求 target。结果按显示名、编号排序。同名身份保留独立记录。不会改动本库元数据、入库或自动请求远程媒体。

- 所有路由支持 locale，默认 ja，另有 zh-Hans、zh-Hant、en。refresh=true 可主动检查当前清单。target 另支持 metadata_locale 选择本库元数据语言。
- 列表支持 q（最多 512 个 UTF-8 字节）、include_tags 和 exclude_tags（逗号分隔的标签 ID，各最多 2048 字节，前者须全部具备，后者排除任一匹配）、limit（默认 50，范围 1 至 500）、offset（从 0 起）。响应包含 items、total、limit、offset、source。总数按过滤后、分页前统计。不同请求可能跨越发布版本，需要稳定遍历时请在 source.revision 变化后重新开始。
- 列表条目有 kind、id、name，可能包含 works_count 和 meta。作品 id 为保留前导零的完整 RJ。人物和社团的 id 是不透明字符串，直接使用返回值，不从姓名或其他站点的编号拼接。声优与画师按职责分开查询。
- 作品的 meta 可含 actor_ids、illustrator_ids、circle_id、tags、评分与统计时间。meta.versions 可列出相关版本的 kind、code 和可选的 language。语言仅指该版本的语言，不能据此推断配音语言。同作品的不同 RJ 各自保留。
- 人物、社团的 meta.work_ids 可能含尚无详情的编号。works_count 和关联作品接口仅统计当前目录中按对应职责署名的作品，每个 RJ 计一次。缺失的声质分数、简介或统计值不能当作零。
- 详情是 {item,source}，item.fields 为文本或字符串数组，item.languages 按字段标记实际语言。缺译或版本不符时该字段回退到原文，item.source_locale 标记原文语言，省略时默认 ja。仅有基本资料时可能省略 fields、languages。文本按纯文本显示。
- Core 根据需要向固定的 api.rurimecha.top 请求目录清单、索引、详情。分发端能看到对象路径和必要网络信息，不接收本库内容、登录凭据和搜索词。索引通常五分钟复查。通过校验才切换，更新失败时可返回上次索引并标记 source.stale=true。详情未缓存时仍可能失败。来源未发布也可能导致暂不可用。
- 400 参数不合法，401 未登录，403 权限不足，404 当前目录没有该对象。远端不可用、内容损坏或不支持的版本返回 502，缓存无法写入返回 503。响应及错误结构见 [OpenAPI](openapi.json)。
