import psycopg2

def seed():
    try:
        conn = psycopg2.connect('postgresql://postgres:devsecops@localhost:5432/bda_stock')
        cur = conn.cursor()

        # Seed default Products
        products = [
            ("Air Max", 10),
            ("Ultraboost", 15),
            ("Speedcat", 5)
        ]
        cur.executemany("INSERT INTO produit (design, stock) VALUES (%s, %s)", products)

        # Seed default Suppliers
        suppliers = [("Nike",), ("Adidas",), ("Puma",)]
        cur.executemany("INSERT INTO fournisseur (nom) VALUES (%s)", suppliers)

        conn.commit()

        # Perform a sample provisioning to trigger audit
        cur.execute("SELECT n_produit FROM produit LIMIT 1")
        prod_id = cur.fetchone()[0]
        cur.execute("SELECT n_frs FROM fournisseur LIMIT 1")
        frs_id = cur.fetchone()[0]

        cur.execute("INSERT INTO approvisionnement (n_frs, n_produit, qteentree) VALUES (%s, %s, %s)", (frs_id, prod_id, 50))
        
        conn.commit()
        print("Database seeded successfully with products, suppliers, and a sample provisioning!")

        cur.close()
        conn.close()
    except Exception as e:
        print(f"Error seeding: {e}")

if __name__ == "__main__":
    seed()
