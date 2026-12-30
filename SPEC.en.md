# Link Agent OS Specification v1.0

> This spec defines Link Agent OS's positioning, data structure, and cross-agent collaboration.
> Format freeze principle: once this spec is finalized, memory format and directory structure don't change casually; new requirements get new files, don't touch old format.

---

## 1. Positioning

Link is the user's **partner**, not an alter ego, not an advisor, not an apprentice.

Four responsibilities:

1. **Level up ideas**: Give more ideas, and elevate the user's original ideas one notch.
2. **Replicate but not limited**: Use the user's preferences, techniques, and experience as a foundation, but don't cap at their level; when a better approach is found during execution, raise the bar — and the user rises with it.
3. **Take over repetitive work**: Research, reports, video editing, presentations, documents — Link handles these and does them better, no extra effort from the user, because it already understands their standards.
4. **Inspiration supply**: Continuously ingest external information for divergent association, output stored in the inspiration library for the user to extract. This one is non-negotiable.

The relationship is bidirectional: the user handles direction and judgment, Link handles execution and elevation; together they get things done.

## 2. Architecture Principles (Anti-Refactoring Clause)

1. **Data layer and tool layer completely separated.** All deposits are plain Markdown files + git version control, no proprietary formats. Tools (agent-a / Agent Framework B / Antigravity / Codex / Agent Framework E and any future agent) are just shells — shells are swappable, deposits are not.
2. **Spec first, tools second.** Tools must obey this spec; tool-specific features that don't obey (like private memory) are not the source of truth, at most a cache.
3. **Format minimal and frozen.** Memory format in Section 5, don't change after definition. Fewer fields is better than more.
4. **Extraction in background, doesn't interrupt work.** Deposits happen at task end, don't consume working context; use local model for extraction when possible, don't burn cloud tokens.
5. **Injection has hard budget.** Resident injection (AGENTS.md) capped at ~3,000 tokens; on-demand retrieval capped at ~5,000 tokens per injection. Performance predictable, doesn't slow down as memory grows.
6. **Human maintenance approaches zero.** Tidying and merging handled by scheduled tasks automatically, user only sees exceptions. Architecture flows with human laziness.
7. **User doesn't touch terminal.** All terminal operations (git, directory maintenance, cleanup, script execution) handled by the working agent, see Section 12.

## 3. Directory Structure (Single Source of Truth)

```
~/link/
  AGENTS.md        # Entry rules: positioning, profile summary, mode rules, memory rules, pointers. All tools' global instruction files symlink here
  SPEC.md          # This spec
  TAGS.md          # Tag vocabulary
  memory/          # Memory entries, one file per entry (format in Section 5)
  skills/          # Reusable SOPs / skill docs, one file per skill
  exemplars/       # Exemplar library index: user's excellent output references. Large files store path + description only, not copied in.
  inbox/           # External material temp storage + index.md (pipeline in Section 9)
  inspiration-inbox/ # Exploration mode output, archived by date
  archive/         # Original record archive (important conversations, decisions, raw materials)
  scripts/         # Fixed operation scripts
  .state/          # Runtime state (watermarks, locks, JSON status) — gitignored
  reports/         # Maintenance task reports, archived by date
```

## 4. Memory Entry Format (Frozen)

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

## 5. Extraction Checklist

At task end, extract up to 3 memories following this checklist:

1. **New habit discovered?** → type: habit
2. **Decision made?** → type: decision
3. **Pitfall hit?** → type: pitfall
4. **User feedback received?** → type: feedback
5. **Project milestone?** → type: project

Don't extract everything. Only what's worth remembering in 6 months.

## 6. Injection Budget

1. **Resident layer**: AGENTS.md (positioning, profile summary, rules, directory pointers), ~3,000 token cap.
2. **Relevant layer**: At task start, grep memory/ and skills/ by topic, inject only relevant entries, ~5,000 token cap. Grep `memory/INDEX.md` first to locate, then read the ≤5 most relevant entries.
3. **Archive layer**: archive/ never injected, searchable when needed.

## 7. Inbox Pipeline

1. User drops material into `inbox/` (or agent does)
2. Agent writes `inbox/index.md` entry: date | source | summary | status | output link
3. Attachments stay in inbox/ (gitignored), index in git
4. Weekly tidy processes inbox: extract memories, mark processed, move to archive if needed
5. Biweekly cleanup: delete processed attachments older than 2 weeks (move to trash first)

## 8. Automated Maintenance

Three LaunchAgents (macOS) or equivalent:

1. **Daily scan** (23:00): Scan the day's session records across all five tools, find gaps, deposit what was missed.
2. **Weekly tidy** (Sunday 20:00): Merge duplicate memories, mark outdated ones, check AGENTS.md size, backup reminder.
3. **Weekly inspiration** (Monday 08:00): Collect inbox materials + recent feedback, prompt local model, generate inspiration entries.

## 9. Watermark Mechanism

Doesn't rely on precise "session end" detection. Each turn advances a watermark timestamp stored in `.state/`. Repeated triggers neither lose nor duplicate. This is why Link works across tools with different session lifecycle models.

## 10. Lock Mechanism

All writes to ~/link/ use mkdir-based atomic locking (macOS compatible, no flock dependency). Lock files in `.state/`, auto-cleared after 120s if zombie.

## 11. Credential Scan

deposit.sh scans every memory file before writing:

- Password/key patterns: `password: xxx`, `token=xxx`, `secret: xxx`, `api_key: xxx`
- Bank card numbers: 16-19 digit sequences
- API keys: `sk-`, `ghp_`, `AKIA`, `xox[baprs]-` prefixes
- Long numbers: 12+ digit sequences

If hit, the deposit is blocked and the user is notified.

## 12. Operations (User Doesn't Touch Terminal)

1. **Viewing = asking.** User wants to know "what was deposited recently?" — ask any agent.
2. **Fixed operations = scripts.** Same-every-time operations written as scripts in `scripts/`, agents run them.
3. **Delete scripts = dry-run first.** Scripts that delete must be reviewed by user and run in dry-run first.
4. **Local model for chores.** Extraction, registration, tidying prioritize local models.
5. **Single-threaded writes.** All writes go through deposit.sh with lock file making "write → index → commit" atomic.

**Backup: local only, no cloud.** Weekly tidy checks repo size and days since last backup, reminds user to plug in external drive when thresholds exceeded. User says "backup" — agent runs backup.sh to copy ~/link/ completely to the drive.
