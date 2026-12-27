# 刷机与恢复说明

## 1. 底层固件选择

Air780EPM（EC718PM）必须使用带 `sms` / `httpsrv` / `netdrv` 的固件，推荐：

- 官方 **LuatOS V2058 103**：目录标识 `LuatOS-SoC_V2058_Air780EPM`，下载页见 [LuatOS Air780EPM 版本页](https://docs.openluat.com/air780epm/luatos/firmware/version/)。
- 也可使用同系列其他 V20xx 103 版本（需确认包含 `sms`、`httpsrv`、`fskv`、`netdrv` 等库）。

> ⚠️ **不要刷 109 固件**：109 是随身 WiFi 形态固件，原厂移除了短信能力。

## 2. 使用官方 Luatools 烧录（推荐普通用户）

1. 安装合宙官方 **Luatools**。
2. 新建工程，选择底层固件 `.soc`（如 `LuatOS-SoC_V2058_Air780EPM_103.soc`）。
3. 将下列脚本加入工程（来自本仓库 `src/`）：
   - `main.lua`
   - `web_server.lua`
   - `sms_store.lua`
   - `net_info.lua`
   - `web_ui.lua`
4. 选择正确串口，勾选“添加底层和提示下载”，点击下载底层和脚本。
5. 等待烧录完成后模块自动重启。

### 仅更新脚本

如果模块已经刷好 V2058 103 底层，只需在 Luatools 中更新上述 5 个 Lua 脚本，不必重新擦除底层或用户区。

## 3. 关于 `firmware/script.bin`

仓库 `firmware/script.bin` 是编译后的 luadb 脚本镜像，大小 64 KiB，写入地址 `0x279000`，SHA-256 见 `firmware/manifest.json`。

它适用于已刷好 V2058 103 底层的高级用户或自定义烧录工具。普通用户使用 Luatools 导入 `src/` 脚本更直观，也能直接修改网页或 Lua 后重新烧录。

重新构建 `script.bin`：

```bash
pip install lupa
python tools/build_firmware.py
```

生成：

- `build/script.bin`
- `build/manifest.json`
- `build/lua/web_ui.lua`

脚本区上限 384 KiB；当前镜像约 64 KiB。

## 4. 校准/平台保护区域（重要）

EC718 平台有一块受保护的校准与设备身份区域：

| 项目 | 值 |
| :--- | :--- |
| 保护区范围 | `0x3F2000 .. 0x400000` |
| 长度 | `0xE000`（57,344 字节） |
| 内容 | RF 校准、IMEI/SN 等不可逆设备数据 |

**刷机时严禁整片擦除，严禁写入或擦除该区域。**

本项目的自定义烧录流程只操作用户/脚本分区：

- `script`：`0x279000`，长度 `0x60000`
- `script_ota`：`0x2D9000`，长度 `0x48000`
- `fota`：`0x321000`，长度 `0x96000`
- `lfs`：`0x3B7000`，长度 `0x2A000`
- `fdb`：`0x3E1000`，长度 `0x10000`

基础镜像写入：

- `bootloader`：`0x3000`
- `system`：`0x82000`
- `cp_system`：`0x1E000`

## 5. 从 CellHive 或其他固件切换过来

1. 先备份你原来的项目包或恢复包（如有）。
2. 使用官方 Luatools 或兼容 EC718M 的烧录工具，刷入 V2058 103 底层 + WebGate 脚本。
3. 若之前固件改写过用户文件系统（`lfs` / `fskv`），建议在刷机工具中擦除 `lfs` 与 `fdb` 用户分区后再写入 WebGate 脚本，避免旧配置残留。
4. 不要选择“全片擦除”或覆盖 `0x3F2000..0x400000`。

## 6. 救砖/无法进入下载模式

- 参考合宙官方文档使用 Luatools 的强制下载/救砖流程。
- 确认使用支持数据传输的 Type-C 线，并给模块接好 4G 天线（射频发射需要天线，否则可能异常重启/信号差）。
- 确认 USB 端口对应 EC718M 的下载口（通常为 BootROM 端口，VID `0x17D1`）。

## 7. 常见问题

| 现象 | 可能原因 | 处理 |
| :--- | :--- | :--- |
| 网页打不开 | RNDIS 网卡未识别/未启用，或地址不是 192.168.10.1 | 设备管理器检查 Remote NDIS 网卡；重新插拔；确认网卡 IP 为 192.168.10.x |
| 状态页“未注册 / CSQ 0” | 无 SIM 卡、卡未开通数据或天线未接好 | 插好 Nano SIM 与天线，等待 10~30 秒；检查 SIM 方向和套餐 |
| 短信收不到 | 4G 未注册或固件不是 103 | 查看状态页；确认底层为 V2058 103；确认 SIM 支持短信 |
| 通知测试返回 HTTP -8 | 蜂窝网络未注册/无数据，DNS/连接失败 | 先确认状态页已注册 4G，再点测试 |
| 飞书/钉钉返回错误码 | 安全设置启用了签名校验或关键词不匹配 | 改为“关键词”安全设置，关键词填 `WebGate` |
| 推送失败 | 4G 断开或渠道地址/Token 错误 | 查看网页测试结果与设备日志；当前版本失败后不会自动重试 |
