#!/usr/bin/env bash
set -euo pipefail

# 《光明力量 III：中文加强版 v1.0.3》（三部曲 S1 / S2 / S3）一键打补丁脚本 (macOS / Linux)
# 自动兼容：Redump 日版原盘 Track 1 或 意志之路 2009 汉化版 .bin
# 用法: ./apply_patch_trilogy_macos_linux.sh [原盘所在目录] [输出目录]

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
  stat -Lf%z "$1" 2>/dev/null || stat -Lc%s "$1"
}

# Disc definitions: (id|base_label|size|orig_sha|patch_name|out_stem|exp_sha|t2_idx)
DISCS=(
  "S1|Redump 日版 Rev A|247717344|f07b0d440e9bb05ff466ca1c9dad8cfd94b3009c1d2c999e06b9481cf3af1590|sf3_s1_from_jp_redump_v1.0.3.xdelta|Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3)|8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9|23:25:62"
  "S1|意志之路 2009|249450768|8cccc95eae91c781497664119021577c3b73edd066a09f3979b8833e706ff163|sf3_s1_cn_enhanced_v1.0.3.xdelta|Shining Force III Scenario 1 - Outo no Kyoshin (CN Enhanced v1.0.3)|8c73c2f89fd0befc64b3743312faf36cdf5d2ea9ad95129d3dbf687be9ec67c9|23:25:62"
  "S2|Redump 日版 Rev A|307093584|2b385904b6f177885d2c0264555a79f5cb1333c731666de5ac1687b6338921e7|sf3_s2_from_jp_redump_v1.0.3.xdelta|Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3)|0b6cb9d4199720d602dab0211ada714797c94042aeca7309aebf7e10d034924c|29:00:37"
  "S2|意志之路 2009|308488320|b85db391ec3b987db0414ea88fcbdd1232cb013fa06ca823d2c29a207f456341|sf3_s2_cn_enhanced_v1.0.3.xdelta|Shining Force III Scenario 2 - Nerawareta Miko (CN Enhanced v1.0.3)|0b6cb9d4199720d602dab0211ada714797c94042aeca7309aebf7e10d034924c|29:00:37"
  "S3|Redump 日版|508594128|ee31a9be6552a075266d95c92c881a5db3cb4958ceaa3cea793f43c9cd8b4a1f|sf3_s3_from_jp_redump_v1.0.3.xdelta|Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3)|5d28ec7578c4396b1a2229c0bb2ec2c755a7426921dc7481af59a62beb35c241|48:03:14"
  "S3|意志之路 2009|510059424|c5a58256a4943e6bfe8ee44122486dcc33af0dae0dd039ef149d7f6fe70f76d5|sf3_s3_cn_enhanced_v1.0.3.xdelta|Shining Force III Scenario 3 - Hyouheki no Jashingu (CN Enhanced v1.0.3)|5d28ec7578c4396b1a2229c0bb2ec2c755a7426921dc7481af59a62beb35c241|48:03:14"
)

echo "🔍 正在扫描目录中的 S1 / S2 / S3 原盘 .bin（支持 Redump 日版或意志之路 2009 版）：${SRC_DIR}"
PATCHED=0
DONE_DISCS=" "
shopt -s nullglob
ALL_BINS=("$SRC_DIR"/*.bin "$SRC_DIR"/*.BIN)
shopt -u nullglob

for spec in "${DISCS[@]}"; do
  IFS='|' read -r DID BASE_LABEL EXP_SIZE ORIG_SHA PATCH_NAME OUT_STEM EXP_OUT_SHA T2_IDX <<< "$spec"
  PATCH_FILE="$SCRIPT_DIR/$PATCH_NAME"
  if [[ ! -f "$PATCH_FILE" ]]; then
    continue
  fi
  if [[ "$DONE_DISCS" == *" $DID "* ]]; then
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
    echo "⏭️  未找到 ${DID}（${BASE_LABEL}，大小 ${EXP_SIZE} B / SHA-256 ${ORIG_SHA:0:12}..），跳过"
    continue
  fi

  echo ""
  echo "✅ 匹配 ${DID} 原盘（${BASE_LABEL}）: $(basename "$MATCH_BIN")"
  mkdir -p "$OUT_DIR"
  OUT_BIN="$OUT_DIR/${OUT_STEM}.bin"
  OUT_CUE="$OUT_DIR/${OUT_STEM}.cue"

  echo "🛠️  正在应用 ${PATCH_NAME} ..."
  xdelta3 -f -d -s "$MATCH_BIN" "$PATCH_FILE" "$OUT_BIN"

  GOT_SHA="$(sha256_of "$OUT_BIN")"
  if [[ "$GOT_SHA" != "$EXP_OUT_SHA" ]]; then
    echo "❌ ${DID} 成品校验不匹配！"
    echo "   期望: ${EXP_OUT_SHA}"
    echo "   实际: ${GOT_SHA}"
    exit 1
  fi

  printf 'FILE "%s.bin" BINARY\r\n  TRACK 01 MODE1/2352\r\n    INDEX 01 00:00:00\r\n  TRACK 02 AUDIO\r\n    PREGAP 00:02:00\r\n    INDEX 01 %s\r\n' "$OUT_STEM" "$T2_IDX" > "$OUT_CUE"
  echo "✅ ${DID} 校验通过 (${GOT_SHA})"
  DONE_DISCS="${DONE_DISCS}${DID} "
  PATCHED=$((PATCHED + 1))
done

echo ""
if [[ "$PATCHED" -eq 0 ]]; then
  echo "❌ 未在 ${SRC_DIR} 中找到与当前补丁包匹配的 S1 / S2 / S3 原盘 .bin。"
  echo "   请确认原盘类型与下载的补丁包一致（Redump 日版原盘请用 From_JP_Redump 包；意志之路 2009 版请用标准包，详见 README 校验表）。"
  exit 1
fi

echo "🎉 已成功生成 ${PATCHED} 盘《光明力量 III：中文加强版 v1.0.3》！输出目录："
echo "   ${OUT_DIR}"
echo "👉 使用模拟器加载 .cue 文件即可开始游玩（三部曲请务必在模拟器中手动开启 4MB/1MB 扩展内存卡，勿选 Auto）！"
