#!/bin/bash
# Link hook — SessionStart 事件触发（新窗口 opening / agent-a 启动）
# 干三件事：1) capture 捞上一轮会话全文 2) summarize 调 llm-engine local-llm提炼写 memory 3) 输出接续清单到对话开头
set -uo pipefail
LINK_DIR="$HOME/link"
STATE_DIR="$LINK_DIR/.state"
mkdir -p "$STATE_DIR"
echo "$(date +%s)" > "$STATE_DIR/hook-session-start.last"

# 1. capture：捞五工具会话全文进原料库
python3 "$LINK_DIR/scripts/capture-sessions.py" >/dev/null 2>&1 || true

# 2. summarize：调 llm-engine 独立进程提炼原料库写 memory（不占 agent-a slot）
python3 "$LINK_DIR/scripts/summarize-sessions.py" >/dev/null 2>&1 || true

# 3. 接续清单注入：把待办接续清单打印到 stdout，agent-a SessionStart hook 会把它塞进对话开头
PENDING="$STATE_DIR/pending-tasks.md"
if [ -f "$PENDING" ]; then
    echo "=== Link Agent OS 接续清单（自动注入）==="
    cat "$PENDING"
    echo "=== 清单结束 ==="
else
    # 没 pending-tasks.md 就读 知识库 那份日志的接续清单节
    DOC="/Users/link/path/to/your/vault/Link/2026-12-29 Link Agent OS 细化-记忆抽取双引擎落地日志.md"
    if [ -f "$DOC" ]; then
        echo "=== Link Agent OS 接续清单（从 知识库 日志提取）==="
        sed -n '/## 六、新窗口接续清单/,/^## /p' "$DOC" | head -20
        echo "=== 清单结束 ==="
    fi
fi
exit 0
