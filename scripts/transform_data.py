
import json
import pandas as pd
from pathlib import Path

# Menentukan lokasi project
BASE_DIR = Path(__file__).resolve().parent.parent

# Menentukan lokasi file JSON dan CSV
INPUT_FILE = BASE_DIR / "data" / "autogempa.json"
OUTPUT_FILE = BASE_DIR / "data" / "earthquake.csv"

# Membaca data JSON dari BMKG
with open(INPUT_FILE, "r", encoding="utf-8") as file:
    raw_data = json.load(file)

# Mengambil informasi gempa
gempa = raw_data["Infogempa"]["gempa"]

# Memilih kolom yang dibutuhkan
data = {
    "tanggal": gempa["Tanggal"],
    "jam": gempa["Jam"],
    "koordinat": gempa["Coordinates"],
    "lintang": gempa["Lintang"],
    "bujur": gempa["Bujur"],
    "magnitudo": gempa["Magnitude"],
    "kedalaman": gempa["Kedalaman"],
    "wilayah": gempa["Wilayah"],
    "potensi": gempa["Potensi"],
    "dirasakan": gempa.get("Dirasakan", "")
}

# Mengubah dictionary menjadi DataFrame
df = pd.DataFrame([data])

# Menyimpan hasil transformasi menjadi CSV
df.to_csv(OUTPUT_FILE, index=False, encoding="utf-8")

print("Transformasi data berhasil!")
print(df)
print(f"\nFile CSV tersimpan di: {OUTPUT_FILE}")
