#!/bin/bash
set -e
BASE_DIR="$HOME/mini_project_wsoj"
{
    echo "=== TIMESTAMP: $(date '+%Y-%m-%d %H:%M:%S') ==="
    top -b -n 1 | head -n 5
    ps -eo pid,user,%cpu,%mem,comm --sort=-%mem | head -n 6
} >> "$BASE_DIR/logs/resource.log"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [MONITOR] Resource dicatat ke logs/resource.log" | tee -a "$BASE_DIR/logs/pipeline.log"
