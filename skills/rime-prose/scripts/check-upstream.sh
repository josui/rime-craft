#!/usr/bin/env bash
# 列出 sources.md 里每个上游在「已看到」commit 之后的新提交。只读，不改任何文件。
# 用法: scripts/check-upstream.sh
set -euo pipefail

dir="$(cd "$(dirname "$0")/.." && pwd)"
sources="$dir/sources.md"

command -v gh >/dev/null || { echo "需要 gh CLI" >&2; exit 1; }

# 解析表格行：| owner/repo | 协议 | 取了什么 | 已看到 | 上次检查 |
grep -E '^\|[[:space:]]*[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+[[:space:]]*\|' "$sources" | while IFS='|' read -r _ repo _ _ seen checked _; do
  repo="$(echo "$repo" | xargs)"
  seen="$(echo "$seen" | xargs)"
  checked="$(echo "$checked" | xargs)"

  if ! out="$(gh api "repos/$repo/compare/$seen...HEAD" \
      --jq '"\(.ahead_by)\t" + ([.commits[] | "  \(.commit.author.date[:10]) \(.sha[:7]) \(.commit.message | split("\n")[0])"] | join("\n"))' 2>/dev/null)"; then
    echo "== $repo: 读取失败（仓库改名、删除或 commit 不存在）"
    continue
  fi

  ahead="${out%%$'\t'*}"
  commits="${out#*$'\t'}"
  if [ "$ahead" = "0" ]; then
    echo "== $repo: 无新提交（上次检查 $checked）"
  else
    echo "== $repo: $ahead 个新提交（上次检查 $checked，已看到 $seen）"
    echo "$commits"
  fi
done
