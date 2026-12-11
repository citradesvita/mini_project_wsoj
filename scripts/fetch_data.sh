#!/bin/bash
set -e

TODAY=$(date '+%Y-%m-%d')
BASE_DIR="$HOME/mini_project_wsoj"
RAW_DIR="$BASE_DIR/data/raw/$TODAY"
LOG_DIR="$BASE_DIR/logs"
LOG_FILE="$LOG_DIR/pipeline.log"

BMKG_HOST="data.bmkg.go.id"
BMKG_URL="https://data.bmkg.go.id/DataMKG/TEWS/gempaterkini.json"
APACHE_LOG="/var/log/apache2/access.log"

mkdir -p "$RAW_DIR" "$LOG_DIR"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INGESTION] Mengecek konektivitas jaringan ke $BMKG_HOST..." | tee -a "$LOG_FILE"

if ping -c 2 -W 3 "$BMKG_HOST" > /dev/null 2>&1; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INGESTION] Koneksi jaringan OK." | tee -a "$LOG_FILE"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] Jaringan ke $BMKG_HOST terputus!" | tee -a "$LOG_FILE"
    exit 1
fi

# 1. Tarik data API BMKG
if curl -fsSL "$BMKG_URL" -o "$RAW_DIR/gempaterkini.json" && jq empty "$RAW_DIR/gempaterkini.json" 2>/dev/null; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INGESTION] Berhasil menarik gempaterkini.json ke $RAW_DIR" | tee -a "$LOG_FILE"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] Gagal mengambil atau memvalidasi JSON BMKG." | tee -a "$LOG_FILE"
    exit 1
fi

# 2. Picu 1 akses lokal agar log tidak kosong lalu ambil access.log Apache
curl -s http://localhost > /dev/null 2>&1 || true

if [ -r "$APACHE_LOG" ]; then
    cp "$APACHE_LOG" "$RAW_DIR/apache_access.log"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INGESTION] Berhasil menyalin access.log Apache ke $RAW_DIR" | tee -a "$LOG_FILE"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [WARNING] $APACHE_LOG tidak terbaca, membuat sampel log cadangan." | tee -a "$LOG_FILE"
    echo '127.0.0.1 - - [11/Dec/2026:15:00:00 +0700] "GET / HTTP/1.1" 200 512 "-" "curl/8.14.1"' > "$RAW_DIR/apache_access.log"
fi
