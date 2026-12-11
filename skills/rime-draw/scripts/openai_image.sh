#!/usr/bin/env bash
# openai_image.sh — OpenAI 直连生图（gpt-image-2.5 / 2.6 系）：生成 / 编辑 → b64 落盘 → 真实成本 → 记画廊。
#
# 用法（prompt 走文件，避免长 prompt 撑爆命令行）:
#   bash openai_image.sh gen  --prompt-file /tmp/p.txt --out files/gen/<案件>/openai-gi25-foo-v1.png \
#        [--model sunburst|flare|<完整id>] [--quality low|medium|high|xhigh|max] [--size 1024x1024] [-n 1] \
#        [--complexity low|medium|high] [--background transparent|opaque|auto] [--yes]
#   bash openai_image.sh edit --prompt-file /tmp/p.txt --out <out.png> --image ref.png [--image ref2.png] [--mask m.png] ...
#
# 设计要点（与 fal 后端的关键区别）:
#   1. quality 默认 low。升档必须显式传 + --yes。
#   2. 别名 sunburst / flare 一律展开成 2.5：按下面的价表，2.5 在每一档都不比 2.6 贵
#      （low / medium 便宜 3~4 倍，high 同价），所以不按 quality 换代。
#      要 2.6（complexity、更新一代）时 --model 传完整 id。complexity 不影响价格，不传 = API 默认 high。
#   3. 响应带 usage.output_tokens → ×$30/1M 得**真实成本**，不是估算（fal 不回带 cost）。
#   4. key 只经 openai-req 使用，本脚本拿不到也不打印。
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ── key：openai-req 从钥匙串取 key 并代发请求，本脚本不接触 key ─────────────
# 安装与钥匙串登记：tools/openai-req/README.md（m3-mono）
OPENAI_REQ="$HOME/.local/bin/openai-req"
check_req() {
  [ -x "$OPENAI_REQ" ] || { echo "ERROR: 未安装 openai-req（bash ~/Develop/m3-mono/tools/openai-req/build.sh）"; exit 1; }
  "$OPENAI_REQ" status | grep -q 'KEY: FOUND' || { echo "ERROR: 钥匙串里没有 openai-api-key（见 tools/openai-req/README.md）"; exit 3; }
}

# ── 每张估价表（$/张）────────────────────────────────────────────────────────
# 2.5：取自 fal 模型页的每张价表（图片输出同为 $30/1M，核于 2026-12-11）；
#      OpenAI 定价页现已不列 2.5 的每张价，直连实价以 usage 为准。
# 2.6：sunburst 实测于 2026-11-29（flare 仅 low 实测，同 token），官方无每张价表。
# sunburst 与 flare 的 token 单价相同。表外组合 → 返回空，实测由 usage 反推。
price_of() {  # $1=model  $2=size  $3=quality  → 每张 USD，未知返回空
  case "${1#gpt-image-}" in
    2.5-*)
      case "$3:$2" in
        low:1024x768)  echo 0.004 ;; medium:1024x768)  echo 0.009 ;; high:1024x768)  echo 0.036 ;; xhigh:1024x768)  echo 0.064 ;; max:1024x768)  echo 0.144 ;;
        low:1024x1024) echo 0.006 ;; medium:1024x1024) echo 0.013 ;; high:1024x1024) echo 0.053 ;; xhigh:1024x1024) echo 0.094 ;; max:1024x1024) echo 0.211 ;;
        low:1024x1536) echo 0.005 ;; medium:1024x1536) echo 0.010 ;; high:1024x1536) echo 0.041 ;; xhigh:1024x1536) echo 0.074 ;; max:1024x1536) echo 0.165 ;;
        low:1920x1072) echo 0.004 ;; medium:1920x1072) echo 0.010 ;; high:1920x1072) echo 0.039 ;; xhigh:1920x1072) echo 0.070 ;; max:1920x1072) echo 0.158 ;;
        low:2560x1440) echo 0.006 ;; medium:2560x1440) echo 0.014 ;; high:2560x1440) echo 0.055 ;; xhigh:2560x1440) echo 0.098 ;; max:2560x1440) echo 0.221 ;;
        low:3840x2160) echo 0.011 ;; medium:3840x2160) echo 0.026 ;; high:3840x2160) echo 0.100 ;; xhigh:3840x2160) echo 0.178 ;; max:3840x2160) echo 0.400 ;;
        *) echo "" ;;
      esac ;;
    2.6-*)
      case "$3:$2" in
        low:1024x1024) echo 0.025 ;; medium:1024x1024) echo 0.043 ;; high:1024x1024) echo 0.053 ;;
        low:1024x1536) echo 0.020 ;;
        *) echo "" ;;
      esac ;;
    *) echo "" ;;
  esac
}

MODE="${1:?用法: openai_image.sh gen|edit ...}"; shift

MODEL="sunburst"
QUALITY="low"          # ← 抽卡档兜底。API 自身默认 auto（可落到最贵档），这里刻意压低
SIZE="1024x1024"
N=1
OUT=""; PROMPT_FILE=""; MASK=""; BACKGROUND=""; COMPLEXITY=""; YES=0
IMAGES=()

while [ $# -gt 0 ]; do
  case "$1" in
    --model)   MODEL="$2"; shift 2 ;;
    --complexity) COMPLEXITY="$2"; shift 2 ;;
    --background) BACKGROUND="$2"; shift 2 ;;
    --quality) QUALITY="$2"; shift 2 ;;
    --size)    SIZE="$2"; shift 2 ;;
    -n|--num)  N="$2"; shift 2 ;;
    --out)     OUT="$2"; shift 2 ;;
    --prompt-file) PROMPT_FILE="$2"; shift 2 ;;
    --image)   IMAGES+=("$2"); shift 2 ;;
    --mask)    MASK="$2"; shift 2 ;;
    --yes)     YES=1; shift ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done

# 别名展开：一律 2.5（每档都不比 2.6 贵）；要 2.6 传完整 id
case "$MODEL" in
  sunburst|flare) MODEL="gpt-image-2.5-$MODEL" ;;
esac
# 尺寸：宽高必须是 16 的倍数（官方约束；1920x1080 不合法，用 1920x1072）
case "$SIZE" in
  *x*)
    SW="${SIZE%x*}"; SH="${SIZE#*x}"
    case "$SW$SH" in
      *[!0-9]*|"") ;;
      *) [ $((SW % 16)) -eq 0 ] && [ $((SH % 16)) -eq 0 ] || { echo "ERROR: --size 宽高必须是 16 的倍数（当前 ${SIZE}）"; exit 1; } ;;
    esac ;;
esac
case "$MODEL" in
  gpt-image-2.6-*) ;;
  *) [ -z "$COMPLEXITY" ] || { echo "ERROR: --complexity 只有 gpt-image-2.6 支持（当前 ${MODEL}）"; exit 1; } ;;
esac
echo "model: $MODEL  quality: $QUALITY"

case "$MODE" in
  gen)  ;;
  edit) [ "${#IMAGES[@]}" -gt 0 ] || { echo "ERROR: edit 模式需要至少一个 --image"; exit 1; } ;;
  *)    echo "ERROR: MODE 只能是 gen 或 edit"; exit 1 ;;
esac
[ -n "$OUT" ] || { echo "ERROR: --out 必填"; exit 1; }
[ -n "$PROMPT_FILE" ] && [ -f "$PROMPT_FILE" ] || { echo "ERROR: --prompt-file 必填且需存在"; exit 1; }
PROMPT="$(cat "$PROMPT_FILE")"

# ── 升档闸门：非 low 必须显式 --yes，并先报价 ──────────────────────────────
UNIT="$(price_of "$MODEL" "$SIZE" "$QUALITY")"
if [ "$QUALITY" != "low" ] && [ "$YES" -ne 1 ]; then
  if [ -n "$UNIT" ]; then
    EST=$(awk -v u="$UNIT" -v n="$N" 'BEGIN{printf "%.4f", u*n}')
    echo "⚠ 定稿档 quality=$QUALITY @ $SIZE ≈ \$$UNIT/张 × $N = \$$EST"
  else
    echo "⚠ 定稿档 quality=${QUALITY} @ ${SIZE}：未实测单价，先出 1 张由 usage 读实价再批量"
  fi
  echo "  确认后加 --yes 重跑。"
  exit 2
fi

check_req
mkdir -p "$(dirname "$OUT")"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
RESP="$TMP/resp.json"

if [ "$MODE" = "gen" ]; then
  jq -n --arg m "$MODEL" --arg p "$PROMPT" --arg s "$SIZE" --arg q "$QUALITY" --argjson n "$N" --arg bg "$BACKGROUND" --arg cx "$COMPLEXITY" \
    '{model:$m, prompt:$p, size:$s, quality:$q, n:$n}
     + (if $bg == "" then {} else {background:$bg, output_format:"png"} end)
     + (if $cx == "" then {} else {complexity:$cx} end)' > "$TMP/body.json"
  "$OPENAI_REQ" post /v1/images/generations --json "$TMP/body.json" > "$RESP"
else
  ARGS=(--field "model=$MODEL" --field-file "prompt=$PROMPT_FILE" --field "size=$SIZE" --field "quality=$QUALITY" --field "n=$N")
  for img in "${IMAGES[@]}"; do ARGS+=(--file "image[]=$img"); done
  [ -n "$MASK" ] && ARGS+=(--file "mask=$MASK")
  [ -n "$BACKGROUND" ] && ARGS+=(--field "background=$BACKGROUND" --field "output_format=png")
  [ -n "$COMPLEXITY" ] && ARGS+=(--field "complexity=$COMPLEXITY")
  "$OPENAI_REQ" post /v1/images/edits "${ARGS[@]}" > "$RESP"
fi

# ── 错误处理 ───────────────────────────────────────────────────────────────
if jq -e '.error' "$RESP" >/dev/null 2>&1; then
  echo "API error: $(jq -r '.error.message // .error' "$RESP")"; exit 1
fi
COUNT=$(jq -r '.data | length' "$RESP" 2>/dev/null || echo 0)
[ "$COUNT" -gt 0 ] || { echo "无图片返回: $(head -c 500 "$RESP")"; exit 1; }

# ── 落盘（n>1 时补 -1/-2 后缀）────────────────────────────────────────────
SAVED=()
for i in $(seq 0 $((COUNT - 1))); do
  if [ "$COUNT" -eq 1 ]; then DEST="$OUT"; else DEST="${OUT%.png}-$((i + 1)).png"; fi
  jq -r ".data[$i].b64_json" "$RESP" | base64 -d > "$DEST"
  SAVED+=("$DEST")
done

# ── 真实成本：usage.output_tokens × $30/1M（fal 做不到这步）────────────────
OUT_TOK=$(jq -r '.usage.output_tokens // empty' "$RESP")
IN_TOK=$(jq -r '.usage.input_tokens // empty' "$RESP")
if [ -n "$OUT_TOK" ]; then
  COST=$(awk -v o="$OUT_TOK" 'BEGIN{printf "%.4f", o*30/1000000}')
  PER=$(awk -v c="$COST" -v n="$COUNT" 'BEGIN{printf "%.4f", c/n}')
  echo "usage: in=$IN_TOK out=$OUT_TOK → 实际 \$${COST}（${COUNT} 张，\$$PER/张）"
else
  COST="${UNIT:-0}"
  echo "响应无 usage，回退估价 \$$COST/张"
fi
PER_ONE=$(awk -v c="$COST" -v n="$COUNT" 'BEGIN{printf "%.4f", c/n}')

# ── 记画廊（每张一条）──────────────────────────────────────────────────────
for f in "${SAVED[@]}"; do
  echo "saved: $f"
  python3 "$SKILL_DIR/scripts/record.py" add \
    --out "$f" --prompt "$PROMPT" --model "$MODEL" --backend openai \
    --cost "$PER_ONE" --quality "$QUALITY" --size "$SIZE" \
    || echo "record.py failed (non-fatal)"
done
