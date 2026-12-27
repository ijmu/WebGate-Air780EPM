# 验证记录

验证时间：2026-12-27  
硬件：合宙 Air780EPM（EC718PM）  
底层固件：LuatOS V2058 103（`LuatOS-SoC_V2058_Air780EPM`）  
脚本：WebGate v1.1.0

## 固件镜像 SHA-256

| 镜像 | 烧录地址 | SHA-256 |
| :--- | :--- | :--- |
| `ap_bootloader.bin` | `0x3000` | `00871837373099175f5e8a4b6f6508fc09066068784e517e86e61c1a8561f68e` |
| `cp-demo-flash.bin` | `0x1E000` | `ebc1231468a76eb81425efe95ae7af147013371fe73aa2d43d325bc8e7f70ae3` |
| `ap.bin` | `0x82000` | `c881b55ab0e5a8af5a7f97584806b24fbf4a40a9b33a0e6c2fc1cad2be87a28f` |
| `script.bin` | `0x279000` | `eb6fcf03bf95da07ff7760053046bba4c222712fb3b8ae22895e8d89c4c33fa3` |

## 刷写验证

- 擦除的分区：`script`、`script_ota`、`fota`、`lfs`、`fdb`；
- 擦除后逐字节回读均为 `0xFF`；
- 烧写 `bootloader + system + cp_system + flexfile2(script)` 后，逐分区回读 SHA-256 与镜像一致；
- 校准/平台区域 `0x3F2000..0x400000` 在刷写前后内容一致（未改动）；
- 最终脚本经仅脚本重刷并回读校验一致。

## 本地网页与接口验证

| 验证项 | 结果 |
| :--- | :--- |
| Windows 识别 RNDIS 网卡 | 通过（`Remote NDIS based Internet Sharing Device`，PC 获取 `192.168.10.2/24`） |
| 访问 `http://192.168.10.1/` | 通过，HTTP 200，页面约 21.2 KB，完整包含 WebGate UI |
| `/api/status` | 通过，返回 `app_version=1.1.0`、`usb_ip=192.168.10.1` |
| `/api/settings` 保存与回读 | 通过，四种渠道配置写入 `fskv` 后可正确读回 |
| 配置校验 | 通过，非法 URL、空必填项返回中文错误 |
| `/api/notify/test` 异步任务 | 通过，返回 task id，可通过 `/api/notify/test/result` 查询结果 |
| 无 4G 网络下的测试结果 | 返回 `HTTP -8` 并正确回传页面，不阻塞 Web 服务 |
| `/api/sms/clear` | 通过 |
| `/api/reboot` | 通过，重启后约 5 秒恢复 HTTP 服务 |
| `/api/sms/send` 参数校验 | 通过（空号码/空内容返回 400） |

## 受环境限制未验证

测试时 SIM 未注册 4G（`registered=false`、`csq=0`、无 ICCID），因此以下项目需要在有效 SIM 卡注册后复测：

- 真实 4G 网络注册、信号指标与数据连通；
- 真实短信接收（`SMS_INC`）与发送（含长短信）；
- Bark、飞书、钉钉、Telegram 的真实外网送达与业务错误码处理；
- `push_otp_only` 在真实短信上的过滤效果。

> 本文件不包含设备 IMEI、ICCID、校准数据或任何真实推送 Token。
