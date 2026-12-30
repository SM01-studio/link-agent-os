#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; NOW=$(date +%s)
DAILY_LAST=0; [ -f "$STATE_DIR/daily-scan.last" ] && DAILY_LAST=$(cat "$STATE_DIR/daily-scan.last")
DAILY_AGE=$(( (NOW - DAILY_LAST) / 3600 ))
if [ "$DAILY_LAST" -eq 0 ] || [ "$DAILY_AGE" -ge 36 ]; then echo "[session-start] 每日扫描逾期（${DAILY_AGE}h），补跑";  bash "$LINK_DIR/scripts/daily-scan.sh" & fi
WEEKLY_LAST=0; [ -f "$STATE_DIR/weekly-tidy.last" ] && WEEKLY_LAST=$(cat "$STATE_DIR/weekly-tidy.last")
WEEKLY_AGE=$(( (NOW - WEEKLY_LAST) / 86400 ))
if [ "$WEEKLY_LAST" -eq 0 ] || [ "$WEEKLY_AGE" -ge 8 ]; then echo "[session-start] 每周整理逾期（${WEEKLY_AGE}d），补跑";  bash "$LINK_DIR/scripts/weekly-tidy.sh" & fi
if [ -f "$STATE_DIR/backup-check.json" ]; then NEED=$(python3 -c "import json;print(json.load(open('$STATE_DIR/backup-check.json')).get('need_backup',0))" 2>/dev/null||echo 0); [ "$NEED" = "1" ] && echo "[session-start] ⚠️ 有未处理备份提醒"; fi
REPORT_DIR="$LINK_DIR/reports"
if [ -d "$REPORT_DIR" ]; then UNREAD=$(find "$REPORT_DIR" -name '*.md' -newer "$STATE_DIR/.last-read-report" 2>/dev/null|wc -l|tr -d ' '); [ "$UNREAD" -gt 0 ] && echo "[session-start] 📋 $UNREAD 份未读reports"; fi
echo "[session-start] ✅ 检查完成"
