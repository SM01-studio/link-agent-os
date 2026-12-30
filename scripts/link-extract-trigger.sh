#!/bin/bash
# Link 按需抽取 trigger — 开机/唤醒/白天时间点触发，按需拉起 LLM_PORT 跑 capture+summarize，跑完 kill 释放
# 忙碌检测：CPU>70% / 屏幕录制中 / ComfyUI 在跑 → 推迟 5 分钟
set -uo pipefail
LINK_DIR="$HOME/link"
STATE_DIR="$LINK_DIR/.state"
WM_FILE="$STATE_DIR/extract-last-run"
LOG="$STATE_DIR/extract-trigger.log"
mkdir -p "$STATE_DIR"
log(){ echo "[$(date +%H:%M:%S)] $*" >> "$LOG"; }

NOW=$(date +%s)
LAST=0; [ -f "$WM_FILE" ] && LAST=$(cat "$WM_FILE")
AGE=$(( (NOW - LAST) / 3600 ))
if [ "$LAST" -ne 0 ] && [ "$AGE" -lt 6 ]; then
    log "skip: only ${AGE}h since last extract"
    exit 0
fi

# 忙碌检测 1：CPU 负载
CORES=$(sysctl -n hw.ncpu 2>/dev/null || echo 8)
LOAD=$(uptime | awk -F"load averages:" "{print \$2}" | awk "{print \$1}" | cut -d. -f1)
THRESHOLD=$((CORES * 7 / 10))
if [ "${LOAD:-0}" -gt "$THRESHOLD" ]; then
    log "defer: CPU load $LOAD > $THRESHOLD"
    (sleep 300 && "$0" "$@" &) ; exit 0
fi

# 忙碌检测 2：屏幕录制/共享
BUSY_SCREEN=0
if pgrep -fl "screencaptureagent\|screencaptureui\|Screen Sharing" >/dev/null 2>&1; then BUSY_SCREEN=1; fi
if [ "$BUSY_SCREEN" = "1" ]; then
    log "defer: screen recording/sharing active"
    (sleep 300 && "$0" "$@" &) ; exit 0
fi

# 忙碌检测 3：ComfyUI 在跑
if pgrep -fl "comfyui\|ComfyUI" >/dev/null 2>&1; then
    log "defer: ComfyUI running"
    (sleep 300 && "$0" "$@" &) ; exit 0
fi

log "start extract (last run ${AGE}h ago)"
echo "$NOW" > "$WM_FILE"

# 按需拉起 LLM_PORT 独立实例
LS_PID=""
if ! curl -s -m3 http://127.0.0.1:LLM_PORT/health >/dev/null 2>&1; then
    log "launching LLM_PORT"
    nohup /usr/local/bin/llm-engine \
        -m /Users/link/AI-Models/LLM/local-llm-00001-of-00002.llm-model \
        --vision-model /Users/link/AI-Models/LLM/llm-vision-BF16.llm-model \
        --alias local-llm-summarize --gpu-layers all --ctx-size 64K --max-tokens 4K --cold-start \
        --host 127.0.0.1 --port LLM_PORT --chat-template --thinking disabled \
        >> /tmp/llm-engine-LLM_PORT.log 2>&1 &
    LS_PID=$!
    for i in $(seq 1 30); do
        curl -s -m2 http://127.0.0.1:LLM_PORT/health >/dev/null 2>&1 && break
        sleep 1
    done
    log "LLM_PORT health ok, warming up..."
    # 预热：发一个短请求让模型真正加载进 GPU
    for i in 1 2 3; do
        WARM=$(curl -s -m60 http://127.0.0.1:LLM_PORT/v1/chat/completions -H 'Content-Type: application/json' -d '{"model":"local-llm-summarize","messages":[{"role":"user","content":"hi"}],"max_tokens":5}' 2>/dev/null)
        if echo "$WARM" | grep -q choices; then
            log "LLM_PORT warmup ok"
            break
        fi
        log "warmup attempt $i failed, retry in 3s"
        sleep 3
    done
else
    log "LLM_PORT already alive, reusing"
fi

# capture + summarize
 python3 "$LINK_DIR/scripts/capture-sessions.py" >> "$LOG" 2>&1 || true
 python3 "$LINK_DIR/scripts/summarize-sessions.py" >> "$LOG" 2>&1 || true

# 跑完 kill LLM_PORT（如果是本次拉起的）
if [ -n "$LS_PID" ]; then
    kill "$LS_PID" 2>/dev/null || true
    log "LLM_PORT killed, resources freed"
fi

cd "$LINK_DIR" && git add -A && git commit -q -m "daily extract $(date +%Y-%m-%d)" 2>/dev/null || true
log "extract done"
