# SmartLockbox v1 通信与加密协议说明

> 适用固件：`smart_lockbox.ino`（ESP32-C3，80MHz 轻省电 + 按需 Wi-Fi/OTA + 无合盖自动上锁）  
> 目的：防止未授权的蓝牙/局域网工具通过明文指令操控锁盒；仅持有正确 `deviceKey` 的客户端可执行状态变更与 OTA。

---

## 1. 传输通道

### 蓝牙 BLE (Nordic UART 风格)
- 广播名：`SmartLockbox-<MAC后4位HEX>`（如 `SmartLockbox-8C7B`）
- Service UUID：`6e400001-b5a3-f393-e0a9-e50e24dcca9e`
- RX Write Characteristic：`6e400002-b5a3-f393-e0a9-e50e24dcca9e`
- TX Read/Notify Characteristic：`6e400003-b5a3-f393-e0a9-e50e24dcca9e`

### 按需 Wi-Fi HTTP
- 开机默认 **Wi-Fi 关闭**（省电）。通过已鉴权指令 `{"cmd":"wifi_on","minutes":15}` 开启，到期自动关闭。
- `GET /`：内置加密网页控制台
- `GET /api/hello`：强制刷新并返回 8 字节一次性挑战码 `nonce`（16 位小写 hex，30 秒内有效）及当前状态
- `GET /api/status`：返回当前状态与有效 `nonce`（只读，不轮换未过期的 `nonce`）
- `POST /api/cmd`：接收 `v:1` 加密指令信封
- `POST /api/ota?n=<16hex>&t=<32hex>`：接收已鉴权的 `.bin` 固件上传（**上锁状态下禁止 OTA，返回 `403 locked_no_ota`**）

> **明文限制**：除了只读 `{"cmd":"hello"}` / `{"cmd":"status"}` 外，任何未加密控制指令均被直接拒绝（`401 auth_required`）。有线 USB/TTL 串口仍保留明文调试 CLI 供本地救援。

---

## 2. 密钥派生与加密信封 (`v:1`)

- **默认共享密钥**：`SLB-K9X4-7M2Q-V8P3-R6W1`（持久化在 NVS `authKey`，可通过 `setkey` 修改）
- **密钥派生**：
  - `K_enc = SHA256("SLB-ENC-V1:" + deviceKey)`（32 字节）
  - `K_mac = SHA256("SLB-MAC-V1:" + deviceKey)`（32 字节）
- **发送端构造 `v:1` 信封**：
  1. 获取设备当前有效 `n`（16 位小写 hex）。
  2. 生成随机 8 字节 `iv` → `i`（16 位小写 hex）。
  3. 构造明文 JSON 并附加随机混淆填充字段 `"_p"`（如 `{"cmd":"unlock","_p":"a1b2c3d4"}`）。
  4. 使用 **RFC 8439 ChaCha20** 加密明文 UTF-8 字节：
     - Key = `K_enc`（32 字节）
     - Counter = `1`
     - Nonce12 = `[0x00, 0x00, 0x00, 0x00] + iv[0..7]`（12 字节）
     - 输出标准 RFC 4648 Base64 字符串 `c`。
  5. 计算防篡改/防重放认证标签 `t`：
     - `t = HMAC-SHA256(K_mac, "v1:" + n + ":" + i + ":" + c)[0..16]` → 32 位小写 hex。
  6. 发送 JSON：
     ```json
     {"v":1,"n":"<16hex>","i":"<16hex>","c":"<base64>","t":"<32hex>"}
     ```
- 设备校验成功并执行后，**立即作废本次 `n` 并生成新的 `n`** 随响应 JSON 返回。

---

## 3. OTA 鉴权 (`POST /api/ota`)

- 认证消息为：`"v1:" + n + ":ota"`
- `t = HMAC-SHA256(K_mac, "v1:" + n + ":ota")[0..16]`（32 位小写 hex）
- URL 查询参数传入 `?n=<16hex>&t=<32hex>`，请求体为 `multipart/form-data` 上传 `.bin` 文件。

---

## 4. 支持的加密内部指令（明文 JSON）

- `{"cmd":"lock","seconds":60,"_p":"..."}`（`seconds=0` 为常锁）
- `{"cmd":"unlock","_p":"..."}`
- `{"cmd":"add","seconds":60,"_p":"..."}` / `{"cmd":"sub","seconds":60,"_p":"..."}`
- `{"cmd":"servo","angle":90,"saveAs":"lock","_p":"..."}`（`saveAs` 可选 `"lock"` / `"unlock"` / `""`）
- `{"cmd":"hall","mode":"open"| "closed","_p":"..."}`
- `{"cmd":"config","requireClosedToLock":true,"maxLockSec":86400,"_p":"..."}`
- `{"cmd":"wifi_on","minutes":15,"_p":"..."}` / `{"cmd":"wifi_off","_p":"..."}`
- `{"cmd":"wifi","ssid":"...","pass":"...","_p":"..."}`
- `{"cmd":"setkey","key":"新密钥(6~64位)","_p":"..."}`
