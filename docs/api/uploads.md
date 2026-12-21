# 上传区、解压与移动导入

这些接口仅供服务器管理员使用，沿用 Cookie/Origin 与 Bearer 认证，不需要额外产品授权。Android 本机资料库不注册这些路由，Android 连接服务器可使用。`/info` 的 `uploads.manage` 表示支持上传区，`uploads.move` 表示支持区内移动与仅列目录。上传区内容仅管理员可见。移入本地来源后按共享媒体库现有权限可见。

路径均为 slash 相对路径，空字符串表示根。上传区路径相对于服务器应用数据目录下的 uploads，不接受绝对路径、父目录穿越或链接。区内移动的目标仍相对于上传区。仅导入媒体库时，目标相对于所选本地来源，必须已存在。没有创建来源目录的接口。文件名保留用户输入，格式检测读取内容，不依据扩展名。

| 请求 | 输入与结果 |
| --- | --- |
| GET `/uploads` | `path`、`limit`（默认 50，最多 200）、`offset`（默认 0）、`directories_only`（默认 false，true 时只统计和分页返回目录）。返回 path,parent,items,total。条目含 name,path,kind,size_bytes,modified_at。 |
| POST `/uploads/files` | query `path`、`name`，正文 `application/octet-stream`；流式上传，单文件最大512 GiB，完成返回201条目。失败不发布未完成文件，不覆盖同名文件。 |
| POST `/uploads/directories` | `{path,name}`，仅在上传区创建直接子目录，201条目。 |
| POST `/uploads/rename` | `{path,name}`，修改所选项目名称，返回条目。 |
| POST `/uploads/move` | `{paths,destination}`，将文件或目录移动到上传区内已有目录。返回 200 及 moved,failures。不会启动扫描。 |
| DELETE `/uploads` | query `path`，递归删除上传区所选项目；不能删除根，成功204。 |
| GET `/uploads/destinations` | `source_id`、`path`、分页；列本地来源现有子目录，返回 path,parent,items,total。 |
| POST `/uploads/import` | `{paths,source_id,destination}`；返回 moved,failures，可附 scan_job_id 或 scan_error。 |
| POST `/uploads/extractions` | `{paths,destination,create_directory,delete_original,max_depth,passwords,filename_encoding}`，202解压任务。max_depth为1..5。 |
| GET `/uploads/filename-encodings` | 返回 `{items:[{code_page,name}]}`，列出当前服务器支持的文件名代码页。`code_page` 使用 7-Zip 相同的十进制代码页编号字符串；名称为字符集标准名。 |
| GET `/uploads/extraction` | `{task:Task|null}`；服务仅保留最后一个任务。 |
| POST `/uploads/extraction/password` | `{task_id,waiting_id,password,skip}`；提交密码或 skip=true，返回 `{task:Task}`。 |
| POST `/uploads/extraction/cancel` | `{task_id}`；返回 `{task:Task}`，以服务最终状态确认取消。 |

## 浏览与区内移动

目录优先，按名称排序。列举期间已消失的条目略过。原目录已消失或被普通文件替换时，读取返回 404 `uploads_not_found`。客户端可逐级读取上级，直到可用目录或根，并清除旧选择。末页超出 total 时重新读取最后一页。权限与连接错误应提供重试和返回。服务器可重新建立缺失的上传区根和私有暂存目录，用户目录及内容不会自动恢复。任何写请求都只对明确指定的位置生效，目标失效后不得自动改投其他位置。

例如 `POST /uploads/move` 发送 `{"paths":["收件/作品","收件/说明.txt"],"destination":"待解压"}`，成功返回 `{"moved":["收件/作品","收件/说明.txt"],"failures":[]}`。路径为相对于上传区的原路径，项目保留原名。`destination` 必填，传空字符串表示移至上传区根目录。请求没有来源参数，响应没有扫描字段。

每次 1–200 项。不能移动根、重复选择或同时选择目录及其后代。目标不能是原目录、所选目录本身或其子目录。禁止越界、链接、特殊文件和私有暂存目录。无效选择返回 400 `uploads_invalid`，缺失项返回 404 `uploads_not_found`，顶层同名冲突返回 409 `uploads_conflict`，预检失败整批不移动。移动和其他写操作串行，解压或处理下载包期间返回 409 `uploads_busy`。

区内移动与移入媒体库均为同步请求。开始执行后逐项返回结果，已完成项目不回滚。目标已保存但源未完全删除时，同时列入 moved 和 failures（`delete_failed`）。执行期中止时，未完成项目列入 failures（`cancelled`）。请求中断且未收到响应时，先核对两处目录再重试。

## 解压任务

Task 字段为 id,state,current_path,depth,deepest_depth,max_depth,processed,issues,waiting_id,waiting_path,started_at,finished_at。时间为 RFC3339；issues 和移动 failures 均为 `{path,message,code?}`，path 仅上传区相对路径。前端按稳定 code 显示本地化提示，不显示底层异常。

状态为 running、waiting_password、completed、completed_with_errors、cancelled、failed。全服务器只有一个 running/waiting_password 任务，等待密码仍占用。任务独立于发起 HTTP 请求，关闭页面继续运行，客户端重新读取当前任务即可提交密码。waiting_id 与当前密码提示绑定，旧提示不能回答后续包。任务内复用密码，响应、日志和持久内容不包含密码；服务器重启不恢复任务。

采用逻辑目录广度优先处理：最初解包结果为第1层，进入真实子目录或展开内层包增加一层，不要求创建真实包名目录；create_directory 只影响最外层物理路径。混有普通文件时仍处理其他压缩分支。超过 max_depth 保留内容，不继续扫描。分卷归为单一包，不重复执行；无法确认、缺卷或解码失败记录后跳过，不提供手动配组或重试接口。

中间包完整解压并保存后自动删除全部分卷。最外层完整解开且 delete_original=true 时，正常结束后删除全部分卷，即使达到层数上限或内层有跳过项；失败包保留，取消不补做最外层删除。删除失败记录到 issues。客户端应区分完整完成、有跳过或错误、取消，不能把列目录或部分解码成功当成全部文件有效。

任务运行期间上传区允许浏览、密码输入和取消，其余写操作返回409 uploads_busy。最外层同名冲突返回409 uploads_conflict并提示改名；不支持覆盖、合并或自动改名。

## 移动与媒体库更新

导入仅移动：同一文件系统改名移动，跨文件系统复制完整成功后删除源项目。复制失败保留源，清理本次未完成目标；已成功的其他项目不回滚。开始前检查顶层同名冲突，不合并目录。移动成功后启动来源扫描，沿用来源后续处理策略；移动与扫描结果分别表达。scan_error 表示文件已经移入，用户应在来源中刷新，不能重发移动请求来更新索引。

错误码包括 uploads_busy、uploads_conflict、uploads_invalid、uploads_not_found、uploads_permission、uploads_size、uploads_source、uploads_destination、uploads_failed、uploads_unavailable。上传和解压过程不访问外部解压服务，导入后的资料获取沿用来源既有策略。

### 压缩包文件名编码

`filename_encoding` 为可选字符串，省略、空字符串或 `auto` 使用自动读取；其他值必须来自 `/uploads/filename-encodings` 的 `code_page`，未知值在创建任务前返回 400 `uploads_invalid`。手动选择作用于同一任务的所有层级，不改变文件内容、上传文件名或已有输出。

ZIP 优先 UTF-8 标志，其次使用版本、原始名称 CRC32 和 UTF-8 内容校验有效的 Info-ZIP Unicode Path（0x7075）；这些明确的 Unicode 名称不受手动代码页影响。无声明的 ZIP 名称按所选代码页读取；自动时保留有效 UTF-8，否则回退 CP437。RAR4 仅转换没有 Unicode 标记的原始名称，先解码再处理路径分隔符；RAR5 与 7z 的 Unicode 名称保持原样。TAR 的 PAX Unicode path 优先，旧 TAR 名称自动按 UTF-8，必要时由管理员选择代码页；gzip 内置文件名恢复原始字节后按所选代码页读取，自动时优先有效 UTF-8，再按 ISO-8859-1。其他单文件压缩流使用上传文件名，不转换服务器文件系统路径。

非法序列拒绝解压，不使用替换字符。全部输出继续校验有效 UTF-8、相对路径、重复项目和禁止覆盖；失败的包保留，临时结果不发布。此功能不修改媒体内容，不发往外部解压服务。
