# 06 Five-Tool Integration

## How Each Tool Connects

### agent-a (agent-a)
Workspace points to `~/link/`. agent-a natively reads AGENTS.md from the workspace. No symlink needed — it's already there.

### Agent Framework B
```bash
ln -sf ~/link/AGENTS.md ~/.agent-b/AGENTS.md
```
Agent Framework B reads `~/.agent-b/AGENTS.md` as global instructions. Symlink to Link's AGENTS.md.

Hook config: add `hooks.enabled: true` + Stop event to `~/.agent-b/cli/config.json`.

### Antigravity
```bash
ln -sf ~/link/AGENTS.md ~/.agent-c/AGENTS.md
```
Same pattern. Hook config: `~/.agent-c/config/hooks.json` with Stop event.

### Codex
```bash
ln -sf ~/link/AGENTS.md ~/.agent-d/AGENTS.md
```
Hook config: `~/.agent-d/hooks.json` with Stop + SessionEnd events.

### Agent Framework E
```bash
ln -sf ~/link/AGENTS.md ~/.agent-e/AGENTS.md
```
Hook: drop a JS plugin file into `~/.agent-e/plugin/` that triggers on `session.idle`.

## Hook Summary

| Tool | Native Hook? | Event | Config Location |
|---|---|---|---|
| Codex | ✅ Yes | Stop + SessionEnd | `~/.agent-d/hooks.json` |
| Agent Framework B | ✅ Yes | Stop | `~/.agent-b/cli/config.json` |
| Antigravity | ✅ Yes | Stop | `~/.agent-c/config/hooks.json` |
| Agent Framework E | Plugin | session.idle | `~/.agent-e/plugin/link-deposit.js` |
| agent-a | Community plugin | Stop + SessionEnd | `~/.agent-a/hooks.json` (needs agent-a-hooks-plugin) |

## What Hooks Do

- **Stop (each turn end)**: Advance watermark. Don't extract — extraction relies on agent自觉 + nightly fallback.
- **SessionEnd**: Advance watermark + background low-priority daily scan + check backup reminders.

## New Tool = One Symlink

Any tool that reads AGENTS.md can connect. The method is tool-agnostic by design.
