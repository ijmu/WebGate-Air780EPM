local M = {}

local ui = require "web_ui"
local UI_HTML = (type(ui) == "table" and ui.HTML) or ui
local sms_store = require "sms_store"
local net_info = require "net_info"

local JSON_HEAD = {
    ["Content-Type"] = "application/json; charset=utf-8",
    ["Cache-Control"] = "no-store, no-cache"
}
local HTML_HEAD = {
    ["Content-Type"] = "text/html; charset=utf-8",
    ["Cache-Control"] = "no-store, no-cache"
}

local function json_reply(code, obj)
    local ok, body = pcall(json.encode, obj)
    if not ok then
        return 500, JSON_HEAD, '{"ok":false,"error":"json encode failed"}'
    end
    return code, JSON_HEAD, body
end

local function decode_body(body)
    if type(body) ~= "string" or #body == 0 then return nil end
    local ok, obj = pcall(json.decode, body)
    if ok and type(obj) == "table" then return obj end
    return nil
end

local function route(method, uri, body)
    local path = uri:match("^([^?]*)") or uri or "/"

    if method == "GET" and (path == "/" or path == "/index.html") then
        return 200, HTML_HEAD, UI_HTML
    end

    if method == "GET" and path == "/api/status" then
        local st = net_info.status()
        st.sms_count = sms_store.count()
        st.project = PROJECT or "WebGate"
        st.app_version = VERSION or "dev"
        return json_reply(200, { ok = true, data = st })
    end

    if method == "GET" and path == "/api/sms/list" then
        local limit = tonumber(uri:match("[?&]limit=(%d+)") or "") or 50
        local items = sms_store.list(limit)
        return json_reply(200, { ok = true, data = { items = items, count = sms_store.count() } })
    end

    if method == "POST" and path == "/api/sms/send" then
        local data = decode_body(body)
        if not data then return json_reply(400, { ok = false, error = "请求 JSON 格式错误" }) end
        local ok, msg = sms_store.send(data.to, data.text)
        if not ok then return json_reply(400, { ok = false, error = msg }) end
        return json_reply(200, { ok = true, message = msg })
    end

    if method == "POST" and path == "/api/sms/clear" then
        sms_store.clear()
        return json_reply(200, { ok = true, message = "短信记录已清空" })
    end

    if method == "GET" and path == "/api/settings" then
        return json_reply(200, { ok = true, data = sms_store.get_config() })
    end

    if method == "POST" and path == "/api/notify/test" then
        local data = decode_body(body)
        if not data then return json_reply(400, { ok = false, error = "请求 JSON 格式错误" }) end
        local ok, id_or_msg = sms_store.start_test(data.channel)
        if not ok then return json_reply(400, { ok = false, error = id_or_msg }) end
        return json_reply(200, { ok = true, pending = true, id = id_or_msg, message = "测试消息已发起" })
    end

    if method == "GET" and path == "/api/notify/test/result" then
        local id = uri:match("[?&]id=([^&]+)") or ""
        local job = sms_store.test_result(id)
        if not job then return json_reply(404, { ok = false, error = "测试任务不存在或已过期" }) end
        return json_reply(200, { ok = true, data = job })
    end

    if method == "POST" and path == "/api/settings" then
        local data = decode_body(body)
        if not data then return json_reply(400, { ok = false, error = "请求 JSON 格式错误" }) end
        local ok, msg = sms_store.set_config(data)
        if not ok then return json_reply(400, { ok = false, error = msg }) end
        return json_reply(200, { ok = true, message = msg, data = sms_store.get_config() })
    end

    if method == "POST" and path == "/api/reboot" then
        sys.timerStart(function()
            log.warn("web", "Reboot requested from web admin")
            rtos.reboot()
        end, 500)
        return json_reply(200, { ok = true, message = "模块即将重启" })
    end

    if path:match("^/api/") then
        return json_reply(404, { ok = false, error = "接口不存在" })
    end
    return 404, { ["Content-Type"] = "text/plain; charset=utf-8" }, "Not Found"
end

function M.handle(fd, method, uri, headers, body)
    method = tostring(method or "GET"):upper()
    local ok, code, hdr, out = xpcall(function()
        return route(method, uri, body)
    end, function(err)
        return tostring(err)
    end)
    if not ok then
        log.error("web", "Request failed", method, uri, code)
        return json_reply(500, { ok = false, error = "内部错误，请查看设备日志" })
    end
    log.info("web", method, uri, code, out and #out or 0)
    return code, hdr, out
end

function M.start()
    sys.taskInit(function()
        sys.wait(1000)
        local adapter = socket and (socket.LWIP_ANY or socket.LWIP_USB)
        if not adapter then
            log.error("web", "No usable network adapter")
            return
        end
        -- LWIP_ANY binds 0.0.0.0, so the USB RNDIS side is reachable even
        -- though the SDK manages the USB netif outside LuatOS netdrv.
        local ok, ret = pcall(httpsrv.start, 80, M.handle, adapter)
        if ok and ret then
            log.info("web", "HTTP server listening on port 80")
        else
            log.error("web", "HTTP server start failed", ok, ret)
        end
    end)
end

return M
