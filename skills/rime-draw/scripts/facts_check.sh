#!/usr/bin/env bash
# facts_check.sh — 查 reference/facts.json 里的事实（单价 / 端点 / 上限），并提醒是否过期。
#
# 用法:
#   bash facts_check.sh                    # 只报全量复核是否过期
#   bash facts_check.sh list               # 列出全部别名
#   bash facts_check.sh <别名|model-id>    # 打印该模型的事实 + 过期提醒（如 gi25s、nb3、ideogram/v4）
#   bash facts_check.sh <别名> --probe     # 另对它的 fal 端点做一次免费的 schema GET（不带 key、不出图）
#   bash facts_check.sh <别名> --quiet     # 不打印事实本体，只打印提醒（脚本内部调用用）
#
# 只提醒、不拦截：任何情况都退出 0，可以放心在 set -e 的脚本里调。
set -uo pipefail

FACTS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/reference/facts.json"
command -v jq >/dev/null || { echo "facts_check: 没有 jq，跳过"; exit 0; }
[ -f "$FACTS" ] || { echo "facts_check: 找不到 $FACTS，跳过"; exit 0; }
jq -e . "$FACTS" >/dev/null 2>&1 || { echo "facts_check: facts.json 不是合法 JSON，跳过"; exit 0; }

KEY=""; PROBE=0; QUIET=0
for a in "$@"; do
  case "$a" in
    --probe) PROBE=1 ;;
    --quiet) QUIET=1 ;;
    *) [ -n "$KEY" ] || KEY="$a" ;;
  esac
done

days_since='def days: if . == null then null else ((now - (strptime("%Y-%m-%d") | mktime)) / 86400 | floor) end;'

# ── 全量复核是否过期 ─────────────────────────────────────────────────────────
jq -r "$days_since"'
  (.reviewed_at | days) as $d
  | if $d > .stale_after_days
    then "⚠ rime-draw 的事实已 \($d) 天没全量复核（上次 \(.reviewed_at)，阈值 \(.stale_after_days) 天）。先问用户要不要现在复核（流程见 \(.review_guide)）；不复核就在报价时注明「价格核于 \(.reviewed_at)」。"
    else "facts: 上次全量复核 \(.reviewed_at)（\($d) 天前）"
    end' "$FACTS" || true

[ -n "$KEY" ] || exit 0

if [ "$KEY" = "list" ]; then
  jq -r '.models | to_entries[] | "\(.key)\t\(.value.name)\t\(.value.ids | to_entries | map("\(.key)=\(.value)") | join(" "))"' "$FACTS" || true
  exit 0
fi

# ── 按别名或任意一个 id 找模型 ───────────────────────────────────────────────
ALIAS="$(jq -r --arg k "$KEY" '
  .models | to_entries[]
  | select(.key == $k or ([.value.ids[]] | index($k)))
  | .key' "$FACTS" | head -1)"
if [ -z "$ALIAS" ]; then
  echo "facts: 没有「${KEY}」的记录——这个模型的单价 / 端点未核实，先到官方页核对再报价"
  exit 0
fi

# 事实本体（price_ref 展开成实际价表）
[ "$QUIET" -eq 1 ] || jq --arg a "$ALIAS" '
  . as $root
  | .models[$a]
  | if .price_ref then . + { price: $root.price_tables[.price_ref] } | del(.price_ref) else . end
  | { alias: $a } + .' "$FACTS" || true

# 单条过期 / 未核实提醒
jq -r --arg a "$ALIAS" "$days_since"'
  . as $root
  | .stale_after_days as $max
  | .models[$a]
  | (if .price_ref then $root.price_tables[.price_ref] else .price end) as $p
  | [ { what: "单价", f: $p }, { what: "上限 / 参数", f: .limits } ][]
  | select(.f != null)
  | (.f.verified_at | days) as $d
  | if .f.basis == "unverified" or $d == null then "⚠ \(.what)未核实，报价时说明"
    elif $d > $max then "⚠ \(.what)核于 \(.f.verified_at)（\($d) 天前，依据 \(.f.basis)），已过期，报价时注明日期"
    elif .f.basis == "measured" or .f.basis == "fal-same-rate" then "ℹ \(.what)依据是 \(.f.basis)（\(.f.verified_at)），不是官方来源，以实际为准"
    else empty end' "$FACTS" || true

# ── 可选：探测 fal 端点还在不在（公开 schema，不带 key，不产生费用）────────────
if [ "$PROBE" -eq 1 ]; then
  jq -r --arg a "$ALIAS" '.models[$a].ids | to_entries[] | select(.key | startswith("fal")) | .value' "$FACTS" \
  | while IFS= read -r EP; do
      [ -n "$EP" ] || continue
      CODE="$(curl -s -o /dev/null -m 15 -w '%{http_code}' "https://fal.ai/api/openapi/queue/openapi.json?endpoint_id=$EP" || echo 000)"
      if [ "$CODE" = "200" ]; then echo "probe: $EP 存在"
      else echo "⚠ probe: $EP 返回 HTTP ${CODE}——端点可能已下线或改名，先核对再用"; fi
    done
fi
exit 0
