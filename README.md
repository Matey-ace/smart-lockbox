# SmartLockbox · ESP32-C3 智能定时锁盒系统

基于 **ESP32-C3 SuperMini**、**3D 打印结构外壳（OpenSCAD 参数化建模）** 与 **离线 Web 蓝牙 / Wi-Fi AI 控制台** 设计的智能定时锁盒项目（含自定义 AI 对话控锁、3D 装配仿真与端到端加密通信实现）。

---

## 目录结构

```text
smart-lockbox/
├── README.md                        # 项目总览与使用说明
├── WIRING.md                        # 免焊硬件接线、引脚分配与装机指南
├── PROTOCOL.md                      # SmartLockbox v1 (ChaCha20 + HMAC-SHA256) 协议规范
├── cad/                             # OpenSCAD 参数化 3D 模型与打印文件
│   ├── smart_key_lockbox.scad       # 主建模源码（108 × 67.7 × 45 mm 巴洛克浮雕盒）
│   ├── lockbox_body.stl             # 主体外壳（含隔离钥匙仓、舵机/ESP32/霍尔/电源卡槽）
│   ├── lockbox_cover.stl            # 加厚加固内盖（含弹片防脱扣舌与加强筋）
│   ├── lockbox_lid.stl              # 铰链大盖（含防撬内裙边、磁铁凹槽与 16mm 锁舌）
│   └── lockbox_engineering_review.md
├── firmware/
│   └── smart_lockbox/
│       └── smart_lockbox.ino        # ESP32-C3 固件源码（BLE GATT + Wi-Fi HTTP + OTA + 加密指令引擎）
└── web-ai/
    ├── index.html                   # 离线单文件控制台（BLE/Wi-Fi 双连 + 自动兼容 v1/v2 + AI 对话控锁）
    ├── assembly_3d.html             # WebGL 3D 装配与舵机锁舌机构交互仿真页（内嵌真实 STL 网格）
    └── wiring_assembly_guide.html   # 1:1 俯视分步接线与装机图解
```

---

## 核心特性

1. **机械结构与防撬设计（`cad/`）**
   - 独立隔离左侧钥匙仓（`34 × 60 × 26 mm`）与右侧电子仓，中间由 `3.1 mm` 实心隔墙物理隔离。
   - 采用伺服舵机 + `14.5 mm` 单臂舵盘作为双端支撑机械插销：解锁态退回让位，上锁态横穿大盖 `11 × 6.2 mm` 锁舌方孔并嵌入盒体接收槽；到位 `0.65s` 后自动断电释放 PWM，兼顾抗掀强度与低待机功耗。
   - **免孔磁吸感应**：`Φ6 × 3 mm` N38 磁铁藏于大盖内侧，磁场直接穿透实心内盖由内部 `KY-035 (49E)` 线性霍尔模块采集毫伏值判定开合状态。

2. **嵌入式固件（`firmware/smart_lockbox/`）**
   - **双模通信**：支持 **Web Bluetooth (BLE Nordic UART 风格)** 与 **Wi-Fi HTTP REST API (`192.168.4.1` / mDNS `lockbox.local`)**。
   - **断电记忆与防锁死**：倒计时、开关锁角度、霍尔校准阈值均持久化至 NVS Flash；内置最长 `86400s`（24 小时）硬上限防死锁。
   - **v2 安全与省电扩展**（支持 `min_spiffs` 双分区）：`80 MHz` 降频、Wi-Fi 按需开启并在空闲 15 分钟后自动关闭、基于 `ChaCha20 + HMAC-SHA256 + 一次性随机 Nonce` 的端到端指令认证，以及上锁期间禁止刷写的 Wi-Fi HTTP OTA。

3. **AI 交互控制与 3D 仿真前端（`web-ai/`）**
   - 纯本地单文件运行（无需后端服务器），支持接入任意 OpenAI / DeepSeek 兼容对话与视觉接口，实时注入锁盒状态并自动解析执行 ```` ```lockbox ```` 控制指令。
   - 自动识别设备运行初代直连协议（v1）或加密认证协议（v2），主界面提供舵机 `0°~180°` 滑块与 `±1°/±5°` 独立微调校准。
   - 内置纯手写 WebGL 3D 装配仿真与交互式 1:1 走线图，方便核对零件定位与走线高度层。

---

## 硬件清单 (BOM)

| 模块 | 型号 / 规格 | 接线引脚 (ESP32-C3 SuperMini) |
| --- | --- | --- |
| 主控芯片 | ESP32-C3 SuperMini (4MB Flash) | USB-Serial/JTAG, BLE 5.0 + Wi-Fi |
| 锁舌执行器 | 舵机（`ES08MA II` 矮身金属齿推荐 / `MG90S`） | 信号 `GPIO4`，电源 `5V / GND` |
| 盖状态感应 | KY-035 线性霍尔模块（`49E`） | 模拟输入 `GPIO3 (ADC1)`，电源 **仅接 `3.3V`** |
| 触发磁铁 | `Φ6 × 3 mm` N38 钕铁硼磁铁 | 嵌于尼龙大盖内侧圆窝 |
| 供电模块 | `3.3V / 5V` 双路电源管理板 + `1000 mAh` 锂电 | `5V` 供主控与舵机，`3.3V` 供霍尔 |
| 合页销轴 | `Φ2 × 68 mm` 金属销钉（或 `M2 × 70 mm` 螺丝） | 贯穿后部 5 节合页 |

详细逐针接线图与装机顺序请查阅 [WIRING.md](./WIRING.md)。

---

## 快速上手

1. **硬件刷写**：用 Arduino IDE / `arduino-cli`（板型 `ESP32C3 Dev Module`，开启 `USB CDC On Boot`）烧录 `firmware/smart_lockbox/smart_lockbox.ino`；如需启用 Wi-Fi OTA 双分区，分区表选择 `Minimal SPIFFS (1.9MB APP with OTA)`。
2. **连接控制**：使用桌面或 Android Chrome/Edge 浏览器直接打开 `web-ai/index.html`，点击 **「连接蓝牙 (BLE)」** 选择 `SmartLockbox-XXXX`，或连接热点 `Lockbox-Setup`（密码 `12345678`）访问 `http://192.168.4.1`。
3. **校准装机**：空盒状态下先调整解锁/上锁舵机角度并保存，再分别完成开盖与合盖霍尔阈值校准，确认开关十余次机械顺滑后即可投入使用。
