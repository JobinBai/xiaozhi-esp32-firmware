# Xiaozhi ESP32-S3 定制固件（面包板 / 服务器AEC / 中文唤醒词）

为 **ESP32-S3-N16R8**（16MB Flash + 8MB PSRAM）面包板方案定制的 [xiaozhi-esp32](https://github.com/78/xiaozhi-esp32) 固件。

## 包含两款固件（按屏幕分辨率选）
| 文件 | 屏幕 | 说明 |
|---|---|---|
| `xiaozhi-v2.6.0_bread_128x32_ServerAEC_NihaoXiaozhi.zip` / `merged-binary_128x32.bin` | **0.91" 128×32**（SSD1306/SSD1315） | 适合小尺寸 0.91 寸 OLED |
| `xiaozhi-v2.6.0_bread_128x64_ServerAEC_NihaoXiaozhi.zip` / `merged-binary_128x64.bin` | **0.96" 128×64** | 适合 0.96 寸 OLED |

zip 内就是 `merged-binary.bin`（完整 Flash 镜像，含 bootloader/分区表/应用），烧到 **0x0** 即可。

## 功能特性
- 基座：**xiaozhi-esp32 v2.6.0**
- 板型：`bread-compact-wifi`（Simplex 单工 I2S，无需音频 codec 芯片）
- **服务器端 AEC（`CONFIG_USE_SERVER_AEC=y`）**：开启后为 Realtime 全双工，**正常说话即可打断**（服务端做回声消除）
- **中文唤醒词「你好小智」**（`wn9_nihaoxiaozhi_tts`）
- 语言 zh-CN
- 屏幕：SSD1306 I2C OLED

## 硬件接线
**麦克风 INMP441（I2S）**
| INMP441 | ESP32-S3 |
|---|---|
| VDD | 3V3 |
| GND、L/R | GND |
| WS | GPIO4 |
| SCK | GPIO5 |
| SD | GPIO6 |

**功放（I2S，如 MAX98357）**
| 功放 | ESP32-S3 |
|---|---|
| VIN | 5V |
| GND | GND |
| DIN | GPIO7 |
| BCLK | GPIO15 |
| LRC | GPIO16 |
| SD/EN（如有）| 3V3 或悬空 |

**OLED（I2C，地址 0x3C）**
| OLED | ESP32-S3 |
|---|---|
| VCC | 3V3 |
| GND | GND |
| SDA | GPIO41 |
| SCL | GPIO42 |

## 烧录
```bash
# 1) 擦除
esptool --port <PORT> erase-flash
# 2) 写入（zip 内 merged-binary.bin，或直接用 merged-binary_*.bin）
esptool --port <PORT> --baud 921600 write-flash 0x0 merged-binary.bin
# 3) 复位后进入配网：手机连热点 Xiaozhi-XXXX，打开 http://192.168.4.1 配网
```
> 注意：烧录会覆盖 NVS → 需**重新配网**，并可能在 xiaozhi.me 需要**重新绑定设备**（UUID 会变）。

## 切换后端服务器（可选）
默认 OTA 指向官方 xiaozhi.me。若自建服务端：进入配网页面 → 顶部「高级选项」→ 填入你的 OTA 地址（如 `http://<IP>:8003/xiaozhi/ota/`）→ 保存重启。

## 构建信息
- 源码：`78/xiaozhi-esp32` tag `v2.6.0`
- 工具链：ESP-IDF `release-v6.1`（v6.1.1），Docker 交叉编译
- 关键 sdkconfig：`CONFIG_BOARD_TYPE_BREAD_COMPACT_WIFI=y`、`CONFIG_OLED_SSD1306_128X32|128X64=y`、`CONFIG_USE_SERVER_AEC=y`、`CONFIG_USE_AUDIO_PROCESSOR=y`、`CONFIG_SR_WN_WN9_NIHAOXIAOZHI_TTS=y`

## 许可与声明
固件基于开源项目 [78/xiaozhi-esp32](https://github.com/78/xiaozhi-esp32)（MIT）构建，仅供个人学习/自用；服务器端 AEC 效果依赖官方/自建服务端支持与硬件声学条件。

## 构建（可复现）
本仓库 `build/` 目录含**可复现构建套件**（源码 tag、`dependencies.lock` 依赖锁、板级 config、`sdkconfig` 参考、Docker 一键脚本）：
```bash
cd build && ./build.sh bread-compact-wifi        # 128x32
cd build && ./build.sh bread-compact-wifi-128x64 # 128x64
```
详见 [build/README.md](build/README.md)。
