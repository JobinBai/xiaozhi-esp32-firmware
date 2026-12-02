# 可复现构建说明

本目录用于**从源码重新编译**本仓库的定制固件，并方便以后编其它变体。

## 关键事实
| 项 | 值 |
|---|---|
| 源码 | `78/xiaozhi-esp32` tag **v2.6.0** |
| 工具链 | **ESP-IDF `release-v6.1`**（v6.1.1）——注意 v2.6.0 要求 IDF ≥6.0.1，**5.x 不支持** |
| 板型 | `bread-compact-wifi`（ESP32-S3, Simplex I2S, SSD1306 OLED） |
| 定制点 | 每个变体 `sdkconfig_append` 追加 `CONFIG_USE_SERVER_AEC=y` + `CONFIG_USE_AUDIO_PROCESSOR=y`；唤醒词 `wn9_nihaoxiaozhi_tts`；语言 zh-CN |

## 一键构建（Docker，不污染本机）
```bash
cd build
./build.sh bread-compact-wifi          # 128x32 (0.91")
./build.sh bread-compact-wifi-128x64   # 128x64 (0.96")
```
- 脚本会：克隆源码 → 套用 `config/bread-compact-wifi.config.json` → Docker 内 `scripts/build.py` 编译并打包 zip → 产物复制到 `build/out/`。
- Apple 芯片自动加 `--platform linux/amd64`（QEMU 模拟，较慢，约 10-20 分钟）。
- 首次会 `docker pull espressif/idf:release-v6.1`（几 GB）。

## 改动点（相对上游）
只有板级 `main/boards/bread-compact-wifi/config.json`：在原 `sdkconfig_append`（OLED 分辨率）基础上，追加
```
CONFIG_USE_SERVER_AEC=y
CONFIG_USE_AUDIO_PROCESSOR=y
```
唤醒词通过 `--wake-word nihaoxiaozhi` 传入（映射到 `CONFIG_SR_WN_WN9_NIHAOXIAOZHI_TTS=y`）。

## 想编“别的版本/变体”
- **换屏幕分辨率**：改 `config/...config.json` 里 `CONFIG_OLED_SSD1306_128X32/128X64`，或加一个新的 `builds` 变体条目，然后 `./build.sh <新变体名>`。
- **换唤醒词**：`./build.sh bread-compact-wifi hiesp`（Hi ESP）或其它 `wn9_*` 模型名。
- **换板型**：`scripts/build.py <板型目录> --name <变体>`（参考 xiaozhi-esp32 的 `main/boards/`）。
- **是否开服务器AEC**：删/保留 `CONFIG_USE_SERVER_AEC=y` 即可。

## 依赖与版本
- `dependencies.lock`：锁定 74 个组件的精确版本（可复现）。
- `sdkconfig.reference.128x64`：一次 128x64 构建的**解析后 sdkconfig**，供参考对比（实际以 config.json 的 append 为准）。

## 产物烧录
编译出的 `merged-binary.bin` 烧到 **0x0**：
```bash
esptool --port <PORT> erase-flash
esptool --port <PORT> --baud 921600 write-flash 0x0 merged-binary.bin
```
