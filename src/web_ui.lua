return [==[
<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>WebGate · Air780EPM 本地管理台</title>
<style>
:root{--bg:#0b1020;--panel:#121a31;--panel2:#18223d;--line:#263553;--text:#e7eefc;--muted:#91a1bd;--accent:#55d6ff;--good:#34d399;--warn:#f59e0b;--bad:#fb7185;--radius:16px}
*{box-sizing:border-box}
html,body{margin:0;background:radial-gradient(circle at 10% -10%,#1a335b 0,transparent 42%),var(--bg);color:var(--text);font-family:system-ui,-apple-system,"Segoe UI","Microsoft YaHei",sans-serif}
body{min-height:100vh}
.wrap{max-width:1060px;margin:0 auto;padding:24px 18px 48px}
header{display:flex;align-items:center;justify-content:space-between;gap:16px;margin-bottom:22px}
.brand{display:flex;align-items:center;gap:12px}
.logo{width:44px;height:44px;border-radius:13px;display:grid;place-items:center;background:linear-gradient(135deg,#2f80ed,#55d6ff);color:#061326;font-weight:900;font-size:18px;box-shadow:0 8px 28px #2f80ed45}
h1{font-size:22px;margin:0;letter-spacing:.3px}
.sub{font-size:12px;color:var(--muted);margin-top:3px}
.pill{display:inline-flex;align-items:center;gap:7px;padding:8px 12px;border:1px solid var(--line);border-radius:999px;background:#0e162b;font-size:13px;color:var(--muted);white-space:nowrap}
.dot{width:8px;height:8px;border-radius:50%;background:var(--warn)}
.pill.ok .dot{background:var(--good);box-shadow:0 0 12px var(--good)}
.pill.bad .dot{background:var(--bad)}
.cards{display:grid;grid-template-columns:repeat(3,1fr);gap:12px;margin-bottom:20px}
.card{background:linear-gradient(180deg,var(--panel2),var(--panel));border:1px solid var(--line);border-radius:var(--radius);padding:16px}
.card .k{font-size:12px;color:var(--muted);margin-bottom:7px}
.card .v{font-size:19px;font-weight:700;word-break:break-all}
.card .small{font-size:12px;color:var(--muted);margin-top:6px}
.tabs{display:flex;gap:8px;flex-wrap:wrap;margin:22px 0 14px}
.tab{border:1px solid var(--line);background:#10182d;color:var(--muted);padding:10px 17px;border-radius:10px;cursor:pointer;font-size:14px}
.tab.active{color:#071225;background:linear-gradient(135deg,#55d6ff,#a5e7ff);border-color:transparent;font-weight:700}
.panel{background:var(--panel);border:1px solid var(--line);border-radius:var(--radius);padding:18px}
.toolbar{display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:14px}
.muted{color:var(--muted);font-size:13px}
button,.btn{border:0;border-radius:10px;padding:10px 15px;font-size:14px;font-weight:650;cursor:pointer;background:#24416e;color:#e7f3ff}
button:hover{filter:brightness(1.12)}
button:disabled{opacity:.5;cursor:not-allowed}
button.primary{background:linear-gradient(135deg,#2f80ed,#55d6ff);color:#061326}
button.danger{background:#4b1d2a;color:#ffc2cd;border:1px solid #7a3045}
button.ghost{background:#15213a;color:var(--muted);border:1px solid var(--line)}
.inbox{display:flex;flex-direction:column;gap:10px}
.msg{border:1px solid var(--line);background:var(--panel2);border-radius:13px;padding:13px 14px}
.msg .top{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:8px}
.sender{font-weight:750;color:#cfe9ff}
.time{font-size:12px;color:var(--muted)}
.msg .body{white-space:pre-wrap;word-break:break-word;line-height:1.55;font-size:14px;color:#d9e5f8}
.otp{display:inline-flex;align-items:center;gap:6px;margin-top:10px;padding:4px 9px;border-radius:999px;background:#173a33;color:#8df5d2;font-size:12px}
.empty{text-align:center;padding:46px 10px;color:var(--muted);border:1px dashed var(--line);border-radius:13px}
label.field{display:block;margin-bottom:13px}
label.field span{display:block;font-size:13px;color:var(--muted);margin-bottom:6px}
input[type=text],input[type=url],input[type=tel],textarea{width:100%;background:#0c1428;border:1px solid var(--line);border-radius:10px;padding:11px 12px;color:var(--text);font-size:14px;outline:none;font-family:inherit}
input:focus,textarea:focus{border-color:var(--accent);box-shadow:0 0 0 3px #55d6ff22}
textarea{min-height:130px;resize:vertical}
.check{display:flex;align-items:center;gap:9px;color:#d4e0f4;font-size:14px;margin-bottom:12px}
.check input{width:18px;height:18px;accent-color:#55d6ff}
.channel{border:1px solid var(--line);background:var(--panel2);border-radius:12px;padding:14px 14px 2px;margin-bottom:12px}
.ch-head{display:flex;justify-content:space-between;align-items:center;gap:10px;margin-bottom:12px;font-size:15px}
.ch-head button{padding:6px 12px;font-size:12px}
code{background:#0c1428;border:1px solid var(--line);border-radius:5px;padding:1px 5px;color:#bfe9ff}
.hint{font-size:12px;color:var(--muted);line-height:1.6;margin:10px 0 15px}
.row{display:flex;gap:10px;flex-wrap:wrap;align-items:center}
.toast{position:fixed;left:50%;bottom:24px;transform:translateX(-50%) translateY(20px);background:#e8f4ff;color:#0b1a33;padding:11px 17px;border-radius:12px;font-size:14px;opacity:0;pointer-events:none;transition:.2s;box-shadow:0 8px 30px #0008;z-index:9}
.toast.show{opacity:1;transform:translateX(-50%)}
.toast.err{background:#ffe1e8;color:#611526}
details{margin-top:22px;border-top:1px solid var(--line);padding-top:16px}
summary{cursor:pointer;color:var(--muted);font-size:13px}
details .row{margin-top:12px}
.foot{margin-top:18px;color:#71829e;font-size:12px;text-align:center}
@media(max-width:720px){.cards{grid-template-columns:repeat(2,1fr)}h1{font-size:19px}.wrap{padding:16px 12px 36px}.panel{padding:14px}}
@media(max-width:420px){.cards{grid-template-columns:1fr 1fr}}
</style>
</head>
<body>
<div class="wrap">
  <header>
    <div class="brand">
      <div class="logo">4G</div>
      <div>
        <h1>WebGate 本地管理台</h1>
        <div class="sub">Air780EPM · LuatOS 独立固件 · 192.168.10.1</div>
      </div>
    </div>
    <div id="netPill" class="pill"><span class="dot"></span><span id="netText">读取中</span></div>
  </header>

  <section class="cards">
    <div class="card"><div class="k">网络注册</div><div id="cReg" class="v">--</div><div id="cCops" class="small">--</div></div>
    <div class="card"><div class="k">信号强度</div><div id="cCsq" class="v">--</div><div id="cRsrp" class="small">--</div></div>
    <div class="card"><div class="k">USB RNDIS 地址</div><div id="cIp" class="v">--</div><div class="small">电脑网卡：192.168.10.2</div></div>
    <div class="card"><div class="k">SIM 卡</div><div id="cSim" class="v">--</div><div id="cTail" class="small">--</div></div>
    <div class="card"><div class="k">已保存短信</div><div id="cSms" class="v">--</div><div class="small">最多 100 条</div></div>
    <div class="card"><div class="k">设备运行</div><div id="cUp" class="v">--</div><div class="small" id="cVer">--</div></div>
  </section>

  <nav class="tabs">
    <button class="tab active" data-tab="inbox">短信收件箱</button>
    <button class="tab" data-tab="send">发送短信</button>
    <button class="tab" data-tab="settings">推送与设备</button>
  </nav>

  <section id="tab-inbox" class="panel">
    <div class="toolbar">
      <div class="muted">短信保存在设备内部存储中，重启不会丢失。</div>
      <div class="row">
        <button class="ghost" id="btnRefreshSms">刷新</button>
        <button class="danger" id="btnClearSms">清空记录</button>
      </div>
    </div>
    <div id="smsList" class="inbox"><div class="empty">正在读取短信…</div></div>
  </section>

  <section id="tab-send" class="panel" hidden>
    <div class="toolbar"><div class="muted">通过本机 SIM 卡发送短信，中文与英文均可。</div></div>
    <form id="sendForm">
      <label class="field"><span>接收号码</span><input id="sendTo" type="tel" inputmode="tel" placeholder="例如 10086" maxlength="24" autocomplete="off" required></label>
      <label class="field"><span>短信内容</span><textarea id="sendText" maxlength="400" placeholder="输入要发送的短信内容…" required></textarea></label>
      <div class="row">
        <button class="primary" type="submit" id="btnSend">发送短信</button>
        <span id="sendHint" class="muted">发送结果由模块异步返回，请留意手机短信状态。</span>
      </div>
    </form>
  </section>

  <section id="tab-settings" class="panel" hidden>
    <details open style="margin-top:0;border-top:0;padding-top:0">
      <summary>通知渠道 · Bark / 飞书 / 钉钉 / Telegram</summary>
      <p class="hint">收到新短信时，由设备通过 4G 网络推送到已启用的渠道。可同时启用多个渠道；各渠道独立发送，单个失败不影响其他渠道。</p>
      <label class="check"><input id="pushOtpOnly" type="checkbox"><span>仅推送识别到验证码的短信（对所有渠道生效）</span></label>
      <div class="channel">
        <div class="ch-head"><b>Bark（iPhone）</b><button class="ghost" data-test="bark">测试</button></div>
        <label class="check"><input id="barkEnabled" type="checkbox"><span>启用 Bark 推送</span></label>
        <label class="field"><span>Bark 地址</span><input id="barkUrl" type="url" placeholder="https://api.day.app/xxxxx" autocomplete="off"></label>
      </div>
      <div class="channel">
        <div class="ch-head"><b>飞书群机器人</b><button class="ghost" data-test="feishu">测试</button></div>
        <label class="check"><input id="feishuEnabled" type="checkbox"><span>启用飞书通知</span></label>
        <label class="field"><span>飞书自定义机器人 Webhook 地址</span><input id="feishuUrl" type="url" placeholder="https://open.feishu.cn/open-apis/bot/v2/hook/xxxxx" autocomplete="off"></label>
        <div class="hint" style="margin-top:-4px">若机器人启用了安全设置，建议使用关键词 <code>WebGate</code>（通知内容已包含）。</div>
      </div>
      <div class="channel">
        <div class="ch-head"><b>钉钉群机器人</b><button class="ghost" data-test="dingtalk">测试</button></div>
        <label class="check"><input id="dingtalkEnabled" type="checkbox"><span>启用钉钉通知</span></label>
        <label class="field"><span>钉钉自定义机器人 Webhook 地址</span><input id="dingtalkUrl" type="url" placeholder="https://oapi.dingtalk.com/robot/send?access_token=xxxxx" autocomplete="off"></label>
        <div class="hint" style="margin-top:-4px">若机器人启用了安全设置，建议使用关键词 <code>WebGate</code>（通知内容已包含）。</div>
      </div>
      <div class="channel">
        <div class="ch-head"><b>Telegram Bot</b><button class="ghost" data-test="telegram">测试</button></div>
        <label class="check"><input id="tgEnabled" type="checkbox"><span>启用 Telegram 通知</span></label>
        <label class="field"><span>Bot Token</span><input id="tgToken" type="text" placeholder="123456789:ABC..." autocomplete="off"></label>
        <label class="field"><span>Chat ID</span><input id="tgChatId" type="text" placeholder="例如 123456789 或 -100xxxxxxxxxx" autocomplete="off"></label>
        <label class="field"><span>API 地址（可选，默认 https://api.telegram.org）</span><input id="tgApiBase" type="url" placeholder="https://api.telegram.org" autocomplete="off"></label>
        <div class="hint" style="margin-top:-4px">国内 4G 直连 api.telegram.org 可能失败；如已部署反向代理，可在此填写代理地址。</div>
      </div>
      <div class="row">
        <button class="primary" id="btnSaveSettings">保存全部设置</button>
        <span id="settingsHint" class="muted">配置保存在模组 fskv 中；修改后请先保存再测试。</span>
      </div>
    </details>
    <details>
      <summary>设备维护</summary>
      <p class="hint">重启会短暂断开 USB 网卡，浏览器页面约几秒后可恢复。当前固件为板载网页后台，无需电脑端程序。</p>
      <div class="row">
        <button class="danger" id="btnReboot">重启模块</button>
        <span class="muted">重启后 USB 地址仍为 http://192.168.10.1</span>
      </div>
    </details>
  </section>

  <div class="foot">WebGate v1.1.0 · 本地 USB 内网管理页面 · 不需要外部 CDN</div>
</div>
<div id="toast" class="toast"></div>

<script>
const $ = s => document.querySelector(s);
const esc = s => String(s == null ? "" : s).replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
let currentTab = "inbox";
let toastTimer = null;

function toast(msg, err) {
  const t = $("#toast");
  t.textContent = msg;
  t.className = "toast show" + (err ? " err" : "");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => t.className = "toast", 2600);
}

async function api(path, options) {
  const res = await fetch(path, Object.assign({cache: "no-store"}, options || {}));
  let obj = null;
  try { obj = await res.json(); } catch (e) {}
  if (!res.ok || !obj || obj.ok === false) throw new Error((obj && obj.error) || ("请求失败 (" + res.status + ")"));
  return obj;
}

function fmtTime(ts) {
  if (!ts) return "";
  const d = new Date(ts * 1000);
  const p = n => String(n).padStart(2, "0");
  return d.getFullYear() + "-" + p(d.getMonth()+1) + "-" + p(d.getDate()) + " " + p(d.getHours()) + ":" + p(d.getMinutes());
}
function fmtUptime(sec) {
  sec = Number(sec) || 0;
  if (sec < 60) return sec + " 秒";
  if (sec < 3600) return Math.floor(sec / 60) + " 分钟";
  return Math.floor(sec / 3600) + " 小时 " + Math.floor((sec % 3600) / 60) + " 分";
}

async function refreshStatus() {
  try {
    const obj = await api("/api/status");
    const d = obj.data || {};
    const ok = d.registered === true;
    $("#netPill").className = "pill " + (ok ? "ok" : "bad");
    $("#netText").textContent = ok ? "4G 已注册" : (d.registration_text || "未注册");
    $("#cReg").textContent = d.registration_text || "--";
    $("#cCops").textContent = "CSQ " + (d.csq || 0) + " / 31";
    $("#cCsq").textContent = d.rsrp != null ? (d.rsrp + " dBm") : ("CSQ " + (d.csq || 0));
    $("#cRsrp").textContent = "RSSI " + (d.rssi != null ? d.rssi : "--") + " dBm";
    $("#cIp").textContent = d.usb_ip || "--";
    $("#cSim").textContent = d.sim_ready ? "已识别" : "未识别";
    $("#cTail").textContent = d.iccid_tail ? ("ICCID 尾号 " + d.iccid_tail) : "等待 SIM 卡信息";
    $("#cSms").textContent = d.sms_count != null ? d.sms_count : "--";
    $("#cUp").textContent = fmtUptime(d.uptime_seconds);
    $("#cVer").textContent = (d.model || "Air780EPM") + " · WebGate v" + (d.app_version || "1.1.0");
  } catch (e) {
    $("#netPill").className = "pill bad";
    $("#netText").textContent = "后台连接中断";
  }
}

async function waitNotifyTest(id) {
  for (let i = 0; i < 30; i++) {
    await new Promise(r => setTimeout(r, 600));
    const obj = await api("/api/notify/test/result?id=" + encodeURIComponent(id));
    if (obj.data && obj.data.done) return obj.data;
  }
  throw new Error("测试超时，请检查设备网络状态");
}

async function loadSms() {
  const box = $("#smsList");
  try {
    const obj = await api("/api/sms/list?limit=100");
    const items = (obj.data && obj.data.items) || [];
    if (!items.length) {
      box.innerHTML = '<div class="empty">暂无短信记录。<br>新收到的短信会自动出现在这里。</div>';
      return;
    }
    box.innerHTML = items.map(item => {
      const from = esc(item.from || "未知号码");
      const content = esc(item.content || "");
      const otp = item.otp ? '<div class="otp">验证码：<b>' + esc(item.otp) + '</b><button class="ghost" style="padding:4px 8px;font-size:12px" data-copy="' + esc(item.otp) + '">复制</button></div>' : "";
      return '<article class="msg"><div class="top"><span class="sender">' + from + '</span><span class="time">' + esc(fmtTime(item.time)) + '</span></div><div class="body">' + content + '</div>' + otp + '</article>';
    }).join("");
    box.querySelectorAll("[data-copy]").forEach(btn => btn.onclick = () => copyText(btn.getAttribute("data-copy")));
  } catch (e) {
    box.innerHTML = '<div class="empty">读取短信失败：' + esc(e.message) + '</div>';
  }
}

function copyText(text) {
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(text).then(() => toast("已复制验证码")).catch(() => fallbackCopy(text));
  } else fallbackCopy(text);
}
function fallbackCopy(text) {
  const ta = document.createElement("textarea");
  ta.value = text; ta.style.position = "fixed"; ta.style.opacity = "0";
  document.body.appendChild(ta); ta.select();
  try { document.execCommand("copy"); toast("已复制验证码"); } catch (e) { toast("复制失败，请手动选择", true); }
  ta.remove();
}

function switchTab(tab) {
  currentTab = tab;
  document.querySelectorAll(".tab").forEach(b => b.classList.toggle("active", b.dataset.tab === tab));
  $("#tab-inbox").hidden = tab !== "inbox";
  $("#tab-send").hidden = tab !== "send";
  $("#tab-settings").hidden = tab !== "settings";
  if (tab === "inbox") loadSms();
  if (tab === "settings") loadSettings();
}

async function loadSettings() {
  try {
    const obj = await api("/api/settings");
    const d = obj.data || {};
    $("#barkEnabled").checked = d.bark_enabled === true;
    $("#barkUrl").value = d.bark_url || "";
    $("#feishuEnabled").checked = d.feishu_enabled === true;
    $("#feishuUrl").value = d.feishu_url || "";
    $("#dingtalkEnabled").checked = d.dingtalk_enabled === true;
    $("#dingtalkUrl").value = d.dingtalk_url || "";
    $("#tgEnabled").checked = d.tg_enabled === true;
    $("#tgToken").value = d.tg_token || "";
    $("#tgChatId").value = d.tg_chat_id || "";
    $("#tgApiBase").value = d.tg_api_base || "https://api.telegram.org";
    $("#pushOtpOnly").checked = d.push_otp_only === true;
  } catch (e) { toast("读取设置失败：" + e.message, true); }
}

document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll(".tab").forEach(b => b.addEventListener("click", () => switchTab(b.dataset.tab)));
  $("#btnRefreshSms").onclick = () => { loadSms(); refreshStatus(); };
  $("#btnClearSms").onclick = async () => {
    if (!confirm("确定清空设备内保存的全部短信记录吗？此操作不可恢复。")) return;
    try { const r = await api("/api/sms/clear", {method:"POST", headers:{"Content-Type":"application/json"}, body:"{}"}); toast(r.message || "已清空"); loadSms(); refreshStatus(); }
    catch (e) { toast(e.message, true); }
  };
  $("#sendForm").onsubmit = async (ev) => {
    ev.preventDefault();
    const to = $("#sendTo").value.trim(), text = $("#sendText").value;
    if (!to || !text) return;
    const btn = $("#btnSend"); btn.disabled = true;
    try {
      const r = await api("/api/sms/send", {method:"POST", headers:{"Content-Type":"application/json"}, body: JSON.stringify({to, text})});
      toast(r.message || "已提交发送");
      $("#sendText").value = "";
    } catch (e) { toast(e.message, true); }
    finally { btn.disabled = false; }
  };
  $("#btnSaveSettings").onclick = async () => {
    try {
      const r = await api("/api/settings", {method:"POST", headers:{"Content-Type":"application/json"}, body: JSON.stringify({
        bark_enabled: $("#barkEnabled").checked,
        bark_url: $("#barkUrl").value.trim(),
        feishu_enabled: $("#feishuEnabled").checked,
        feishu_url: $("#feishuUrl").value.trim(),
        dingtalk_enabled: $("#dingtalkEnabled").checked,
        dingtalk_url: $("#dingtalkUrl").value.trim(),
        tg_enabled: $("#tgEnabled").checked,
        tg_token: $("#tgToken").value.trim(),
        tg_chat_id: $("#tgChatId").value.trim(),
        tg_api_base: $("#tgApiBase").value.trim(),
        push_otp_only: $("#pushOtpOnly").checked
      })});
      toast(r.message || "已保存");
    } catch (e) { toast(e.message, true); }
  };
  document.querySelectorAll("[data-test]").forEach(btn => btn.addEventListener("click", async () => {
    const ch = btn.getAttribute("data-test");
    const old = btn.textContent;
    btn.disabled = true;
    btn.textContent = "测试中…";
    try {
      const r = await api("/api/notify/test", {method:"POST", headers:{"Content-Type":"application/json"}, body: JSON.stringify({channel: ch})});
      if (r.pending && r.id) {
        const res = await waitNotifyTest(r.id);
        if (res.success) toast(res.message || "测试成功");
        else throw new Error(res.message || "测试失败");
      } else {
        toast(r.message || "测试成功");
      }
    } catch (e) { toast(e.message, true); }
    finally { btn.disabled = false; btn.textContent = old; }
  }));
  $("#btnReboot").onclick = async () => {
    if (!confirm("确定重启 Air780EPM 模块吗？")) return;
    try { const r = await api("/api/reboot", {method:"POST", headers:{"Content-Type":"application/json"}, body:"{}"}); toast(r.message || "正在重启"); }
    catch (e) { toast(e.message, true); }
  };
  refreshStatus();
  loadSms();
  setInterval(() => { if (!document.hidden) { refreshStatus(); if (currentTab === "inbox") loadSms(); } }, 5000);
});
</script>
</body>
</html>

]==]
