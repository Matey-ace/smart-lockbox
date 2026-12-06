#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include <Preferences.h>
#include <ESP32Servo.h>
#include <ArduinoJson.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <Update.h>
#include "mbedtls/sha256.h"
#include "esp_random.h"

// ======================== Hardware Pin Definitions (ESP32-C3 SuperMini) ========================
static const int PIN_SERVO = 4;  // GPIO4 -> Servo orange signal wire
static const int PIN_HALL  = 3;  // GPIO3 (ADC1_CH3, safe with Wi-Fi) -> KY-035 S analog output
static const int PIN_LED   = 8;  // GPIO8 onboard LED (active LOW on ESP32-C3 SuperMini)

// ======================== BLE UUIDs (Nordic UART-style) ========================
static const char* BLE_SERVICE_UUID = "6e400001-b5a3-f393-e0a9-e50e24dcca9e";
static const char* BLE_RX_CHAR_UUID = "6e400002-b5a3-f393-e0a9-e50e24dcca9e";
static const char* BLE_TX_CHAR_UUID = "6e400003-b5a3-f393-e0a9-e50e24dcca9e";

// ======================== Default Shared Key (changeable in NVS) ========================
static const char* DEFAULT_DEVICE_KEY = "SLB-K9X4-7M2Q-V8P3-R6W1";
static const unsigned long NONCE_TTL_MS = 30000UL;

// ======================== Globals ========================
Preferences prefs;
Servo lockServo;
WebServer server(80);

BLEServer* bleServer = nullptr;
BLECharacteristic* bleTxChar = nullptr;
bool bleConnected = false;
bool bleAdvRestartPending = false;
portMUX_TYPE bleMux = portMUX_INITIALIZER_UNLOCKED;
bool bleCmdPending = false;
String bleCmdBuffer = "";

// Lock & Servo State
bool isLocked = false;
uint32_t remainingSec = 0;
uint32_t maxLockSec = 86400; // 24h anti-deadlock cap
bool requireClosedToLock = false;
int unlockAngle = 0;
int lockAngle = 90;
int currentAngle = 0;

bool servoAttached = false;
unsigned long servoDetachAt = 0;

// Hall Sensor Calibration (monitoring + anti-empty-lock only; NO auto-lock on close)
int hallOpenMv = 1650;
int hallThresholdMv = 120;
int lastHallMv = 1650;

// Security / Crypto State
String deviceKey = DEFAULT_DEVICE_KEY;
uint8_t kEnc[32];
uint8_t kMac[32];
String activeNonce = "";
unsigned long activeNonceAtMs = 0;

// On-Demand Wi-Fi Config (OFF by default to save power)
bool wifiActive = false;
unsigned long wifiOffAtMs = 0;
String wifiSsid = "";
String wifiPass = "";
String wifiModeStr = "OFF";
String ipStr = "";
String bleDeviceName = "SmartLockbox";
String lastReason = "boot";

// OTA upload state
bool otaAuthorized = false;
String otaError = "";

// Timers
unsigned long lastTickMs = 0;
unsigned long lastNvsSaveMs = 0;
unsigned long lastBleNotifyMs = 0;
unsigned long lastHallSampleMs = 0;
bool ledState = false;
String serialLineBuf = "";

// ======================== Forward Declarations ========================
String buildStatusJson(bool ok = true, const char* err = nullptr);
void notifyStatus(bool printSerial = true);
void startWifiWindow(uint32_t minutes);
void stopWifiWindow();

// ======================== Built-in Encrypted Web Dashboard ========================
const char INDEX_HTML[] PROGMEM = R"rawliteral(
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>智能定时锁盒 · 本地加密控制台</title>
<style>
  :root { --bg:#12100e; --card:#1d1916; --border:#3b3127; --gold:#d4a857; --text:#f3ede2; --muted:#a69885; --danger:#d9534f; --ok:#4caf50; }
  * { box-sizing:border-box; }
  body { margin:0; padding:16px; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif; background:var(--bg); color:var(--text); }
  .wrap { max-width:640px; margin:0 auto; display:grid; gap:14px; }
  .card { background:var(--card); border:1px solid var(--border); border-radius:14px; padding:16px; }
  h1 { margin:0 0 4px; font-size:20px; color:var(--gold); }
  h2 { margin:0 0 12px; font-size:15px; color:var(--gold); border-bottom:1px solid var(--border); padding-bottom:6px; }
  .sub { font-size:12px; color:var(--muted); }
  .status-grid { display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-top:10px; }
  .stat { background:#151210; border:1px solid var(--border); border-radius:10px; padding:10px; }
  .stat .k { font-size:11px; color:var(--muted); }
  .stat .v { font-size:18px; font-weight:700; margin-top:4px; }
  .badge-lock { color:#ff7b72; }
  .badge-open { color:#7ee787; }
  .row { display:flex; gap:8px; flex-wrap:wrap; align-items:center; margin-top:10px; }
  input, button { font-size:14px; border-radius:8px; border:1px solid var(--border); padding:9px 12px; }
  input { background:#120f0d; color:var(--text); flex:1; min-width:90px; }
  button { background:#2b231b; color:var(--text); cursor:pointer; font-weight:600; }
  button:hover { border-color:var(--gold); }
  button.primary { background:var(--gold); color:#19140e; border-color:var(--gold); }
  button.danger { background:#4b1f1e; border-color:#8a3330; color:#ffd7d5; }
  button.ok { background:#1c3b24; border-color:#2e6b3d; color:#b9f6ca; }
  .toast { position:fixed; bottom:16px; left:50%; transform:translateX(-50%); background:#2c241b; border:1px solid var(--gold); color:var(--text); padding:8px 16px; border-radius:999px; font-size:13px; display:none; z-index:99; }
</style>
</head>
<body>
<div class="wrap">
  <div class="card">
    <h1>智能定时锁盒 · 加密控制台</h1>
    <div class="sub" id="netInfo">连接中...</div>
    <div class="row">
      <input id="devKey" type="password" placeholder="设备访问密钥">
      <button onclick="toggleKeyVis()">显示/隐藏</button>
      <button class="primary" onclick="saveKeyLocal()">保存密钥</button>
    </div>
    <div class="status-grid">
      <div class="stat"><div class="k">锁状态</div><div class="v" id="lockState">--</div></div>
      <div class="stat"><div class="k">剩余倒计时</div><div class="v" id="timerVal">--:--:--</div></div>
      <div class="stat"><div class="k">盒盖感应 (霍尔)</div><div class="v" id="lidState">--</div></div>
      <div class="stat"><div class="k">舵机角度 / 霍尔电压</div><div class="v" id="rawInfo">--</div></div>
    </div>
  </div>

  <div class="card">
    <h2>开关锁与定时控制</h2>
    <div class="row">
      <button class="danger" onclick="sendCmd({cmd:'lock',seconds:0})">立即上锁 (不定时)</button>
      <button class="ok" onclick="sendCmd({cmd:'unlock'})">立即解锁</button>
    </div>
    <div class="row">
      <input type="number" id="secInput" value="60" min="1" max="86400" placeholder="秒数">
      <button class="primary" onclick="lockTimed()">定时上锁 (秒)</button>
      <button onclick="sendCmd({cmd:'add',seconds:60})">+1 分钟</button>
      <button onclick="sendCmd({cmd:'sub',seconds:60})">-1 分钟</button>
    </div>
  </div>

  <div class="card">
    <h2>舵机角度校准</h2>
    <div class="row">
      <input type="range" id="servoSlider" min="0" max="180" value="0" oninput="document.getElementById('angTxt').textContent=this.value+'°'">
      <span id="angTxt" style="min-width:42px;text-align:right;font-weight:700">0°</span>
      <button onclick="moveServo('')">试转</button>
    </div>
    <div class="row">
      <button class="ok" onclick="moveServo('unlock')">保存为解锁角度</button>
      <button class="danger" onclick="moveServo('lock')">保存为上锁角度</button>
    </div>
  </div>

  <div class="card">
    <h2>霍尔盖子校准 & 规则</h2>
    <div class="row">
      <button onclick="sendCmd({cmd:'hall',mode:'open'})">设为【开盖】基准</button>
      <button onclick="sendCmd({cmd:'hall',mode:'closed'})">设为【合盖】自动算阈值</button>
    </div>
    <div class="row">
      <label style="display:flex;align-items:center;gap:8px;font-size:13px;cursor:pointer">
        <input type="checkbox" id="reqClosed" style="flex:0" onchange="saveCfg()">
        上锁前必须检测到盒盖已合上
      </label>
    </div>
  </div>

  <div class="card">
    <h2>Wi-Fi 省电管理 & 无线 OTA 升级</h2>
    <div class="row">
      <button onclick="sendCmd({cmd:'wifi_on',minutes:15})">续期 15 分钟</button>
      <button class="danger" onclick="sendCmd({cmd:'wifi_off'})">立即关闭 Wi-Fi 省电</button>
    </div>
    <div class="row">
      <input id="ssid" placeholder="家里 2.4G Wi-Fi 名称">
      <input id="wpass" type="password" placeholder="Wi-Fi 密码">
      <button class="primary" onclick="saveWifi()">保存并联网</button>
    </div>
    <div class="row">
      <input type="file" id="otaFile" accept=".bin">
      <button class="primary" onclick="uploadOta()">无线刷入固件 (.bin)</button>
    </div>
    <div class="sub" id="otaProg">提示：仅解锁状态下允许 OTA；刷机完设备自动重启并回到省电模式。</div>
  </div>
</div>
<div class="toast" id="toast"></div>
<script>
const K_HASH = new Uint32Array([
  0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
  0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
  0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
  0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
  0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
  0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
  0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
  0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
]);
const rotr = (v, n) => ((v >>> n) | (v << (32 - n))) >>> 0;
const rotl = (v, n) => ((v << n) | (v >>> (32 - n))) >>> 0;
function sha256(bytes) {
  const len = bytes.length;
  const padLen = ((len + 9 + 63) >> 6) << 6;
  const buf = new Uint8Array(padLen);
  buf.set(bytes);
  buf[len] = 0x80;
  const bitHi = Math.floor((len * 8) / 0x100000000);
  const bitLo = (len * 8) >>> 0;
  const dv = new DataView(buf.buffer);
  dv.setUint32(padLen - 8, bitHi, false);
  dv.setUint32(padLen - 4, bitLo, false);
  const H = new Uint32Array([0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19]);
  const w = new Uint32Array(64);
  for (let off = 0; off < padLen; off += 64) {
    for (let i = 0; i < 16; i++) w[i] = dv.getUint32(off + i * 4, false);
    for (let i = 16; i < 64; i++) {
      const s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
      const s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) >>> 0;
    }
    let [a,b,c,d,e,f,g,h] = H;
    for (let i = 0; i < 64; i++) {
      const S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      const ch = (e & f) ^ ((~e) & g);
      const t1 = (h + S1 + ch + K_HASH[i] + w[i]) >>> 0;
      const S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      const maj = (a & b) ^ (a & c) ^ (b & c);
      const t2 = (S0 + maj) >>> 0;
      h = g; g = f; f = e; e = (d + t1) >>> 0; d = c; c = b; b = a; a = (t1 + t2) >>> 0;
    }
    H[0]=(H[0]+a)>>>0; H[1]=(H[1]+b)>>>0; H[2]=(H[2]+c)>>>0; H[3]=(H[3]+d)>>>0;
    H[4]=(H[4]+e)>>>0; H[5]=(H[5]+f)>>>0; H[6]=(H[6]+g)>>>0; H[7]=(H[7]+h)>>>0;
  }
  const out = new Uint8Array(32);
  const odv = new DataView(out.buffer);
  for (let i = 0; i < 8; i++) odv.setUint32(i * 4, H[i], false);
  return out;
}
function hmacSha256(keyBytes, msgBytes) {
  let k = keyBytes.length > 64 ? sha256(keyBytes) : keyBytes;
  const ipad = new Uint8Array(64 + msgBytes.length);
  const opad = new Uint8Array(64 + 32);
  ipad.fill(0x36, 0, 64); opad.fill(0x5c, 0, 64);
  for (let i = 0; i < k.length; i++) { ipad[i] ^= k[i]; opad[i] ^= k[i]; }
  ipad.set(msgBytes, 64);
  opad.set(sha256(ipad), 64);
  return sha256(opad);
}
function qr(s, a, b, c, d) {
  s[a] = (s[a] + s[b]) >>> 0; s[d] = rotl(s[d] ^ s[a], 16);
  s[c] = (s[c] + s[d]) >>> 0; s[b] = rotl(s[b] ^ s[c], 12);
  s[a] = (s[a] + s[b]) >>> 0; s[d] = rotl(s[d] ^ s[a], 8);
  s[c] = (s[c] + s[d]) >>> 0; s[b] = rotl(s[b] ^ s[c], 7);
}
function chacha20Xor(key32, counter, nonce12, data) {
  const kdv = new DataView(key32.buffer, key32.byteOffset, 32);
  const ndv = new DataView(nonce12.buffer, nonce12.byteOffset, 12);
  const out = new Uint8Array(data.length);
  const st = new Uint32Array(16), wk = new Uint32Array(16), blk = new Uint8Array(64);
  st[0]=0x61707865; st[1]=0x3320646e; st[2]=0x79622d32; st[3]=0x6b206574;
  for (let i = 0; i < 8; i++) st[4 + i] = kdv.getUint32(i * 4, true);
  st[13] = ndv.getUint32(0, true); st[14] = ndv.getUint32(4, true); st[15] = ndv.getUint32(8, true);
  for (let off = 0; off < data.length; off += 64) {
    st[12] = (counter + (off >> 6)) >>> 0;
    wk.set(st);
    for (let r = 0; r < 10; r++) {
      qr(wk,0,4,8,12); qr(wk,1,5,9,13); qr(wk,2,6,10,14); qr(wk,3,7,11,15);
      qr(wk,0,5,10,15); qr(wk,1,6,11,12); qr(wk,2,7,8,13); qr(wk,3,4,9,14);
    }
    const bdv = new DataView(blk.buffer);
    for (let i = 0; i < 16; i++) bdv.setUint32(i * 4, (wk[i] + st[i]) >>> 0, true);
    const lim = Math.min(64, data.length - off);
    for (let i = 0; i < lim; i++) out[off + i] = data[off + i] ^ blk[i];
  }
  return out;
}
const B64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
function toB64(bytes) {
  let s = '';
  for (let i = 0; i < bytes.length; i += 3) {
    const a = bytes[i], b = i + 1 < bytes.length ? bytes[i + 1] : 0, c = i + 2 < bytes.length ? bytes[i + 2] : 0;
    const n = (a << 16) | (b << 8) | c;
    s += B64[(n >> 18) & 63] + B64[(n >> 12) & 63] + (i + 1 < bytes.length ? B64[(n >> 6) & 63] : '=') + (i + 2 < bytes.length ? B64[n & 63] : '=');
  }
  return s;
}
function toHex(bytes) { return Array.from(bytes, b => b.toString(16).padStart(2, '0')).join(''); }
function fromHex(hex) {
  const u = new Uint8Array(hex.length >> 1);
  for (let i = 0; i < u.length; i++) u[i] = parseInt(hex.substr(i * 2, 2), 16);
  return u;
}
function deriveKeys(devKey) {
  const te = new TextEncoder();
  return {
    kEnc: sha256(te.encode('SLB-ENC-V1:' + devKey)),
    kMac: sha256(te.encode('SLB-MAC-V1:' + devKey))
  };
}
function randHex(nBytes) {
  const b = new Uint8Array(nBytes);
  (window.crypto || window.msCrypto).getRandomValues(b);
  return toHex(b);
}
function buildEncryptedEnvelope(devKey, nonceHex, payloadObj, ivHexOpt, padHexOpt) {
  const { kEnc, kMac } = deriveKeys(devKey);
  const ivHex = ivHexOpt || randHex(8);
  const ivBytes = fromHex(ivHex);
  const nonce12 = new Uint8Array(12);
  nonce12.set(ivBytes, 4);
  const plainObj = Object.assign({}, payloadObj, { _p: padHexOpt || randHex(4) });
  const plainBytes = new TextEncoder().encode(JSON.stringify(plainObj));
  const cB64 = toB64(chacha20Xor(kEnc, 1, nonce12, plainBytes));
  const macMsg = new TextEncoder().encode(`v1:${nonceHex}:${ivHex}:${cB64}`);
  const tagHex = toHex(hmacSha256(kMac, macMsg).slice(0, 16));
  return { v: 1, n: nonceHex, i: ivHex, c: cB64, t: tagHex };
}
function buildOtaAuth(devKey, nonceHex) {
  const { kMac } = deriveKeys(devKey);
  const tagHex = toHex(hmacSha256(kMac, new TextEncoder().encode(`v1:${nonceHex}:ota`)).slice(0, 16));
  return { n: nonceHex, t: tagHex };
}

let latestNonce = '';
let latestNonceAt = 0;
function getDevKey() { return (document.getElementById('devKey').value || '').trim() || 'SLB-K9X4-7M2Q-V8P3-R6W1'; }
function saveKeyLocal() { localStorage.setItem('lockbox_dev_key', getDevKey()); toast('密钥已保存在浏览器本地'); }
function toggleKeyVis() { const el = document.getElementById('devKey'); el.type = el.type === 'password' ? 'text' : 'password'; }
document.getElementById('devKey').value = localStorage.getItem('lockbox_dev_key') || 'SLB-K9X4-7M2Q-V8P3-R6W1';

function fmt(s){
  if(!s || s<=0) return '00:00:00';
  const h=Math.floor(s/3600), m=Math.floor((s%3600)/60), sec=s%60;
  return [h,m,sec].map(v=>String(v).padStart(2,'0')).join(':');
}
function toast(msg){
  const el=document.getElementById('toast');
  el.textContent=msg; el.style.display='block';
  clearTimeout(window._tt); window._tt=setTimeout(()=>el.style.display='none',2200);
}
function applyStatus(d) {
  if (!d || typeof d !== 'object') return;
  if (d.nonce) { latestNonce = d.nonce; latestNonceAt = Date.now(); }
  const ls=document.getElementById('lockState');
  ls.textContent=d.locked?'已上锁':'已解锁';
  ls.className='v '+(d.locked?'badge-lock':'badge-open');
  document.getElementById('timerVal').textContent=d.locked?(d.remainingSec>0?fmt(d.remainingSec):'手动常锁'):'00:00:00';
  document.getElementById('lidState').textContent=d.lidClosed?'已合盖':'未合盖';
  document.getElementById('rawInfo').textContent=`${d.servoAngle}° / ${d.hallMv}mV`;
  const wTxt = d.wifiOn ? `Wi-Fi(${d.wifiMode}): ${d.ip} 剩${d.wifiRemainingSec}s` : 'Wi-Fi 省电关闭';
  document.getElementById('netInfo').textContent=`BLE: ${d.bleName} | ${wTxt} | 开=${d.unlockAngle}° 锁=${d.lockAngle}°`;
  document.getElementById('reqClosed').checked=!!d.requireClosedToLock;
}
async function refresh(forceHello=false){
  try{
    const r=await fetch(forceHello ? '/api/hello' : '/api/status');
    const d=await r.json();
    applyStatus(d);
    return d;
  }catch(e){ return null; }
}
async function sendCmd(payload, retried=false){
  if (!latestNonce || Date.now() - latestNonceAt > 24000) await refresh(true);
  if (!latestNonce) return toast('无法获取设备挑战码');
  const env = buildEncryptedEnvelope(getDevKey(), latestNonce, payload);
  const r = await fetch('/api/cmd', { method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(env) });
  const d = await r.json();
  applyStatus(d);
  if (d.ok === false && d.error === 'bad_nonce' && !retried) {
    await refresh(true);
    return sendCmd(payload, true);
  }
  toast(d.ok===false?('失败: '+(d.error||'unknown')):'指令已加密执行');
}
function lockTimed(){
  const s=parseInt(document.getElementById('secInput').value||'60',10);
  sendCmd({cmd:'lock',seconds:Math.max(1,s)});
}
function moveServo(saveAs){
  const ang=parseInt(document.getElementById('servoSlider').value,10);
  sendCmd({cmd:'servo',angle:ang,saveAs});
}
function saveCfg(){ sendCmd({cmd:'config',requireClosedToLock:document.getElementById('reqClosed').checked}); }
function saveWifi(){
  const ssid=document.getElementById('ssid').value.trim();
  const password=document.getElementById('wpass').value;
  if(!ssid) return toast('请输入 Wi-Fi 名称');
  sendCmd({cmd:'wifi',ssid,password});
}
async function uploadOta(){
  const fi = document.getElementById('otaFile');
  if(!fi.files || !fi.files[0]) return toast('请先选择 .bin 固件文件');
  await refresh(true);
  if(!latestNonce) return toast('无法获取挑战码');
  const { n, t } = buildOtaAuth(getDevKey(), latestNonce);
  const fd = new FormData();
  fd.append('firmware', fi.files[0]);
  document.getElementById('otaProg').textContent = '正在加密校验并上传固件，请勿断电...';
  try {
    const r = await fetch(`/api/ota?n=${n}&t=${t}`, { method:'POST', body: fd });
    const d = await r.json();
    applyStatus(d);
    document.getElementById('otaProg').textContent = d.ok ? '刷入成功，设备正在重启！' : ('OTA 失败: ' + (d.error || 'unknown'));
  } catch (e) {
    document.getElementById('otaProg').textContent = '上传结束或设备已重启: ' + e.message;
  }
}
refresh(true);
setInterval(()=>refresh(false),1500);
</script>
</body>
</html>
)rawliteral";

// ======================== Crypto Helpers (SHA256, HMAC, ChaCha20, Base64) ========================
String bytesToHex(const uint8_t* data, size_t len) {
  static const char hex[] = "0123456789abcdef";
  String s;
  s.reserve(len * 2);
  for (size_t i = 0; i < len; i++) {
    s += hex[(data[i] >> 4) & 0x0F];
    s += hex[data[i] & 0x0F];
  }
  return s;
}

bool hexToBytes(const String& hex, uint8_t* out, size_t expectedBytes) {
  if (hex.length() != expectedBytes * 2) return false;
  for (size_t i = 0; i < expectedBytes; i++) {
    uint8_t hi = 0, lo = 0;
    char c1 = hex[i * 2], c2 = hex[i * 2 + 1];
    if (c1 >= '0' && c1 <= '9') hi = c1 - '0';
    else if (c1 >= 'a' && c1 <= 'f') hi = c1 - 'a' + 10;
    else if (c1 >= 'A' && c1 <= 'F') hi = c1 - 'A' + 10;
    else return false;
    if (c2 >= '0' && c2 <= '9') lo = c2 - '0';
    else if (c2 >= 'a' && c2 <= 'f') lo = c2 - 'a' + 10;
    else if (c2 >= 'A' && c2 <= 'F') lo = c2 - 'A' + 10;
    else return false;
    out[i] = (hi << 4) | lo;
  }
  return true;
}

bool constTimeEqualHex(const String& a, const String& b) {
  if (a.length() != b.length()) return false;
  uint8_t diff = 0;
  for (size_t i = 0; i < a.length(); i++) {
    char ca = tolower((unsigned char)a[i]);
    char cb = tolower((unsigned char)b[i]);
    diff |= (uint8_t)(ca ^ cb);
  }
  return diff == 0;
}

void sha256Bytes(const uint8_t* data, size_t len, uint8_t out32[32]) {
  mbedtls_sha256_context ctx;
  mbedtls_sha256_init(&ctx);
  mbedtls_sha256_starts(&ctx, 0);
  mbedtls_sha256_update(&ctx, data, len);
  mbedtls_sha256_finish(&ctx, out32);
  mbedtls_sha256_free(&ctx);
}

void hmacSha256(const uint8_t key32[32], const uint8_t* msg, size_t msgLen, uint8_t out32[32]) {
  uint8_t kPad[64];
  memset(kPad, 0, sizeof(kPad));
  memcpy(kPad, key32, 32);

  uint8_t ipad[64];
  uint8_t opad[64];
  for (int i = 0; i < 64; i++) {
    ipad[i] = kPad[i] ^ 0x36;
    opad[i] = kPad[i] ^ 0x5C;
  }

  uint8_t inner[32];
  mbedtls_sha256_context ctx;
  mbedtls_sha256_init(&ctx);
  mbedtls_sha256_starts(&ctx, 0);
  mbedtls_sha256_update(&ctx, ipad, 64);
  mbedtls_sha256_update(&ctx, msg, msgLen);
  mbedtls_sha256_finish(&ctx, inner);
  mbedtls_sha256_free(&ctx);

  mbedtls_sha256_init(&ctx);
  mbedtls_sha256_starts(&ctx, 0);
  mbedtls_sha256_update(&ctx, opad, 64);
  mbedtls_sha256_update(&ctx, inner, 32);
  mbedtls_sha256_finish(&ctx, out32);
  mbedtls_sha256_free(&ctx);
}

static inline uint32_t rotl32(uint32_t v, int n) {
  return (v << n) | (v >> (32 - n));
}

static inline uint32_t loadLe32(const uint8_t* p) {
  return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static inline void storeLe32(uint8_t* p, uint32_t v) {
  p[0] = (uint8_t)(v & 0xFF);
  p[1] = (uint8_t)((v >> 8) & 0xFF);
  p[2] = (uint8_t)((v >> 16) & 0xFF);
  p[3] = (uint8_t)((v >> 24) & 0xFF);
}

static inline void quarterRound(uint32_t& a, uint32_t& b, uint32_t& c, uint32_t& d) {
  a += b; d = rotl32(d ^ a, 16);
  c += d; b = rotl32(b ^ c, 12);
  a += b; d = rotl32(d ^ a, 8);
  c += d; b = rotl32(b ^ c, 7);
}

void chacha20Xor(const uint8_t key32[32], uint32_t counter, const uint8_t nonce12[12],
                 const uint8_t* in, uint8_t* out, size_t len) {
  uint32_t st[16], wk[16];
  uint8_t block[64];
  st[0] = 0x61707865;
  st[1] = 0x3320646e;
  st[2] = 0x79622d32;
  st[3] = 0x6b206574;
  for (int i = 0; i < 8; i++) st[4 + i] = loadLe32(key32 + i * 4);
  st[13] = loadLe32(nonce12 + 0);
  st[14] = loadLe32(nonce12 + 4);
  st[15] = loadLe32(nonce12 + 8);

  for (size_t off = 0; off < len; off += 64) {
    st[12] = counter + (uint32_t)(off / 64);
    memcpy(wk, st, sizeof(st));
    for (int r = 0; r < 10; r++) {
      quarterRound(wk[0], wk[4], wk[8],  wk[12]);
      quarterRound(wk[1], wk[5], wk[9],  wk[13]);
      quarterRound(wk[2], wk[6], wk[10], wk[14]);
      quarterRound(wk[3], wk[7], wk[11], wk[15]);
      quarterRound(wk[0], wk[5], wk[10], wk[15]);
      quarterRound(wk[1], wk[6], wk[11], wk[12]);
      quarterRound(wk[2], wk[7], wk[8],  wk[13]);
      quarterRound(wk[3], wk[4], wk[9],  wk[14]);
    }
    for (int i = 0; i < 16; i++) storeLe32(block + i * 4, wk[i] + st[i]);
    size_t lim = (len - off < 64) ? (len - off) : 64;
    for (size_t i = 0; i < lim; i++) out[off + i] = in[off + i] ^ block[i];
  }
}

int b64Val(char c) {
  if (c >= 'A' && c <= 'Z') return c - 'A';
  if (c >= 'a' && c <= 'z') return c - 'a' + 26;
  if (c >= '0' && c <= '9') return c - '0' + 52;
  if (c == '+') return 62;
  if (c == '/') return 63;
  return -1;
}

bool base64Decode(const String& in, uint8_t* out, size_t maxOut, size_t* outLen) {
  size_t len = in.length();
  if (len == 0 || (len % 4) != 0) return false;
  size_t idx = 0;
  for (size_t i = 0; i < len; i += 4) {
    int v0 = b64Val(in[i]);
    int v1 = b64Val(in[i + 1]);
    int v2 = (in[i + 2] == '=') ? -2 : b64Val(in[i + 2]);
    int v3 = (in[i + 3] == '=') ? -2 : b64Val(in[i + 3]);
    if (v0 < 0 || v1 < 0 || v2 == -1 || v3 == -1) return false;
    if (idx >= maxOut) return false;
    out[idx++] = (uint8_t)((v0 << 2) | (v1 >> 4));
    if (v2 >= 0) {
      if (idx >= maxOut) return false;
      out[idx++] = (uint8_t)(((v1 & 0x0F) << 4) | (v2 >> 2));
      if (v3 >= 0) {
        if (idx >= maxOut) return false;
        out[idx++] = (uint8_t)(((v2 & 0x03) << 6) | v3);
      }
    } else if (v3 >= 0) {
      return false;
    }
  }
  *outLen = idx;
  return true;
}

void deriveDeviceKeys(const String& key) {
  String sEnc = "SLB-ENC-V1:" + key;
  String sMac = "SLB-MAC-V1:" + key;
  sha256Bytes((const uint8_t*)sEnc.c_str(), sEnc.length(), kEnc);
  sha256Bytes((const uint8_t*)sMac.c_str(), sMac.length(), kMac);
}

void ensureNonce(bool forceNew) {
  unsigned long now = millis();
  if (forceNew || activeNonce.length() != 16 || (unsigned long)(now - activeNonceAtMs) >= NONCE_TTL_MS) {
    uint8_t rnd[8];
    esp_fill_random(rnd, sizeof(rnd));
    activeNonce = bytesToHex(rnd, sizeof(rnd));
    activeNonceAtMs = now;
  }
}

bool consumeNonceAndVerifyMac(const String& nHex, const String& msg, const String& tagHex, String& errOut) {
  unsigned long now = millis();
  if (activeNonce.length() != 16 || (unsigned long)(now - activeNonceAtMs) >= NONCE_TTL_MS) {
    ensureNonce(true);
    errOut = "bad_nonce";
    return false;
  }
  if (!constTimeEqualHex(nHex, activeNonce)) {
    errOut = "bad_nonce";
    return false;
  }
  uint8_t macFull[32];
  hmacSha256(kMac, (const uint8_t*)msg.c_str(), msg.length(), macFull);
  String expectedTag = bytesToHex(macFull, 16);
  if (!constTimeEqualHex(tagHex, expectedTag)) {
    errOut = "bad_mac";
    return false;
  }
  ensureNonce(true); // strictly single-use: rotate immediately after successful auth
  return true;
}

// ======================== Hardware Helpers ========================
int readHallMv() {
  uint32_t sum = 0;
  for (int i = 0; i < 16; i++) {
    sum += analogReadMilliVolts(PIN_HALL);
  }
  return (int)(sum / 16);
}

bool isLidClosed() {
  return abs(lastHallMv - hallOpenMv) >= hallThresholdMv;
}

void moveServoTo(int angle) {
  angle = constrain(angle, 0, 180);
  if (!servoAttached) {
    lockServo.attach(PIN_SERVO, 500, 2400);
    servoAttached = true;
  }
  lockServo.write(angle);
  currentAngle = angle;
  servoDetachAt = millis() + 650;
}

void saveRuntimeState() {
  prefs.putBool("locked", isLocked);
  prefs.putUInt("remSec", remainingSec);
}

String buildStatusJson(bool ok, const char* err) {
  ensureNonce(false);
  JsonDocument doc;
  doc["ok"] = ok;
  if (err && err[0]) doc["error"] = err;
  doc["locked"] = isLocked;
  doc["remainingSec"] = remainingSec;
  doc["lidClosed"] = isLidClosed();
  doc["hallMv"] = lastHallMv;
  doc["hallOpenMv"] = hallOpenMv;
  doc["hallThresholdMv"] = hallThresholdMv;
  doc["servoAngle"] = currentAngle;
  doc["unlockAngle"] = unlockAngle;
  doc["lockAngle"] = lockAngle;
  doc["requireClosedToLock"] = requireClosedToLock;
  doc["maxLockSec"] = maxLockSec;
  doc["wifiOn"] = wifiActive;
  uint32_t wifiRem = 0;
  if (wifiActive) {
    long diff = (long)(wifiOffAtMs - millis());
    if (diff > 0) wifiRem = (uint32_t)(diff / 1000);
  }
  doc["wifiRemainingSec"] = wifiRem;
  doc["wifiMode"] = wifiModeStr;
  doc["ip"] = ipStr;
  doc["bleName"] = bleDeviceName;
  doc["authRequired"] = true;
  doc["nonce"] = activeNonce;
  doc["reason"] = lastReason;
  String out;
  serializeJson(doc, out);
  return out;
}

void notifyStatus(bool printSerial) {
  String json = buildStatusJson(true, nullptr);
  if (printSerial) {
    Serial.print("STATUS:");
    Serial.println(json);
  }
  if (bleConnected && bleTxChar != nullptr) {
    bleTxChar->setValue((uint8_t*)json.c_str(), json.length());
    bleTxChar->notify();
  }
}

bool doLock(uint32_t seconds, const char* reason, String* errOut = nullptr) {
  lastHallMv = readHallMv();
  if (requireClosedToLock && !isLidClosed()) {
    if (errOut) *errOut = "lid_open";
    return false;
  }
  if (seconds > maxLockSec) seconds = maxLockSec;
  isLocked = true;
  remainingSec = seconds;
  lastReason = reason;
  moveServoTo(lockAngle);
  saveRuntimeState();
  lastTickMs = millis();
  notifyStatus(true);
  return true;
}

void doUnlock(const char* reason) {
  isLocked = false;
  remainingSec = 0;
  lastReason = reason;
  moveServoTo(unlockAngle);
  saveRuntimeState();
  notifyStatus(true);
}

bool doAdjustTimer(int32_t deltaSec, const char* reason, String* errOut = nullptr) {
  if (!isLocked) {
    if (deltaSec > 0) {
      return doLock((uint32_t)deltaSec, reason, errOut);
    }
    if (errOut) *errOut = "not_locked";
    return false;
  }
  int64_t next = (int64_t)remainingSec + (int64_t)deltaSec;
  if (next <= 0) {
    doUnlock("timer_reduced_to_zero");
    return true;
  }
  if (next > (int64_t)maxLockSec) next = maxLockSec;
  remainingSec = (uint32_t)next;
  lastReason = reason;
  saveRuntimeState();
  notifyStatus(true);
  return true;
}

String applyCalibration(const String& mode, int deltaMv) {
  lastHallMv = readHallMv();
  if (mode == "open") {
    hallOpenMv = lastHallMv;
    prefs.putInt("hallOpen", hallOpenMv);
    lastReason = "hall_open_cal";
  } else if (mode == "closed") {
    int diff = abs(lastHallMv - hallOpenMv);
    if (diff < 40) return "magnetic_diff_too_small";
    hallThresholdMv = max(30, diff / 2);
    prefs.putInt("hallThr", hallThresholdMv);
    lastReason = "hall_closed_cal";
  } else if (mode == "threshold" && deltaMv >= 20) {
    hallThresholdMv = deltaMv;
    prefs.putInt("hallThr", hallThresholdMv);
    lastReason = "hall_thr_set";
  } else {
    return "invalid_mode";
  }
  notifyStatus(true);
  return "";
}

// ======================== On-Demand Wi-Fi Window ========================
void stopWifiWindow() {
  if (wifiActive) {
    server.stop();
    MDNS.end();
  }
  WiFi.softAPdisconnect(true);
  WiFi.disconnect(true, false);
  WiFi.mode(WIFI_OFF);
  wifiActive = false;
  wifiModeStr = "OFF";
  ipStr = "";
  lastReason = "wifi_off";
  Serial.println("Wi-Fi OFF (power-saving)");
  notifyStatus(true);
}

void startWifiWindow(uint32_t minutes) {
  minutes = constrain(minutes, 1UL, 120UL);
  if (wifiActive) {
    server.stop();
    MDNS.end();
  }
  bool staOk = false;
  if (wifiSsid.length() > 0) {
    WiFi.mode(WIFI_STA);
    WiFi.begin(wifiSsid.c_str(), wifiPass.c_str());
    Serial.printf("Connecting Wi-Fi [%s]", wifiSsid.c_str());
    unsigned long start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < 8000) {
      delay(200);
      Serial.print(".");
    }
    Serial.println();
    if (WiFi.status() == WL_CONNECTED) {
      staOk = true;
      wifiModeStr = "STA";
      ipStr = WiFi.localIP().toString();
      Serial.printf("Wi-Fi STA connected: http://%s\n", ipStr.c_str());
    }
  }
  if (!staOk) {
    WiFi.mode(WIFI_AP_STA);
    WiFi.softAP("Lockbox-Setup", "12345678");
    wifiModeStr = "AP";
    ipStr = WiFi.softAPIP().toString();
    Serial.printf("Wi-Fi SoftAP active: SSID=Lockbox-Setup Pass=12345678 URL=http://%s\n", ipStr.c_str());
  }
  MDNS.begin("lockbox");
  server.begin();
  wifiActive = true;
  wifiOffAtMs = millis() + (unsigned long)minutes * 60000UL;
  lastReason = "wifi_on";
  notifyStatus(true);
}

// ======================== Authenticated Command Execution ========================
String executeAuthorizedCommand(const JsonDocument& doc, const char* srcTag, int* httpCodeOut = nullptr) {
  String cmd = doc["cmd"] | "";
  if (httpCodeOut) *httpCodeOut = 200;

  if (cmd == "status" || cmd == "hello" || cmd == "") {
    lastHallMv = readHallMv();
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "lock") {
    uint32_t sec = doc["seconds"] | 0;
    String e;
    if (!doLock(sec, "cmd_lock", &e)) {
      if (httpCodeOut) *httpCodeOut = 400;
      return buildStatusJson(false, e.c_str());
    }
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "unlock") {
    doUnlock("cmd_unlock");
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "add" || cmd == "sub" || cmd == "timer") {
    int32_t sec = doc["seconds"] | (doc["delta"] | 60);
    if (cmd == "sub") sec = -abs(sec);
    String e;
    if (!doAdjustTimer(sec, "cmd_timer", &e)) {
      if (httpCodeOut) *httpCodeOut = 400;
      return buildStatusJson(false, e.c_str());
    }
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "servo") {
    int ang = doc["angle"] | currentAngle;
    String saveAs = doc["saveAs"] | "";
    moveServoTo(ang);
    if (saveAs == "unlock") {
      unlockAngle = constrain(ang, 0, 180);
      prefs.putInt("unlockAng", unlockAngle);
    } else if (saveAs == "lock") {
      lockAngle = constrain(ang, 0, 180);
      prefs.putInt("lockAng", lockAngle);
    }
    lastReason = "cmd_servo";
    notifyStatus(true);
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "hall") {
    String mode = doc["mode"] | "open";
    int d = doc["deltaMv"] | 120;
    String e = applyCalibration(mode, d);
    if (e.length()) {
      if (httpCodeOut) *httpCodeOut = 400;
      return buildStatusJson(false, e.c_str());
    }
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "config") {
    if (!doc["requireClosedToLock"].isNull()) {
      requireClosedToLock = doc["requireClosedToLock"].as<bool>();
      prefs.putBool("reqClosed", requireClosedToLock);
    }
    if (!doc["maxLockSec"].isNull()) {
      maxLockSec = constrain(doc["maxLockSec"].as<uint32_t>(), 60, 604800);
      prefs.putUInt("maxSec", maxLockSec);
    }
    lastReason = "cmd_config";
    notifyStatus(true);
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "wifi_on") {
    uint32_t mins = doc["minutes"] | 15;
    startWifiWindow(mins);
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "wifi_off") {
    stopWifiWindow();
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "wifi") {
    String s = doc["ssid"] | "";
    String p = doc["pass"] | (doc["password"] | "");
    s.trim();
    if (s.length() == 0) {
      if (httpCodeOut) *httpCodeOut = 400;
      return buildStatusJson(false, "empty_ssid");
    }
    wifiSsid = s;
    wifiPass = p;
    prefs.putString("ssid", wifiSsid);
    prefs.putString("wpass", wifiPass);
    startWifiWindow(15);
    return buildStatusJson(true, nullptr);
  }
  if (cmd == "setkey") {
    String nk = doc["key"] | "";
    nk.trim();
    if (nk.length() < 6 || nk.length() > 64) {
      if (httpCodeOut) *httpCodeOut = 400;
      return buildStatusJson(false, "invalid_key_length");
    }
    deviceKey = nk;
    prefs.putString("authKey", deviceKey);
    deriveDeviceKeys(deviceKey);
    lastReason = "key_updated";
    notifyStatus(true);
    return buildStatusJson(true, nullptr);
  }
  if (httpCodeOut) *httpCodeOut = 400;
  return buildStatusJson(false, "unknown_cmd");
}

String handleEncryptedEnvelope(const String& raw, int* httpCodeOut = nullptr) {
  JsonDocument env;
  DeserializationError err = deserializeJson(env, raw);
  if (err) {
    if (httpCodeOut) *httpCodeOut = 400;
    return buildStatusJson(false, "invalid_json");
  }

  // Allow unencrypted read-only hello / status ONLY (no state mutation)
  String plainCmd = env["cmd"] | "";
  if (env["v"].isNull() && (plainCmd == "hello" || plainCmd == "status")) {
    lastHallMv = readHallMv();
    if (plainCmd == "hello") ensureNonce(true);
    else ensureNonce(false);
    if (httpCodeOut) *httpCodeOut = 200;
    return buildStatusJson(true, nullptr);
  }

  if (env["v"].as<int>() != 1 || env["n"].isNull() || env["i"].isNull() || env["c"].isNull() || env["t"].isNull()) {
    if (httpCodeOut) *httpCodeOut = 401;
    return buildStatusJson(false, "auth_required");
  }

  String nHex = env["n"].as<String>();
  String iHex = env["i"].as<String>();
  String cB64 = env["c"].as<String>();
  String tHex = env["t"].as<String>();

  uint8_t iv8[8];
  if (!hexToBytes(iHex, iv8, 8)) {
    if (httpCodeOut) *httpCodeOut = 400;
    return buildStatusJson(false, "bad_iv");
  }

  String macMsg = "v1:" + nHex + ":" + iHex + ":" + cB64;
  String authErr;
  if (!consumeNonceAndVerifyMac(nHex, macMsg, tHex, authErr)) {
    if (httpCodeOut) *httpCodeOut = 401;
    return buildStatusJson(false, authErr.c_str());
  }

  uint8_t cipherBuf[512];
  size_t cLen = 0;
  if (!base64Decode(cB64, cipherBuf, sizeof(cipherBuf) - 1, &cLen) || cLen == 0) {
    if (httpCodeOut) *httpCodeOut = 400;
    return buildStatusJson(false, "bad_cipher");
  }

  uint8_t nonce12[12] = {0};
  memcpy(nonce12 + 4, iv8, 8);
  uint8_t plainBuf[512];
  chacha20Xor(kEnc, 1, nonce12, cipherBuf, plainBuf, cLen);
  plainBuf[cLen] = '\0';

  JsonDocument inner;
  if (deserializeJson(inner, (const char*)plainBuf)) {
    if (httpCodeOut) *httpCodeOut = 400;
    return buildStatusJson(false, "bad_inner_json");
  }
  return executeAuthorizedCommand(inner, "enc", httpCodeOut);
}

// ======================== BLE Callbacks ========================
class LockBleServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer* s) override {
    bleConnected = true;
    lastBleNotifyMs = 0;
  }
  void onDisconnect(BLEServer* s) override {
    bleConnected = false;
    bleAdvRestartPending = true;
  }
};

class LockBleRxCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pChar) override {
    uint8_t* data = pChar->getData();
    size_t len = pChar->getLength();
    if (!data || len == 0) return;
    String s;
    s.reserve(len + 1);
    for (size_t i = 0; i < len; i++) s += (char)data[i];
    portENTER_CRITICAL(&bleMux);
    bleCmdBuffer = s;
    bleCmdPending = true;
    portEXIT_CRITICAL(&bleMux);
  }
};

// ======================== HTTP Handlers ========================
void sendCors() {
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.sendHeader("Access-Control-Allow-Methods", "GET,POST,OPTIONS");
  server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
}

void sendJson(int code, const String& json) {
  sendCors();
  server.send(code, "application/json; charset=utf-8", json);
}

void setupHttpRoutes() {
  server.on("/", HTTP_GET, []() {
    sendCors();
    server.send_P(200, "text/html; charset=utf-8", INDEX_HTML);
  });
  server.on("/api/hello", HTTP_GET, []() {
    lastHallMv = readHallMv();
    ensureNonce(true);
    sendJson(200, buildStatusJson(true, nullptr));
  });
  server.on("/api/status", HTTP_GET, []() {
    lastHallMv = readHallMv();
    ensureNonce(false);
    sendJson(200, buildStatusJson(true, nullptr));
  });
  server.on("/api/cmd", HTTP_POST, []() {
    int code = 200;
    String resp = handleEncryptedEnvelope(server.arg("plain"), &code);
    sendJson(code, resp);
  });
  server.on(
    "/api/ota",
    HTTP_POST,
    []() {
      if (!otaAuthorized) {
        sendJson(otaError == "locked_no_ota" ? 403 : 401, buildStatusJson(false, otaError.c_str()));
        return;
      }
      if (Update.hasError()) {
        sendJson(500, buildStatusJson(false, "ota_update_failed"));
        return;
      }
      sendJson(200, "{\"ok\":true,\"ota\":\"success_rebooting\"}");
      delay(450);
      ESP.restart();
    },
    []() {
      HTTPUpload& upload = server.upload();
      if (upload.status == UPLOAD_FILE_START) {
        otaAuthorized = false;
        otaError = "";
        if (isLocked) {
          otaError = "locked_no_ota";
          return;
        }
        String nHex = server.arg("n");
        String tHex = server.arg("t");
        String authErr;
        if (!consumeNonceAndVerifyMac(nHex, "v1:" + nHex + ":ota", tHex, authErr)) {
          otaError = authErr;
          return;
        }
        if (!Update.begin(UPDATE_SIZE_UNKNOWN)) {
          otaError = "ota_begin_failed";
          return;
        }
        otaAuthorized = true;
        Serial.printf("OTA started: %s\n", upload.filename.c_str());
      } else if (upload.status == UPLOAD_FILE_WRITE && otaAuthorized) {
        if (Update.write(upload.buf, upload.currentSize) != upload.currentSize) {
          otaError = "ota_write_failed";
          Update.abort();
          otaAuthorized = false;
        }
      } else if (upload.status == UPLOAD_FILE_END && otaAuthorized) {
        if (!Update.end(true)) {
          otaError = "ota_end_failed";
          otaAuthorized = false;
        } else {
          Serial.printf("OTA finished: %u bytes\n", upload.totalSize);
        }
      } else if (upload.status == UPLOAD_FILE_ABORTED && otaAuthorized) {
        Update.abort();
        otaAuthorized = false;
        otaError = "ota_aborted";
      }
    }
  );
  server.onNotFound([]() {
    if (server.method() == HTTP_OPTIONS) {
      sendCors();
      server.send(204, "text/plain", "");
      return;
    }
    sendJson(404, buildStatusJson(false, "not_found"));
  });
}

// ======================== Wired USB/TTL Serial CLI ========================
void handleSerialLine(String line) {
  line.trim();
  if (line.length() == 0) return;

  if (line.startsWith("{")) {
    JsonDocument doc;
    if (deserializeJson(doc, line)) {
      Serial.print("STATUS:");
      Serial.println(buildStatusJson(false, "invalid_json"));
      return;
    }
    String resp = executeAuthorizedCommand(doc, "serial", nullptr);
    Serial.print("STATUS:");
    Serial.println(resp);
    return;
  }

  int sp1 = line.indexOf(' ');
  String cmd = (sp1 < 0) ? line : line.substring(0, sp1);
  String arg = (sp1 < 0) ? "" : line.substring(sp1 + 1);
  cmd.toLowerCase();
  arg.trim();

  if (cmd == "status") {
    lastHallMv = readHallMv();
    notifyStatus(true);
  } else if (cmd == "lock") {
    uint32_t sec = arg.length() ? (uint32_t)arg.toInt() : 0;
    String err;
    if (!doLock(sec, "serial_lock", &err)) {
      Serial.print("STATUS:");
      Serial.println(buildStatusJson(false, err.c_str()));
    }
  } else if (cmd == "unlock") {
    doUnlock("serial_unlock");
  } else if (cmd == "add") {
    int32_t sec = arg.length() ? arg.toInt() : 60;
    String err;
    if (!doAdjustTimer(sec, "serial_add", &err)) {
      Serial.print("STATUS:");
      Serial.println(buildStatusJson(false, err.c_str()));
    }
  } else if (cmd == "sub") {
    int32_t sec = arg.length() ? abs(arg.toInt()) : 60;
    String err;
    if (!doAdjustTimer(-sec, "serial_sub", &err)) {
      Serial.print("STATUS:");
      Serial.println(buildStatusJson(false, err.c_str()));
    }
  } else if (cmd == "servo") {
    int ang = arg.toInt();
    moveServoTo(ang);
    lastReason = "serial_servo";
    notifyStatus(true);
  } else if (cmd == "wifi_on") {
    uint32_t mins = arg.length() ? (uint32_t)arg.toInt() : 15;
    startWifiWindow(mins);
  } else if (cmd == "wifi_off") {
    stopWifiWindow();
  } else if (cmd == "setkey") {
    if (arg.length() < 6 || arg.length() > 64) {
      Serial.println("STATUS:{\"ok\":false,\"error\":\"key_len_6_to_64\"}");
    } else {
      deviceKey = arg;
      prefs.putString("authKey", deviceKey);
      deriveDeviceKeys(deviceKey);
      lastReason = "serial_setkey";
      notifyStatus(true);
    }
  } else if (cmd == "wifi") {
    int sp2 = arg.indexOf(' ');
    String ssid = (sp2 < 0) ? arg : arg.substring(0, sp2);
    String pass = (sp2 < 0) ? "" : arg.substring(sp2 + 1);
    ssid.trim(); pass.trim();
    if (ssid.length() == 0) {
      Serial.println("STATUS:{\"ok\":false,\"error\":\"usage: wifi <ssid> <pass>\"}");
    } else {
      wifiSsid = ssid;
      wifiPass = pass;
      prefs.putString("ssid", wifiSsid);
      prefs.putString("wpass", wifiPass);
      startWifiWindow(15);
    }
  } else if (cmd == "reboot") {
    ESP.restart();
  } else {
    Serial.println("HELP: status | lock [sec] | unlock | add <sec> | sub <sec> | servo <deg> | wifi_on [min] | wifi_off | wifi <ssid> <pass> | setkey <key> | reboot");
  }
}

// ======================== Setup & Loop ========================
void setup() {
  setCpuFrequencyMhz(80); // Light power-saving clock (BLE/Wi-Fi/PWM safe)

  Serial.begin(115200);
  delay(600);
  Serial.println("\n=== SmartLockbox v2 Booting (80MHz + Encrypted + On-Demand Wi-Fi/OTA) ===");

  pinMode(PIN_LED, OUTPUT);
  digitalWrite(PIN_LED, HIGH); // active LOW -> OFF

  analogReadResolution(12);
  analogSetAttenuation(ADC_11db);
  ESP32PWM::allocateTimer(0);

  prefs.begin("lockbox", false);
  isLocked = prefs.getBool("locked", false);
  remainingSec = prefs.getUInt("remSec", 0);
  maxLockSec = prefs.getUInt("maxSec", 86400);
  requireClosedToLock = prefs.getBool("reqClosed", false);
  unlockAngle = prefs.getInt("unlockAng", 0);
  lockAngle = prefs.getInt("lockAng", 90);
  hallOpenMv = prefs.getInt("hallOpen", 1650);
  hallThresholdMv = prefs.getInt("hallThr", 120);
  wifiSsid = prefs.getString("ssid", "");
  wifiPass = prefs.getString("wpass", "");
  deviceKey = prefs.getString("authKey", DEFAULT_DEVICE_KEY);
  deriveDeviceKeys(deviceKey);

  lastHallMv = readHallMv();
  moveServoTo(isLocked ? lockAngle : unlockAngle);

  // Wi-Fi starts OFF by default for low power; HTTP routes stay prepared
  WiFi.mode(WIFI_OFF);
  wifiActive = false;
  wifiModeStr = "OFF";
  ipStr = "";
  setupHttpRoutes();

  // Build unique BLE name from MAC
  uint64_t mac = ESP.getEfuseMac();
  char suffix[8];
  snprintf(suffix, sizeof(suffix), "%04X", (uint16_t)(mac >> 32));
  bleDeviceName = String("SmartLockbox-") + suffix;

  // Start BLE GATT Server with power-friendly advertising interval
  BLEDevice::init(bleDeviceName.c_str());
  BLEDevice::setMTU(512);
  bleServer = BLEDevice::createServer();
  bleServer->setCallbacks(new LockBleServerCallbacks());
  BLEService* svc = bleServer->createService(BLE_SERVICE_UUID);
  bleTxChar = svc->createCharacteristic(
    BLE_TX_CHAR_UUID,
    BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY
  );
  bleTxChar->addDescriptor(new BLE2902());
  BLECharacteristic* rxChar = svc->createCharacteristic(
    BLE_RX_CHAR_UUID,
    BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_WRITE_NR
  );
  rxChar->setCallbacks(new LockBleRxCallbacks());
  svc->start();

  BLEAdvertising* adv = BLEDevice::getAdvertising();
  adv->addServiceUUID(BLE_SERVICE_UUID);
  adv->setScanResponse(true);
  adv->setMinInterval(0x80); // 80ms (in 0.625ms units)
  adv->setMaxInterval(0x100); // 160ms
  BLEDevice::startAdvertising();
  Serial.printf("BLE advertising started: %s (Wi-Fi OFF for power saving)\n", bleDeviceName.c_str());

  ensureNonce(true);
  lastTickMs = millis();
  lastNvsSaveMs = millis();
  notifyStatus(true);
}

void loop() {
  unsigned long now = millis();

  if (wifiActive) {
    server.handleClient();
    if ((long)(now - wifiOffAtMs) >= 0) {
      stopWifiWindow();
    }
  }

  // Detach servo after travel completes so actuator stays quiet and cool
  if (servoAttached && (int32_t)(now - servoDetachAt) >= 0) {
    lockServo.detach();
    servoAttached = false;
  }

  // Restart BLE advertising after disconnect
  if (bleAdvRestartPending) {
    bleAdvRestartPending = false;
    delay(50);
    BLEDevice::startAdvertising();
  }

  // Execute queued encrypted BLE command safely in loop()
  String pendingCmd = "";
  portENTER_CRITICAL(&bleMux);
  if (bleCmdPending) {
    pendingCmd = bleCmdBuffer;
    bleCmdPending = false;
  }
  portEXIT_CRITICAL(&bleMux);
  if (pendingCmd.length() > 0) {
    String resp = handleEncryptedEnvelope(pendingCmd, nullptr);
    if (bleConnected && bleTxChar != nullptr) {
      bleTxChar->setValue((uint8_t*)resp.c_str(), resp.length());
      bleTxChar->notify();
    }
  }

  // Handle USB/TTL Serial CLI
  while (Serial.available()) {
    char c = (char)Serial.read();
    if (c == '\r') continue;
    if (c == '\n') {
      String cmd = serialLineBuf;
      serialLineBuf = "";
      handleSerialLine(cmd);
    } else if (serialLineBuf.length() < 512) {
      serialLineBuf += c;
    }
  }

  // Periodic Hall sampling
  if (now - lastHallSampleMs >= 400) {
    lastHallSampleMs = now;
    lastHallMv = readHallMv();
  }

  // 1-second hardware countdown timer
  unsigned long tickNow = millis();
  if ((int32_t)(tickNow - lastTickMs) >= 1000) {
    lastTickMs = tickNow;
    if (isLocked && remainingSec > 0) {
      remainingSec--;
      if (remainingSec == 0) {
        doUnlock("timer_expired");
      } else if (tickNow - lastNvsSaveMs >= 30000) {
        lastNvsSaveMs = tickNow;
        prefs.putUInt("remSec", remainingSec);
      }
    }
  }

  // Periodic BLE status push while connected (does NOT overwrite active valid nonce)
  if (bleConnected && now - lastBleNotifyMs >= 2000) {
    lastBleNotifyMs = now;
    notifyStatus(false);
  }

  // Onboard LED pattern (active LOW)
  if (!isLocked) {
    unsigned long phase = now % 3000;
    bool on = (phase < 80);
    if (on != ledState) { ledState = on; digitalWrite(PIN_LED, on ? LOW : HIGH); }
  } else if (remainingSec == 0) {
    if (!ledState) { ledState = true; digitalWrite(PIN_LED, LOW); }
  } else {
    bool on = ((now / 500) % 2) == 0;
    if (on != ledState) { ledState = on; digitalWrite(PIN_LED, on ? LOW : HIGH); }
  }

  delay(15); // Light idle sleep to cut active CPU power draw
}
