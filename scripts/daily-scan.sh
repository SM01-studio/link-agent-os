#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; REPORT_DIR="$LINK_DIR/reports"; LOCK_DIR="$STATE_DIR/daily-scan.lock"; WATERMARK_FILE="$STATE_DIR/daily-scan.last"
mkdir -p "$STATE_DIR" "$REPORT_DIR"
# 内联锁逻辑，不 source 外部文件
LOCK_DIR="$STATE_DIR/$(basename "$0").lock"
mkdir -p "$LOCK_DIR"
exec 9>"$LOCK_DIR/fd"
flock -n 9 || { echo "另一个实例在跑，退出"; exit 0; }
acquire_lock "$LOCK_DIR" 60 || { echo "[daily-scan] 锁超时" >&2; exit 1; }

NOW=$(date +%s); LAST_RUN=0; [ -f "$WATERMARK_FILE" ] && LAST_RUN=$(cat "$WATERMARK_FILE")
echo "[daily-scan] 开始扫描，水位线: $(date -r "$LAST_RUN" '+%Y-%m-%d %H:%M' 2>/dev/null || echo '从未运行')"

MISSED=0; RESULTS=""
for tool_dir in "$HOME/.agent-b/cli/sessions" "$HOME/.agent-d/sessions" "$HOME/.agent-a/sessions"; do
    [ -d "$tool_dir" ] || continue
    tool=$(basename "$(dirname "$tool_dir")")
    today_files=$(find "$tool_dir" -type f -newermt "$(date +%Y-%m-%d) 00:00" 2>/dev/null | head -20)
    [ -z "$today_files" ] && continue
    for f in $today_files; do
        fmod=$(stat -f %m "$f" 2>/dev/null || echo 0)
        [ "$fmod" -gt "$LAST_RUN" ] && { MISSED=$((MISSED+1)); RESULTS="${RESULTS}- $tool: $(basename "$f")\n"; }
    done
done

# Antigravity
for d in "$HOME/.gemini"/agent-c/brain/*/.system_generated/logs; do
    [ -d "$d" ] || continue
    today_files=$(find "$d" -type f -newermt "$(date +%Y-%m-%d) 00:00" 2>/dev/null | head -10)
    [ -z "$today_files" ] && continue
    for f in $today_files; do
        fmod=$(stat -f %m "$f" 2>/dev/null || echo 0)
        [ "$fmod" -gt "$LAST_RUN" ] && { MISSED=$((MISSED+1)); RESULTS="${RESULTS}- agent-c: $(basename "$f")\n"; }
    done
done

REPORT_FILE="$REPORT_DIR/$(date +%Y-%m-%d)-daily-scan.md"
{ echo "# 每日兜底扫描报告 — $(date +%Y-%m-%d)"; echo ""; echo "> 扫描时间：$(date '+%Y-%m-%d %H:%M:%S')"; echo "> 水位线：$(date -r "$LAST_RUN" '+%Y-%m-%d %H:%M' 2>/dev/null || echo '从未运行')"; echo ""
if [ "$MISSED" -eq 0 ]; then echo "✅ 今天没有发现漏沉淀的会话。"; else echo "⚠️ 发现 $MISSED 个今天有修改但可能未沉淀的会话文件："; echo ""; echo -e "$RESULTS"; echo ""; echo "**建议**：用对应工具打开这些会话，确认是否已沉淀。"; fi; } > "$REPORT_FILE"

echo "$NOW" > "$WATERMARK_FILE"
cat > "$STATE_DIR/daily-scan.json" << JSONEOF
{"last_run":"$NOW","last_run_human":"$(date -r "$NOW" '+%Y-%m-%d %H:%M:%S')","missed_count":$MISSED,"report":"$REPORT_FILE"}
JSONEOF
release_lock "$LOCK_DIR"
echo "[daily-scan] ✅ 扫描完成，发现 $MISSED 个可能漏沉淀的会话"
