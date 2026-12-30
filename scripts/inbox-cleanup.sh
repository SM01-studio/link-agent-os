#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; INBOX_DIR="$LINK_DIR/inbox"; TRASH_DIR="$HOME/.Trash/link-inbox-cleanup"; LOCK_DIR="$STATE_DIR/inbox-cleanup.lock"; WATERMARK_FILE="$STATE_DIR/inbox-cleanup.last"; INDEX_FILE="$INBOX_DIR/索引.md"
mkdir -p "$STATE_DIR" "$TRASH_DIR"
# 内联锁逻辑，不 source 外部文件
LOCK_DIR="$STATE_DIR/$(basename "$0").lock"
mkdir -p "$LOCK_DIR"
exec 9>"$LOCK_DIR/fd"
flock -n 9 || { echo "另一个实例在跑，退出"; exit 0; }
acquire_lock "$LOCK_DIR" 60 || { echo "[inbox-cleanup] 锁超时" >&2; exit 1; }

NOW=$(date +%s); LAST_RUN=0; [ -f "$WATERMARK_FILE" ] && LAST_RUN=$(cat "$WATERMARK_FILE")
DAYS_SINCE=$(( (NOW - LAST_RUN) / 86400 ))
if [ "$LAST_RUN" -gt 0 ] && [ "$DAYS_SINCE" -lt 12 ]; then echo "[inbox-cleanup] 距上次仅 ${DAYS_SINCE} 天，跳过"; release_lock "$LOCK_DIR"; exit 0; fi

CLEANED=0; MOVED=0
for f in "$INBOX_DIR"/*; do [ -f "$f" ] || continue; fname=$(basename "$f"); case "$fname" in 索引.md|.gitkeep) continue;; esac
fmod=$(stat -f %m "$f" 2>/dev/null || echo 0); age=$(( (NOW - fmod) / 86400 ))
if [ "$age" -ge 14 ]; then
    if [ "${1:-}" = "--dry-run" ]; then echo "[inbox-cleanup] DRY-RUN: $fname (${age}d)"; MOVED=$((MOVED+1)); continue; fi
    dest="$TRASH_DIR/$(date +%Y%m%d)-$fname"; mv "$f" "$dest"; CLEANED=$((CLEANED+1)); echo "[inbox-cleanup] 移动: $fname (${age}d)"
fi; done

if [ "$CLEANED" -gt 0 ] && [ -f "$INDEX_FILE" ]; then { echo ""; echo "---"; echo ""; echo "## 清理记录"; echo ""; echo "| 日期 | 文件 | 原因 |"; echo "|---|---|---|"; echo "| $(date +%Y-%m-%d) | $CLEANED 个 | 已处理满两周 |"; } >> "$INDEX_FILE"; fi

REPORT_FILE="$LINK_DIR/reports/$(date +%Y-%m-%d)-inbox-cleanup.md"; mkdir -p "$LINK_DIR/reports"
{ echo "# Inbox 清理reports — $(date +%Y-%m-%d)"; echo ""; echo "> 模式：${1:-正常}"; echo ""; if [ "${1:-}" = "--dry-run" ]; then echo "打算移动 $MOVED 个附件。"; else echo "- 移动：$CLEANED 个"; echo "- 回收站：$TRASH_DIR"; fi; } > "$REPORT_FILE"

echo "$NOW" > "$WATERMARK_FILE"
cat > "$STATE_DIR/inbox-cleanup.json" << JSONEOF
{"last_run":"$NOW","last_run_human":"$(date -r "$NOW" '+%Y-%m-%d %H:%M:%S')","cleaned_count":$CLEANED,"dry_run":"${1:-}","report":"$REPORT_FILE"}
JSONEOF
release_lock "$LOCK_DIR"
echo "[inbox-cleanup] ✅ 完成，移动 $CLEANED 个"
