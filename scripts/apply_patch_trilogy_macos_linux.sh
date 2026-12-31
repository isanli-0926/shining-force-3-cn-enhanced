#!/usr/bin/env bash
set -euo pipefail

# 《光明力量 III：中文加强版 v1.0.3》（三部曲 S1 / S2 / S3）一键打补丁脚本 (macOS / Linux)
# 用法: ./apply_patch_trilogy_macos_linux.sh [意志之路原盘所在目录] [输出目录]

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_DIR="${1:-$SCRIPT_DIR}"
OUT_DIR="${2:-$SCRIPT_DIR/output_sf3_trilogy_cn_enhanced_v1.0.3}"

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
  stat -f%z "$1" 2>/dev/null || stat -c%s "$1"
}

# Disc definitions: (id, size, orig_sha, patch_name, out_stem, exp_sha)
DISCS=(
  "S1|249450768|8cccc95eae91c781497664119021577c3b73edd066a09f3979b8833e706ff163|sf3_s1_cn_enhanced_v1.0.3.xdelta|Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3)|8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9"
  "S2|308488320|b85db391ec3b987db0414ea88fcbdd1232cb013fa06ca823d2c29a207f456341|sf3_s2_cn_enhanced_v1.0.3.xdelta|Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3)|bd678b46201811ca7c8b8b33d5f9ded7ea3ceb4e9ef4699ea240e691f5d5f5e9"
  "S3|510059424|c5a58256a4943e6bfe8ee44122486dcc33af0dae0dd039ef149d7f6fe70f76d5|sf3_s3_cn_enhanced_v1.0.3.xdelta|Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3)|e5392143f15889fda7a11d5cc556d8c0c2b6c663ca98b0940e459abbe504eff0"
)

echo "🔍 正在扫描目录中的意志之路原盘 .bin：$SRC_DIR"
PATCHED=0
shopt -s nullglob
ALL_BINS=("$SRC_DIR"/*.bin "$SRC_DIR"/*.BIN)
shopt -u nullglob

for spec in "${DISCS[@]}"; do
  IFS='|' read -r DID EXP_SIZE ORIG_SHA PATCH_NAME OUT_STEM EXP_OUT_SHA <<< "$spec"
  PATCH_FILE="$SCRIPT_DIR/$PATCH_NAME"
  if [[ ! -f "$PATCH_FILE" ]]; then
    continue
  fi

  MATCH_BIN=""
  for f in "${ALL_BINS[@]}"; do
    [[ -f "$f" ]] || continue
    sz="$(file_size_of "$f")"
    if [[ "$sz" == "$EXP_SIZE" ]]; then
      h="$(sha256_of "$f")"
      if [[ "$h" == "$ORIG_SHA" ]]; then
        MATCH_BIN="$f"
        break
      fi
    fi
  done

  if [[ -z "$MATCH_BIN" ]]; then
    echo "⏭️  未找到 $DID 意志之路原盘（大小 $EXP_SIZE B / SHA-256 ${ORIG_SHA:0:12}..），跳过 $DID"
    continue
  fi

  echo ""
  echo "✅ 匹配 $DID 原盘: $(basename "$MATCH_BIN")"
  mkdir -p "$OUT_DIR"
  OUT_BIN="$OUT_DIR/${OUT_STEM}.bin"
  OUT_CUE="$OUT_DIR/${OUT_STEM}.cue"

  echo "🛠️  正在应用 $PATCH_NAME ..."
  xdelta3 -f -d -s "$MATCH_BIN" "$PATCH_FILE" "$OUT_BIN"

  GOT_SHA="$(sha256_of "$OUT_BIN")"
  if [[ "$GOT_SHA" != "$EXP_OUT_SHA" ]]; then
    echo "❌ $DID 成品校验不匹配！"
    echo "   期望: $EXP_OUT_SHA"
    echo "   实际: $GOT_SHA"
    exit 1
  fi

  printf 'FILE "%s.bin" BINARY\r\n  TRACK 01 MODE1/2352\r\n    INDEX 01 00:00:00\r\n' "$OUT_STEM" > "$OUT_CUE"
  echo "✅ $DID 校验通过 ($GOT_SHA)"
  PATCHED=$((PATCHED + 1))
done

echo ""
if [[ "$PATCHED" -eq 0 ]]; then
  echo "❌ 未在 $SRC_DIR 中找到任何校验匹配的意志之路 S1/S2/S3 原盘 .bin。"
  echo "   请确认使用的是标准 MODE1/2352 意志之路汉化版 .bin（详见 README 校验表）。"
  exit 1
fi

echo "🎉 已成功生成 $PATCHED 盘《光明力量 III：中文加强版 v1.0.3》！输出目录："
echo "   $OUT_DIR"
echo "👉 使用模拟器加载 .cue 文件即可开始游玩！"
