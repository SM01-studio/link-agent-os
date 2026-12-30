# 04 Deposit Automation

## Who Deposits

Whoever did the work deposits. At task end, the agent extracts up to 3 memories following the extraction checklist in SPEC.md Section 6.

## Three-Layer Fallback

1. **Rules layer** (AGENTS.md): "Deposit at task end" is written into the entry rules every tool reads. Strong models (Codex, Antigravity) reliably follow this. Local models occasionally forget.
2. **Hook layer**: Each turn end advances the watermark. Session end (Codex/agent-a) triggers a background fallback scan. Hook config is written for all five tools.
3. **Nightly fallback** (launchd 23:00): Scans the day's session records across all five tools, finds gaps, deposits what was missed. **This layer doesn't depend on any tool's hook** — macOS's own scheduler runs it.

## deposit.sh

The unified deposit script. Every agent that wants to write a memory goes through it:

1. Acquire lock (mkdir-based, macOS compatible)
2. Scan for credentials (passwords, API keys, bank card numbers) — block if found
3. Write memory file with frontmatter
4. Regenerate INDEX.md
5. Git commit

## Why Not Full Auto-Extraction

Automatic extraction from conversation logs is unreliable — it produces noise, misses context, and burns tokens. The hybrid approach (agent自觉 + nightly fallback) is more reliable: the agent that did the work knows what's worth remembering; the nightly scan catches what was forgotten.

## Weekly Inspiration

Every Monday 08:00, `weekly-inspiration.sh` runs: collects the week's inbox materials + recent feedback memories, sends a prompt to the local model (llm-engine), generates 5-10 inspiration entries into the inspiration inbox. If no local model is running, it writes a placeholder with the prompt for manual execution.
