import psycopg2
import os

def apply_sql(filename, dbname, user, password, host, port):
    try:
        conn = psycopg2.connect(
            dbname=dbname,
            user=user,
            password=password,
            host=host,
            port=port
        )
        conn.autocommit = True
        cur = conn.cursor()
        
        with open(filename, 'r', encoding='utf-8') as f:
            sql = f.read()
            cur.execute(sql)
            print(f"Successfully applied {filename}")
        
        cur.close()
        conn.close()
    except Exception as e:
        print(f"Error applying {filename}: {e}")

if __name__ == "__main__":
    DB_URL = "postgresql://postgres:devsecops@localhost:5432/bda_stock"
    # Extract components from URL
    # format: postgresql://user:password@host:port/dbname
    parts = DB_URL.replace("postgresql://", "").replace("@", ":").replace("/", ":").split(":")
    
    user = parts[0]
    password = parts[1]
    host = parts[2]
    port = parts[3]
    dbname = parts[4]
    
    apply_sql("database/schema.sql", dbname, user, password, host, port)
    apply_sql("database/triggers.sql", dbname, user, password, host, port)
