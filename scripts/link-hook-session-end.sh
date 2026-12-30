#!/bin/bash
# Link hook — 会话结束（SessionEnd），真抽取 + 后台补漏
set -uo pipefail
LINK_DIR="$HOME/link"
STATE_DIR="$LINK_DIR/.state"
mkdir -p "$STATE_DIR"
echo "$(date +%s)" > "$STATE_DIR/hook-session-end.last"
python3 "$LINK_DIR/scripts/extract-hook.py" >/dev/null 2>&1 || true
 bash "$LINK_DIR/scripts/daily-scan.sh" >/dev/null 2>&1 &
exit 0
