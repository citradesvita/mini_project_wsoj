#!/bin/bash

URL="https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json"
DATA_DIR="$HOME/mini_project_wsoj/data"
LOG_DIR="$HOME/mini_project_wsoj/logs"
LOG_FILE="$LOG_DIR/fetch.log"

mkdir -p "$DATA_DIR" "$LOG_DIR"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Memulai pengambilan data..." >> "$LOG_FILE"

if curl -fsSL "$URL" -o "$DATA_DIR/autogempa.json" &&
   jq empty "$DATA_DIR/autogempa.json" 2>/dev/null; then

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Berhasil mengambil data BMKG." >> "$LOG_FILE"
    echo "Berhasil mengambil data gempa BMKG!"

else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Gagal mengambil atau memvalidasi data." >> "$LOG_FILE"
    echo "Gagal mengambil data BMKG!"
    exit 1
fi
