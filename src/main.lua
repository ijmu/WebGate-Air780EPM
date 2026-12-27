PROJECT = "WebGate"
VERSION = "1.1.0"

log.setLevel(2)
log.style(0)

local sms_store = require "sms_store"
local web_server = require "web_server"

if wdt then
    wdt.init(15000)
    sys.timerLoopStart(wdt.feed, 3000)
end
if errDump then pcall(errDump.config, false) end
if pm then
    pcall(pm.force, pm.NONE)
end

assert(fskv, "missing fskv")
fskv.init()
sms_store.init()

if mobile then
    -- NAT-mode RNDIS: Windows sees a USB Ethernet adapter at 192.168.10.x.
    local ok, rndis = pcall(mobile.config, mobile.CONF_USB_ETHERNET, 3)
    log.info("main", "USB RNDIS config", ok, rndis)
    pcall(mobile.config, mobile.CONF_STATICCONFIG, 1)
    pcall(mobile.config, mobile.CONF_QUALITYFIRST, 2)
    if mobile.ipv6 then pcall(mobile.ipv6, false) end
    if mobile.setAuto then pcall(mobile.setAuto, 10000, 30000, 5) end
end

sys.taskInit(function()
    if mobile then
        local ok1 = pcall(mobile.flymode, 0, true)
        sys.wait(300)
        local ok2 = pcall(mobile.flymode, 0, false)
        log.info("main", "Flymode toggle", ok1, ok2)
    end
    sys.wait(300)
    if pm then
        local ok1 = pcall(pm.power, pm.USB, false)
        sys.wait(600)
        local ok2 = pcall(pm.power, pm.USB, true)
        log.info("main", "USB power toggle", ok1, ok2)
    end
    sys.wait(5000)
    web_server.start()
end)

log.info("main", "WebGate started, Entering sys.run()")
sys.run()
