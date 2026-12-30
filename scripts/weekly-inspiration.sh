#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; INBOX_DIR="$LINK_DIR/inbox"; INSP_DIR="$LINK_DIR/灵感收件箱"; MEMORY_DIR="$LINK_DIR/memory"; LOCK_DIR="$STATE_DIR/weekly-inspiration.lock"; WATERMARK_FILE="$STATE_DIR/weekly-inspiration.last"
mkdir -p "$STATE_DIR" "$INSP_DIR"
LOCK_DIR="$STATE_DIR/$(basename "$0").lock"
mkdir -p "$LOCK_DIR"
exec 9>"$LOCK_DIR/fd"
flock -n 9 || { echo "另一个实例在跑，退出"; exit 0; }
acquire_lock "$LOCK_DIR" 60 || { echo "[weekly-inspiration] 锁超时" >&2; exit 1; }

NOW=$(date +%s); WEEK_AGO=$(date -v-7d +%Y-%m-%d 2>/dev/null || date -d "7 days ago" +%Y-%m-%d)
NEW_MATERIALS=""
for f in "$INBOX_DIR"/*; do [ -f "$f" ] || continue; fname=$(basename "$f"); case "$fname" in 索引.md|.gitkeep) continue;; esac; fmod=$(stat -f %m "$f" 2>/dev/null || echo 0); fdate=$(date -r "$fmod" "+%Y-%m-%d" 2>/dev/null || echo "x"); [ "$fdate" \> "$WEEK_AGO" ] && NEW_MATERIALS="${NEW_MATERIALS}- $fname\n"; done

RECENT_FEEDBACK=""
for f in "$MEMORY_DIR"/20*.md; do [ -f "$f" ] || continue; grep -q "type: 反馈" "$f" 2>/dev/null || continue; fmod=$(stat -f %m "$f" 2>/dev/null || echo 0); fdate=$(date -r "$fmod" "+%Y-%m-%d" 2>/dev/null || echo "x"); [ "$fdate" \> "$WEEK_AGO" ] && { conclusion=$(awk "/^---$/{n++; next} n>=2 && NF{print; exit}" "$f"); RECENT_FEEDBACK="${RECENT_FEEDBACK}- $conclusion\n"; }; done

PROMPT_FILE="/tmp/link-inspiration-prompt.md"
{ echo "# Link 每周灵感产出"; echo ""; echo "你是 Link，你的搭档。探索模式。"; echo ""; echo "## 规则"; echo "- 不挑矛盾、不求正确、量大优先"; echo "- 原料 = 记忆 + inbox 素材 + 外部信息"; echo ""; echo "## 本周 inbox 素材"; echo ""; [ -n "$NEW_MATERIALS" ] && echo -e "$NEW_MATERIALS" || echo "（无新素材）"; echo ""; echo "## 最近反馈"; echo ""; [ -n "$RECENT_FEEDBACK" ] && echo -e "$RECENT_FEEDBACK" || echo "（无新反馈）"; echo ""; echo "## 任务"; echo ""; echo "产出 5-10 条灵感，每条一句话 + 展开联想。跨领域连接都允许。直接输出 Markdown。"; } > "$PROMPT_FILE"

OUTPUT_FILE="$INSP_DIR/$(date +%Y-%m-%d)-weekly-inspiration.md"; LOCAL_LLM_OK=0
if command -v llm-engine &>/dev/null && curl -s http://localhost:OLLAMA_PORT/api/tags 2>/dev/null | grep -q llm-engine; then
    MODEL=$(curl -s http://localhost:OLLAMA_PORT/api/tags 2>/dev/null | grep -o '"name":"[^"]*local-llm[^"]*"' | head -1 | cut -d'"' -f4)
    [ -z "$MODEL" ] && MODEL=$(curl -s http://localhost:OLLAMA_PORT/api/tags 2>/dev/null | grep -o '"name":"[^"]*"' | head -1 | cut -d'"' -f4)
    [ -n "$MODEL" ] && curl -s http://localhost:OLLAMA_PORT/api/generate -d "{\"model\":\"$MODEL\",\"prompt\":$(cat "$PROMPT_FILE" | python3 -c 'import sys,json;print(json.dumps(sys.stdin.read()))'),\"stream\":false}" 2>/dev/null | python3 -c 'import sys,json;print(json.load(sys.stdin).get("response",""))' > "$OUTPUT_FILE" 2>/dev/null && LOCAL_LLM_OK=1
fi
if [ "$LOCAL_LLM_OK" -eq 0 ] && curl -s http://localhost:LLM_PORT/health 2>/dev/null | grep -q ok; then
    curl -s http://localhost:LLM_PORT/completion -d "{\"prompt\":$(cat "$PROMPT_FILE" | python3 -c 'import sys,json;print(json.dumps(sys.stdin.read()))'),\"n_predict\":2048,\"stream\":false}" 2>/dev/null | python3 -c 'import sys,json;print(json.load(sys.stdin).get("content",""))' > "$OUTPUT_FILE" 2>/dev/null && LOCAL_LLM_OK=1
fi
if [ "$LOCAL_LLM_OK" -eq 0 ]; then
    { echo "# 每周灵感产出 — $(date +%Y-%m-%d)"; echo ""; echo "> ⚠️ local-llm 未运行，无法自动产出。启动 llm-engine 或 llm-engine(LLM_PORT) 后手动跑。"; echo ""; echo "## 本周 inbox 素材"; echo ""; [ -n "$NEW_MATERIALS" ] && echo -e "$NEW_MATERIALS" || echo "（无）"; echo ""; echo "## Prompt"; echo '```'; cat "$PROMPT_FILE"; echo '```'; } > "$OUTPUT_FILE"
    echo "[weekly-inspiration] ⚠️ local-llm 未运行，已写占位文件"
else
    echo "[weekly-inspiration] ✅ 灵感产出完成: $OUTPUT_FILE"
fi

echo "$NOW" > "$WATERMARK_FILE"
cat > "$STATE_DIR/weekly-inspiration.json" << JSONEOF
{"last_run":"$NOW","last_run_human":"$(date -r "$NOW" '+%Y-%m-%d %H:%M:%S')","local_llm_ok":$LOCAL_LLM_OK,"output":"$OUTPUT_FILE"}
JSONEOF
rm -f "$PROMPT_FILE"
release_lock "$LOCK_DIR"
