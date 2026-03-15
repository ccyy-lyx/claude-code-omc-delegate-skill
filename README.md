# claude-code-omc-delegate

这是一个 OpenClaw Skill，用来让 龙虾调用本地 Claude Code CLI 写代码。

支持三种触发指令

/code 直接调用 Claude Code 执行任务

/omc 调用 Claude Code，并尽量用 oh-my-claudecode@omc 的编排方式跑起来

/ccg 调用 Claude Code，并触发 OMC 的 ccg 工作流

ccg 降级规则

ccg 工作流通常需要 tmux 来拉起并行工作者。如果当前系统没有 tmux，/ccg 会自动降级为 autopilot 模式来执行任务。

项目路径可以不写

默认允许不带项目路径。

如果消息里没有项目路径，只写了项目名，就会从记忆文件里找这个项目对应的路径，然后把路径发出来让你确认。

如果既没写路径也没写项目名，就会先问清楚要操作哪个项目。

脚本层面支持只给项目名

invoke-claude.ps1 支持用 -ProjectName 自动映射到路径。映射来源是 references/project-paths.json。

使用格式

可以直接带路径

/code D:\workspace\ZhiShu 修复 xxx 报错并跑 npm test

/omc D:\workspace\ZhiShu 实现一个新功能，补测试，提交信息用中文

/ccg D:\workspace\ZhiShu 做一次安全审查，列出风险并给出可直接合并的修复

也可以只写项目

/code ZhiShu 修复 xxx 报错并跑 npm test

/omg 智枢 实现一个新功能，补测试

还可以不写项目

/code 修复单测失败并把 npm test 跑绿

这种写法会先让你确认要对哪个项目动手。

脚本说明

本 skill 自带一个 PowerShell 脚本，专门用来在 PowerShell 5.1 环境里稳定执行 claude 命令。

脚本路径

C:\Users\Administrator\.openclaw\workspace\skills\claude-code-omc-delegate\scripts\invoke-claude.ps1

脚本参数说明

-Mode 只能是 code / omc / ccg。ProjectDir 或 ProjectName 二选一。-Task 是要做的事。-Continue 用来续跑同一个 Claude Code 会话。其余参数都有默认值。

发布到 GitHub

这个目录本身就是一个可直接提交的仓库内容。初始化 git 后推到你的 GitHub 即可。
