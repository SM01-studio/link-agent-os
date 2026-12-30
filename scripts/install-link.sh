#!/bin/bash
# Link Agent OS 一键安装
# 用法: bash scripts/install-link.sh

set -euo pipefail

LINK_DIR="$HOME/link"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Link Agent OS 安装 ==="
echo "目标目录: $LINK_DIR"
echo "源目录: $REPO_DIR"
echo ""

# 1. 建目录
mkdir -p "$LINK_DIR"/{memory,skills,exemplars,inbox,灵感收件箱,archive,scripts,.state,reports}
echo "✅ 目录结构已创建"

# 2. 复制核心文件
cp "$REPO_DIR/SPEC.md" "$LINK_DIR/"
cp "$REPO_DIR/AGENTS.md" "$LINK_DIR/"
cp "$REPO_DIR/TAGS.md" "$LINK_DIR/"
cp -R "$REPO_DIR/scripts/"* "$LINK_DIR/scripts/"
chmod +x "$LINK_DIR/scripts/"*.sh
echo "✅ 核心文件与脚本已复制"

# 3. .gitignore
cat > "$LINK_DIR/.gitignore" << 'EOF'
inbox/*
!inbox/索引.md
.state/
.DS_Store
.github-copy/
EOF
echo "✅ .gitignore 已创建"

# 4. 初始索引文件
cat > "$LINK_DIR/memory/INDEX.md" << 'EOF'
# 记忆索引

由脚本在每次沉淀后自动重生成。格式：日期 | 类型 | tags | 一句话结论 | 文件名

EOF

cat > "$LINK_DIR/inbox/索引.md" << 'EOF'
# Inbox 索引

| 日期 | 来源 | 摘要 | 状态 | 产出链接 |
|---|---|---|---|---|

EOF

cat > "$LINK_DIR/exemplars/INDEX.md" << 'EOF'
# 样例库索引

| 类型 | 名称 | 路径 | 说明 | 登记日期 |
|---|---|---|---|---|

EOF
echo "✅ 索引文件已创建"

# 5. git init
cd "$LINK_DIR"
if [ ! -d .git ]; then
    git init
    git add -A
    git commit -m "Link Agent OS 初始安装" --quiet 2>/dev/null || true
    echo "✅ git 仓库已初始化"
else
    echo "⚠️ git 仓库已存在，跳过初始化"
fi

# 6. 软链五工具
bash "$LINK_DIR/scripts/link-agents-md.sh"
echo "✅ 五工具 AGENTS.md 软链完成"

# 7. 写 hook 配置
echo ""
echo "=== 写入 Hook 配置 ==="

# Agent Framework B (Agent Framework B)
ZCODE_CONFIG="$HOME/.agent-b/cli/config.json"
mkdir -p "$HOME/.agent-b/cli"
if [ -f "$ZCODE_CONFIG" ]; then
    python3 -c "
import json
c=json.load(open('$ZCODE_CONFIG'))
c['hooks']={'enabled':True,'events':{'Stop':{'command':'/bin/bash $LINK_DIR/scripts/link-hook-stop.sh','timeout':30}}}
json.dump(c,open('$ZCODE_CONFIG','w'),indent=2,ensure_ascii=False)
print('  Agent Framework B: hooks 已写入 config.json')
" 2>/dev/null || echo "  Agent Framework B: config.json 写入失败，请手动添加 hooks 段"
else
    python3 -c "
import json
c={'hooks':{'enabled':True,'events':{'Stop':{'command':'/bin/bash $LINK_DIR/scripts/link-hook-stop.sh','timeout':30}}}}
json.dump(c,open('$ZCODE_CONFIG','w'),indent=2,ensure_ascii=False)
print('  Agent Framework B: config.json 已创建')
"
fi

# Antigravity (Agent Framework C)
mkdir -p "$HOME/.agent-c/config"
cat > "$HOME/.agent-c/config/hooks.json" << HKEOF
{"hooks":{"Stop":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-stop.sh","timeout":30}}}
HKEOF
echo "  Antigravity: hooks.json 已写入"

# Codex (Agent Framework D)
cat > "$HOME/.agent-d/hooks.json" << HKEOF
{"hooks":{"Stop":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-stop.sh","timeout":30},"SessionEnd":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-session-end.sh","timeout":60},"SessionStart":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-session-start.sh","timeout":60}}}
HKEOF
echo "  Codex: hooks.json 已写入"

# Agent Framework E (Agent Framework E)
mkdir -p "$HOME/.config/agent-e/plugin"
cp "$REPO_DIR/hooks/agent-e-plugin.js" "$HOME/.config/agent-e/plugin/link-deposit.js" 2>/dev/null || echo "  Agent Framework E: plugin 文件不存在，跳过"
echo "  Agent Framework E: plugin/link-deposit.js 已写入"

# DSH
mkdir -p "$HOME/.agent-a"
cat > "$HOME/.agent-a/hooks.json" << HKEOF
{"hooks":{"Stop":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-stop.sh","timeout":30},"SessionEnd":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-session-end.sh","timeout":60},"SessionStart":{"command":"/bin/bash $LINK_DIR/scripts/link-hook-session-start.sh","timeout":60}}}
HKEOF
echo "  DSH: hooks.json 已写入"

# 8. 安装 LaunchAgent（macOS）
if [[ "$OSTYPE" == darwin* ]]; then
    bash "$LINK_DIR/scripts/install-launchagents.sh"
    echo "✅ LaunchAgent 已安装"
else
    echo "⚠️ 非 macOS，跳过 LaunchAgent。请手动配置 cron 或 systemd timer。"
fi

echo ""
echo "=== 安装完成 ==="
echo ""
echo "下一步："
echo "1. 编辑 ~/link/AGENTS.md，填入你的画像、规矩、禁区"
echo "2. 正常用 AI 工具干活"
echo "3. 任务结束时 AI 自动沉淀记忆"
echo ""
echo "查看状态: launchctl list | grep com.link"
