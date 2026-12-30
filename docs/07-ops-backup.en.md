# 07 Ops & Backup

## User Doesn't Touch Terminal

All terminal operations (git, directory maintenance, cleanup, script execution) are handled by the working agent. This is SPEC.md Section 12.

1. **Viewing = asking, not typing.** Want to know "what was deposited recently?" Ask any agent. It reads git log and summarizes.
2. **Fixed operations = scripts.** Every-time-the-same operations are written as scripts in `scripts/`. Agents run scripts, not improvise.
3. **Delete scripts = dry-run first.** Scripts that delete things must be reviewed by the user and run in dry-run mode first.
4. **Local model for chores.** Extraction, registration, tidying — background work prioritizes local models to save cloud tokens.
5. **Single-threaded writes.** All writes to ~/link/ go through the unified deposit script, which uses a lock file to make "write file → regenerate index → git commit" an atomic transaction.

## Backup: Local Only, No Cloud

Weekly tidy checks repo size and days since last backup. When thresholds are exceeded (30 days or 50MB growth), it reminds the user to plug in an external drive. User says "backup" — agent runs `backup.sh` to copy ~/link/ completely (including .git history) to the drive.

Why no cloud? The data is yours. Cloud introduces a third party, sync conflicts, and subscription costs. An external drive in a drawer is simpler and more private.

## Rollback

Something went wrong? Tell any agent: "Link memories are messed up, roll back to last week's state." The agent:

1. `git log --oneline` to see history
2. Find the target point
3. `git checkout <commit> -- memory/` to restore the memory directory
4. Or `git revert <commit>` to undo a specific deposit

## Git History as Memory Insurance

Git is Link's memory insurance, not your daily tool. Agent commits automatically during work. You only touch git when you want to roll back, backup, or view history — and even then, you just tell the agent.
