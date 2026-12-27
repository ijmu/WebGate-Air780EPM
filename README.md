# ⚡ WebGate — 合宙 Air780EPM 本地网页短信网关

<div align="center">

[![Release](https://img.shields.io/badge/Release-v1.1.0-brightgreen.svg)](CHANGELOG.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Hardware](https://img.shields.io/badge/硬件-Air780EPM%20%7C%20EC718PM-orange.svg)](#hardware)
[![LuatOS](https://img.shields.io/badge/LuatOS-V2058%20%7C%20103-blue.svg)](docs/FLASHING.md)
[![No PC App](https://img.shields.io/badge/PC%20端-免安装%20%7C%20浏览器直接访问-success.svg)](#quickstart)

**插上 USB → 浏览器打开 `http://192.168.10.1` → 不需要任何电脑端启动软件**

<br />

```text
┌──────────────────────┐       USB RNDIS        ┌─────────────────────────┐
│ Windows / macOS / PC │ ◀──────────────────▶  │  Air780EPM (EC718PM)    │
│ 192.168.10.2         │   http://192.168.10.1 │  WebGate 本地 HTTP 服务  │
└──────────────────────┘                        │  SMS + 4 路通知 + 状态   │
                                                └────────────┬────────────┘
                                                             │ 4G / SIM
                                                             ▼
                                              Bark · 飞书 · 钉钉 · Telegram
```

<br />

[🚀 3 步快速上手](#quickstart) • [✨ 功能介绍](#features) • [📢 通知渠道](#channels) • [📖 进阶文档](#docs) • [⚠️ 注意事项](#pitfalls)

</div>

---

<a id="features"></a>
## ✨ 它能做什么？

1. **插上就用，不依赖电脑客户端**
   - 模块通过 USB RNDIS 暴露本地管理页面，Windows 免驱识别为 `Remote NDIS based Internet Sharing Device`。
   - 浏览器直接打开 `http://192.168.10.1`，全部页面和接口内置在模块中，不依赖外部 CDN、不需要 Python/Node/Exe。

2. **短信收发与验证码管理**
   - 收到短信自动保存到模组 Flash（`/sms_box.jsonl`，最多 100 条，自动清理旧记录）。
   - 网页查看短信、自动提取验证码、一键复制、发送短信、清空记录。
   - 支持长短信自动拆分（`sms.autoLong(true)`）。

3. **四种通知渠道**
   - **Bark（iPhone）**
   - **飞书群机器人 Webhook**
   - **钉钉群机器人 Webhook**
   - **Telegram Bot**
   - 支持“仅推送识别到验证码的短信”；设置页每个渠道可单独启用并点击“测试”。

4. **状态面板与设备管理**
   - 4G 注册状态、CSQ / RSRP / RSSI / SNR、SIM 识别、ICCID / 号码尾号、USB IP、运行时间、短信数量。
   - 网页保存通知配置（模组 `fskv` 持久化）。
   - 网页一键重启模块。

---

<a id="hardware"></a>
## 📱 硬件与底层固件

| 项目 | 说明 |
| :--- | :--- |
| 硬件 | 合宙 **Air780EPM**（移芯 EC718PM，4MB Flash / 4MB RAM，USB 上网 + 外接天线） |
| 底层固件 | 官方 LuatOS **V2058 103**（目录标识 `LuatOS-SoC_V2058_Air780EPM`） |
| 运行方式 | 纯 LuatOS 脚本，Web 页面与 HTTP API 全部在模组内部 |
| 重要提醒 | 必须使用 **103** 这类包含 `sms` / `httpsrv` / `netdrv` 的固件；**不要刷 109**（纯随身 WiFi 固件，已移除短信功能） |

> 本仓库不附带合宙官方底层二进制。请从 [LuatOS Air780EPM 固件下载页](https://docs.openluat.com/air780epm/luatos/firmware/version/) 获取 `LuatOS-SoC_V2058_Air780EPM_103.soc` 或同版本 103 `.soc` 文件。

---

<a id="quickstart"></a>
## 🚀 3 步快速上手

### 第 1 步：准备固件与脚本

使用官方 **Luatools**：

1. 新建工程，选择底层固件：`LuatOS-SoC_V2058_Air780EPM_103.soc`（或同版本 103 `.soc`）。
2. 把本仓库 `src/` 下的 5 个 Lua 文件加入脚本：
   - `main.lua`
   - `web_server.lua`
   - `sms_store.lua`
   - `net_info.lua`
   - `web_ui.lua`（由 `web/index.html` 生成，已预生成放入 `src/`）
3. 烧录到底层 + 脚本。

> 高级用户也可以直接使用 `firmware/script.bin`（SHA-256 见 `firmware/manifest.json`）配合自定义烧录流程写到 `0x279000`，但推荐普通用户直接使用 Luatools 导入 `src/` 脚本。
>
> 需要修改网页时：编辑 `web/index.html`，然后运行 `python tools/build_firmware.py` 重新生成 `build/script.bin` 和 `build/lua/web_ui.lua`（依赖：`pip install lupa`）。

### 第 2 步：插卡并连接电脑

1. 插入可用的 **Nano SIM 卡**（开通 4G 数据和短信功能）并接好天线。
2. 用**可传数据的 Type-C 数据线**连接电脑 USB。
3. 等 Windows 出现 `Remote NDIS based Internet Sharing Device`，电脑网卡通常自动获得 `192.168.10.2/24`。

### 第 3 步：浏览器打开管理页

```text
http://192.168.10.1
```

无需安装任何 PC 客户端或启动脚本。

---

<a id="channels"></a>
## 📢 通知渠道配置

进入网页 **“推送与设备”** 页，填写后先 **保存设置**，再点击对应渠道的 **测试** 按钮（测试为异步发送并自动返回结果）。

### Bark
- 填写 Bark App 的完整推送地址，例如：`https://api.day.app/你的Key/`
- 通知标题：`WebGate 验证码 xxxx` 或 `WebGate 短信通知`

### 飞书群机器人
- 群设置 → 群机器人 → 添加自定义机器人 → 复制 Webhook URL。
- 安全设置建议选 **关键词**，关键词填 `WebGate`。
- 当前发送 `msg_type=text` 纯文本，**暂不支持加签校验**。

### 钉钉群机器人
- 群设置 → 机器人 → 添加自定义机器人 → 复制 Webhook URL。
- 安全设置建议选 **关键词**，关键词填 `WebGate`。
- 当前发送 `msgtype=text`，**暂不支持加签校验**。

### Telegram Bot
- 通过 `@BotFather` 创建 Bot 获取 Token。
- 将 Bot 拉入目标会话并获取 Chat ID（可用 `@userinfobot` 等）。
- 默认 API：`https://api.telegram.org`；如直连困难，可改为自己的反向代理地址（必须以 `http://` 或 `https://` 开头）。
- 请求路径：`{API 地址}/bot{Token}/sendMessage`。

> 多个渠道按 Bark → 飞书 → 钉钉 → Telegram 顺序依次发送，单个渠道失败不会阻塞后续渠道。

---

<a id="docs"></a>
## 📖 进阶文档

| 文档 | 内容 |
| :--- | :--- |
| [docs/FLASHING.md](docs/FLASHING.md) | 刷机流程、底层选择、保护区域说明、恢复与救砖注意事项 |
| [docs/API.md](docs/API.md) | 本地 HTTP 接口列表与请求/响应示例 |
| [docs/ROADMAP.md](docs/ROADMAP.md) | 同类项目需求调研、功能可行性分析与后续路线图 |
| [docs/VERIFICATION.md](docs/VERIFICATION.md) | 已完成实机验证项与受环境限制未验证项 |

---

<a id="pitfalls"></a>
## ⚠️ 注意事项

1. **4G 未注册时不能收发短信或外发通知**
   - 本地网页、状态面板、设置保存不依赖 SIM；但短信收发和推送依赖有效 SIM 卡且 4G 注册成功。
2. **WebHook 凭据以明文保存在模组 `fskv` 中**
   - 请勿把设备或配置备份交给不可信的人；不要在公网暴露 `http://192.168.10.1`。
   - 当前版本管理页**无登录认证**，依赖 USB 直连的物理隔离；后续路线图已列出登录保护。
3. **飞书 / 钉钉加签校验暂不支持**
   - 请使用“关键词”安全设置并填入 `WebGate`。
4. **本仓库不包含任何厂商烧录工具或设备校准数据**
   - 请使用官方 Luatools；刷机时不要整片擦除，不要覆盖 `0x3F2000..0x400000` 校准/平台区域。
5. **Air780EPM 定位是“短信 + USB 数据”**
   - 不支持电话振铃/语音提醒（缺少 `cc`/audio 库与硬件能力），不支持 WiFi 热点（无 WiFi 射频硬件）。

---

## 📊 需求调研与可行性概览

基于 CellHive、Air780EPV SMS Forwarder、Air780ehvForwarder、air780-sms-gateway 等项目与 LuatOS 103 固件库能力的调研（详见 [docs/ROADMAP.md](docs/ROADMAP.md)）：

| 需求 | 需求热度 | Air780EPM 可行性 | 当前状态 |
| :--- | :---: | :---: | :--- |
| 短信收发 / 本地存储 / 验证码提取 | 高 | ✅ 已实现 | v1.1.0 |
| Bark / 飞书 / 钉钉 / Telegram | 高 | ✅ 已实现 | v1.1.0 |
| 仅验证码推送、渠道测试 | 高 | ✅ 已实现 | v1.1.0 |
| NTP 时间同步（修正设备时间） | 高 | ✅ 易 | 计划中 |
| 推送失败持久化队列 / 重试 | 高 | ✅ 易 | 计划中 |
| 管理页登录保护 | 中高 | ✅ 易 | 计划中 |
| 企业微信 / 通用 Webhook / PushPlus | 高 | ✅ 易 | 计划中 |
| 飞书 / 钉钉加签 | 中 | ✅ 中 | 计划中 |
| 短信规则引擎（按关键词/来源分流） | 中 | ✅ 中 | 计划中 |
| MQTT / WebSocket 远程控制 | 中 | ✅ 中 | 可选 |
| 电话/振铃提醒 | 中 | ❌ 不支持（无 `cc`/audio） | 不可行 |
| WiFi 热点 | 低 | ❌ 不支持（无 WiFi 硬件） | 不可行 |

> 当前版本核心功能已在真机验证通过。其余新增项在缺少有效 4G SIM 注册的情况下无法完整做端到端验证，因此首个公开版本先保持稳定，后续按路线图迭代。

---

## 📄 开源协议

本项目遵循 [MIT License](LICENSE)。欢迎 Issue / PR。

---

<details>
<summary><b>📖 English Abstract</b></summary>

> **WebGate** is a self-contained LuatOS firmware for the **Air780EPM (EC718PM)** USB 4G dongle. Plug it into a PC, open `http://192.168.10.1` over USB RNDIS, and manage SMS and notifications from a built-in web UI without installing any desktop software. It stores incoming SMS on-device, extracts OTP codes, and forwards messages to **Bark, Feishu, DingTalk, and Telegram**. Built on official LuatOS V2058 103 (`LuatOS-SoC_V2058_Air780EPM`), MIT licensed.

</details>
