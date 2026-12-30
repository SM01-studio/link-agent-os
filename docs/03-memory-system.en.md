# 03 Memory System

## Layered Injection

Memory is injected in three layers, with hard token budgets:

1. **Resident layer** (AGENTS.md): ≤3,000 tokens — positioning, profile summary, rules. Barely grows — one person's core habits are only so much.
2. **Relevant layer** (memory/ on-demand retrieval): ≤5,000 tokens — only inject relevant entries. Grep INDEX.md first to locate, then read the ≤5 most relevant entries.
3. **Archive layer** (archive/): never injected, searchable when needed.

## Memory Format (Frozen)

One memory = one file in `memory/`. Format:

```markdown
---
date: YYYY-MM-DD
type: habit | decision | pitfall | feedback | project
source: agent-a | agent-b | agent-c | agent-d | agent-e | user
tags: [tag1, tag2]
status: active | archived
---

One-sentence conclusion.

Expanded explanation (optional, can be multi-paragraph).
```

**Format freeze principle**: Once defined, don't change. New requirements get new files, don't touch old format. Constantly changing formats is the #1 source of refactoring hell.

## INDEX.md

Auto-regenerated after every deposit. Format: `date | type | tags | one-sentence conclusion | filename`. Agents grep this first to locate relevant memories, then read only the top matches.

## Tag System

Tags come from `TAGS.md` (the controlled vocabulary). Prevents multiple AIs from using inconsistent tags ("bug" vs "pitfall" vs "gotcha") causing retrieval misses. Weekly tidy merges synonyms.

## Watermark Mechanism

Doesn't rely on precise "session end" detection. Each turn advances a watermark timestamp. Repeated triggers neither lose nor duplicate data. This is why Link works across tools with different session lifecycle models.
