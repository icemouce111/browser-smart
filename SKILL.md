---
name: browser-smart
description: "基于 agent-browser-cli 的智能浏览器操控。自动追踪用户当前活跃标签页（document.visibilityState），解决 agent-browser-cli scan 不跟踪手动切标签的已知缺陷。每次浏览器操作前自动定位活跃标签。"
version: 1.0.0
author: 学山 & Hermes
source: developed-from-agent-browser-cli
tags: [browser, chrome, web, agent-browser-cli]
platforms: [macos, linux]
metadata:
  hermes:
    related_skills: [agent-browser-cli]
---

# browser-smart — 智能浏览器操控

基于 `agent-browser-cli` 的增强包装，核心解决一个痛点：**agent-browser-cli 的 `scan` 不追踪用户在 Chrome 中的手动标签切换。**

## 使用原则

每次浏览器操作前，先用 `scripts/find-active-tab.sh` 定位用户真正在看的标签页，然后再执行具体操作。

## 标准流程

```bash
# 1. 找到活跃标签页
ACTIVE=$(bash ~/.hermes/skills/browser-smart/scripts/find-active-tab.sh)
TAB_ID=$(echo "$ACTIVE" | python3 -c "import sys,json; print(json.load(sys.stdin)['active_tab_id'])")

# 2. 对活跃标签页执行操作
agent-browser-cli scan --tab "$TAB_ID" --text-only
agent-browser-cli snapshot --tab "$TAB_ID" --limit 200
agent-browser-cli click --tab "$TAB_ID" '@e1'
agent-browser-cli fill --tab "$TAB_ID" '@e2' '搜索内容'
```

## 常用命令（带自动定位）

### 扫描当前页面
```bash
TAB=$(bash ~/.hermes/skills/browser-smart/scripts/find-active-tab.sh | python3 -c "import sys,json; print(json.load(sys.stdin)['active_tab_id'])")
agent-browser-cli scan --tab "$TAB" --text-only
```

### 截图当前页面
```bash
TAB=$(bash ~/.hermes/skills/browser-smart/scripts/find-active-tab.sh | python3 -c "import sys,json; print(json.load(sys.stdin)['active_tab_id'])")
agent-browser-cli screenshot --tab "$TAB" --out /tmp/page.png
```

### 在活跃标签页执行 JS
```bash
TAB=$(bash ~/.hermes/skills/browser-smart/scripts/find-active-tab.sh | python3 -c "import sys,json; print(json.load(sys.stdin)['active_tab_id'])")
agent-browser-cli exec --tab "$TAB" 'return document.title'
```

## 工作原理

`find-active-tab.sh` 遍历 Chrome 所有标签页，对每个执行 `document.visibilityState`。`visibilityState === 'visible'` 的就是用户当前正在浏览的标签页。这比 agent-browser-cli 内部记录的 "active tab" 更准确，因为它来自浏览器原生 API。

## 依赖

- `agent-browser-cli` — 已安装
- Chrome 扩展 `tmwd_cdp_bridge` — 已加载

## 常见问题

**Q: 为什么不用 agent-browser-cli scan 的默认行为？**
A: agent-browser-cli 的 "active tab" 是 CLI 内部状态（最后一次 CLI 操作的标签页），不是用户手动在 Chrome 中切到的标签页。`visibilityState` 才是真实的。

**Q: 和 agent-browser-cli skill 的关系？**
A: browser-smart 是 agent-browser-cli 的上层包装。底层命令仍用 agent-browser-cli，但增加了自动标签定位。
