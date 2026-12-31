#!/usr/bin/env bash
set -euo pipefail

# 《光明力量 III 特典盘：中文加强版 v1.0.3》一键打补丁脚本 (macOS / Linux)
# 用法: ./apply_patch_premium_enhanced_macos_linux.sh [Redump 日文原盘目录] [输出目录]

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="${1:-$SCRIPT_DIR}"
OUT_DIR="${2:-$SCRIPT_DIR/output_sf3_premium_cn_enhanced_v1.0.3}"

ORIG_T1_SIZE=555869328
ORIG_T2_SIZE=1818096
ORIG_T1_SHA="f024e086293812f0dfa0b46626a9235ef0d54397d1b4a42d2f56036833da358a"
ORIG_T2_SHA="f5b6d03d99bb85f42066a4691df5b43cc4e64f792e434e38d68ebf15f10ea047"
EXP_OUT_T1_SHA="13cd2bda7adc47ad2230c2cc777501f4a589897595480690d23e0281ff7dc33c"

PATCH_FILE="$SCRIPT_DIR/sf3_premium_disc_cn_enhanced_v1.0.3_track1.xdelta"
if [[ ! -f "$PATCH_FILE" ]]; then
  echo "❌ 找不到补丁文件：$PATCH_FILE"
  echo "   请先从 GitHub Releases 下载完整补丁包并放在脚本同目录。"
  exit 1
fi

if ! command -v xdelta3 >/dev/null 2>&1; then
  echo "❌ 未检测到 xdelta3，请先安装："
  echo "   macOS : brew install xdelta"
  echo "   Ubuntu: sudo apt install xdelta3"
  exit 1
fi

sha256_of() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    sha256sum "$1" | awk '{print $1}'
  fi
}

file_size_of() {
  stat -Lf%z "$1" 2>/dev/null || stat -Lc%s "$1"
}

echo "🔍 正在目录中查找并校验 Redump 日文原盘 Track 1 & Track 2：$SRC_DIR"
FOUND_T1=""
FOUND_T2=""
shopt -s nullglob
for f in "$SRC_DIR"/*.bin "$SRC_DIR"/*.BIN; do
  [[ -f "$f" ]] || continue
  sz="$(file_size_of "$f")"
  if [[ "$sz" == "$ORIG_T1_SIZE" && -z "$FOUND_T1" ]]; then
    h="$(sha256_of "$f")"
    if [[ "$h" == "$ORIG_T1_SHA" ]]; then
      FOUND_T1="$f"
    fi
  elif [[ "$sz" == "$ORIG_T2_SIZE" && -z "$FOUND_T2" ]]; then
    h="$(sha256_of "$f")"
    if [[ "$h" == "$ORIG_T2_SHA" ]]; then
      FOUND_T2="$f"
    fi
  fi
done
shopt -u nullglob

if [[ -z "$FOUND_T1" ]]; then
  echo "❌ 未找到校验匹配的 Redump 日文原盘 Track 1（需 555,869,328 字节，SHA-256: ${ORIG_T1_SHA}）"
  echo "   请将 Redump 日文原盘 Track 1 与 Track 2 两个 .bin 文件一起放入源目录后重试。"
  exit 1
fi
if [[ -z "$FOUND_T2" ]]; then
  echo "❌ 未找到校验匹配的 Redump 日文原盘 Track 2（需 1,818,096 字节，SHA-256: ${ORIG_T2_SHA}）"
  echo "   特典盘为双轨镜像（Track 1 数据轨 + Track 2 音轨），缺少 Track 2 将导致 .cue 无法在模拟器中加载。"
  echo "   请将原盘 Track 2 一起放入源目录后重试。"
  exit 1
fi

echo "✅ 已匹配原盘 Track 1: $(basename "$FOUND_T1")"
echo "✅ 已匹配原盘 Track 2: $(basename "$FOUND_T2")"
mkdir -p "$OUT_DIR"

OUT_T1="$OUT_DIR/Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 1).bin"
OUT_T2="$OUT_DIR/Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 2).bin"
OUT_CUE="$OUT_DIR/Shining Force III Premium Disc (CN Enhanced v1.0.3).cue"

echo "🛠️  正在应用 xdelta3 差分补丁..."
xdelta3 -f -d -s "$FOUND_T1" "$PATCH_FILE" "$OUT_T1"
cp "$FOUND_T2" "$OUT_T2"

GOT_T1_SHA="$(sha256_of "$OUT_T1")"
if [[ "$GOT_T1_SHA" != "$EXP_OUT_T1_SHA" ]]; then
  echo "❌ 成品 Track 1 校验不匹配！"
  echo "   期望: $EXP_OUT_T1_SHA"
  echo "   实际: $GOT_T1_SHA"
  exit 1
fi
GOT_T2_SHA="$(sha256_of "$OUT_T2")"
if [[ "$GOT_T2_SHA" != "$ORIG_T2_SHA" ]]; then
  echo "❌ 成品 Track 2 校验不匹配！"
  echo "   期望: $ORIG_T2_SHA"
  echo "   实际: $GOT_T2_SHA"
  exit 1
fi
echo "✅ Track 1 校验通过 ($GOT_T1_SHA)"
echo "✅ Track 2 校验通过 ($GOT_T2_SHA)"

printf 'FILE "Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 1).bin" BINARY\r\n  TRACK 01 MODE1/2352\r\n    INDEX 01 00:00:00\r\nFILE "Shining Force III Premium Disc (CN Enhanced v1.0.3) (Track 2).bin" BINARY\r\n  TRACK 02 AUDIO\r\n    INDEX 00 00:00:00\r\n    INDEX 01 00:02:00\r\n' > "$OUT_CUE"

echo ""
echo "🎉 特典盘中文加强版 v1.0.3 构建完成！输出目录："
echo "   $OUT_DIR"
echo "👉 使用模拟器加载 .cue 文件即可开始体验！"
