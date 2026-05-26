#!/bin/bash
# find-active-tab.sh — 找到 Chrome 中用户当前正在浏览的标签页
# 依赖: agent-browser-cli

TABS_JSON=$(agent-browser-cli tabs 2>/dev/null)
if [ $? -ne 0 ]; then
  echo '{"error":"agent-browser-cli tabs failed","ok":false}' >&2
  exit 1
fi

TAB_IDS=$(echo "$TABS_JSON" | python3 -c "
import sys,json
tabs=json.load(sys.stdin)['result']['metadata']['tabs']
for t in tabs:
    print(t['tab_id'])
")

for tid in $TAB_IDS; do
  RESULT=$(agent-browser-cli exec --tab "$tid" 'return JSON.stringify({v:document.visibilityState,t:document.title,u:location.href})' 2>/dev/null)
  if [ $? -ne 0 ]; then continue; fi
  
  JS_RETURN=$(echo "$RESULT" | python3 -c "import sys,json; print(json.load(sys.stdin)['result']['js_return'])" 2>/dev/null)
  VISIBLE=$(echo "$JS_RETURN" | python3 -c "import sys,json; print(json.load(sys.stdin).get('v','hidden'))" 2>/dev/null)
  
  if [ "$VISIBLE" = "visible" ]; then
    echo "$RESULT" | python3 -c "
import sys,json
data = json.load(sys.stdin)
info = json.loads(data['result']['js_return'])
print(json.dumps({
    'ok': True,
    'active_tab_id': data['result']['tab_id'],
    'session_key': data['result']['session_key'],
    'title': info.get('t',''),
    'url': info.get('u','')
}))
"
    exit 0
  fi
done

echo '{"error":"no visible tab found","ok":false}' >&2
exit 1
