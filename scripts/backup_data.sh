#!/bin/bash
set -e
BASE_DIR="$HOME/mini_project_wsoj"
mkdir -p "$BASE_DIR/backups/data" "$BASE_DIR/backups/logs"
rsync -av --delete "$BASE_DIR/data/" "$BASE_DIR/backups/data/" >> "$BASE_DIR/logs/pipeline.log" 2>&1
rsync -av --exclude="pipeline.log" "$BASE_DIR/logs/" "$BASE_DIR/backups/logs/" >> "$BASE_DIR/logs/pipeline.log" 2>&1
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [BACKUP] Sinkronisasi rsync selesai" | tee -a "$BASE_DIR/logs/pipeline.log"
