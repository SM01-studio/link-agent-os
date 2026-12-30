# 02 Architecture

## Data Layer / Tool Layer Separation

This is the foundation of the entire method.

```
~/link/              ← Your data, always here
  AGENTS.md          ← Entry rules (shared by all tools)
  SPEC.md            ← Specification
  memory/            ← Memories
  skills/            ← Skills
  exemplars/         ← Exemplars
  ...

agent-a / Agent Framework B / Antigravity / Codex / Agent Framework E  ← Shells, swappable
```

All deposits are plain Markdown + git, no proprietary formats. Tools are just shells — shells are swappable, deposits are not.

## Spec First, Tools Second

Tools must obey the spec. Tool-specific private memory features (if any) are not the source of truth — at most a cache.

## Why This Design

1. **Prevents重构 (refactoring hell).** The #1 cause of abandoned personal AI systems is反复改格式 (constantly changing formats). Freeze the format, add new requirements as new files, never touch old ones.
2. **Tool-agnostic.** Any tool that reads AGENTS.md and writes to memory/ participates. No vendor lock-in.
3. **Future-proof.** When the next AI tool arrives, it's one symlink away. Your data doesn't care what shell it's in.
4. **Migration is trivial.** New computer: `git clone` your ~/link/ repo, run install-link.sh, done.
