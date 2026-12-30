#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; REPORT_DIR="$LINK_DIR/reports"; MEMORY_DIR="$LINK_DIR/memory"; LOCK_DIR="$STATE_DIR/weekly-tidy.lock"; WATERMARK_FILE="$STATE_DIR/weekly-tidy.last"
mkdir -p "$STATE_DIR" "$REPORT_DIR"
# 内联锁逻辑，不 source 外部文件
LOCK_DIR="$STATE_DIR/$(basename "$0").lock"
mkdir -p "$LOCK_DIR"
exec 9>"$LOCK_DIR/fd"
flock -n 9 || { echo "另一个实例在跑，退出"; exit 0; }
acquire_lock "$LOCK_DIR" 60 || { echo "[weekly-tidy] 锁超时" >&2; exit 1; }

NOW=$(date +%s)
MEM_COUNT=$(find "$MEMORY_DIR" -name '20*.md' -type f | wc -l | tr -d ' ')
SKILL_COUNT=$(find "$LINK_DIR/skills" -name '*.md' -type f 2>/dev/null | wc -l | tr -d ' ')
AGENTS_SIZE=$(wc -c < "$LINK_DIR/AGENTS.md" | tr -d ' ')
REPO_SIZE=$(du -sh "$LINK_DIR" 2>/dev/null | cut -f1)

AGENTS_WARN=""; [ "$AGENTS_SIZE" -gt 3072 ] && AGENTS_WARN="⚠️ AGENTS.md ${AGENTS_SIZE}B 超 3000 token 预算"

# 重复检测：用 sort+uniq 替代 declare -A
DUPES=""
DUP_FILE="/tmp/link-tidy-dupes-$$"
for f in "$MEMORY_DIR"/20*.md; do
    [ -f "$f" ] || continue
    conclusion=$(awk '/^---$/{n++; next} n>=2 && NF{print; exit}' "$f")
    ftype=$(grep -m1 '^type:' "$f" | sed 's/type: //')
    echo "$ftype::$conclusion::$(basename "$f")"
done | sort > "$DUP_FILE"

# 找重复
prev_key=""
prev_file=""
while IFS= read -r line; do
    key=$(echo "$line" | sed 's/::[^:]*$//')
    fname=$(echo "$line" | sed 's/.*:://')
    if [ "$key" = "$prev_key" ] && [ -n "$prev_key" ]; then
        DUPES="${DUPES}- 重复: $prev_file ↔ $fname\n"
    fi
    prev_key="$key"
    prev_file="$fname"
done < "$DUP_FILE"
rm -f "$DUP_FILE"

BACKUP_WARN=""; LAST_BACKUP_FILE="$STATE_DIR/last-backup"
if [ -f "$LAST_BACKUP_FILE" ]; then LB=$(cat "$LAST_BACKUP_FILE"); DS=$(( (NOW - LB) / 86400 )); [ "$DS" -ge 30 ] && BACKUP_WARN="⚠️ 距上次备份 $DS 天"; else BACKUP_WARN="⚠️ 从未备份"; fi

REPORT_FILE="$REPORT_DIR/$(date +%Y-%m-%d)-weekly-tidy.md"
{ echo "# 每周记忆整理reports — $(date +%Y-%m-%d)"; echo ""; echo "> 整理时间：$(date '+%Y-%m-%d %H:%M:%S')"; echo ""; echo "## 统计"; echo ""; echo "| 指标 | 数值 |"; echo "|---|---|"; echo "| 记忆条目 | $MEM_COUNT |"; echo "| 技能 SOP | $SKILL_COUNT |"; echo "| AGENTS.md | ${AGENTS_SIZE}B |"; echo "| 仓库体积 | $REPO_SIZE |"; echo ""
[ -n "$AGENTS_WARN" ] && { echo "## ⚠️ AGENTS.md"; echo ""; echo "$AGENTS_WARN"; echo ""; }
[ -n "$DUPES" ] && { echo "## 重复记忆"; echo ""; echo -e "$DUPES"; }
[ -n "$BACKUP_WARN" ] && { echo "## 备份"; echo ""; echo "$BACKUP_WARN"; echo ""; }
echo "## 本周灵感清单"; echo ""
INSP_DIR="$LINK_DIR/灵感收件箱"
if [ -d "$INSP_DIR" ]; then INSP=$(find "$INSP_DIR" -name '*.md' -newermt "$(date -v-7d +%Y-%m-%d 2>/dev/null || date -d '7 days ago' +%Y-%m-%d)" 2>/dev/null); [ -n "$INSP" ] && echo "$INSP" | while read -r f; do echo "- $(basename "$f")"; done || echo "本周无新灵感。"; else echo "目录不存在。"; fi; } > "$REPORT_FILE"

echo "$NOW" > "$WATERMARK_FILE"
cat > "$STATE_DIR/weekly-tidy.json" << JSONEOF
{"last_run":"$NOW","last_run_human":"$(date -r "$NOW" '+%Y-%m-%d %H:%M:%S')","mem_count":$MEM_COUNT,"skill_count":$SKILL_COUNT,"agents_size":$AGENTS_SIZE,"report":"$REPORT_FILE"}
JSONEOF
release_lock "$LOCK_DIR"
echo "[weekly-tidy] ✅ 整理完成 — 记忆:$MEM_COUNT 技能:$SKILL_COUNT AGENTS:${AGENTS_SIZE}B"
