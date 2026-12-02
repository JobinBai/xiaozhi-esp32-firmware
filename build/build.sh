#!/usr/bin/env bash
# 可复现构建：Xiaozhi ESP32-S3 面包板定制固件
# 用法:  ./build.sh [变体] [唤醒词] [语言]
#   ./build.sh bread-compact-wifi            # 0.91" 128x32 屏
#   ./build.sh bread-compact-wifi-128x64     # 0.96" 128x64 屏
# 环境:  需已安装 Docker；Apple 芯片会自动加 --platform linux/amd64（较慢）
set -euo pipefail

VARIANT="${1:-bread-compact-wifi}"
WAKE="${2:-nihaoxiaozhi}"
LANG_="${3:-zh-CN}"

XIAOZHI_REPO="https://github.com/78/xiaozhi-esp32.git"
XIAOZHI_TAG="v2.6.0"
IDF_IMAGE="espressif/idf:release-v6.1"
ROOT="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$ROOT/work/xiaozhi-esp32}"
OUT="$ROOT/out"
mkdir -p "$OUT" "$(dirname "$WORK")"

PLATFORM=""
if [ "$(uname -s)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ]; then PLATFORM="--platform linux/amd64"; fi

echo ">> [1/4] 准备源码 ($XIAOZHI_TAG)"
if [ ! -d "$WORK/.git" ]; then
  git clone --depth 1 -b "$XIAOZHI_TAG" --recursive "$XIAOZHI_REPO" "$WORK"
fi
echo ">> [2/4] 应用板级配置（开启 Server-Side AEC）"
cp "$ROOT/config/bread-compact-wifi.config.json" "$WORK/main/boards/bread-compact-wifi/config.json"
[ -f "$ROOT/dependencies.lock" ] && cp "$ROOT/dependencies.lock" "$WORK/dependencies.lock"
echo ">> [3/4] 首次拉取 IDF 镜像（若本地没有，约数 GB）"
docker pull $PLATFORM "$IDF_IMAGE" >/dev/null 2>&1 || true
echo ">> [4/4] Docker 编译变体: $VARIANT , 唤醒词: $WAKE , 语言: $LANG_"
docker run --rm $PLATFORM -v "$WORK":/project -w /project "$IDF_IMAGE" \
  bash -lc "python scripts/build.py bread-compact-wifi --name ${VARIANT} --language ${LANG_} --wake-word ${WAKE} --zip"

cp "$WORK/build/merged-binary.bin" "$OUT/${VARIANT}_merged-binary.bin"
cp "$WORK/releases/"*"${VARIANT}.zip" "$OUT/" 2>/dev/null || true
echo ">> 完成，产物在: $OUT"; ls -la "$OUT"
