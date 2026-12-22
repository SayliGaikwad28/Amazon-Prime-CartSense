"""Validate core CartSense dataset counts and headline KPIs."""
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "sql" / "amazon_prime_cartsense.db"

with sqlite3.connect(DB_PATH) as conn:
    cur = conn.cursor()
    print("\n===== CARTSENSE VALIDATION =====")
    print("Total records:", cur.execute("SELECT COUNT(*) FROM cart_sessions").fetchone()[0])
    print("Unique sessions:", cur.execute("SELECT COUNT(DISTINCT Session_ID) FROM cart_sessions").fetchone()[0])
    print("Missing cart values:", cur.execute("SELECT SUM(Value_missing) FROM cart_sessions").fetchone()[0])
    print("Negative cart values:", cur.execute("SELECT SUM(Negative_Value_Flag) FROM cart_sessions").fetchone()[0])
    print("Value outliers:", cur.execute("SELECT COUNT(*) FROM cart_sessions WHERE Value_Flag='Outlier'").fetchone()[0])
    print("Duration outliers:", cur.execute("SELECT COUNT(*) FROM cart_sessions WHERE Duration_Flag='Outlier'").fetchone()[0])
    cur.execute("""SELECT ROUND(100.0*SUM(CASE WHEN Drop_off_Stage='Success' THEN 1 ELSE 0 END)/COUNT(*),2),
                         ROUND(100.0*SUM(Is_Abandoned)/NULLIF(SUM(Is_Cart_Session),0),2),
                         ROUND(SUM(CASE WHEN Is_Abandoned=1 AND Value_Flag='OK' AND Value_missing=0 THEN Total_Cart_Value ELSE 0 END),2),
                         ROUND(AVG(CASE WHEN Is_Abandoned=1 AND Value_Flag='OK' AND Value_missing=0 THEN Total_Cart_Value END),2)
                  FROM cart_sessions""")
    print("Headline KPIs (conversion %, abandonment %, revenue at risk USD, average abandoned cart USD):", cur.fetchone())
    print("\nMissing cart values by segment and outcome:")
    for row in cur.execute("SELECT Segment, Value_missing, COUNT(*) FROM cart_sessions GROUP BY Segment, Value_missing ORDER BY Segment, Value_missing"):
        print(row)
    print("\n===== VALIDATION COMPLETE =====")
