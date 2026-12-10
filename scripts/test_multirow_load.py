
import pandas as pd
import psycopg
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
INPUT_FILE = BASE_DIR / "data" / "earthquake_test.csv"
df = pd.read_csv(INPUT_FILE)

if df.empty:
    raise ValueError("CSV tidak memiliki data!")

if len(df) != 2:
    raise ValueError(f"Pengujian mengharapkan 2 baris, ditemukan {len(df)}")

bulan_map = {
    "Jan": "01", "Feb": "02", "Mar": "03", "Apr": "04",
    "Mei": "05", "Jun": "06", "Jul": "07", "Agu": "08",
    "Sep": "09", "Okt": "10", "Nov": "11", "Des": "12"
}

def parse_datetime(tanggal, jam):
    parts = tanggal.split()
    parts[1] = bulan_map[parts[1]]
    tanggal_normal = " ".join(parts)

    waktu = jam.replace(" WIB", "")
    dt = pd.to_datetime(
        tanggal_normal + " " + waktu,
        format="%d %m %Y %H:%M:%S"
    )
    return dt.tz_localize("Asia/Jakarta")

with psycopg.connect("dbname=earthquake_db user=rayhan") as conn:
    with conn.cursor() as cur:

        cur.execute("""
            CREATE TEMP TABLE earthquake_multirow_test
            (LIKE earthquake_history INCLUDING ALL);
        """)
        for _, row in df.iterrows():
            cur.execute(
                """
                INSERT INTO earthquake_multirow_test (
                    event_datetime, tanggal, jam, koordinat,
                    lintang, bujur, magnitudo, kedalaman,
                    wilayah, potensi, dirasakan
                )
                VALUES (
                    %(datetime)s, %(tanggal)s, %(jam)s,
                    %(koordinat)s, %(lintang)s, %(bujur)s,
                    %(magnitudo)s, %(kedalaman)s, %(wilayah)s,
                    %(potensi)s, %(dirasakan)s
                )
                """,
                {
                    "datetime": parse_datetime(row["tanggal"], row["jam"]),
                    "tanggal": row["tanggal"],
                    "jam": row["jam"],
                    "koordinat": row["koordinat"],
                    "lintang": row["lintang"],
                    "bujur": row["bujur"],
                    "magnitudo": float(row["magnitudo"]),
                    "kedalaman": row["kedalaman"],
                    "wilayah": row["wilayah"],
                    "potensi": row["potensi"],
                    "dirasakan": row["dirasakan"],
                }
            )

        cur.execute("SELECT COUNT(*) FROM earthquake_multirow_test")
        total = cur.fetchone()[0]

        print(f"Jumlah data berhasil dimuat: {total}")
        cur.execute("""
            SELECT
                COUNT(*) AS total_data,
                COUNT(DISTINCT event_datetime) AS waktu_unik,
                SUM(magnitudo) AS total_magnitudo
            FROM earthquake_multirow_test;
        """)

        result = cur.fetchone()

        print("Hasil pemeriksaan PostgreSQL:")
        print(f"Total data       : {result[0]}")
        print(f"Waktu unik       : {result[1]}")
        print(f"Total magnitudo  : {result[2]}")

        assert result[0] == len(df), "Jumlah data tidak konsisten!"
        assert result[1] == len(df), "Ada waktu kejadian duplikat!"
        if total != 2:
            raise ValueError("Pengujian multi-row load gagal!")

print("MULTI-ROW LOAD BERHASIL!")
