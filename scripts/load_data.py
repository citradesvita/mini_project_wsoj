import json
import psycopg
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
INPUT_FILE = BASE_DIR / "data" / "autogempa.json"

# Baca data JSON BMKG
with open(INPUT_FILE, "r", encoding="utf-8") as file:
    raw_data = json.load(file)

gempa = raw_data["Infogempa"]["gempa"]

# Hubungkan ke PostgreSQL
with psycopg.connect(
    "dbname=earthquake_db user=rayhan"
) as conn:

    with conn.cursor() as cur:
        cur.execute(
            """
            INSERT INTO earthquake_history (
                event_datetime,
                tanggal,
                jam,
                koordinat,
                lintang,
                bujur,
                magnitudo,
                kedalaman,
                wilayah,
                potensi,
                dirasakan
            )
            VALUES (
                %(datetime)s,
                %(tanggal)s,
                %(jam)s,
                %(koordinat)s,
                %(lintang)s,
                %(bujur)s,
                %(magnitudo)s,
                %(kedalaman)s,
                %(wilayah)s,
                %(potensi)s,
                %(dirasakan)s
            )
            ON CONFLICT (event_datetime) DO NOTHING;
            """,
            {
                "datetime": gempa["DateTime"],
                "tanggal": gempa["Tanggal"],
                "jam": gempa["Jam"],
                "koordinat": gempa["Coordinates"],
                "lintang": gempa["Lintang"],
                "bujur": gempa["Bujur"],
                "magnitudo": float(gempa["Magnitude"]),
                "kedalaman": gempa["Kedalaman"],
                "wilayah": gempa["Wilayah"],
                "potensi": gempa["Potensi"],
                "dirasakan": gempa.get("Dirasakan", ""),
            },
        )

        if cur.rowcount == 1:
            print("Data gempa berhasil dimasukkan ke PostgreSQL!")
        else:
            print("Data gempa sudah ada, tidak dimasukkan ulang.")
