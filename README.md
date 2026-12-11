# Mini Project WSOJ — Automated BMKG & Apache2 Data Pipeline

Sistem otomasi pengolahan data gempa BMKG dan log web server Apache2 berbasis Linux & Bash scripting.

## Pembagian Peran & Arsitektur
- **Data Engineer:** Cek konektivitas (`ping`), ingestion API BMKG (`curl`/`jq`) dan `/var/log/apache2/access.log`, pembersihan data menggunakan Linux pipeline (`grep`, `awk`, `sed`, `sort`, `uniq`), penyimpanan terstruktur `data/raw/YYYY-MM-DD/` & `data/clean/YYYY-MM-DD/`, serta pengarsipan `.tar.gz`.
- **SysAdmin:** Manajemen hak akses (`chown`/`chmod`), penyajian dashboard statis via Apache2 (`http://localhost:8080/gempa/`), monitoring resource (`ps`/`top`), backup inkremental (`rsync`), dan penjadwalan otomatis (`cron`).
- **DevOps:** Pengelolaan branch (`main`, `dev`, `fitur/integrasi-pipeline-web`), `.gitignore`, release tagging (`v1.0.0`), dan auto-deploy melalui `.git/hooks/post-merge`.
