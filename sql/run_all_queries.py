"""Execute every statement in queries.sql and print its result."""
import re
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "sql" / "amazon_prime_cartsense.db"
SQL_PATH = ROOT / "sql" / "queries.sql"

sql_text = SQL_PATH.read_text(encoding="utf-8")
# Strip full-line SQL comments before splitting on statement terminators.
sql_text = re.sub(r"(?m)^\s*--.*$", "", sql_text)
statements = [part.strip() for part in sql_text.split(";") if part.strip()]

with sqlite3.connect(DB_PATH) as conn:
    cursor = conn.cursor()
    print("\n===== CARTSENSE SQL ANALYSIS =====")
    for number, statement in enumerate(statements, start=1):
        print(f"\n--- QUERY {number} ---")
        cursor.execute(statement)
        if cursor.description:
            print(" | ".join(column[0] for column in cursor.description))
            for row in cursor.fetchall():
                print(row)
    print("\n===== ALL SQL QUERIES COMPLETED =====")
