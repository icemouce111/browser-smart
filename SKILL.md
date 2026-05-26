---
name: browser-smart
description: "基于 agent-browser-cli 的智能浏览器操控。自动追踪用户当前活跃标签页（document.visibilityState），一条命令完成定位+操作，避免扫错标签页。"
version: 1.1.0
author: 学山 & Hermes
source: developed-from-agent-browser-cli
tags: [browser, chrome, web, agent-browser-cli]
platforms: [macos, linux]
metadata:
  hermes:
    related_skills: [agent-browser-cli]
---

# browser-smart — 智能浏览器操控

基于 `agent-browser-cli` 增强。核心：**一条命令自动定位活跃标签页 + 执行操作，不再扫错标签。**

## 快速使用（推荐）

不再需要手动两步走，直接用 smart 命令：

```bash
# 扫描当前页面
bash scripts/smart-scan.sh --text-only

# 生成操作快照
bash scripts/smart-snapshot.sh --limit 200

# 执行 JS
bash scripts/smart-exec.sh 'return document.title'

# 截图
bash scripts/smart-scan.sh  # 先定位
# 然后 agent-browser-cli screenshot --tab <id> --out /tmp/page.png
```

## 底层命令（需要手动定位时）

```bash
# 只找活跃标签，不执行操作
bash scripts/find-active-tab.sh
# → {"ok":true, "active_tab_id":"...", "title":"...", "url":"..."}

# 然后用返回的 tab_id 执行任意 agent-browser-cli 命令
agent-browser-cli click --tab "$TAB_ID" '@e1'
agent-browser-cli fill --tab "$TAB_ID" '@e2" "搜索内容'
agent-browser-cli open https://example.com
```

## 工作原理

`find-active-tab.sh` 遍历 Chrome 所有标签页，对每个执行 `document.visibilityState`。值为 `visible` 的就是用户正在浏览的标签页。smart-*.sh 封装了「定位 → 操作」流程。

## 与同类工具的对比

| 工具 | 活跃标签追踪 | 说明 |
|------|-------------|------|
| agent-browser-cli | ❌ CLI 内部状态 | `scan` 默认扫的是 CLI 上次操作的标签 |
| Browser Relay | ✅ 扩展原生 API | `chrome.tabs.query({active:true})` |
| **browser-smart** | ✅ visibilityState | 为 agent-browser-cli 补上此能力 |

如果你用的是 Browser Relay（`@linsoai/browser-relay`），它原生支持活跃标签追踪，不需要本项目。

## 依赖

- `agent-browser-cli`（`npm install -g @sleepinsummer/agent-browser-cli`）
- Chrome 扩展 `tmwd_cdp_bridge`（已加载）

## 常见问题

**Q: 为什么不用 agent-browser-cli scan 的默认行为？**
A: 它的 "active tab" 是 CLI 内部状态，不跟踪用户手动切标签。`visibilityState` 来自浏览器原生 API，才是真实的。

**Q: 跟 agent-browser-cli skill 的关系？**
A: browser-smart 是上层包装，底层仍用 agent-browser-cli。smart-* 命令 = find-active + agent-browser-cli 原生命令。

## 常见错误

**在对话中直接用 agent-browser-cli scan（不带 --tab）扫到了旧页面。** 这通常发生在用户手动切标签页后。解决：始终用 `smart-scan.sh` 替代裸 `scan`。

## 致谢

- [agent-browser-cli](https://github.com/sleepinginsummer/agent-browser-cli) — 底层浏览器操控能力
- [GenericAgent](https://github.com/lsdefine/GenericAgent) — 浏览器桥接原始实现
- [Browser Relay](https://github.com/reliefeai/browser-relay) — 同类项目参考
