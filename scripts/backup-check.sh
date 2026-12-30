#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; REPORT_DIR="$LINK_DIR/reports"; LOCK_DIR="$STATE_DIR/backup-check.lock"
mkdir -p "$STATE_DIR" "$REPORT_DIR"
# 内联锁逻辑，不 source 外部文件
LOCK_DIR="$STATE_DIR/$(basename "$0").lock"
mkdir -p "$LOCK_DIR"
exec 9>"$LOCK_DIR/fd"
flock -n 9 || { echo "另一个实例在跑，退出"; exit 0; }
acquire_lock "$LOCK_DIR" 30 || { echo "[backup-check] 锁超时" >&2; exit 1; }

NOW=$(date +%s)
REPO_SIZE_KB=$(du -sk "$LINK_DIR" 2>/dev/null | cut -f1)
REPO_SIZE_MB=$((REPO_SIZE_KB / 1024))
LAST_BACKUP_FILE="$STATE_DIR/last-backup"; LAST_SIZE_FILE="$STATE_DIR/last-backup-size"

DAYS_SINCE=999; LAST_BACKUP=0
[ -f "$LAST_BACKUP_FILE" ] && LAST_BACKUP=$(cat "$LAST_BACKUP_FILE") && DAYS_SINCE=$(( (NOW - LAST_BACKUP) / 86400 ))
LAST_SIZE=0; [ -f "$LAST_SIZE_FILE" ] && LAST_SIZE=$(cat "$LAST_SIZE_FILE")
SIZE_GROWTH=$((REPO_SIZE_MB - LAST_SIZE))

NEED=0; REASON=""
if [ "$LAST_BACKUP" -eq 0 ]; then NEED=1; REASON="从未备份"; elif [ "$DAYS_SINCE" -ge 30 ]; then NEED=1; REASON="距上次备份 ${DAYS_SINCE} 天"; elif [ "$SIZE_GROWTH" -gt 50 ]; then NEED=1; REASON="体积增长 ${SIZE_GROWTH}MB"; fi

if [ "$NEED" -eq 1 ]; then
    REPORT_FILE="$REPORT_DIR/$(date +%Y-%m-%d)-backup-reminder.md"
    { echo "# 备份提醒 — $(date +%Y-%m-%d)"; echo ""; echo "> 原因：$REASON"; echo ""; echo "| 指标 | 数值 |"; echo "|---|---|"; echo "| 仓库体积 | ${REPO_SIZE_MB} MB |"; echo "| 距上次备份 | $DAYS_SINCE 天 |"; echo "| 增长 | ${SIZE_GROWTH} MB |"; echo ""; echo "插移动硬盘后对 agent 说\"备份\"。"; } > "$REPORT_FILE"
    echo "[backup-check] ⚠️ 需要备份: $REASON"
else
    echo "[backup-check] ✅ 不需要备份（${DAYS_SINCE}d, +${SIZE_GROWTH}MB）"
fi

echo "$NOW" > "$STATE_DIR/backup-check.last"
cat > "$STATE_DIR/backup-check.json" << JSONEOF
{"last_check":"$NOW","repo_size_mb":$REPO_SIZE_MB,"days_since_backup":$DAYS_SINCE,"size_growth_mb":$SIZE_GROWTH,"need_backup":$NEED}
JSONEOF
release_lock "$LOCK_DIR"
