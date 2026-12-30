#!/bin/bash
# Link GitHub 推送前自查 — 扫个人数据残留，干净了才让推
# 用法: bash scripts/pre-push-check.sh
set -uo pipefail
LINK_DIR="$HOME/link"
cd "$LINK_DIR" || exit 1

FAIL=0

# 1. 用户名/机器名
echo "=== 1. 用户名1 / 用户名2 / 姓名 / /Users/user1 / user1@ ==="
HITS=$(git ls-files | grep -v 'pre-push-check.sh' | xargs grep -l 'user1\|USER1\|REALNAME\|/Users/user1\|user1@' 2>/dev/null | head -10)
if [ -n "$HITS" ]; then
    echo "❌ 发现残留:"
    echo "$HITS"
    FAIL=1
else
    echo "✅ clean"
fi

# 2. git committer/author
echo
echo "=== 2. git history committer/author ==="
AUTHORS=$(git log --all --format='%an <%ae>' | sort -u)
echo "$AUTHORS"
if echo "$AUTHORS" | grep -qi 'user1\|realname'; then
    echo "❌ git 历史含个人身份"
    FAIL=1
else
    echo "✅ clean"
fi

# 3. 服务器信息
echo
echo "=== 3. 服务器 IP / SSH 端口 / 漏洞端点 ==="
HITS=$(git ls-files | grep -v 'pre-push-check.sh' | xargs grep -l '47\.79\|:2222\|port 2222\|forgot-password\|dev_token' 2>/dev/null | head -5)
if [ -n "$HITS" ]; then
    echo "❌ 发现残留:"
    echo "$HITS"
    FAIL=1
else
    echo "✅ clean"
fi

# 4. 密钥/token/password
echo
echo "=== 4. api_key / password / token= / Bearer / sk- / ghp_ / AKIA ==="
# 排除 pre-push-check.sh 自己（自指）+ 排除反引号包裹的模式示例
HITS=$(git ls-files | grep -v 'pre-push-check.sh' | xargs grep -nE '(api[_-]?key|password|token|secret)\s*[:=]\s*\S+|(sk-|ghp_|AKIA|xox[baprs]-)[A-Za-z0-9]{10}' 2>/dev/null | grep -v '`' | head -5)
if [ -n "$HITS" ]; then
    echo "❌ 发现残留:"
    echo "$HITS"
    FAIL=1
else
    echo "✅ clean"
fi

# 5. 个人数据目录不在 git 追踪里
echo
echo "=== 5. 个人数据目录追踪状态 ==="
for d in memory .state/sessions-raw archive exemplars reports inbox; do
    TRACKED=$(git ls-files "$d/" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$TRACKED" -gt 0 ]; then
        echo "❌ $d/ 有 $TRACKED 个文件被 git 追踪"
        FAIL=1
    else
        echo "✅ $d/ 未追踪"
    fi
done

# 6. .gitignore 存在
echo
echo "=== 6. .gitignore ==="
if [ -f .gitignore ]; then
    echo "✅ .gitignore 存在"
else
    echo "❌ .gitignore 不存在"
    FAIL=1
fi

echo
if [ "$FAIL" -eq 0 ]; then
    echo "================================"
    echo "✅ 全部通过，可以 push"
    echo "================================"
    exit 0
else
    echo "================================"
    echo "❌ 有残留，先清理再 push"
    echo "================================"
    exit 1
fi
