import psycopg2
from psycopg2 import sql
import os

# Configuration
DB_NAME = "bda_stock"
DB_USER = "postgres"
DB_PASS = "devsecops"
DB_HOST = "localhost"
DB_PORT = "5432"

def init_db():
    conn = None
    try:
        # Connect to default postgres DB to create bda_stock
        conn = psycopg2.connect(dbname="postgres", user=DB_USER, password=DB_PASS, host=DB_HOST, port=DB_PORT)
        conn.autocommit = True
        cur = conn.cursor()
        
        # Check if DB exists
        cur.execute(f"SELECT 1 FROM pg_catalog.pg_database WHERE datname = '{DB_NAME}'")
        exists = cur.fetchone()
        if not exists:
            cur.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(DB_NAME)))
            print(f"Base de données '{DB_NAME}' créée.")
        else:
            print(f"Base de données '{DB_NAME}' existe déjà.")
        
        cur.close()
        conn.close()

        # Connect to bda_stock to run scripts
        conn = psycopg2.connect(dbname=DB_NAME, user=DB_USER, password=DB_PASS, host=DB_HOST, port=DB_PORT)
        cur = conn.cursor()

        # Run schema
        schema_path = os.path.join("..", "database", "schema.sql")
        with open(schema_path, 'r', encoding='utf-8') as f:
            cur.execute(f.read())
        print("Schéma SQL appliqué.")

        # Run triggers
        triggers_path = os.path.join("..", "database", "triggers.sql")
        with open(triggers_path, 'r', encoding='utf-8') as f:
            cur.execute(f.read())
        print("Triggers SQL appliqués.")

        conn.commit()
        print("Initialisation terminée avec succès !")

    except Exception as e:
        print(f"Erreur lors de l'initialisation : {e}")
    finally:
        if conn:
            conn.close()

if __name__ == "__main__":
    init_db()
