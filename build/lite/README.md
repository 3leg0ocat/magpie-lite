# magpie-lite

[yetone/magpie](https://github.com/yetone/magpie) 的 Windows x64 发行版，基于上游发布版本，修改如下。

## 修改

- **更新**：移除自动更新、更新检查和 What's new。
- **隐私**：不发送使用统计。
- **供应商**：“添加供应商”仅列出以下选项，并移除赞助商推荐。
  - 官方：Anthropic、OpenAI、Google Gemini、DeepSeek、xAI、Kimi、智谱 / Z.ai、MiniMax、阿里云百炼
  - OpenCode：OpenCode Go、OpenCode Zen
  - 本地：Ollama、LM Studio、oMLX、MLX-Serve
  - Remote magpie
- **分享**：不运行 Artifacts；路由组、规则和 Instructions 都不能分享到 usemagpie.ai，也不显示画廊；路由组仍可复制为文本或从文本导入。
- **资源库**：仅保留 MCP 服务器和技能。其余功能（Instructions、Memory、Hooks、环境变量、子代理、斜杠命令、规则、Claude 插件、RTK、billion-context、context-mode、Pi packages、omp 插件）不显示，也不在后台运行或同步到各 agent。

订阅、插件、自定义供应商和已有配置不受影响。

## 第三方组件

Microsoft.Windows.Console.ConPTY 1.25.260930003，MIT 许可，见 [ConPTY-LICENSE.txt](https://github.com/3leg0ocat/magpie-lite/blob/lite/windows/build/lite/ConPTY-LICENSE.txt)。
