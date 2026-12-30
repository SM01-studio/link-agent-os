#!/bin/bash
# pre-push-scan-copy.sh — GitHub 副本推送前安全扫描
# 用法: bash scripts/pre-push-scan-copy.sh
# 扫描 .github-copy/ 的 15 项安全检查，全绿才让推

set -uo pipefail
COPY_DIR="$HOME/link/.github-copy"

if [ ! -d "$COPY_DIR" ]; then
    echo "❌ .github-copy/ 不存在，先跑 make-github-copy.sh"
    exit 1
fi

cd "$COPY_DIR"
PASS=0; FAIL=0

check() {
    local name="$1"
    local hits="$2"
    if [ -n "$hits" ]; then
        echo "FAIL: $name"
        echo "$hits" | head -5
        FAIL=$((FAIL+1))
    else
        echo "PASS: $name"
        PASS=$((PASS+1))
    fi
}

echo "=========================================="
echo "  GitHub 副本安全扫描"
echo "=========================================="
echo

check "用户名/msl/用户/MacBook" "$(grep -rn 'msl\|MSL\|用户\|/Users/link\|msl@\|MacBook-Pro' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' --include='*.js' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan')"

check "真实工具名(.agent-a/.agent-b/.agent-d/.agent-c/agent-e)" "$(grep -rn '\.agent-a/\|\.agent-b/\|\.agent-d/\|\.agent-c/\|agent-a-hooks\|agent-b-config\|agent-c-hooks\|agent-d-hooks\|agent-e-plugin' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' --include='*.js' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan')"

check "模型名(local-llm/llama/local-llm/local-llm)" "$(grep -rn 'local-llm\|local-llm\|llm-engine\|llm-engine\|local-llm\|local-llm\|local-llm' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan')"

check "端口号(LLM_PORT/LLM_PORT/OLLAMA_PORT)" "$(grep -rn 'LLM_PORT\|LLM_PORT\|OLLAMA_PORT' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan')"

check "服务器IP/域名(47.79/2222/your-domain.com/your-org)" "$(grep -rn '47\.79\|:2222\|your-domain.com\|your-org' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan' | grep -v 'pre-push-check')"

check "公司名(甲方/甲方/项目管理平台/用户)" "$(grep -rn '甲方\|甲方\|项目管理平台\|用户' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan')"

check "知识库真实路径" "$(grep -rn '知识库\|path/to/your/vault\|/Users/link/Documents' . --include='*.py' --include='*.sh' --include='*.md' --include='*.json' 2>/dev/null | grep -v 'make-github-copy' | grep -v 'pre-push-scan')"

# Personal data dirs
for d in memory .state/sessions-raw archive exemplars reports inbox; do
    COUNT=$(find "$d" -type f 2>/dev/null | wc -l | tr -d ' ')
    if [ "$COUNT" -gt 0 ]; then
        echo "FAIL: $d/ has $COUNT files"
        FAIL=$((FAIL+1))
    else
        echo "PASS: $d/ clean"
        PASS=$((PASS+1))
    fi
done

# Symlinks
SYMLINKS=$(find . -type l 2>/dev/null)
if [ -n "$SYMLINKS" ]; then
    echo "FAIL: symlinks found"
    echo "$SYMLINKS"
    FAIL=$((FAIL+1))
else
    echo "PASS: no symlinks"
    PASS=$((PASS+1))
fi

# .gitignore
if [ -f .gitignore ]; then
    echo "PASS: .gitignore exists"
    PASS=$((PASS+1))
else
    echo "FAIL: no .gitignore"
    FAIL=$((FAIL+1))
fi

echo
echo "=========================================="
echo "  结果: $PASS PASS / $FAIL FAIL"
echo "=========================================="

if [ "$FAIL" -eq 0 ]; then
    echo "✅ 全部通过，可以 push"
    exit 0
else
    echo "❌ 有残留，先清理再 push"
    exit 1
fi
