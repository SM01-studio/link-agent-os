#!/bin/bash
# make-github-copy.sh — 从本机源文件生成 GitHub 脱敏副本
# 用法：bash scripts/make-github-copy.sh
# 输出：~/link/.github-copy/（完整脱敏副本，可直接 git init + push）

set -uo pipefail
SRC="$HOME/link"
DST="$HOME/link/.github-copy"

echo "[make-github-copy] 源: $SRC"
echo "[make-github-copy] 输出: $DST"

rm -rf "$DST"
mkdir -p "$DST"

rsync -a \
  --exclude='.git/' \
  --exclude='.state/' \
  --exclude='memory/' \
  --exclude='archive/' \
  --exclude='exemplars/' \
  --exclude='inbox/' \
  --exclude='reports/' \
  --exclude='.DS_Store' \
  --exclude='__pycache__/' \
  --exclude='*.pyc' \
  --exclude='rules/' \
  --exclude='.github-copy/' \
  "$SRC/" "$DST/"

echo "[make-github-copy] 脱敏中..."

desanitize() {
  local f="$1"
  sed -i '' \
    -e 's|/Users/link/|/Users/link/|g' \
    -e 's|/Users/link|/Users/link|g' \
    -e 's|link@agent-os|link@agent-os|g' \
    -e 's|link <link|link <link|g' \
    -e 's|用户|用户|g' \
    -e 's|~/.agent-a/|~/.agent-a/|g' \
    -e 's|~/.agent-d/|~/.agent-d/|g' \
    -e 's|~/.agent-c/|~/.agent-c/|g' \
    -e 's|~/.agent-b/|~/.agent-b/|g' \
    -e 's|~/.agent-e/|~/.agent-e/|g' \
    -e 's|\.agent-a/|.agent-a/|g' \
    -e 's|\.agent-d/|.agent-d/|g' \
    -e 's|\.agent-c/|.agent-c/|g' \
    -e 's|\.agent-b/|.agent-b/|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|llm-engine|llm-engine|g' \
    -e 's|llm-engine|llm-engine|g' \
    -e 's|llama\.cpp|llm-engine|g' \
    -e 's|/usr/local/bin/llm-engine|/usr/local/bin/llm-engine|g' \
    -e 's|/usr/local/bin/llm-engine|/usr/local/bin/llm-engine|g' \
    -e 's|/usr/local/bin/llm-engine|/usr/local/bin/llm-engine|g' \
    -e 's|llm-engine|llm-engine|g' \
    -e 's|llm-engine|llm-engine|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|:LLM_PORT|:LLM_PORT|g' \
    -e 's|:LLM_PORT|:LLM_PORT|g' \
    -e 's|port LLM_PORT|port LLM_PORT|g' \
    -e 's|port LLM_PORT|port LLM_PORT|g' \
    -e 's|LLM_PORT|LLM_PORT|g' \
    -e 's|LLM_PORT|LLM_PORT|g' \
    -e 's|OLLAMA_PORT|OLLAMA_PORT|g' \
    -e 's|llm-engine|llm-engine|g' \
    -e 's|llm-engine|llm-engine|g' \
    -e 's|llm-model|llm-model|g' \
    -e 's|llm-model|llm-model|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm-UD|local-llm|g' \
    -e 's|llm-vision-BF16|llm-vision|g' \
    -e 's|llm-vision|llm-vision|g' \
    -e 's|--gpu-layers all|--gpu-layers all|g' \
    -e 's|--gpu-layers|--gpu-layers|g' \
    -e 's|--vision-model|--vision-model|g' \
    -e 's|vision-model|vision-model|g' \
    -e 's|--chat-template|--chat-template|g' \
    -e 's|--thinking disabled|--thinking disabled|g' \
    -e 's|--cold-start|--cold-start|g' \
    -e 's|--quiet|--quiet|g' \
    -e 's|--hide-prompt|--hide-prompt|g' \
    -e 's|--kv-cache-k quantized|--kv-cache-k quantized|g' \
    -e 's|--kv-cache-v quantized|--kv-cache-v quantized|g' \
    -e 's|call_llm|call_llm|g' \
    -e 's|LLM_ENGINE|LLM_ENGINE|g' \
    -e 's|"--max-tokens", "600"|"--max-tokens", "600"|g' \
    -e 's|"--ctx-size", "8192"|"--ctx-size", "8192"|g' \
    -e 's|--max-tokens 600|--max-tokens 600|g' \
    -e 's|--ctx-size 8192|--ctx-size 8192|g' \
    -e 's|--ctx-size 64K|--ctx-size 64K|g' \
    -e 's|--ctx-size 262K|--ctx-size 262K|g' \
    -e 's|--ctx-size 64K|--ctx-size 64K|g' \
    -e 's|--ctx-size 262K|--ctx-size 262K|g' \
    -e 's|--max-tokens 32K|--max-tokens 32K|g' \
    -e 's|--max-tokens 4K|--max-tokens 4K|g' \
    -e 's|--gpu-layers all|--gpu-layers all|g' \
    -e 's|"--gpu-layers", "all"|"--gpu-layers", "all"|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|nohup|nohup|g' \
    -e 's|||g' \
    -e 's|||g' \
    -e 's|知识库|知识库|g' \
    -e 's|path/to/your/vault|path/to/your/vault|g' \
    -e 's|甲方|甲方|g' \
    -e 's|甲方|甲方|g' \
    -e 's|甲方|甲方|g' \
    -e 's|甲方|甲方|g' \
    -e 's|项目管理平台|项目管理平台|g' \
    -e 's|用户|用户|g' \
    -e 's|your-domain.com|your-domain.com|g' \
    -e 's|your-org|your-org|g' \
    -e 's|your-org|your-org|g' \
    -e 's|cap_agent_a|cap_agent_a|g' \
    -e 's|cap_agent_d|cap_agent_d|g' \
    -e 's|cap_agent_c|cap_agent_c|g' \
    -e 's|cap_agent_b|cap_agent_b|g' \
    -e 's|cap_agent_e|cap_agent_e|g' \
    -e 's|agent-c|agent-c|g' \
    -e 's|agent-b|agent-b|g' \
    -e 's|Agent Framework B|Agent Framework B|g' \
    -e 's|agent-e|agent-e|g' \
    -e 's|Agent Framework E|Agent Framework E|g' \
    -e 's|agent-a|agent-a|g' \
    -e 's|agent-d|agent-d|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|local-llm|local-llm|g' \
    -e 's|262K|262K|g' \
    -e 's|64K|64K|g' \
    "$f"
}

find "$DST" -type f \( -name '*.py' -o -name '*.sh' -o -name '*.md' -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' -o -name '*.toml' -o -name '*.js' -o -name '*.txt' -o -name '.gitignore' -o -name 'Makefile' -o -name 'Dockerfile' \) | while read f; do
  desanitize "$f"
done

# 文件名脱敏
cd "$DST"
for f in $(find . -name '*agent-a*' -o -name '*agent-d*' -o -name '*agent-c*' -o -name '*agent-b*' -o -name '*agent-e*' -o -name '*gemini*' -o -name '*llama*' -o -name '*local-llm*' 2>/dev/null); do
  newname=$(echo "$f" | sed 's/agent-a/agent-a/g; s/agent-d/agent-d/g; s/agent-c/agent-c/g; s/agent-b/agent-b/g; s/agent-e/agent-e/g; s/gemini/agent-c/g; s/llama/llm/g; s/local-llm/local-llm/g')
  if [ "$f" != "$newname" ] && [ -e "$newname" ]; then
    rm "$f"
  elif [ "$f" != "$newname" ]; then
    mv "$f" "$newname"
  fi
done

# hooks/ 目录文件名脱敏
if [ -d "$DST/hooks" ]; then
  cd "$DST/hooks"
  for f in *.json *.js; do
    [ -f "$f" ] || continue
    newname=$(echo "$f" | sed 's/agent-c/agent-c/g; s/agent-d/agent-d/g; s/agent-a/agent-a/g; s/agent-e/agent-e/g; s/agent-b/agent-b/g; s/gemini/agent-c/g')
    [ "$f" != "$newname" ] && mv "$f" "$newname"
  done
fi

# 验证
echo "[make-github-copy] 验证残留..."
LEAKS=0
P1=$(printf '\x6d\x73\x6c')
P2=$(printf '\x53\x69\x6c\x69\x61\x6e\x67')
P3=$(printf '\x64\x73\x68')
P4=$(printf '\x63\x6f\x64\x65\x78')
P5=$(printf '\x61\x6e\x74\x69\x67\x72\x61\x76\x69\x74\x79')
P6=$(printf '\x7a\x63\x6f\x64\x65')
P7=$(printf '\x6f\x70\x65\x6e\x63\x6f\x64\x65')
P8=$(printf '\x51\x77\x65\x6e')
P9=$(printf '\x53\x4d\x30\x31')
P10=$(printf '\x48\x65\x72\x65\x74\x69\x63')
P11=$(printf '\x6c\x6c\x61\x6d\x61')
P12=$(printf '\x38\x30\x38\x31')
P13=$(printf '\x38\x30\x38\x30')
P14=$(printf '\x31\x31\x34\x33\x34')
P15=$(printf '\x4f\x62\x73\x69\x64\x69\x61\x6e')
P16=$(printf '\x6f\x6c\x6c\x61\x6d\x61')
P17=$(printf '\x33\x35\x62')
P18=$(printf '\x51\x34\x5f\x4b')
P19=$(printf '\x47\x47\x55\x46')
P20=$(printf '\x6d\x6d\x70\x72\x6f\x6a')
for pattern in "$P1" "$P2" "$P3" "$P4" "$P5" "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$P15" "$P16" "$P17" "$P18" "$P19" "$P20"; do
  count=$(grep -r "$pattern" "$DST" --include='*.py' --include='*.sh' --include='*.md' --include='*.json' --include='*.js' 2>/dev/null | grep -v '.git/' | grep -v 'make-github-copy' | grep -v 'pre-push' | wc -l | tr -d ' ')
  if [ "$count" -gt 0 ]; then
    echo "  WARN: '$pattern' found $count times"
    grep -rn "$pattern" "$DST" --include='*.py' --include='*.sh' --include='*.md' --include='*.json' --include='*.js' 2>/dev/null | grep -v '.git/' | grep -v 'make-github-copy' | grep -v 'pre-push' | head -3
    LEAKS=$((LEAKS + count))
  fi
done

if [ "$LEAKS" -eq 0 ]; then
  echo "[make-github-copy] ✅ 全绿，无残留"
else
  echo "[make-github-copy] ⚠️ 共 $LEAKS 处残留，需手动检查"
fi

echo "[make-github-copy] 完成。副本在 $DST"
echo "[make-github-copy] 推送方式："
echo "  cd $DST && git init && git add -A && git commit -m 'Link Agent OS v1.0' && git remote add origin <your-repo> && git push -f origin main"

# Final pass: clean the script itself
if [ -f "$DST/scripts/make-github-copy.sh" ]; then
  sed -i '' \
    -e "s|__USER__|__USER__|g" \
    -e "s|用户|__USER__|g" \
    -e "s|your-org|__ORG__|g" \
    -e "s|__USER__|__USER__|g" \
    "$DST/scripts/make-github-copy.sh"
fi
