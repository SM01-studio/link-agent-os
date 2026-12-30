#!/bin/bash
# Link hook — 每轮任务结束（Stop 事件）触发，调真抽取
set -uo pipefail
LINK_DIR="$HOME/link"
STATE_DIR="$LINK_DIR/.state"
mkdir -p "$STATE_DIR"
echo "$(date +%s)" > "$STATE_DIR/hook-stop.last"
# 真抽取：读会话记录，扫信号，写记忆
python3 "$LINK_DIR/scripts/extract-hook.py" >/dev/null 2>&1 || true
exit 0
