#!/bin/bash
# llm-engine LLM_PORT — local-llm
# 262K context，不可动。用户 定死。
# 任何 agent 重启 llm-engine 必须调这个脚本。

set -e

pkill -f 'llm-engine.*LLM_PORT' 2>/dev/null || true
sleep 3

cd /Users/link/AI-Models/LLM

nohup /usr/local/bin/llm-engine \
  -m local-llm-00001-of-00002.llm-model \
  --alias local-llm \
  --vision-model llm-vision-BF16.llm-model \
  --gpu-layers all --ctx-size 262K --max-tokens 32K \
  --kv-cache-k quantized --kv-cache-v quantized \
  --spec-type draft-mtp --spec-draft-n-max 2 \
  --host 127.0.0.1 --port LLM_PORT --chat-template --thinking disabled \
  > /tmp/llm-engine-LLM_PORT.log 2>&1 &

echo "waiting for startup..."
for i in $(seq 1 90); do
  sleep 2
  health=$(curl -s --max-time 2 http://127.0.0.1:LLM_PORT/health 2>/dev/null)
  if echo "$health" | grep -q '"status":"ok"'; then
    echo "ready after $((i*2))s"
    exit 0
  fi
done

echo "TIMEOUT — check /tmp/llm-engine-LLM_PORT.log"
exit 1
