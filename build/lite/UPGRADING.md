# 何时随上游更新

lite 不跟每个上游版本。每次准备升级前，先看 `git log <当前基线>..<上游新 tag>`（当前基线：`git describe --tags --abbrev=0 --match 'v[0-9]*' --exclude '*-*'`），把有价值的改动列给用户。价值不高就不升级，告诉用户新版有什么、为什么跳过。

## 算有价值（至少一条）

- **修了本机在用的路径**。先用 `magpie providers`、`magpie status` 和 `magpie groups` 看本机实际在用什么，再对照改动。2026-12-11 时本机在用：
  - Claude Code 订阅，经 Claude 订阅桥接（`internal/claudetui`、`internal/gateway/claude_subscription.go`）供 Pi 使用；
  - OpenCode Go，以及建在它上面的路由组；
  - Antigravity（agy TUI 插件）；
  - Windows 上的托盘和窗口。
- **本机 Claude Code 新版本需要的适配**：完整性检查、tap/preload、状态行等。升级 Claude Code 后如果 `build/lite/e2e.py` 不过，就要跟。
- **安全修复**。
- **明显降低内存或 CPU**：lite 常驻托盘，长期运行的占用要算。

## 不算价值

- 新增的 agent 或供应商，本机没用的；
- lite 隐藏或不运行的部分：资源库里 MCP 服务器和技能以外的功能、记忆、Artifacts、分享、自动更新、统计（见 `README.md`）；
- 只在 macOS、Linux、Termux 上生效的改动；
- 测试、文档、`LESSONS.md`、贡献者名单。

## 不升级时

lite 自己的修复照样可以发：`build/lite/upgrade.sh <当前基线 tag>` 不 rebase，只跑检查和打包，再推送、运行 `build/lite/release.sh`。
