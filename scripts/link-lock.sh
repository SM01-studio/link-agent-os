#!/bin/bash
# Link 通用锁库 — macOS 原生，用 mkdir 原子操作
acquire_lock() {
    local lockdir="$1"
    local timeout="${2:-60}"
    local waited=0
    while ! mkdir "$lockdir" 2>/dev/null; do
        if [ -d "$lockdir" ]; then
            local lock_age=$(( $(date +%s) - $(stat -f %B "$lockdir" 2>/dev/null || echo $(date +%s)) ))
            if [ "$lock_age" -gt 120 ]; then
                rmdir "$lockdir" 2>/dev/null || true
                continue
            fi
        fi
        sleep 1
        waited=$((waited + 1))
        [ "$waited" -ge "$timeout" ] && return 1
    done
    return 0
}
release_lock() { rmdir "$1" 2>/dev/null || true; }
