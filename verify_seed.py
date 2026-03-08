import psycopg2

def verify():
    try:
        conn = psycopg2.connect(
            dbname="bda_stock",
            user="postgres",
            password="devsecops",
            host="localhost",
            port="5432"
        )
        cur = conn.cursor()

        print("--- Tables Check ---")
        cur.execute("SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'")
        tables = cur.fetchall()
        for t in tables:
            print(f"Table: {t[0]}")

        print("\n--- Users Check ---")
        cur.execute("SELECT username, role FROM utilisateur")
        users = cur.fetchall()
        for u in users:
            print(f"User: {u[0]} (Role: {u[1]})")

        print("\n--- Products Check ---")
        cur.execute("SELECT design, stock FROM produit")
        prods = cur.fetchall()
        for p in prods:
            print(f"Product: {p[0]} (Stock: {p[1]})")

        cur.close()
        conn.close()
    except Exception as e:
        print(f"Verification error: {e}")

if __name__ == "__main__":
    verify()
