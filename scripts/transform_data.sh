#!/bin/bash
set -e

TODAY=$(date '+%Y-%m-%d')
BASE_DIR="$HOME/mini_project_wsoj"
RAW_DIR="$BASE_DIR/data/raw/$TODAY"
CLEAN_DIR="$BASE_DIR/data/clean/$TODAY"
ARCHIVE_DIR="$BASE_DIR/data/archive"
LOG_FILE="$BASE_DIR/logs/pipeline.log"

mkdir -p "$CLEAN_DIR" "$ARCHIVE_DIR"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] [CLEANING] Memulai transformasi data..." | tee -a "$LOG_FILE"

# 1. CLEANING DATA GEMPA BMKG (jq, sed, awk, sort, uniq)
RAW_JSON="$RAW_DIR/gempaterkini.json"
CLEAN_GEMPA_CSV="$CLEAN_DIR/gempa_bersih.csv"
STAT_GEMPA="$CLEAN_DIR/statistik_gempa.txt"

echo "tanggal,jam,lintang,bujur,magnitudo,kedalaman_km,wilayah,potensi" > "$CLEAN_GEMPA_CSV"

jq -r '.Infogempa.gempa[] | [.Tanggal, .Jam, .Lintang, .Bujur, .Magnitude, .Kedalaman, .Wilayah, .Potensi] | @tsv' "$RAW_JSON" \
  | sed 's/,/;/g; s/ km//g' \
  | awk -F'\t' 'BEGIN {OFS=","} {print $1,$2,$3,$4,$5,$6,$7,$8}' \
  | sort -u >> "$CLEAN_GEMPA_CSV"

{
    echo "=== RINGKASAN STATISTIK GEMPA ($TODAY) ==="
    awk -F',' 'NR>1 {
        sum += $5; count++;
        if (count == 1 || $5 > max) { max = $5; max_wil = $7 }
        if (count == 1 || $5 < min) { min = $5; min_wil = $7 }
    } END {
        if (count > 0) {
            printf "Total Kejadian Tercatat : %d\n", count
            printf "Rata-rata Magnitudo     : %.2f SR\n", sum/count
            printf "Magnitudo Tertinggi     : %.1f SR (%s)\n", max, max_wil
            printf "Magnitudo Terendah      : %.1f SR (%s)\n", min, min_wil
        }
    }' "$CLEAN_GEMPA_CSV"
    echo -e "\nDistribusi Potensi Tsunami:"
    awk -F',' 'NR>1 {print $8}' "$CLEAN_GEMPA_CSV" | sort | uniq -c | sed 's/^ *//'
} > "$STAT_GEMPA"

# 2. CLEANING DATA LOG APACHE (grep, sed, awk, sort, uniq)
RAW_LOG="$RAW_DIR/apache_access.log"
CLEAN_LOG_CSV="$CLEAN_DIR/apache_access_bersih.csv"
STAT_WEB="$CLEAN_DIR/statistik_web.txt"

echo "ip_address,waktu,method,endpoint,status_code" > "$CLEAN_LOG_CSV"

grep -E 'HTTP/[0-9.]+' "$RAW_LOG" \
  | sed 's/\[//g; s/"//g' \
  | awk 'BEGIN {OFS=","} {print $1,$4,$6,$7,$9}' >> "$CLEAN_LOG_CSV"

{
    echo "=== RINGKASAN TRAFFIC WEB SERVER ($TODAY) ==="
    printf "Total Request HTTP : %d\n" "$(awk 'NR>1' "$CLEAN_LOG_CSV" | wc -l)"
    echo -e "\nRekap HTTP Status Code:"
    awk -F',' 'NR>1 {print $5}' "$CLEAN_LOG_CSV" | sort | uniq -c | sort -nr | sed 's/^ *//'
    echo -e "\nTop IP Pengakses:"
    awk -F',' 'NR>1 {print $1}' "$CLEAN_LOG_CSV" | sort | uniq -c | sort -nr | sed 's/^ *//'
} > "$STAT_WEB"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] [CLEANING] CSV bersih dan statistik tersimpan di $CLEAN_DIR" | tee -a "$LOG_FILE"

# 3. ARSIP DATA LAMA (tar + gzip)
for FOLDER in "$BASE_DIR/data/raw"/* "$BASE_DIR/data/clean"/*; do
    [ -d "$FOLDER" ] || continue
    FOLDER_NAME=$(basename "$FOLDER")
    CATEGORY=$(basename "$(dirname "$FOLDER")")
    if [ "$FOLDER_NAME" != "$TODAY" ]; then
        ARCHIVE_FILE="$ARCHIVE_DIR/${CATEGORY}_${FOLDER_NAME}.tar.gz"
        tar -czf "$ARCHIVE_FILE" -C "$(dirname "$FOLDER")" "$FOLDER_NAME"
        rm -rf "$FOLDER"
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ARCHIVE] Mengarsipkan $CATEGORY/$FOLDER_NAME -> $ARCHIVE_FILE" | tee -a "$LOG_FILE"
    fi
done
