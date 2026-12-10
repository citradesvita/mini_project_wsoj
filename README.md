# BMKG Earthquake Data Pipeline

## 1. Project Overview

Proyek ini merupakan mini project Data Engineering untuk mengambil, mengolah, memvalidasi, dan menyimpan data gempa bumi dari BMKG.

Proyek ini menggunakan pendekatan ETL (Extract, Transform, Load) dengan PostgreSQL sebagai database penyimpanan historis.

## 2. Architecture

Alur pipeline:

1. Extract: Mengambil data gempa terbaru dari BMKG.
2. Transform: Mengubah JSON menjadi CSV menggunakan Python dan Pandas.
3. Validate: Memeriksa kualitas data.
4. Load: Memasukkan data ke PostgreSQL menggunakan Psycopg.

## 3. Technology Stack

- Linux
- Bash
- Python 3
- Pandas
- PostgreSQL
- Psycopg 3
- cURL
- jq

## 4. Project Structure

mini_project_wsoj/
├── data/
│   ├── autogempa.json
│   ├── earthquake.csv
│   └── earthquake_test.csv
├── scripts/
│   ├── fetch_data.sh
│   ├── transform_data.py
│   ├── validate_data.py
│   ├── load_data.py
│   ├── test_multirow_load.py
│   └── run_pipeline.sh
├── logs/
├── .gitignore
├── README.md
└── requirements.txt

## 5. Database

Database: earthquake_db

Table: earthquake_history

| Column | Description |
|---|---|
| id | Primary key |
| event_datetime | Waktu kejadian gempa |
| tanggal | Tanggal kejadian |
| jam | Jam kejadian |
| koordinat | Koordinat gempa |
| lintang | Latitude |
| bujur | Longitude |
| magnitudo | Magnitude |
| kedalaman | Kedalaman gempa |
| wilayah | Lokasi gempa |
| potensi | Informasi potensi |
| dirasakan | Informasi gempa dirasakan |
| ingested_at | Waktu data dimasukkan |

Constraint:
- PRIMARY KEY pada id.
- UNIQUE pada event_datetime.
- NOT NULL pada event_datetime.

## 6. Installation

Clone repository:

```bash
git clone https://github.com/citradesvita/mini_project_wsoj.git
cd mini_project_wsoj
```

Buat virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install dependencies:

```bash
pip install pandas "psycopg[binary]"
```

## 7. Running the Pipeline

Jalankan seluruh pipeline:

```bash
./scripts/run_pipeline.sh
```

Pipeline menjalankan empat tahap:
- Fetch data BMKG.
- Transform JSON menjadi CSV.
- Validate kualitas data.
- Load data ke PostgreSQL.

## 8. Data Quality Checks

Pemeriksaan kualitas data meliputi:
- Nilai kosong.
- Data duplikat.
- Magnitudo tidak valid.
- Tanggal dan waktu tidak valid.
- Lintang tidak valid.
- Bujur tidak valid.
- Kedalaman tidak valid.

Jalankan validasi:

```bash
python scripts/validate_data.py
```

## 9. Historical Data Storage

Data gempa disimpan dalam PostgreSQL.

Pencegahan duplikasi menggunakan UNIQUE constraint pada event_datetime dan ON CONFLICT DO NOTHING.

Periksa jumlah data:

```sql
SELECT COUNT(*) FROM earthquake_history;
```

Lihat data gempa:

```sql
SELECT event_datetime, magnitudo, wilayah
FROM earthquake_history
ORDER BY event_datetime DESC;
```

## 10. Project Limitations

Endpoint autogempa.json BMKG menyediakan data gempa terbaru, bukan arsip lengkap seluruh kejadian gempa.

Kelengkapan data historis bergantung pada kejadian yang berhasil diambil oleh pipeline.

CSV digunakan sebagai hasil transformasi, sedangkan PostgreSQL menjadi tempat penyimpanan historis.

## 11. Project Status

- [x] Data extraction
- [x] Data transformation
- [x] Data quality validation
- [x] PostgreSQL data loading
- [x] Duplicate prevention
- [x] Database integrity constraints
- [ ] Historical data testing dengan beberapa kejadian berbeda
- [ ] Pengujian dataset lebih besar
