# 在线资料库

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
