#!/usr/bin/env bash
# fal_video.sh — fal 视频任务：提交到队列 → 轮询 → 下载 .mp4。
#
# 用法（payload 走文件，避免 i2v 的 base64 data URI 撑爆命令行）:
#   bash fal_video.sh <model-id> <payload.json> <out.mp4> [估算成本USD]
# 例:
#   bash fal_video.sh bytedance/seedance-2.5/flash/text-to-video /tmp/p.json files/gen/foo/fal-seedance-bar-v1.mp4 0.67
#
# 设计成可后台跑（耗时几分钟）：用 run_in_background 起本脚本，完成自带通知。
# 密钥：单命令内从 ~/.config/api/.env 临时 source $FAL_API_KEY，绝不打印值。
# 落盘后内置调 record.py 记录到画廊（视频的硬卡点）。
set -euo pipefail

MODEL_ID="${1:?model-id required, e.g. bytedance/seedance-2.5/flash/text-to-video}"
PAYLOAD_FILE="${2:?payload json file required}"
OUT="${3:?output .mp4 path required}"
COST="${4:-0}"  # 估算成本 USD（提交前按单价×时长算好传入）
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 时长闸门：Seedance 2.5 的 duration 默认 auto、上限 30s，不显式给秒数就无法报价
DUR_CHECK=$(jq -r '.duration // "auto"' "$PAYLOAD_FILE")
[ "$DUR_CHECK" != "auto" ] || { echo "ERROR: payload 必须显式给 duration（字符串秒数，如 \"5\"）"; exit 1; }

set -a; . ~/.config/api/.env; set +a
[ -n "${FAL_API_KEY:-}" ] || { echo "FAL_API_KEY UNSET"; exit 1; }

mkdir -p "$(dirname "$OUT")"

# 0) 事实是否过期 + 端点是否还在（免费 schema GET，只提醒不拦截）
bash "$SKILL_DIR/scripts/facts_check.sh" "$MODEL_ID" --probe --quiet || true

# 1) 提交到队列
SUB=$(curl -s -X POST "https://queue.fal.run/$MODEL_ID" \
  -H "Authorization: Key $FAL_API_KEY" -H "Content-Type: application/json" \
  --data-binary @"$PAYLOAD_FILE")
STATUS_URL=$(echo "$SUB" | jq -r '.status_url // empty')
RESP_URL=$(echo "$SUB" | jq -r '.response_url // empty')
REQ_ID=$(echo "$SUB" | jq -r '.request_id // empty')
if [ -z "$STATUS_URL" ] || [ -z "$RESP_URL" ]; then
  echo "submit failed: $SUB"; exit 1
fi
echo "submitted request_id=$REQ_ID"

# 2) 轮询 status（每 10s，封顶 ~10 分钟 = 60 次）
for i in $(seq 1 60); do
  ST=$(curl -s "$STATUS_URL" -H "Authorization: Key $FAL_API_KEY" | jq -r '.status // empty')
  case "$ST" in
    COMPLETED) break ;;
    IN_QUEUE|IN_PROGRESS) ;;
    *) echo "unexpected status: $ST" ;;
  esac
  if [ "$i" -eq 60 ]; then echo "timeout after ~10min (request_id=$REQ_ID)"; exit 1; fi
  sleep 10
done

# 3) 取结果里的视频 URL
RES=$(curl -s "$RESP_URL" -H "Authorization: Key $FAL_API_KEY")
VURL=$(echo "$RES" | jq -r '.video.url // empty')
SEED=$(echo "$RES" | jq -r '.seed // empty')
[ -n "$VURL" ] || { echo "no video url in result: $RES"; exit 1; }

# 4) 下载落盘
curl -s -o "$OUT" "$VURL"
echo "saved: $OUT  seed=$SEED"

# 5) sidecar 记 seed/参数便于复现（不嵌入图片数据，只记是否用了参考图）
jq -n --arg model "$MODEL_ID" --arg req "$REQ_ID" --arg seed "$SEED" \
  --slurpfile p "$PAYLOAD_FILE" \
  '{model:$model, request_id:$req, seed:$seed,
    prompt:($p[0].prompt), resolution:($p[0].resolution),
    duration:($p[0].duration), aspect_ratio:($p[0].aspect_ratio),
    generate_audio:($p[0].generate_audio),
    has_image:(($p[0].image_url // "")|length>0)}' \
  > "${OUT%.mp4}.json" 2>/dev/null || true

# 6) 记录到画廊（视频硬卡点：从 payload 取参数、result 取 seed，调 record.py）
PROMPT=$(jq -r '.prompt // ""' "$PAYLOAD_FILE")
RESO=$(jq -r '.resolution // ""' "$PAYLOAD_FILE")
DUR=$(jq -r '.duration // ""' "$PAYLOAD_FILE")
ASPECT=$(jq -r '.aspect_ratio // ""' "$PAYLOAD_FILE")
python3 "$SKILL_DIR/scripts/record.py" add \
  --out "$OUT" --prompt "$PROMPT" --model "$MODEL_ID" --backend fal \
  --cost "$COST" \
  ${RESO:+--resolution "$RESO"} ${DUR:+--duration "$DUR"} \
  ${ASPECT:+--aspect "$ASPECT"} ${SEED:+--seed "$SEED"} || echo "record.py failed (non-fatal)"

echo done
