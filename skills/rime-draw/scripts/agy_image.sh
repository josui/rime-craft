#!/usr/bin/env bash
# agy_image.sh — Antigravity CLI（agy）用 Ultra 订阅额度出图：文生图 / 参考图编辑 → 落盘 → 记画廊。
#
# 用法（prompt 走文件）:
#   bash agy_image.sh --prompt-file /tmp/p.txt --out files/gen/<案件>/agy-nb3-foo-v1.jpg \
#        [--aspect 16:9] [--image ref.png]... [--timeout 300]
#
# 设计要点:
#   1. 服务端模型 Nano Banana 3，约 1K、无分辨率参数；只有比例 + 最多 3 张参考图。
#   2. agy 不能指定输出路径：图固定落在 ~/.gemini/antigravity-cli/brain/<conversation_id>/<ImageName>_<ts>.jpg。
#      本脚本从 stream-json 的 init 事件取 conversation_id，等文件出现后自己复制到 --out。
#   3. generate_image 只有内置子 agent image-generator 能调：主 agent 只负责把整段指令原样转给它。
#   4. 不用 --dangerously-skip-permissions：复制由脚本做，agent 只调 generate_image。
#   5. 防空耗额度：要求只调一次、失败不重试；脚本自身也不重试（agy 子 agent 失败仍可能自动重试，脚本会报张数）。
#   6. 参考图先复制进临时工作区，agent 在工作区内读图不触发权限确认。
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BRAIN="$HOME/.gemini/antigravity-cli/brain"
AGENT_MODEL="gemini-4-hydrogen-low"   # 只负责转调工具，用最省的模型

PROMPT_FILE=""; OUT=""; ASPECT=""; TIMEOUT=300
IMAGES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --prompt-file) PROMPT_FILE="$2"; shift 2 ;;
    --out)         OUT="$2"; shift 2 ;;
    --aspect)      ASPECT="$2"; shift 2 ;;
    --image)       IMAGES+=("$2"); shift 2 ;;
    --timeout)     TIMEOUT="$2"; shift 2 ;;
    *) echo "未知参数: $1"; exit 2 ;;
  esac
done
[ -n "$PROMPT_FILE" ] && [ -f "$PROMPT_FILE" ] || { echo "ERROR: 需要 --prompt-file"; exit 2; }
[ -n "$OUT" ] || { echo "ERROR: 需要 --out"; exit 2; }
[ "${#IMAGES[@]}" -le 3 ] || { echo "ERROR: 参考图最多 3 张"; exit 2; }
command -v agy >/dev/null || { echo "ERROR: 未安装 agy（Antigravity CLI）"; exit 1; }
PROMPT="$(cat "$PROMPT_FILE")"
bash "$SKILL_DIR/scripts/facts_check.sh" nb3-agy --quiet || true

# ── 临时工作区 + 参考图 ──────────────────────────────────────────────────────
WORK="$(mktemp -d /private/tmp/agy-draw.XXXXXX)"
REF_PATHS=()
i=0
for img in ${IMAGES[@]+"${IMAGES[@]}"}; do
  [ -f "$img" ] || { echo "ERROR: 参考图不存在: $img"; exit 2; }
  i=$((i + 1)); ext="${img##*.}"
  cp "$img" "$WORK/ref$i.$ext"
  REF_PATHS+=("$WORK/ref$i.$ext")
done
NAME="draw_$(date +%s)_$$"

ARGS="- Prompt: the text between <<<PROMPT and PROMPT>>>, passed VERBATIM — do not rewrite, expand, translate or shorten it.
- ImageName: $NAME"
[ -n "$ASPECT" ] && ARGS="$ARGS
- AspectRatio: $ASPECT"
if [ "${#REF_PATHS[@]}" -gt 0 ]; then
  ARGS="$ARGS
- ImagePaths: $(printf '%s, ' "${REF_PATHS[@]}" | sed 's/, $//')"
fi

TASK="Call the generate_image tool exactly ONCE with these arguments:
$ARGS
Do not call any other tool. If generate_image fails, do NOT retry: reply FAILED with the error. If it succeeds, reply DONE.

<<<PROMPT
$PROMPT
PROMPT>>>"

INSTR="Invoke the image-generator subagent exactly once. Its prompt must be the text between <<<TASK and TASK>>>, copied verbatim.
Do nothing else: no other tools, no file operations, no retries. When it finishes, reply DONE or FAILED.

<<<TASK
$TASK
TASK>>>"

# ── 调 agy（无头）────────────────────────────────────────────────────────────
echo "agy 生成中（$NAME${ASPECT:+ · $ASPECT}${REF_PATHS:+ · 参考图 ${#REF_PATHS[@]} 张}）…"
set +e
(cd "$WORK" && agy -p "$INSTR" --model "$AGENT_MODEL" --output-format stream-json \
  --print-timeout "${TIMEOUT}s" >"$WORK/events.jsonl" 2>"$WORK/err.txt")
RC=$?
set -e

CONV="$(python3 -c '
import json,sys
for line in open(sys.argv[1]):
    try: e=json.loads(line)
    except ValueError: continue
    if e.get("event")=="init": print(e.get("conversation_id","")); break
' "$WORK/events.jsonl")"
[ -n "$CONV" ] || { echo "ERROR: 没拿到 conversation_id（agy 退出码 ${RC}），日志: $WORK/err.txt"; exit 1; }

# ── 等文件落盘（子 agent 可能晚于主进程结束写入）──────────────────────────────
FOUND=""
for _ in $(seq 1 30); do
  FOUND="$(ls -t "$BRAIN/$CONV/${NAME}"_* 2>/dev/null | head -1 || true)"
  [ -n "$FOUND" ] && break
  sleep 2
done
if [ -z "$FOUND" ]; then
  echo "ERROR: 没有生成图片（agy 退出码 ${RC}）。最后回复:"
  python3 -c '
import json,sys
for line in open(sys.argv[1]):
    try: e=json.loads(line)
    except ValueError: continue
    if e.get("event")=="result": print(e["result"].get("response","")[:500])
' "$WORK/events.jsonl"
  echo "日志: $WORK/events.jsonl"
  exit 1
fi
COUNT="$(ls "$BRAIN/$CONV/${NAME}"_* 2>/dev/null | wc -l | tr -d ' ')"
[ "$COUNT" -gt 1 ] && echo "WARN: 本次生成了 $COUNT 张（发生了重试），取最新一张"

# ── 复制到目标路径（.png 用 sips 转格式，其余原样复制 JPEG）────────────────────
mkdir -p "$(dirname "$OUT")"
case "${OUT##*.}" in
  png|PNG) sips -s format png "$FOUND" --out "$OUT" >/dev/null ;;
  *)       cp "$FOUND" "$OUT" ;;
esac
W="$(sips -g pixelWidth "$OUT" | awk '/pixelWidth/{print $2}')"
H="$(sips -g pixelHeight "$OUT" | awk '/pixelHeight/{print $2}')"
echo "saved: $OUT (${W}x${H})"
rm -rf "$WORK"

# ── 记画廊（订阅内，cost 记 0）────────────────────────────────────────────────
python3 "$SKILL_DIR/scripts/record.py" add \
  --out "$OUT" --prompt "$PROMPT" --model gemini-nano-banana-3 --backend agy \
  --cost 0 --size "${W}x${H}" ${ASPECT:+--aspect "$ASPECT"} \
  || echo "record.py failed (non-fatal)"
