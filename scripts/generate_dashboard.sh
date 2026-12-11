#!/bin/bash
set -e

TODAY=$(date '+%Y-%m-%d')
BASE_DIR="$HOME/mini_project_wsoj"
CLEAN_DIR="$BASE_DIR/data/clean/$TODAY"
WEB_OUT="/var/www/html/gempa/index.html"
LOG_FILE="$BASE_DIR/logs/pipeline.log"

STAT_GEMPA=$(cat "$CLEAN_DIR/statistik_gempa.txt")
STAT_WEB=$(cat "$CLEAN_DIR/statistik_web.txt")
ROWS=$(awk -F',' 'NR>1 {printf "<tr><td>%s</td><td>%s</td><td>%s, %s</td><td><b>%s SR</b></td><td>%s km</td><td>%s</td><td>%s</td></tr>\n",$1,$2,$3,$4,$5,$6,$7,$8}' "$CLEAN_DIR/gempa_bersih.csv")

cat << HTML > "$WEB_OUT"
<!DOCTYPE html>
<html lang="id"><head><meta charset="UTF-8"><title>Dashboard BMKG & Apache2</title>
<style>
body{font-family:Arial,sans-serif;background:#0f172a;color:#e2e8f0;padding:24px}
h1{color:#38bdf8;margin-bottom:4px}.sub{color:#94a3b8;margin-bottom:20px;font-size:14px}
.grid{display:flex;gap:16px;margin-bottom:20px;flex-wrap:wrap}
.card{background:#1e293b;padding:16px;border-radius:8px;flex:1;min-width:260px;border:1px solid #334155}
pre{background:#0f172a;padding:12px;border-radius:6px;color:#a7f3d0;font-size:13px;overflow-x:auto}
table{width:100%;border-collapse:collapse;background:#1e293b}
th,td{padding:10px;text-align:left;border-bottom:1px solid #334155;font-size:13px}
th{background:#0284c7;color:#fff}
</style></head><body>
<h1>Dashboard Monitoring Gempa BMKG & Traffic Apache2</h1>
<div class="sub">Update Otomatis Pipeline Bash/Linux | Tanggal Data: $TODAY</div>
<div class="grid">
  <div class="card"><h3>Statistik Gempa Terkini</h3><pre>$STAT_GEMPA</pre></div>
  <div class="card"><h3>Statistik Web Server</h3><pre>$STAT_WEB</pre></div>
</div>
<table><thead><tr><th>Tanggal</th><th>Jam</th><th>Koordinat</th><th>Magnitudo</th><th>Kedalaman</th><th>Wilayah</th><th>Potensi</th></tr></thead>
<tbody>$ROWS</tbody></table></body></html>
HTML

cp "$WEB_OUT" "$BASE_DIR/web/index.html"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [WEB] Dashboard HTML diperbarui di $WEB_OUT" | tee -a "$LOG_FILE"
