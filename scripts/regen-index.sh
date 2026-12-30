#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; MEMORY_DIR="$LINK_DIR/memory"; INDEX_FILE="$MEMORY_DIR/INDEX.md"
{ echo "# 记忆索引"; echo ""; echo "由脚本在每次沉淀后自动重生成。格式：日期 | 类型 | tags | 一句话结论 | 文件名"; echo ""; for f in "$MEMORY_DIR"/20*.md; do [ -f "$f" ] || continue; fname=$(basename "$f"); fdate=$(grep -m1 '^date:' "$f" | sed 's/date: //'); ftype=$(grep -m1 '^type:' "$f" | sed 's/type: //'); ftags=$(grep -m1 '^tags:' "$f" | sed 's/tags: //'); conclusion=$(awk '/^---$/{n++; next} n>=2 && NF{print; exit}' "$f"); echo "$fdate | $ftype | $ftags | $conclusion | $fname"; done; } > "$INDEX_FILE"
echo "[regen-index] ✅ INDEX.md 已重生成"
