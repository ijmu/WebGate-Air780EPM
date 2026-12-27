# 本地 HTTP API

基础地址：`http://192.168.10.1`

- 所有 JSON 接口返回 `Content-Type: application/json; charset=utf-8`。
- 成功响应一般包含 `"ok": true`；失败包含 `"ok": false, "error": "..."`。
- 当前版本没有登录认证，接口仅在 USB RNDIS 本地链路可达；请勿将设备网卡桥接到公网。

## 1. 管理页面

### `GET /` 或 `GET /index.html`

返回内置的 WebGate 单页管理界面（HTML）。

## 2. 设备状态

### `GET /api/status`

响应示例：

```json
{
  "ok": true,
  "data": {
    "model": "Air780EPM",
    "firmware": "LuatOS-SoC_V2058_Air780EPM",
    "project": "WebGate",
    "app_version": "1.1.0",
    "registered": false,
    "registration": 0,
    "registration_text": "未注册",
    "sim_ready": true,
    "csq": 0,
    "rssi": 0,
    "rsrp": 0,
    "snr": 0,
    "iccid_tail": "",
    "number_tail": "",
    "usb_ip": "192.168.10.1",
    "sms_count": 0,
    "uptime_seconds": 123
  }
}
```

## 3. 短信接口

### `GET /api/sms/list?limit=50`

返回最近短信，最新在前。`limit` 取值 1..100。

```json
{
  "ok": true,
  "data": {
    "count": 2,
    "items": [
      {
        "from": "10086",
        "content": "您的验证码为 123456，5 分钟内有效。",
        "otp": "123456",
        "time": 1790000000
      }
    ]
  }
}
```

无记录时 `items` 可能编码为 `{}`（服务器无数据），前端已兼容。

### `POST /api/sms/send`

请求：

```json
{"to": "10086", "text": "查询余额"}
```

限制：

- 号码长度 3..24，只允许可选 `+`、数字与 `-`；
- 短信内容 1..400 字节（超出请使用长短信，当前接口限制 400 字节）。

响应：

```json
{"ok": true, "message": "已提交发送"}
```

### `POST /api/sms/clear`

清空模块内的短信记录（`/sms_box.jsonl`）。

```json
{"ok": true, "message": "短信记录已清空"}
```

## 4. 通知配置

### `GET /api/settings`

读取保存在 `fskv` 键 `web_cfg` 中的配置：

```json
{
  "ok": true,
  "data": {
    "bark_enabled": false,
    "bark_url": "",
    "feishu_enabled": false,
    "feishu_url": "",
    "dingtalk_enabled": false,
    "dingtalk_url": "",
    "tg_enabled": false,
    "tg_token": "",
    "tg_chat_id": "",
    "tg_api_base": "https://api.telegram.org",
    "push_otp_only": false
  }
}
```

### `POST /api/settings`

提交任意需要修改的字段（未提交字段保持原值）。启用渠道时必须提供对应地址/Token。

字段规则：

- `bark_url`、`feishu_url`、`dingtalk_url`、`tg_api_base` 必须以 `http://` 或 `https://` 开头；
- Telegram Token/Chat ID 不能包含空白字符；
- 所有字符串会去除首尾空白。

成功响应返回保存后的完整配置。

## 5. 通知渠道测试

### `POST /api/notify/test`

请求：

```json
{"channel": "bark"}
```

`channel` 可选：`bark`、`feishu`、`dingtalk`、`telegram`。

渠道未启用时返回 400：

```json
{"ok": false, "error": "该渠道未启用或缺少配置，请先保存设置"}
```

已启用时返回异步任务：

```json
{
  "ok": true,
  "pending": true,
  "id": "1790000123-1",
  "message": "测试消息已发起"
}
```

### `GET /api/notify/test/result?id=<id>`

轮询测试结果：

```json
{
  "ok": true,
  "data": {
    "done": true,
    "success": false,
    "channel": "bark",
    "message": "测试发送失败：HTTP -8"
  }
}
```

`HTTP -8` 属于底层连接/DNS 类错误，常见原因是 4G 未注册或没有数据网络。

## 6. 重启设备

### `POST /api/reboot`

```json
{"ok": true, "message": "模块即将重启"}
```

500ms 后执行 `rtos.reboot()`，约数秒后页面恢复。

## 7. 渠道请求格式

### Bark

```http
POST <bark_url>
Content-Type: application/json

{
  "title": "WebGate 验证码 123456",
  "body": "短信内容...",
  "group": "WebGate",
  "level": "timeSensitive"
}
```

无验证码时标题为 `WebGate 短信通知`，`level` 为 `active`。

### 飞书

```json
{
  "msg_type": "text",
  "content": {"text": "WebGate 短信通知\n发件人：...\n时间：...\n内容：..."}
}
```

### 钉钉

```json
{
  "msgtype": "text",
  "text": {"content": "WebGate 短信通知\n发件人：...\n时间：...\n内容：..."}
}
```

### Telegram

```http
POST <tg_api_base>/bot<tg_token>/sendMessage
Content-Type: application/json

{
  "chat_id": "<tg_chat_id>",
  "text": "WebGate 短信通知\n...",
  "disable_web_page_preview": true
}
```

飞书/钉钉/Telegram 的 HTTP 200 业务错误码（如 `code != 0`、`errcode != 0`、`ok == false`）会被识别为失败。
