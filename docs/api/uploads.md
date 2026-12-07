# 上传区、解压与移动导入

这些接口仅供服务器管理员使用，沿用 Cookie/Origin 与 Bearer 认证，不需要额外产品授权。Android 本机资料库不注册这些路由；Android 连接服务器可使用。`/info` 的 `uploads.manage` 表示支持本接口。上传区内容仅管理员可见；移入本地来源后按共享媒体库现有权限可见。

路径均为 slash 相对路径，空字符串表示根。上传区路径相对于服务器应用数据目录下的 uploads，不接受绝对路径、父目录穿越或链接。目标路径相对于所选本地来源，必须已存在；不提供来源目录创建接口。文件名保留用户输入，格式检测读取内容，不依据扩展名。

| 请求 | 输入与结果 |
| --- | --- |
| GET `/uploads` | `path`、`limit`（默认50，最多200）、`offset`；返回 path,parent,items,total。条目含 name,path,kind,size_bytes,modified_at。 |
| POST `/uploads/files` | query `path`、`name`，正文 `application/octet-stream`；流式上传，单文件最大512 GiB，完成返回201条目。失败不发布未完成文件，不覆盖同名文件。 |
| POST `/uploads/directories` | `{path,name}`，仅在上传区创建直接子目录，201条目。 |
| POST `/uploads/rename` | `{path,name}`，修改所选项目名称，返回条目。 |
| DELETE `/uploads` | query `path`，递归删除上传区所选项目；不能删除根，成功204。 |
| GET `/uploads/destinations` | `source_id`、`path`、分页；列本地来源现有子目录，返回 path,parent,items,total。 |
| POST `/uploads/import` | `{paths,source_id,destination}`；返回 moved,failures，可附 scan_job_id 或 scan_error。 |
| POST `/uploads/extractions` | `{paths,destination,create_directory,delete_original,max_depth,passwords}`，202解压任务。max_depth为1..5。 |
| GET `/uploads/extraction` | `{task:Task|null}`；服务仅保留最后一个任务。 |
| POST `/uploads/extraction/password` | `{task_id,waiting_id,password,skip}`；提交密码或 skip=true，返回 `{task:Task}`。 |
| POST `/uploads/extraction/cancel` | `{task_id}`；返回 `{task:Task}`，以服务最终状态确认取消。 |

## 解压任务

Task 字段为 id,state,current_path,depth,deepest_depth,max_depth,processed,issues,waiting_id,waiting_path,started_at,finished_at。时间为 RFC3339；issues 和移动 failures 均为 `{path,message,code?}`，path 仅上传区相对路径。前端按稳定 code 显示本地化提示，不显示底层异常。

状态为 running、waiting_password、completed、completed_with_errors、cancelled、failed。全服务器只有一个 running/waiting_password 任务，等待密码仍占用。任务独立于发起 HTTP 请求，关闭页面继续运行，客户端重新读取当前任务即可提交密码。waiting_id 与当前密码提示绑定，旧提示不能回答后续包。任务内复用密码，响应、日志和持久内容不包含密码；服务器重启不恢复任务。

采用逻辑目录广度优先处理：最初解包结果为第1层，进入真实子目录或展开内层包增加一层，不要求创建真实包名目录；create_directory 只影响最外层物理路径。混有普通文件时仍处理其他压缩分支。超过 max_depth 保留内容，不继续扫描。分卷归为单一包，不重复执行；无法确认、缺卷或解码失败记录后跳过，不提供手动配组或重试接口。

中间包完整解压并保存后自动删除全部分卷。最外层完整解开且 delete_original=true 时，正常结束后删除全部分卷，即使达到层数上限或内层有跳过项；失败包保留，取消不补做最外层删除。删除失败记录到 issues。客户端应区分完整完成、有跳过或错误、取消，不能把列目录或部分解码成功当成全部文件有效。

任务运行期间上传区允许浏览、密码输入和取消，其余写操作返回409 uploads_busy。最外层同名冲突返回409 uploads_conflict并提示改名；不支持覆盖、合并或自动改名。

## 移动与媒体库更新

导入仅移动：同一文件系统改名移动，跨文件系统复制完整成功后删除源项目。复制失败保留源，清理本次未完成目标；已成功的其他项目不回滚。开始前检查顶层同名冲突，不合并目录。移动成功后启动来源扫描，沿用来源后续处理策略；移动与扫描结果分别表达。scan_error 表示文件已经移入，用户应在来源中刷新，不能重发移动请求来更新索引。

错误码包括 uploads_busy、uploads_conflict、uploads_invalid、uploads_not_found、uploads_permission、uploads_size、uploads_source、uploads_destination、uploads_failed、uploads_unavailable。上传和解压过程不访问外部解压服务，导入后的资料获取沿用来源既有策略。
