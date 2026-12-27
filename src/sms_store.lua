local M = {}

local BOX_FILE = "/sms_box.jsonl"
local MAX_RECORDS = 100
local PRUNE_COUNT = 20
local current_count = 0

local cfg = {
    bark_enabled = false,
    bark_url = "",
    feishu_enabled = false,
    feishu_url = "",
    dingtalk_enabled = false,
    dingtalk_url = "",
    tg_enabled = false,
    tg_token = "",
    tg_chat_id = "",
    tg_api_base = "https://api.telegram.org",
    push_otp_only = false
}

local function trim(v)
    if type(v) ~= "string" then return "" end
    return (v:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function truthy(v)
    return v == true or v == "true" or v == 1 or v == "1"
end

local function valid_url(url)
    return url:match("^https://") ~= nil or url:match("^http://") ~= nil
end

local function scan_records()
    local f = io.open(BOX_FILE, "r")
    if not f then
        current_count = 0
        return 0
    end
    local n = 0
    for _ in f:lines() do n = n + 1 end
    f:close()
    current_count = n
    return n
end

local function prune_old()
    local f = io.open(BOX_FILE, "r")
    if not f then
        current_count = 0
        return
    end
    local lines = {}
    for line in f:lines() do
        if line and #line > 2 then table.insert(lines, line) end
    end
    f:close()
    local drop = math.min(#lines, PRUNE_COUNT)
    for _ = 1, drop do table.remove(lines, 1) end
    local fw = io.open(BOX_FILE, "w")
    if fw then
        for _, line in ipairs(lines) do fw:write(line .. "\n") end
        fw:close()
    end
    current_count = #lines
    lines = nil
    collectgarbage("collect")
end

local function extract_otp(content, from)
    if type(content) ~= "string" or #content < 4 then return "" end
    local keywords = { "验证码", "校验码", "动态码", "动态密码", "授权码", "确认码", "激活码", "安全码", "取件码", "code", "Code", "CODE", "OTP" }
    for _, kw in ipairs(keywords) do
        local pos = 1
        while true do
            local s, e = content:find(kw, pos, true)
            if not s then break end
            local window = content:sub(e + 1, math.min(#content, e + 36))
            local gap, code = window:match("^(%D-)(%d%d%d%d%d?%d?%d?%d?)")
            if code and #gap <= 16 and code ~= from then
                if not (code:sub(1, 3) == "202" or code:sub(1, 3) == "203") then
                    return code
                end
            end
            pos = e + 1
        end
    end
    local code = content:match("【(%d%d%d%d%d?%d?%d?%d?)】") or content:match("[(（](%d%d%d%d%d?%d?%d?%d?)[)）]")
    return code or ""
end

local function append_record(from, content)
    if current_count >= MAX_RECORDS then prune_old() end
    local rec = {
        from = tostring(from or ""),
        content = tostring(content or ""),
        otp = extract_otp(content, from),
        time = os.time()
    }
    local ok, line = pcall(json.encode, rec)
    if not ok or type(line) ~= "string" then return nil end
    local f = io.open(BOX_FILE, "a+")
    if not f then return nil end
    f:write(line .. "\n")
    f:close()
    current_count = current_count + 1
    return rec
end

-- Returns true, http_code, response_body or false, error_text.
local function http_post(url, headers, payload, timeout)
    local ok, code, _, body = pcall(function()
        local co = http.request("POST", url, headers, payload, { timeout = timeout or 10000 })
        if not co then error("http.request returned nil") end
        if type(co) == "table" and co.wait then
            return co.wait()
        end
        return co, nil, nil
    end)
    if not ok then
        return false, tostring(code)
    end
    local n = tonumber(code) or 0
    if n < 200 or n >= 300 then
        local snippet = type(body) == "string" and body:sub(1, 160) or ""
        return false, "HTTP " .. tostring(code) .. (snippet ~= "" and (" " .. snippet) or ""), body
    end
    return true, tostring(code), body
end

-- Feishu/DingTalk return business errors in JSON even with HTTP 200.
local function check_bot_body(body, label)
    if type(body) ~= "string" then return true end
    local ok, obj = pcall(json.decode, body)
    if not ok or type(obj) ~= "table" then return true end
    if obj.code ~= nil and tonumber(obj.code) ~= 0 then
        return false, label .. " 返回错误 " .. tostring(obj.code) .. "：" .. tostring(obj.msg or "")
    end
    if obj.errcode ~= nil and tonumber(obj.errcode) ~= 0 then
        return false, label .. " 返回错误 " .. tostring(obj.errcode) .. "：" .. tostring(obj.errmsg or "")
    end
    if obj.StatusCode ~= nil and tonumber(obj.StatusCode) ~= 0 then
        return false, label .. " 返回错误 " .. tostring(obj.StatusCode) .. "：" .. tostring(obj.StatusMessage or "")
    end
    if obj.ok == false then
        return false, label .. " 返回失败：" .. tostring(obj.description or obj.error_code or "unknown")
    end
    return true
end

local function rec_from_label(rec)
    local f = trim(rec.from or "")
    if f == "" then return "未知号码" end
    return f
end

local function rec_title(rec)
    if rec.otp and #rec.otp > 0 then
        return "WebGate 验证码 " .. rec.otp
    end
    return "WebGate 短信通知"
end

local function rec_text(rec)
    return table.concat({
        rec_title(rec),
        "发件人：" .. rec_from_label(rec),
        "时间：" .. os.date("%Y-%m-%d %H:%M:%S", rec.time or os.time()),
        "内容：" .. tostring(rec.content or "")
    }, "\n")
end

local function channel_enabled(channel)
    if channel == "bark" then return cfg.bark_enabled and #cfg.bark_url > 0 end
    if channel == "feishu" then return cfg.feishu_enabled and #cfg.feishu_url > 0 end
    if channel == "dingtalk" then return cfg.dingtalk_enabled and #cfg.dingtalk_url > 0 end
    if channel == "telegram" then return cfg.tg_enabled and #cfg.tg_token > 0 and #cfg.tg_chat_id > 0 end
    return false
end

local function send_bark(rec)
    if not channel_enabled("bark") then return false, "未启用" end
    local payload = json.encode({
        title = rec_title(rec),
        body = tostring(rec.content or ""),
        group = "WebGate",
        level = (rec.otp and #rec.otp > 0) and "timeSensitive" or "active"
    })
    local ok, detail, body = http_post(cfg.bark_url, {
        ["Content-Type"] = "application/json"
    }, payload, 10000)
    if not ok then return false, detail end
    return true, "HTTP " .. tostring(detail)
end

local function send_feishu(rec)
    if not channel_enabled("feishu") then return false, "未启用" end
    local payload = json.encode({
        msg_type = "text",
        content = { text = rec_text(rec) }
    })
    local ok, detail, body = http_post(cfg.feishu_url, {
        ["Content-Type"] = "application/json"
    }, payload, 10000)
    if not ok then return false, detail end
    local bok, berr = check_bot_body(body, "飞书")
    if not bok then return false, berr end
    return true, "HTTP " .. tostring(detail)
end

local function send_dingtalk(rec)
    if not channel_enabled("dingtalk") then return false, "未启用" end
    local payload = json.encode({
        msgtype = "text",
        text = { content = rec_text(rec) }
    })
    local ok, detail, body = http_post(cfg.dingtalk_url, {
        ["Content-Type"] = "application/json"
    }, payload, 10000)
    if not ok then return false, detail end
    local bok, berr = check_bot_body(body, "钉钉")
    if not bok then return false, berr end
    return true, "HTTP " .. tostring(detail)
end

local function send_telegram(rec)
    if not channel_enabled("telegram") then return false, "未启用" end
    local base = trim(cfg.tg_api_base or "")
    if #base == 0 then base = "https://api.telegram.org" end
    base = base:gsub("/+$", "")
    local url = base .. "/bot" .. cfg.tg_token .. "/sendMessage"
    local payload = json.encode({
        chat_id = cfg.tg_chat_id,
        text = rec_text(rec),
        disable_web_page_preview = true
    })
    local ok, detail, body = http_post(url, {
        ["Content-Type"] = "application/json"
    }, payload, 10000)
    if not ok then return false, detail end
    local bok, berr = check_bot_body(body, "Telegram")
    if not bok then return false, berr end
    return true, "HTTP " .. tostring(detail)
end

local senders = {
    bark = send_bark,
    feishu = send_feishu,
    dingtalk = send_dingtalk,
    telegram = send_telegram
}

local function send_channel(channel, rec)
    local fn = senders[channel]
    if not fn then return false, "未知通知渠道" end
    local pok, ok, detail = pcall(fn, rec)
    if not pok then return false, "发送异常：" .. tostring(ok) end
    return ok, detail
end

local function push_all(rec)
    if cfg.push_otp_only and (not rec.otp or #rec.otp == 0) then return end
    local order = { "bark", "feishu", "dingtalk", "telegram" }
    local enabled = {}
    for _, name in ipairs(order) do
        if channel_enabled(name) then table.insert(enabled, name) end
    end
    if #enabled == 0 then return end
    sys.taskInit(function()
        sys.wait(800)
        for _, name in ipairs(enabled) do
            local ok, detail = send_channel(name, rec)
            log.info("notify", name, ok and "ok" or "fail", detail or "")
        end
    end)
end

local function load_cfg()
    local ok, stored = pcall(fskv.get, "web_cfg")
    if ok and type(stored) == "table" then
        cfg.bark_enabled = stored.bark_enabled == true
        cfg.bark_url = trim(stored.bark_url or "")
        cfg.feishu_enabled = stored.feishu_enabled == true
        cfg.feishu_url = trim(stored.feishu_url or "")
        cfg.dingtalk_enabled = stored.dingtalk_enabled == true
        cfg.dingtalk_url = trim(stored.dingtalk_url or "")
        cfg.tg_enabled = stored.tg_enabled == true
        cfg.tg_token = trim(stored.tg_token or "")
        cfg.tg_chat_id = trim(stored.tg_chat_id or "")
        cfg.tg_api_base = trim(stored.tg_api_base or "")
        if #cfg.tg_api_base == 0 then cfg.tg_api_base = "https://api.telegram.org" end
        cfg.push_otp_only = stored.push_otp_only == true
    end
end

function M.init()
    scan_records()
    load_cfg()
    if sms and sms.autoLong then
        pcall(sms.autoLong, true)
    end
    sys.subscribe("SMS_INC", function(from, content)
        local rec = append_record(from, content)
        if not rec then
            log.error("sms", "Failed to store incoming SMS")
            return
        end
        log.info("sms", "Incoming SMS stored; otp:", #rec.otp > 0)
        push_all(rec)
    end)
    log.info("sms", "WebGate SMS storage ready; existing:", current_count)
end

function M.send(to, text)
    to = trim(tostring(to or ""))
    text = tostring(text or "")
    if #to < 3 or #to > 24 or not to:match("^%+?%d[%d%-]*$") then
        return false, "手机号码格式不正确"
    end
    if #text < 1 or #text > 400 then
        return false, "短信内容长度需为 1 到 400 字节"
    end
    local ok, ret = pcall(sms.send, to, text)
    log.info("sms", "Send request", ok, ret)
    if ok and ret then
        return true, "已提交发送"
    end
    return false, "模块拒绝了发送请求"
end

function M.list(limit)
    limit = tonumber(limit) or 50
    if limit < 1 then limit = 1 end
    if limit > 100 then limit = 100 end
    local f = io.open(BOX_FILE, "r")
    if not f then return {} end
    local rows = {}
    for line in f:lines() do
        if line and #line > 2 then table.insert(rows, line) end
    end
    f:close()
    local out = {}
    local first = math.max(1, #rows - limit + 1)
    for i = #rows, first, -1 do
        local ok, obj = pcall(json.decode, rows[i])
        if ok and type(obj) == "table" then table.insert(out, obj) end
    end
    rows = nil
    return out
end

function M.count()
    return current_count
end

function M.clear()
    os.remove(BOX_FILE)
    current_count = 0
    collectgarbage("collect")
    return true
end

function M.get_config()
    return {
        bark_enabled = cfg.bark_enabled,
        bark_url = cfg.bark_url,
        feishu_enabled = cfg.feishu_enabled,
        feishu_url = cfg.feishu_url,
        dingtalk_enabled = cfg.dingtalk_enabled,
        dingtalk_url = cfg.dingtalk_url,
        tg_enabled = cfg.tg_enabled,
        tg_token = cfg.tg_token,
        tg_chat_id = cfg.tg_chat_id,
        tg_api_base = cfg.tg_api_base,
        push_otp_only = cfg.push_otp_only
    }
end

local function pick_bool(input, key, old)
    if input[key] == nil then return old end
    return truthy(input[key])
end

local function pick_str(input, key, old, label, maxlen)
    if input[key] == nil then return old, nil end
    local v = trim(tostring(input[key]))
    if #v > maxlen then return nil, label .. "过长" end
    return v, nil
end

function M.set_config(input)
    if type(input) ~= "table" then return false, "参数格式错误" end
    local new = {}
    local err
    new.bark_enabled = pick_bool(input, "bark_enabled", cfg.bark_enabled)
    new.bark_url, err = pick_str(input, "bark_url", cfg.bark_url, "Bark 地址", 600)
    if err then return false, err end
    if #new.bark_url > 0 and not valid_url(new.bark_url) then
        return false, "Bark 地址必须以 http:// 或 https:// 开头"
    end
    if new.bark_enabled and #new.bark_url == 0 then
        return false, "启用 Bark 推送前请填写 Bark 地址"
    end

    new.feishu_enabled = pick_bool(input, "feishu_enabled", cfg.feishu_enabled)
    new.feishu_url, err = pick_str(input, "feishu_url", cfg.feishu_url, "飞书 Webhook 地址", 600)
    if err then return false, err end
    if #new.feishu_url > 0 and not valid_url(new.feishu_url) then
        return false, "飞书 Webhook 地址必须以 http:// 或 https:// 开头"
    end
    if new.feishu_enabled and #new.feishu_url == 0 then
        return false, "启用飞书通知前请填写 Webhook 地址"
    end

    new.dingtalk_enabled = pick_bool(input, "dingtalk_enabled", cfg.dingtalk_enabled)
    new.dingtalk_url, err = pick_str(input, "dingtalk_url", cfg.dingtalk_url, "钉钉 Webhook 地址", 600)
    if err then return false, err end
    if #new.dingtalk_url > 0 and not valid_url(new.dingtalk_url) then
        return false, "钉钉 Webhook 地址必须以 http:// 或 https:// 开头"
    end
    if new.dingtalk_enabled and #new.dingtalk_url == 0 then
        return false, "启用钉钉通知前请填写 Webhook 地址"
    end

    new.tg_enabled = pick_bool(input, "tg_enabled", cfg.tg_enabled)
    new.tg_token, err = pick_str(input, "tg_token", cfg.tg_token, "Telegram Bot Token", 200)
    if err then return false, err end
    new.tg_chat_id, err = pick_str(input, "tg_chat_id", cfg.tg_chat_id, "Telegram Chat ID", 64)
    if err then return false, err end
    new.tg_api_base, err = pick_str(input, "tg_api_base", cfg.tg_api_base, "Telegram API 地址", 300)
    if err then return false, err end
    if #new.tg_api_base == 0 then new.tg_api_base = "https://api.telegram.org" end
    if not valid_url(new.tg_api_base) then
        return false, "Telegram API 地址必须以 http:// 或 https:// 开头"
    end
    if new.tg_token:find("%s") then return false, "Telegram Bot Token 不能包含空白字符" end
    if new.tg_chat_id:find("%s") then return false, "Telegram Chat ID 不能包含空白字符" end
    if new.tg_enabled then
        if #new.tg_token == 0 then return false, "启用 Telegram 前请填写 Bot Token" end
        if #new.tg_chat_id == 0 then return false, "启用 Telegram 前请填写 Chat ID" end
    end

    new.push_otp_only = pick_bool(input, "push_otp_only", cfg.push_otp_only)
    local ok = pcall(fskv.set, "web_cfg", new)
    if not ok then return false, "配置保存失败" end
    cfg = new
    return true, "设置已保存"
end

local test_jobs = {}
local test_job_order = {}
local test_seq = 0

function M.start_test(channel)
    channel = tostring(channel or "")
    if not senders[channel] then return false, "未知通知渠道" end
    if not channel_enabled(channel) then
        return false, "该渠道未启用或缺少配置，请先保存设置"
    end
    test_seq = test_seq + 1
    local id = tostring(os.time()) .. "-" .. tostring(test_seq)
    local job = { done = false, channel = channel }
    test_jobs[id] = job
    table.insert(test_job_order, id)
    while #test_job_order > 8 do
        local old = table.remove(test_job_order, 1)
        test_jobs[old] = nil
    end
    sys.taskInit(function()
        local rec = {
            from = "WebGate 自检",
            content = "这是一条 WebGate 通知渠道测试消息。",
            otp = "",
            time = os.time()
        }
        local ok, detail = send_channel(channel, rec)
        if ok then
            job.message = "测试发送成功（" .. tostring(detail) .. "）"
        else
            job.message = "测试发送失败：" .. tostring(detail)
        end
        log.info("notify", "test", channel, ok and "ok" or "fail", detail or "")
        job.success = ok and true or false
        job.done = true
    end)
    return true, id
end

function M.test_result(id)
    id = tostring(id or "")
    local job = test_jobs[id]
    if not job then return nil end
    return {
        done = job.done,
        success = job.success,
        message = job.message,
        channel = job.channel
    }
end

return M
