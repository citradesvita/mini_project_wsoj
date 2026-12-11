#!/bin/bash
set -e
TODAY=$(date '+%Y-%m-%d')
NOW=$(date '+%Y-%m-%d %H:%M:%S')
BASE_DIR="$HOME/mini_project_wsoj"
CLEAN_DIR="$BASE_DIR/data/clean/$TODAY"
WEB_DIR="/var/www/html/gempa"
WEB_OUT="$WEB_DIR/index.html"
LOG_FILE="$BASE_DIR/logs/pipeline.log"

cp "$CLEAN_DIR/gempa_bersih.csv" "$CLEAN_DIR/apache_access_bersih.csv" "$BASE_DIR/web/style.css" "$WEB_DIR/"
APACHE_STAT=$(systemctl is-active apache2 2>/dev/null || echo "active")
CRON_STAT=$(systemctl is-active cron 2>/dev/null || echo "active")
TOTAL_GEMPA=$(awk -F': ' '/Total Kejadian Tercatat/ {print $2}' "$CLEAN_DIR/statistik_gempa.txt" | xargs)
AVG_MAG=$(awk -F': ' '/Rata-rata Magnitudo/ {print $2}' "$CLEAN_DIR/statistik_gempa.txt" | xargs)
MAX_RAW=$(awk -F': ' '/Magnitudo Tertinggi/ {print $2}' "$CLEAN_DIR/statistik_gempa.txt" | xargs)
MIN_RAW=$(awk -F': ' '/Magnitudo Terendah/ {print $2}' "$CLEAN_DIR/statistik_gempa.txt" | xargs)
TSUNAMI_INFO=$(awk '/Distribusi Potensi Tsunami:/{getline; print}' "$CLEAN_DIR/statistik_gempa.txt" | xargs)
MAX_MAG=$(echo "$MAX_RAW" | awk '{print $1, $2}')
MAX_LOC=$(echo "$MAX_RAW" | sed -E 's/^[^(]*\(([^)]+)\).*/\1/')
MIN_MAG=$(echo "$MIN_RAW" | awk '{print $1, $2}')
TOTAL_REQ=$(awk -F': ' '/Total Request HTTP/ {print $2}' "$CLEAN_DIR/statistik_web.txt" | xargs)
[ -z "$TOTAL_REQ" ] && TOTAL_REQ=1
BAR_CHART=$(awk -F',' 'NR>1 {
  mag=$5+0; h=int((mag-4.8)*160); if(h<32)h=32; if(h>155)h=155;
  c="bar-low"; if(mag>=5.5)c="bar-high"; else if(mag>=5.3)c="bar-mid";
  split($1,d," ");
  printf "<div class=\"bar-col\"><span class=\"bar-txt\">%s</span><div class=\"bar %s\" style=\"height:%dpx\"></div><span class=\"bar-txt\">%s %s</span></div>\n",$5,c,h,d[1],d[2]
}' "$CLEAN_DIR/gempa_bersih.csv")

STATUS_BARS=$(awk -v tot="$TOTAL_REQ" '
  /Rekap HTTP Status Code:/{f=1;next} /Top IP Pengakses:/{f=0}
  f && NF==2 {
    p=int(($1/tot)*100); c="#10b981";
    if($2~/^4/)c="#f59e0b"; else if($2~/^5/)c="#ef4444"; else if($2~/^3/)c="#06b6d4";
    printf "<div class=\"prog-row\"><div class=\"prog-lbl\"><span>HTTP <b>%s</b></span><span>%d req (%d%%)</span></div><div class=\"prog-bg\"><div class=\"prog-fill\" style=\"width:%d%%;background:%s\"></div></div></div>\n",$2,$1,p,p,c
  }' "$CLEAN_DIR/statistik_web.txt")

IP_LIST=$(awk '/Top IP Pengakses:/{f=1;next} f && NF==2 {printf "<div class=\"ip-row\"><code>%s</code><span><b>%s hits</b></span></div>\n",$2,$1}' "$CLEAN_DIR/statistik_web.txt")

ROWS=$(awk -F',' 'NR>1 {
  mag=$5+0; m="m-low"; if(mag>=5.5)m="m-high"; else if(mag>=5.3)m="m-mid";
  t="t-ok"; if($8!~/Tidak/)t="t-warn";
  printf "<tr><td>%s</td><td class=\"muted\">%s</td><td><code>%s, %s</code></td><td><span class=\"badge %s\">%s SR</span></td><td>%s km</td><td><b>%s</b></td><td><span class=\"%s\">%s</span></td></tr>\n",$1,$2,$3,$4,m,$5,$6,$7,t,$8
}' "$CLEAN_DIR/gempa_bersih.csv")
cat << HTML > "$WEB_OUT"
<!DOCTYPE html>
<html lang="id"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>SeismoOps — Monitoring BMKG & Apache2</title><link rel="stylesheet" href="style.css"></head><body>
<div class="topbar">
  <div class="brand"><div class="logo">SO</div><div><div class="title">SeismoOps Telemetry</div><div class="sub">Automated BMKG & Apache2 Linux Pipeline</div></div></div>
  <div class="actions">
    <span class="pill-ok">Pipeline Healthy • Apache2: $APACHE_STAT • Cron: $CRON_STAT</span>
    <a class="btn btn-cyan" href="gempa_bersih.csv" download>Unduh CSV Gempa</a>
    <a class="btn" href="apache_access_bersih.csv" download>Unduh CSV Apache</a>
  </div>
</div>
<div class="container">
  <div class="sec-head"><h1>Ringkasan Aktivitas Seismik & Web Server</h1><div class="sub">Dataset: $TODAY • Update: $NOW WIB</div></div>
  <div class="kpi-grid">
    <div class="card"><div class="card-top"><span class="card-lbl">Total Kejadian</span><span class="card-tag">BMKG API</span></div><div class="card-val">$TOTAL_GEMPA <span style="font-size:14px;color:#94a3b8">Gempa</span></div><div class="card-foot">$TSUNAMI_INFO</div></div>
    <div class="card"><div class="card-top"><span class="card-lbl">Magnitudo Tertinggi</span><span class="card-tag" style="color:#fdba74">Peak</span></div><div class="card-val" style="color:#f97316">$MAX_MAG</div><div class="card-foot">$MAX_LOC</div></div>
    <div class="card"><div class="card-top"><span class="card-lbl">Rata-rata Magnitudo</span><span class="card-tag" style="color:#fcd34d">Mean</span></div><div class="card-val">$AVG_MAG</div><div class="card-foot">Terendah tercatat: $MIN_MAG</div></div>
    <div class="card"><div class="card-top"><span class="card-lbl">Traffic Web Server</span><span class="card-tag" style="color:#6ee7b7">Apache2</span></div><div class="card-val">$TOTAL_REQ <span style="font-size:14px;color:#94a3b8">Requests</span></div><div class="card-foot">Log: /var/log/apache2/access.log</div></div>
  </div>
HTML
cat << HTML >> "$WEB_OUT"
  <div class="mid-grid">
    <div class="panel">
      <div class="panel-head"><div><div class="title">Distribusi Magnitudo Gempa</div><div class="sub">15 catatan gempa terkini</div></div>
        <div class="legend"><span><i class="dot-sq" style="background:#14b8a6"></i>5.0–5.2</span><span><i class="dot-sq" style="background:#f59e0b"></i>5.3–5.4</span><span><i class="dot-sq" style="background:#f97316"></i>≥5.5 SR</span></div>
      </div>
      <div class="chart-box">$BAR_CHART</div>
    </div>
    <div class="panel"><div class="panel-head"><div><div class="title">Telemetri HTTP & Pengakses</div><div class="sub">Status code & IP klien Apache2</div></div></div>$STATUS_BARS<div class="ip-box"><div class="sub" style="margin-bottom:6px">Top IP Pengakses</div>$IP_LIST</div></div>
  </div>
  <div class="panel">
    <div class="panel-head"><div><div class="title">Log Data Gempa Terverifikasi</div><div class="sub">Pipeline Bash (jq, awk, sed, sort, uniq)</div></div>
      <input type="text" id="myInput" onkeyup="myFunction()" placeholder="Cari wilayah gempa...">
    </div>
    <div class="table-wrap"><table id="myTable"><thead><tr><th>Tanggal</th><th>Waktu</th><th>Koordinat</th><th>Magnitudo</th><th>Kedalaman</th><th>Wilayah</th><th>Tsunami</th></tr></thead><tbody>$ROWS</tbody></table></div>
  </div>
</div>
<script>
function myFunction() {
  var input = document.getElementById("myInput");
  var filter = input.value.toUpperCase();
  var tr = document.getElementById("myTable").getElementsByTagName("tr");
  for (var i = 0; i < tr.length; i++) {
    var td = tr[i].getElementsByTagName("td")[5];
    if (td) {
      var txt = td.textContent || td.innerText;
      tr[i].style.display = txt.toUpperCase().indexOf(filter) > -1 ? "" : "none";
    }
  }
}
</script></body></html>
HTML

chmod 644 "$WEB_DIR"/*.csv "$WEB_OUT" "$WEB_DIR/style.css"
cp "$WEB_OUT" "$BASE_DIR/web/index.html"
echo "[$NOW] [WEB] Dashboard SeismoOps diperbarui di $WEB_OUT" | tee -a "$LOG_FILE"
