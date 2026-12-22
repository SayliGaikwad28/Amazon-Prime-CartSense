"""Explain how the 18 missing cart values are represented in segmentation."""
import sqlite3
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
with sqlite3.connect(ROOT / "sql" / "amazon_prime_cartsense.db") as conn:
    print("Missing cart values by drop-off stage:")
    for row in conn.execute("SELECT Drop_off_Stage, COUNT(*) FROM cart_sessions WHERE Value_missing=1 GROUP BY Drop_off_Stage ORDER BY Stage_Order"):
        print(row)
    print("\nMissing cart values by customer segment:")
    for row in conn.execute("SELECT Segment, COUNT(*) FROM cart_sessions WHERE Value_missing=1 GROUP BY Segment ORDER BY Segment"):
        print(row)
