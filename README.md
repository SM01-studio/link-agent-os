# Link Agent OS

**[English](README.en.md)** | 中文

![Link Agent OS](docs/link-agent-os-cover.png)

**Turn AI into your personal partner. 让 AI 成为你的个人搭档。**

A cross-agent memory system in pure Markdown + git. Switch tools without losing memory, switch models without losing your partner. 纯 Markdown + git 的跨工具记忆系统，换工具不丢记忆，换模型不丢搭档。

Not a clone (capped at you), not an advisor (suggests only) — a partner who works alongside you and levels you both up. 不是分身（上限是用户自己），不是参谋（只给建议不接手）——是一起干活、互相抬升的搭档。

你在用 AI 干活，但每次都得重新解释你是谁、你的习惯、你的标准。换了工具，从零开始。用了几个月，AI 还是那个通用 AI——它不了解你。

Link Agent OS 是一套方法，把 AI 变成你的个人搭档：

- 它记住你的偏好、你踩过的坑、你验证过的做法
- 它接手重复工作：调研、报告、剪辑、演示、文档——而且做得更好
- 它把你的想法往上抬一阶，不是替代你
- 换工具不丢记忆，换模型不丢搭档

## 核心原则

**工具是壳，数据是你的。**

所有记忆、规矩、技能都存在你自己电脑上（纯 Markdown + git）。五个 AI 工具读同一套规矩，写同一个记忆库。今天用工具 A 干活，明天换工具 B——上下文不断。

## 核心能力

- **记忆抽取双引擎**：正则糙抽（零 token，每轮触发）+ local-llm语义提炼（独立进程，按需触发）
- **全自动沉淀**：开机/唤醒/白天时间点自动跑，不依赖手动触发
- **五工具共用**：AGENTS.md 软链 + hooks 全配，任意工具干活都沉淀
- **本地零成本**：local-llm跑本地服务，提炼走独立进程，不花钱

## 快速开始

```bash
git clone https://github.com/your-org/link-agent-os.git
cd link-agent-os
bash scripts/install-link.sh
```

## 架构

```
你的电脑（~/link/）
  ├── AGENTS.md          ← 规矩入口（五工具共享）
  ├── memory/            ← 记忆库（习惯/决定/坑/反馈/项目）
  ├── skills/            ← 可复用 SOP
  ├── scripts/           ← 自动化脚本
  │   ├── capture-sessions.py    ← 捞五工具会话全文
  │   ├── extract-hook.py        ← 正则糙抽（零 token）
  │   ├── summarize-sessions.py  ← local-llm语义提炼
  │   └── link-extract-trigger.sh ← 按需调度器
  ├── hooks/             ← 五工具 hooks 配置模板
  └── launchagents/      ← macOS 定时任务模板

五工具（agent-a / Agent Framework B / Codex / Antigravity / Agent Framework E）
  ├── 读 AGENTS.md（规矩）
  ├── 写 memory/（沉淀）
  └── hooks 触发 capture + extract + summarize
```

## 文档

| 文档 | 说明 |
|---|---|
| [SPEC.md](SPEC.md) | 完整规范（格式冻结、抽取清单、注入预算） |
| [AGENTS.md](AGENTS.md) | 规矩入口模板 |
| [docs/](docs/) | 8 篇详细文档（定位/架构/记忆/沉淀/模式/接入/运维/改造） |
| [TAGS.md](TAGS.md) | 标签体系 |

## 许可

MITNC-1.1（MIT + No Capture）——排除 Anthropic 及其关联实体。详见 [LICENSE](LICENSE)。
