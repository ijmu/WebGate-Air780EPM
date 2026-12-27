local M = {}

local function safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
    return nil
end

local function registration_text(status)
    if status == nil then return "未知" end
    if status == 1 then return "已注册" end
    if status == 5 then return "已注册（漫游）" end
    if status == 6 then return "仅短信可用" end
    if status == 7 then return "仅短信可用（漫游）" end
    if status == 0 then return "未注册" end
    if status == 2 then return "搜索网络" end
    if status == 3 then return "注册被拒绝" end
    if status == 4 then return "未知" end
    if status == 8 then return "仅紧急服务" end
    return "状态 " .. tostring(status)
end

function M.status()
    local st = safe(mobile and mobile.status)
    local csq = safe(mobile and mobile.csq)
    local rsrp = safe(mobile and mobile.rsrp)
    local rssi = safe(mobile and mobile.rssi)
    local snr = safe(mobile and mobile.snr)
    local iccid = safe(mobile and mobile.iccid)
    local imei = safe(mobile and mobile.imei)
    local number = safe(mobile and mobile.number)
    local sim_ready = (type(iccid) == "string" and #iccid > 0) or
        (type(imei) == "string" and #imei > 0)
    local registered = (st == 1 or st == 5 or st == 6 or st == 7)
    local usb_ip = safe(socket and socket.localIP, socket and socket.LWIP_USB or nil)
    if type(usb_ip) ~= "string" or #usb_ip == 0 then
        usb_ip = "192.168.10.1"
    end
    local ticks = safe(mcu and mcu.ticks)
    local uptime = 0
    if type(ticks) == "number" and ticks >= 0 then
        uptime = math.floor(ticks / 1000)
    end

    return {
        model = safe(rtos and rtos.bsp) or "Air780EPM",
        firmware = safe(rtos and rtos.firmware) or "LuatOS",
        registered = registered,
        registration = st or 0,
        registration_text = registration_text(st),
        csq = csq or 0,
        rssi = rssi,
        rsrp = rsrp,
        snr = snr,
        sim_ready = sim_ready,
        iccid_tail = (type(iccid) == "string" and #iccid >= 4) and iccid:sub(-4) or "",
        number_tail = (type(number) == "string" and #number >= 4) and number:sub(-4) or "",
        usb_ip = (type(usb_ip) == "string") and usb_ip or "",
        uptime_seconds = uptime
    }
end

return M
