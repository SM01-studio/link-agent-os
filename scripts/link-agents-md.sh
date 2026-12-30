#!/bin/bash
# Link AGENTS.md 软链脚本 — 五个工具的全局指令文件指向 ~/link/AGENTS.md
# 用法: bash ~/link/scripts/link-agents-md.sh

set -e

LINK_AGENTS="$HOME/link/AGENTS.md"

# Agent Framework B (Agent Framework B)
mkdir -p "$HOME/.agent-b"
ln -sf "$LINK_AGENTS" "$HOME/.agent-b/AGENTS.md"
echo "Agent Framework B: ~/.agent-b/AGENTS.md -> ~/link/AGENTS.md"

# Antigravity (Agent Framework C)
mkdir -p "$HOME/.gemini"
ln -sf "$LINK_AGENTS" "$HOME/.agent-c/AGENTS.md"
echo "Antigravity: ~/.agent-c/AGENTS.md -> ~/link/AGENTS.md"

# Codex (Agent Framework D, 备份原文件)
if [ -f "$HOME/.agent-d/AGENTS.md" ] && [ ! -L "$HOME/.agent-d/AGENTS.md" ]; then
    cp "$HOME/.agent-d/AGENTS.md" "$HOME/.agent-d/AGENTS.md.bak-link"
    echo "Codex: 原 AGENTS.md 已备份为 .bak-link"
fi
ln -sf "$LINK_AGENTS" "$HOME/.agent-d/AGENTS.md"
echo "Codex: ~/.agent-d/AGENTS.md -> ~/link/AGENTS.md"

# Agent Framework E (Agent Framework E)
mkdir -p "$HOME/.config/agent-e"
ln -sf "$LINK_AGENTS" "$HOME/.config/agent-e/AGENTS.md"
echo "Agent Framework E: ~/.agent-e/AGENTS.md -> ~/link/AGENTS.md"

# DSH: 工作区直接指向 ~/link/ 即可，AGENTS.md 已在工作区根目录
echo "DSH: 工作区 ~/link/ 已包含 AGENTS.md，无需额外操作"

echo ""
echo "全部完成。验证:"
ls -la "$HOME/.agent-b/AGENTS.md" "$HOME/.agent-c/AGENTS.md" "$HOME/.agent-d/AGENTS.md" "$HOME/.config/agent-e/AGENTS.md"
