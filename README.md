# SeismoOps Telemetry — Monitoring Gempa BMKG & Apache2

Pipeline otomasi Linux berbasis Bash dan Cron untuk mengambil data gempa terkini dari API terbuka BMKG serta log akses web server Apache2, membersihkan data, lalu menampilkannya ke dashboard web secara otomatis.

## Alur Pipeline Otomatis
1. **Ingestion:** Mengambil data `gempaterkini.json` dari BMKG dan menyalin `/var/log/apache2/access.log`.
2. **Cleaning & Statistik:** Memproses data mentah memakai `jq`, `awk`, `sed`, `sort`, dan `uniq` menjadi file CSV bersih serta ringkasan statistik.
3. **Visualisasi Web:** Menjalankan `scripts/generate_dashboard.sh` untuk memperbarui dashboard di `/var/www/html/gempa/`.
4. **Monitoring & Backup:** Mencatat penggunaan resource sistem ke `logs/resource.log` dan menyinkronkan cadangan data menggunakan `rsync`.
5. **DevOps Auto-Deploy:** Git hook otomatis menjalankan ulang pipeline dan menyalin hasil web ke `/var/www/html/gempa/` setiap ada pembaruan di branch `main`.

## Struktur Direktori
- `scripts/` — Skrip otomatisasi pipeline dan generator dashboard HTML/CSS.
- `web/` — Salinan file antarmuka web (`index.html`, `style.css`, dan file CSV bersih).
- `data/` — Penyimpanan data mentah (`raw/`), data terverifikasi (`clean/`), dan arsip (`archive/`).
- `logs/` — Catatan eksekusi pipeline (`pipeline.log`, `fetch.log`, `resource.log`).
- `backups/` — Direktori hasil sinkronisasi `rsync`.

## Akses Dashboard Lokal
Buka browser dan akses `http://localhost:8080/gempa/`.
