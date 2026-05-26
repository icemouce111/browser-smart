#!/bin/bash
# smart-snapshot.sh — 自动定位活跃标签页并生成操作快照
# 用法: bash smart-snapshot.sh [--limit N] [--details]

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

ACTIVE_JSON=$(bash "$SCRIPT_DIR/find-active-tab.sh" 2>/dev/null)
if [ $? -ne 0 ]; then
  echo '{"error":"failed to find active tab","ok":false}' >&2
  exit 1
fi

TAB_ID=$(echo "$ACTIVE_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin)['active_tab_id'])" 2>/dev/null)
if [ -z "$TAB_ID" ]; then
  echo '{"error":"no active tab id","ok":false}' >&2
  exit 1
fi

agent-browser-cli snapshot --tab "$TAB_ID" "$@"
