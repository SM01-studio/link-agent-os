#!/bin/bash
set -euo pipefail
LINK_DIR="$HOME/link"; STATE_DIR="$LINK_DIR/.state"; TARGET="${1:?用法: backup.sh /Volumes/移动硬盘名}"
[ -d "$TARGET" ] || { echo "[backup] ❌ 目标不存在: $TARGET" >&2; exit 1; }
DEST="$TARGET/link-backup-$(date +%Y%m%d-%H%M%S)"; NOW=$(date +%s)
echo "[backup] 复制: $LINK_DIR → $DEST"
cp -R "$LINK_DIR" "$DEST"
SRC_COUNT=$(find "$LINK_DIR" -not -path '*/\.git/*' -type f | wc -l | tr -d ' ')
DST_COUNT=$(find "$DEST" -not -path '*/\.git/*' -type f | wc -l | tr -d ' ')
[ "$SRC_COUNT" -eq "$DST_COUNT" ] && echo "[backup] ✅ 校验通过: $SRC_COUNT 文件" || echo "[backup] ⚠️ 文件数不匹配: $SRC_COUNT vs $DST_COUNT" >&2
echo "$NOW" > "$STATE_DIR/last-backup"
du -sk "$LINK_DIR" 2>/dev/null | cut -f1 > "$STATE_DIR/last-backup-size"
cat > "$STATE_DIR/last-backup.json" << JSONEOF
{"last_backup":"$NOW","last_backup_human":"$(date -r "$NOW" '+%Y-%m-%d %H:%M:%S')","target":"$DEST","file_count":$SRC_COUNT}
JSONEOF
echo "[backup] ✅ 完成: $DEST"
