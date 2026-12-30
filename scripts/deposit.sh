#!/bin/bash
set -euo pipefail
LINK_DIR="/Users/link/Link"; STATE_DIR="$LINK_DIR/.state"; MEMORY_DIR="$LINK_DIR/memory"; INDEX_FILE="$MEMORY_DIR/INDEX.md"
mkdir -p "$STATE_DIR" "$MEMORY_DIR"
# macOS 原生 mkdir 原子锁，复用 link-lock.sh
source "$LINK_DIR/scripts/link-lock.sh"
LOCK_DIR="$STATE_DIR/$(basename "$0").lock"
acquire_lock "$LOCK_DIR" 60 || { echo "[deposit] 锁超时" >&2; exit 1; }

TYPE="${1:?}"; TAGS="${2:-}"; CONCLUSION="${3:?}"; DETAIL_FILE="${4:-}"; SOURCE="${5:-agent-a}"

# 凭据扫描：返回 0 = 命中（拦截），返回 1 = 干净（放行）
scan_credentials() {
    local f="$1"
    grep -qiE '(密码|password|验证码|token|secret|api[_-]?key)\s*[:=]\s*\S+' "$f" && return 0
    grep -qE '[0-9]{16,19}' "$f" && return 0
    grep -qE '(sk-|ghp_|AKIA|xox[baprs]-)[A-Za-z0-9]' "$f" && return 0
    grep -qE '[0-9]{12,}' "$f" && return 0
    return 1
}

DATE=$(date +%Y-%m-%d)
N=1
while [ -f "$MEMORY_DIR/${DATE}-${TYPE}-${N}.md" ]; do N=$((N+1)); done
FILENAME="${DATE}-${TYPE}-${N}.md"
MEMFILE="$MEMORY_DIR/$FILENAME"

{ echo "---"; echo "date: $DATE"; echo "type: $TYPE"; echo "source: $SOURCE"; echo "tags: [$TAGS]"; echo "status: active"; echo "---"; echo ""; echo "$CONCLUSION"; echo ""; if [ -n "$DETAIL_FILE" ] && [ -f "$DETAIL_FILE" ]; then cat "$DETAIL_FILE"; else echo "（无展开说明）"; fi; } > "$MEMFILE"

if scan_credentials "$MEMFILE"; then
    echo "[deposit] ⚠️ 凭据命中，拦截: $FILENAME" >&2
    rm -f "$MEMFILE"
    release_lock "$LOCK_DIR"
    exit 2
fi

{ echo "# 记忆索引"; echo ""; echo "由 deposit.sh 自动重生成。格式：日期 | 类型 | tags | 一句话结论 | 文件名"; echo ""; for f in "$MEMORY_DIR"/20*.md; do [ -f "$f" ] || continue; fname=$(basename "$f"); fdate=$(grep -m1 '^date:' "$f" | sed 's/date: //' || true); ftype=$(grep -m1 '^type:' "$f" | sed 's/type: //' || true); ftags=$(grep -m1 '^tags:' "$f" | sed 's/tags: //' || true); conclusion=$(awk '/^---$/{n++; next} n>=2 && NF{print; exit}' "$f" || true); echo "$fdate | $ftype | $ftags | $conclusion | $fname"; done; } > "$INDEX_FILE"

cd "$LINK_DIR" && git add -A && git commit -m "沉淀: $CONCLUSION" --quiet 2>/dev/null || true
release_lock "$LOCK_DIR"
echo "[deposit] ✅ 已沉淀: $FILENAME"
