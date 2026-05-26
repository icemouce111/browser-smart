# browser-smart

面向 Hermes Agent 的智能浏览器操控 Skill，基于 `agent-browser-cli` 增强，解决原生 CLI 不追踪用户手动切标签的痛点。

智能标签追踪 · 浏览器感知 · Hermes Skill · agent-browser-cli 增强

## 解决什么问题

`agent-browser-cli` 的 `scan` 命令默认扫描的是「CLI 最后一次操作的标签页」，而不是用户在 Chrome 中手动切换到的标签页。用户在浏览器里点了几下切到别的标签，CLI 不知道。

**browser-smart** 通过浏览器原生 API `document.visibilityState` 实时定位用户真正在看的标签页，解决了这个错位问题。

## 快速开始

### 前置依赖

```bash
npm install -g @sleepinsummer/agent-browser-cli
```

并按照 [agent-browser-cli 安装说明](https://github.com/sleepinginsummer/agent-browser-cli/blob/main/AI_INSTALL.md) 加载 Chrome 扩展。

### 安装

```bash
# 安装到 Hermes
ln -sf $(pwd) ~/.hermes/skills/browser-smart
```

### 使用

```bash
# 找到用户当前正在浏览的标签页
bash scripts/find-active-tab.sh

# 返回 JSON:
# {"ok":true, "active_tab_id":"30178909", "title":"...", "url":"..."}

# 扫描当前活跃页面
TAB=$(bash scripts/find-active-tab.sh | python3 -c "import sys,json; print(json.load(sys.stdin)['active_tab_id'])")
agent-browser-cli scan --tab "$TAB" --text-only
```

## 工作原理

```
Chrome 标签页 A (hidden)  ← 用户不在看
Chrome 标签页 B (visible) ← 用户正在看 👁
Chrome 标签页 C (hidden)  ← 用户不在看

find-active-tab.sh → 遍历所有标签 → exec document.visibilityState → 找到 visible
```

## 目录结构

```
browser-smart/
├── README.md
├── LICENSE
├── SKILL.md                       ← Hermes Skill 定义
└── scripts/
    └── find-active-tab.sh         ← 活跃标签追踪脚本
```

## 致谢

- **[agent-browser-cli](https://github.com/sleepinginsummer/agent-browser-cli)** — 本项目作为其上层增强，底层操控能力完全依赖 agent-browser-cli。感谢 [sleepinginsummer](https://github.com/sleepinginsummer) 提供的优秀 CLI 工具。
- **[GenericAgent](https://github.com/lsdefine/GenericAgent)** — agent-browser-cli 的浏览器控制能力来源于此项目的 Web 工具链（TMWebDriver、simphtml、tmwd_cdp_bridge）。感谢 [lsdefine](https://github.com/lsdefine) 的开创性工作。

## 免责声明

本项目为个人开源实验项目，按 MIT 协议「按原样」提供，不提供任何明示或暗示的保证。使用者自行承担因使用本项目产生的任何风险，作者不对因使用本项目造成的任何损失负责。

本项目不包含 `agent-browser-cli` 的任何代码，仅为基于其 CLI 接口的脚本包装。`agent-browser-cli` 的版权和许可遵循其原始仓库的规定。

## 许可证

MIT License — 详见 [LICENSE](LICENSE)
