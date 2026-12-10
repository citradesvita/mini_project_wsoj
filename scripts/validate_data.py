
import pandas as pd
import sys
import re
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
INPUT_FILE = BASE_DIR / "data" / "earthquake.csv"

REQUIRED_COLUMNS = [
    "tanggal",
    "jam",
    "koordinat",
    "lintang",
    "bujur",
    "magnitudo",
    "kedalaman",
    "wilayah",
    "potensi",
    "dirasakan"
]

print("=== DATA QUALITY CHECK ===")

# 1. Periksa keberadaan file
if not INPUT_FILE.exists():
    print("ERROR: File CSV tidak ditemukan!")
    sys.exit(1)

df = pd.read_csv(INPUT_FILE)

# 2. Periksa struktur kolom
missing_columns = [
    col for col in REQUIRED_COLUMNS if col not in df.columns
]

if missing_columns:
    print("Kolom tidak ditemukan:", missing_columns)
    sys.exit(1)

if df.empty:
    print("ERROR: Dataset kosong!")
    sys.exit(1)

# 3. Periksa nilai kosong
missing = df[REQUIRED_COLUMNS].isnull().sum().sum()

# 4. Periksa duplikasi
duplicates = df.duplicated().sum()

# 5. Periksa magnitudo
magnitude = pd.to_numeric(df["magnitudo"], errors="coerce")
invalid_magnitude = (
    magnitude.isnull() | ~magnitude.between(0, 10)
).sum()


# 6. Periksa tanggal dan waktu
bulan_map = {
    "Jan": "01",
    "Feb": "02",
    "Mar": "03",
    "Apr": "04",
    "Mei": "05",
    "Jun": "06",
    "Jul": "07",
    "Agu": "08",
    "Sep": "09",
    "Okt": "10",
    "Nov": "11",
    "Des": "12"
}

tanggal_normal = df["tanggal"].astype(str).str.strip()

for nama_bulan, angka_bulan in bulan_map.items():
    tanggal_normal = tanggal_normal.str.replace(
        nama_bulan, angka_bulan, regex=False
    )

jam_normal = (
    df["jam"].astype(str)
    .str.replace(" WIB", "", regex=False)
    .str.strip()
)

event_datetime = pd.to_datetime(
    tanggal_normal + " " + jam_normal,
    format="%d %m %Y %H:%M:%S",
    errors="coerce"
)

invalid_datetime = event_datetime.isnull().sum()


invalid_datetime = event_datetime.isnull().sum()

# 7. Periksa lintang dan bujur
latitude = pd.to_numeric(
    df["lintang"].astype(str).str.extract(r"([-+]?\d+(?:\.\d+)?)")[0],
    errors="coerce"
)

longitude = pd.to_numeric(
    df["bujur"].astype(str).str.extract(r"([-+]?\d+(?:\.\d+)?)")[0],
    errors="coerce"
)

# BMKG menggunakan LS untuk lintang selatan dan BT untuk bujur timur
latitude = latitude.where(
    ~df["lintang"].astype(str).str.contains("LS", case=False),
    -latitude
)

invalid_latitude = (
    latitude.isnull() | ~latitude.between(-90, 90)
).sum()

invalid_longitude = (
    longitude.isnull() | ~longitude.between(-180, 180)
).sum()

# 8. Periksa kedalaman
depth = pd.to_numeric(
    df["kedalaman"].astype(str).str.extract(
        r"([-+]?\d+(?:\.\d+)?)"
    )[0],
    errors="coerce"
)

invalid_depth = (
    depth.isnull() | (depth < 0)
).sum()

# 9. Tampilkan hasil
checks = {
    "Nilai kosong": missing,
    "Data duplikat": duplicates,
    "Magnitudo tidak valid": invalid_magnitude,
    "Tanggal/waktu tidak valid": invalid_datetime,
    "Lintang tidak valid": invalid_latitude,
    "Bujur tidak valid": invalid_longitude,
    "Kedalaman tidak valid": invalid_depth
}

print("\n=== HASIL PEMERIKSAAN ===")

for check, result in checks.items():
    status = "LOLOS" if result == 0 else "GAGAL"
    print(f"{check}: {result} [{status}]")

print("\nUkuran dataset:", df.shape)

print("\nStatistik magnitudo:")
print(magnitude.describe())

# 10. Tentukan hasil akhir
if all(result == 0 for result in checks.values()):
    print("\nDATA LOLOS SELURUH PEMERIKSAAN!")
else:
    print("\nDATA GAGAL PEMERIKSAAN!")
    sys.exit(1)
