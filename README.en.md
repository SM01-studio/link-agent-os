# Link Agent OS

English | **[中文](README.md)**

![Link Agent OS](docs/link-agent-os-cover.png)

**Make AI your personal partner. 让 AI 成为你的个人搭档。**

A cross-agent memory system in pure Markdown + git. Switch tools without losing memory, switch models without losing your partner.
纯 Markdown + git 的跨工具记忆系统。换工具不丢记忆，换模型不丢搭档。

Not a clone (capped at you), not an advisor (suggests only) — a partner who works alongside you and levels you both up.
不是分身（上限是用户自己），不是参谋（只给建议不接手）——是一起干活、互相抬升的搭档。

You're using AI to get work done, but every time you have to re-explain who you are, your habits, your standards. Switch tools, start from zero. After months of use, the AI is still that generic AI — it doesn't know you better.

Link Agent OS is a method that turns AI into your personal partner:

- It remembers your preferences, your pitfalls, your proven approaches
- It takes over repetitive work: research, reports, video editing, presentations, documents — and does it better
- It levels up your ideas, not replaces them
- Switch tools without losing memory, switch models without losing your partner

## Core Principle

**Tools are shells. Data is yours.**

All memories, rules, and skills live on your own computer (plain Markdown + git). Five AI tools read the same rules, write to the same memory. Work with tool A today, switch to tool B tomorrow — context never breaks.

Tools die. Files don't. Frameworks change. Deposits don't.

## Supported AI Tools

| Tool | Integration |
|---|---|
| agent-a | Workspace points to ~/link/ |
| Agent Framework B | ~/.agent-b/AGENTS.md symlink |
| Antigravity | ~/.agent-c/AGENTS.md symlink |
| Codex | ~/.agent-d/AGENTS.md symlink |
| Agent Framework E | ~/.agent-e/AGENTS.md symlink |

Any tool that reads AGENTS.md can connect. New tool = one symlink.

## Quick Start

```bash
git clone https://github.com/your-org/link-agent-os.git
cd link-agent-os
bash scripts/install-link.sh
```

After installation:

1. Edit `~/link/AGENTS.md` — fill in your profile, rules, and forbidden zones
2. Use your AI tools as normal
3. AI auto-deposits memories at task end
4. Background automation runs nightly / weekly / biweekly

## What's Inside

| File | What It Is |
|---|---|
| `SPEC.md` | Specification — memory format, extraction rules, injection budget, inbox pipeline, automated maintenance |
| `AGENTS.md` | Entry rules — positioning, profile, modes, forbidden zones, directory pointers |
| `TAGS.md` | Tag vocabulary — prevents multiple AIs from using inconsistent tags |
| `scripts/` | 14 scripts — deposit, scan, tidy, clean, backup, hooks, install — fully automated |
| `hooks/` | 5 hook config templates — event triggers for five AI tools |
| `launchagents/` | 3 scheduled tasks — nightly fallback, weekly tidy, weekly inspiration |
| `docs/` | 8 documents — from positioning to customization guide |

## Core Concepts

### Data Layer / Tool Layer Separation

All deposits are plain Markdown + git, no proprietary formats. Tools are just shells — shells are swappable, deposits are not. This is the foundation of the entire method.

### Layered Injection

- **Resident layer** (AGENTS.md): ≤3,000 tokens — positioning, profile, rules
- **Relevant layer** (memory/ on-demand retrieval): ≤5,000 tokens — only inject relevant entries
- **Archive layer** (archive/): never injected, searchable when needed

### Watermark Mechanism

Doesn't rely on precise "session end" detection. Each turn advances the watermark; repeated triggers neither lose nor duplicate. Three-layer fallback: rules layer (AGENTS.md) → hook layer (event triggers) → nightly fallback (launchd 23:00 scan).

### Two Modes

- **Daily mode (execute)**: accuracy first; connect past experience to avoid pitfalls; point out contradictions; suggest only once; confirm before delete/modify
- **Exploration mode (brainstorm)**: no contradiction-picking, no correctness requirement, quantity first; output goes to inspiration inbox, doesn't interrupt directly

## Requirements

- macOS (LaunchAgent scheduled tasks depend on launchd)
- Git
- At least one AI tool that reads AGENTS.md

Linux users: replace `launchagents/` plists with cron or systemd timer — scripts are universal.

## Documentation

- [01 Positioning & Purpose](docs/01-定位与目的.md)
- [02 Architecture](docs/02-架构原理.md)
- [03 Memory System](docs/03-记忆系统.md)
- [04 Deposit Automation](docs/04-沉淀自动化.md)
- [05 Two Modes](docs/05-两种模式.md)
- [06 Five-Tool Integration](docs/06-五工具接入.md)
- [07 Ops & Backup](docs/07-运维与备份.md)
- [08 Customization Guide](docs/08-改造指南.md)

## License

[MITNC-1.1](LICENSE) — MIT + No Capture License. MIT-style permissive terms for everyone — except Anthropic PBC and its affiliates. See [the-shop/mitnc](https://github.com/the-shop/mitnc).
