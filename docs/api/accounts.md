# 用户、角色与会话

首次安装由操作者设置 `admin` 的密码。没有公开注册。服务器授权生效后，管理员可创建用户。用户目录最多容纳 1000 个账户，用户名区分大小写且唯一，1..80 UTF-8 字节，首尾无空白或控制符。创建或重置密码为 8..1024 UTF-8 字节。

## 首次设置

- `GET /auth/setup` 无需会话，返回 `{ "required": true }` 或 `{ "required": false }`。
- `POST /auth/setup` 无需会话，接收 `setup_code`（默认管理密码）、`password`、`confirm_password`。首次启动随机生成默认管理密码并保存到数据目录的 `default-admin-password.txt`，仅供有服务器本机访问权限的操作者读取；Windows 桌面宿主经本机通道自动提供，普通网页无法读取。仅允许在没有账户时设置内置管理员，两次密码必须相同。成功返回 204，随后用 `admin` 与所设密码调用 `/auth/login`。
- 默认管理密码缺失或错误返回 403 `admin_setup_code_invalid`。默认管理密码不能用于 `/auth/login`；设置成功后失效并尝试删除文件。`GET /auth/setup` 不返回默认管理密码。
- 两次密码不同返回 400 `password_mismatch`。已有账户或另一请求先完成设置时返回 409 `admin_setup_complete`。现有账号、密码和会话继续有效。

## 权限

所有账户共享媒体库和只读 DAV 来源目录。admin 管理用户、媒体来源、作品资料、扫描/归纳/刮削/探测、全局设置、日志，并查看服务器版本和检查服务器更新。member 只读浏览作品、目录、人物/社团/标签、资源/图片/字幕/媒体信息及播放协商，可以解析队列、播放、维护自己的账户/会话/偏好/播放列表/自定义收藏集/进度/书签。普通成员和游客不能读取服务器发行版本或检查服务器更新；客户端自身的版本与更新独立处理。未明确列入普通用户允许范围的新管理路由默认要求管理员；拒绝返回 403 forbidden。

管理员和成员可通过 `GET /works/{work}/family` 查看已收录的版本和副本。服务器管理员可见完整作品目录，普通成员和本机库显示来源内的相对路径。成员只能为自己的账号指定优先副本。游客不开放副本列表和偏好写入。

管理员和成员还可使用[字幕直出](text-ai.md#播放时直出字幕)。首次完整生成可为共享媒体新增字幕，不开放修改现有字幕、管理网关或查看其他账号进度的权限。游客不能使用 AI 功能。

归档收藏集共享且只读；日常读取和播放中的个人记录按认证账户隔离。仅管理员可以使用[系统迁移包](migration.md)迁移所有账号的个人数据。资源 ID 不因用户名改变。当前没有来源级可见范围、公开分享或注册。

## 管理用户

- `GET /users`：管理员目录，返回 items，最多 1000；无密码材料。
- `POST /users`：`{ "username":"alice", "role":"member", "password":"..." }`，201 及当前账户 ETag。
- `PUT /users/{user}`：同上完整替换；password 空字符串保留密码。要求 `If-Match: "<user-id>:<revision>"`。
- `DELETE /users/{user}`：同一 ETag，204；级联删除该用户的个人记录和会话，保留全库资料与源媒体。

- `PUT /users/{user}/access` 完整替换 `{"disabled":false,"allow_remote":false}`，要求当前账户 If-Match，返回账户和 ETag。新账号默认启用并仅允许局域网访问。账号响应包含 `builtin`、`disabled`、`allow_remote`。

内置管理员由固定账户 ID `admin` 识别，用户名可以修改。此账户不能禁用、删除或降权。停用账号撤销全部会话并关闭密码直连。重启用账号后需重新登录。角色变更和重置密码也会撤销受影响账号的会话。重名或保护内置账号返回 409 `account_conflict`，修订过期返回 412。

## 自身账户及认证

`POST /auth/login` 输入 username/password，可选 client_name 和 client_kind；返回 user、access_token、token_type=Bearer、expires_at、session。`client_kind=android` 的会话无固定到期时间，顶层与 session 的 `expires_at` 均为 null；其他账号会话返回 RFC3339 到期时间。浏览器同源响应设置 HttpOnly/SameSite=Strict Cookie，客户端不把令牌保存在网页存储或 URL。所有写 Cookie 请求必须有同源 Origin/Referer。原生/外部客户端使用 Authorization: Bearer。登录计算有界、限速，429 带 Retry-After。


`client_kind` 可选 `browser`、`android`、`desktop`、`other`，省略为 `other`。`client_name` 为客户端上报的显示名称，最多 160 UTF-8 字节，不含首尾空白或控制字符。浏览器可报告浏览器和系统名称，不能直接读取用户电脑的真实主机名；Android 可报告设备型号，桌面客户端可报告本机名称。服务器访问域名不代表客户端设备名称。这些信息仅供辨认，不用于认证。

登录响应及 `GET /auth/sessions` 的每项包含 `id`、`client_kind`、`client_name`、`login_ip`、`created_at`、`expires_at`、`current`。`login_ip` 是服务端在登录时记录的 IP；配置可信代理后为代理转发的客户端 IP。它不是客户端可填写的请求字段，也不随后续网络切换而更新。列表只含当前有效会话；长期会话的 `expires_at` 为 null，不提供已退出或过期的登录历史。WebDAV 密码直连不创建会话。

`GET /auth/me` 返回当前真实用户及 ETag（ID 不固定为 admin）。`PUT /auth/me` 完整输入 username/current_password 并提供 ETag；`POST /auth/password` 输入 current_password/new_password 并提供相同 ETag。修改自身密码撤销自己的全部会话；改名保留会话。`POST /auth/logout` 撤销当前会话并清 Cookie。

`GET /auth/sessions` 仅列出自身未过期会话（无令牌），标记 current。`DELETE /auth/sessions/{session}` 只撤销自己的一个会话；`POST /auth/sessions/revoke` 只撤销自身全部会话。Android 会话长期有效，直到明确退出、撤销或服务端认证失效；其他客户端会话固定有效 30 天。每账户最多 256 个有效会话（包括长期会话），不自动挤掉其他设备。手机切换到本地库、断网、超时、服务器暂时不可用或权限不足不清除已保存的登录；真实认证拒绝（401）与更换服务器地址会清除。升级时将仍有效的旧 Android 会话转为长期会话，不恢复已过期或已撤销的登录。未授权访问 401；长媒体连接每分钟复查账号、会话和网络访问资格。

账号登录、普通播放、下载及 WebDAV 依照账号权限和网络设置使用。正确凭据的登录遇到停用或远程访问限制时返回 403 `account_disabled` 或 `remote_access_denied`。内置管理员账号无需产品授权。其他账号和游客须有有效服务器授权。正确密码遇到授权无效时返回 403 `account_license_required`。非内置账号会话仅在同一段连续有效的服务器授权期内可用。授权中断后重新激活，旧会话保持失效。既有令牌失效返回 401。客户端可以更换网络地址，仍须符合 [网络访问规则](network.md)。

## 游客体验

管理员通过 `GET /settings/guest` 查看开关，通过 `PUT /settings/guest` 提交 `{"enabled":true|false}`。新安装及升级后默认关闭。关闭时撤销所有游客会话。`GET /auth/guest` 公开返回开关状态；启用游客功能与游客登录都需要有效的服务器授权。开启后同源浏览器可用 `POST /auth/guest` 获取一小时的 HttpOnly 会话 Cookie，响应不包含令牌。游客使用固定 `guest` 身份，只能读取普通成员可读的媒体资料并播放；`POST /playback/resolve` 和退出登录可用，其他写入、WebDAV、Android 专用接口、来源浏览及管理接口均返回 403。游客不能修改共享资料，也不保存收藏、列表或收听进度。游客仍受服务器授权和网络远程访问设置约束。演示应使用专用实例及可公开播放的媒体。
