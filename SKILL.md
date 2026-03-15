---
name: claude-code-omc-delegate
description: "在 OpenClaw 里把本机 Claude Code 当作编码执行器使用。识别并处理 /code、/omc（兼容 /omg）以及 /ccg 指令。/code 直接调用 claude -p 执行；/omc 会在调用 claude -p 时引导使用 oh-my-claudecode@omc 的编排方式；/ccg 会调用 OMC 的 ccg 工作流。允许不带项目路径：未提供时先二次确认；只提供项目名时先从记忆文件检索出项目路径再二次确认。适用于写代码、改代码、跑测试、修 Bug。"
---

这个 skill 只做一件事，把编程任务交给本机 Claude Code CLI。

消息以 /code、/omc、/omg、/ccg 开头时，先从用户消息里解析项目与任务。

如果用户直接给了项目路径，用它作为工作目录。

如果用户没给项目路径，只给了项目名，就去记忆文件里查这个项目对应的路径。查到唯一候选时，把路径回显给用户做二次确认。查不到或有多个候选时，先问清楚再执行。

如果用户既没给路径也没给项目名，就先让用户确认要操作哪个项目。

执行层建议走脚本，避免 PowerShell 版本差异导致 && 不可用。

脚本位置：skills/claude-code-omc-delegate/scripts/invoke-claude.ps1

调用约定：

当用户用 /code 时，任务原样交给 claude -p。

当用户用 /omc 或 /omg 时，任务交给 claude -p，并尽量用 autopilot: 或 ralph: 这类关键词触发 OMC 编排。任务本身如果已经以 autopilot:、ralph:、team、ccg 等开头，就不重复加前缀。

当用户用 /ccg 时，任务交给 claude -p，并用 ccg 关键词触发 OMC 的 ccg 工作流。任务本身如果已经以 ccg 开头，就不再重复加前缀。

示例（给执行层用的命令写法）：

powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Administrator\.openclaw\workspace\skills\claude-code-omc-delegate\scripts\invoke-claude.ps1" -Mode code -ProjectDir "D:\lyx\workspace\ZhiShu" -Task "修复 flow run --real 的报错，并跑 npm test"

powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Administrator\.openclaw\workspace\skills\claude-code-omc-delegate\scripts\invoke-claude.ps1" -Mode omc -ProjectDir "D:\lyx\workspace\ZhiShu" -Task "实现一个新的 deliver 子命令，并补单测"

powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Administrator\.openclaw\workspace\skills\claude-code-omc-delegate\scripts\invoke-claude.ps1" -Mode ccg -ProjectDir "D:\lyx\workspace\ZhiShu" -Task "做一次安全审查，列出风险并给出可直接合并的修复"
