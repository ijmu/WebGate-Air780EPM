# WebGate 需求调研与可行性分析

> 调研时间：2026-12-27  
> 目标硬件：合宙 Air780EPM（EC718PM，4MB Flash / 4MB RAM，USB RNDIS，LuatOS V2058 103）

## 1. 调研来源

同类开源项目：

- [ocean1798/CellHive](https://github.com/ocean1798/CellHive)：Air780EPM / Air780E / Air780EPV 短信网关，本地网页 + 多通道推送 + 验证码提取。
- [ocean1798/Air780EPV-Smart-Gateway](https://github.com/ocean1798/Air780EPV-Smart-Gateway)：EC718PM 工业短信网关/短信棒方案说明。
- [f1owkang/Air780ehvForwarder](https://github.com/f1owkang/Air780ehvForwarder)：LuatOS 规则转发器，支持企业微信/飞书/钉钉/自定义 POST/PushPlus/邮件/QQ/Telegram，带失败重试、持久化队列、QQ Bot 控制。
- [MEMZ-JJY/air780-sms-gateway](https://github.com/MEMZ-JJY/air780-sms-gateway)：Air780E 短信转发 + 自建 PHP 服务端 + 网页控制台 + Windows 通知客户端。
- [tyrbcund/air780epv-sms-forwarder](https://github.com/tyrbcund/air780epv-sms-forwarder)：Air780EPV 短信转发，强调持久化队列、看门狗、自愈和 LED 故障码。

官方资料：

- [LuatOS Air780EPM 固件版本页](https://docs.openluat.com/air780epm/luatos/firmware/version/)
- [LuatOS RNDIS/ECM 文档](https://docs.openluat.com/air780ehv/luatos/app/common/rndis/)
- [LuatOS Air780EPM SMS demo](https://github.com/openLuat/LuatOS/tree/master/module/Air780EPM/demo/sms)
- [LuatOS mobile API 源码注释](https://github.com/openLuat/LuatOS/blob/master/components/mobile/luat_lib_mobile.c)
- [LuatOS sms API 源码注释](https://github.com/openLuat/LuatOS/blob/master/components/sms/binding/luat_lib_sms.c)

## 2. 需求统计

> 按上述 5 个代表项目公开 README/功能页粗统计（非严格抽样），用于判断需求优先级。

| 需求 | 公开项目出现情况 | 需求热度 | 说明 |
| :--- | :--- | :---: | :--- |
| 短信收发与记录管理 | 5 / 5 | 高 | 核心能力 |
| 多通道推送（Webhook/群机器人/聊天机器人） | 5 / 5 | 高 | Bark/飞书/钉钉/TG/企微/PushPlus 等 |
| 本地 Web 控制台 | 3 / 5 | 高 | 本项目的核心差异化是页面内置在模组中，不依赖 PC 客户端 |
| 验证码识别/复制/提醒 | 2 / 5 | 高 | Web 端一键复制；无需桌面剪贴板工具 |
| 仅验证码推送 / 关键词过滤 | 2 / 5 | 高 | 减少无关短信打扰 |
| 规则引擎（按关键词/来源匹配渠道） | 2 / 5 | 中高 | 多规则、多渠道并发 |
| 失败重试 / 持久化队列 | 2 / 5 | 高 | 4G 抖动时避免通知丢失 |
| 管理页登录/鉴权/白名单 | 3 / 5 | 中高 | 本地 USB 直连风险较低，但公开项目普遍有关注 |
| NTP 时间同步 | 2 / 5 | 高 | 模组初始时间通常为 2000 年，影响短信与通知时间戳 |
| 远程控制 / MQTT / 云服务端 | 3 / 5 | 中 | 需要服务端或公网，违背“纯本地插上即用”的轻量目标 |
| 电话/振铃提醒 | 1 / 5 | 中 | 仅 Air780EPV 等带 voLTE/cc 的硬件可用 |
| 设备自愈、定时重启、看门狗 | 2 / 5 | 中 | 已有看门狗，可增加网络失败检测 |
| 流量统计、信号/小区信息、频段设置 | 1 / 5 | 低中 | 有用但偏运维调试 |
| 远程 FOTA 升级 | 1 / 5 | 低中 | 需要 OTA 服务端与签名管理 |
| 直连 SMTP 邮件 | 1 / 5 | 低 | LuatOS 103 无内置 SMTP 库，直接实现成本高 |

## 3. Air780EPM 可行性约束

### 3.1 已有能力（由 `info.json` / V2058 103 固件确认）

- 脚本区 384 KB，当前 WebGate luadb 仅约 42 KB；系统 RAM 384 MB？不，这里是 384 KB 系统 RAM / 128 KB Lua 堆（`info.json`：sys 256, total 384, lua 128，单位按固件配置），新增功能要注意 Lua 堆占用。
- 可用库：`sms`、`mobile`、`http`、`httpsrv`、`netdrv`、`socket`、`mqtt`、`websocket`、`ftp`、`fota`、`fskv`、`gmssl`、`rsa`、`json`、`wdt`、`rtos` 等。
- `mobile` 提供：SIM/ICCID/IMSI/号码、CSQ/RSRP/RSSI/SNR、小区信息 `getCellInfo/scell`、流量 `dataTraffic`、APN、频段 `getBand/setBand`、飞行模式、时间同步 `syncTime`、SIM 卡相关 `simPin/simid/csim`、`vsim*` 等。
- `sms` 提供：`sms.send`、`sms.sendLong`、`sms.autoLong`、`SMS_INC` 事件、发送报告回调等。
- USB：RNDIS NAT 模式由 SDK netif 管理；本地 HTTP 必须绑定 `socket.LWIP_ANY`（`0.0.0.0`）才能覆盖 USB 网卡，不能只绑定 `socket.LWIP_USB`（该适配器在 NAT 模式下未注册到 LuatOS `netdrv`）。
- 硬件定位：Air780EPM 为 SMS-only 形态（CellHive 文档也标注 Air780EPM 仅短信，Air780EPV 才支持电话振铃）。

### 3.2 硬件/固件不可行项

| 功能 | 结论 | 原因 |
| :--- | :---: | :--- |
| WiFi AP / 热点 | ❌ 不可行 | Air780EPM 无 WiFi 射频硬件，`wlan` 库存在不代表可用 |
| 电话振铃 / 语音提醒 | ❌ 不可行 | 固件 clib 无 `cc`，模块定位为 SMS-only；无音频/语音链路 |
| 原生 GNSS 定位 | ❌ 不可行（硬件不具备） | 虽有 `libgnss` 库，但 Air780EPM 无 GNSS 天线/射频；仅可评估基站/LBS 类能力 |
| 多 SIM 硬件切换 | ⚠️ 不建议 | 模组接口/固件有 SIM 相关 API，但 Air780EPM 板级仅单卡槽，实际价值低 |

## 4. 可实现功能与编辑可行性

| 功能 | 可行性 | 工作量 | 关键实现 | 风险/备注 |
| :--- | :---: | :---: | :--- | :--- |
| NTP 时间同步 | ✅ 高 | 易 | `socket.sntp()` / `mobile.syncTime(true)`，时区与定时校准 | 当前设备初始时间为 2000-01-01，应优先补 |
| 推送失败持久化重试队列 | ✅ 高 | 中 | 发送前写 `fskv`，失败指数退避重试；成功后删除 | 需要真实 4G 做断网恢复验收 |
| Web 管理登录密码 | ✅ 高 | 易中 | fskv 保存密码哈希，登录换取随机 token；`/api/*` 校验 | 当前为纯 HTTP，本地 USB 链路；降低误暴露风险 |
| 企业微信 / PushPlus / 通用 Webhook | ✅ 高 | 易 | 复用现有 `http_post`，新增配置字段和 payload 模板 | 通用 Webhook 需防止 SSRF/任意地址，只在本机管理页可用 |
| 飞书 / 钉钉加签 | ✅ 高 | 中 | `gmssl`/hmac-sha256 + base64 + timestamp/secret | 需要密钥输入与测试 |
| 短信规则引擎 | ✅ 高 | 中 | 每条规则：关键词/Lua 模式、来源白名单、目标渠道；匹配后异步发送 | 规则数量与 Lua 堆需限制 |
| 推送历史与失败原因页面 | ✅ 高 | 易中 | 内存环形日志或 `/sms_push.jsonl` 存最近 50 条 | 避免无限写入 Flash |
| 配置导入/导出/备份 | ✅ 高 | 易 | 导出 JSON（${敏感}需明确提示），导入校验 | 导出文件包含 Token，前端提示脱敏 |
| 定时重启 / 网络失败自愈 | ✅ 高 | 易中 | 检查注册状态/连续失败计数，按策略飞行模式或重启 | 避免频繁切换飞行模式 |
| APN/频段/流量/小区诊断 | ✅ 高 | 中 | `mobile.*` API + 状态页 | 频段/APN 错误可能导致断网，需二次确认 |
| Telegram 指令 Bot（getUpdates 轮询） | ✅ 高 | 中 | 白名单 chat_id，轮询拉指令，限制敏感操作 | 增加流量与安全面 |
| MQTT / WebSocket 远程控制 | ⚠️ 中 | 中高 | `mqtt` / `websocket` 库，需要 broker/服务端 | 与“纯本地”目标冲突，可选模块 |
| 远程 FOTA | ⚠️ 中 | 中高 | `fota` 库 + HTTPS 服务端与签名/回滚 | 需可靠电源与完整测试 |
| 直连 SMTP 邮件 | ⚠️ 中低 | 高 | 基于 TCP/TLS 实现 SMTP 会话 | 103 无内置 SMTP clib，建议先接邮件 HTTP API/PushPlus |
| 电话/振铃提醒 | ❌ 不可行 | — | — | Air780EPM 无 `cc`/音频能力 |
| WiFi 热点 | ❌ 不可行 | — | — | 无 WiFi 硬件 |

## 5. 路线图

### P0（下一版本优先）

1. **NTP 时间同步**：修正短信/通知时间戳，开机联网后自动校时。
2. **推送持久化重试队列**：短信保存后即入队，渠道发送失败自动重试，重启后可恢复。
3. **管理页登录保护**：避免同一 USB 网络内其他程序直接调用 `/api/settings` 读取 Webhook Token。
4. **更多推送渠道**：企业微信机器人、PushPlus、通用 Webhook。
5. **推送历史/失败原因展示**：网页可查看最近推送结果。

### P1（增强）

- 飞书/钉钉加签；
- 规则引擎与来源/关键词过滤；
- 配置导入导出与脱敏；
- 网络状态诊断（注册/信号/流量/小区信息）；
- 定时重启与失败自愈策略。

### P2（可选扩展）

- Telegram 交互指令或 MQTT 远程控制；
- 远程 FOTA；
- APN/频段设置（带风险确认）；
- 邮件推送（优先 HTTP API，非直连 SMTP）。

## 6. 当前版本决策

WebGate v1.1.0 已完成最初提出的全部核心目标（彻底重刷、无 PC 客户端、本地网页、短信、四种通知渠道）并通过真机验证。由于当前测试卡未注册 4G，新增网络/推送类功能无法做完整端到端验收；因此**首个公开版本保持 v1.1.0 不发散**，先发布可验证的稳定版本，P0 功能在获得有效 4G 测试卡后迭代。
