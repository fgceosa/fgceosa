import sqlite3
import os
from sqlalchemy import create_engine, text

def check_sqlite(path):
    if not os.path.exists(path):
        return
    print(f"--- SQLite: {path} ---")
    try:
        conn = sqlite3.connect(path)
        cursor = conn.cursor()
        cursor.execute("SELECT name FROM sqlite_master WHERE type='table';")
        tables = [t[0] for t in cursor.fetchall()]
        if 'organization' in tables:
            cursor.execute("SELECT name, id FROM organization")
            orgs = cursor.fetchall()
            for name, oid in orgs:
                print(f"  - {name} ({oid})")
        else:
            print("  No 'organization' table found.")
        conn.close()
    except Exception as e:
        print(f"  Error: {e}")

def check_postgres(uri):
    print(f"--- Postgres: {uri.split('@')[-1]} ---")
    try:
        engine = create_engine(uri)
        with engine.connect() as conn:
            result = conn.execute(text("SELECT name, id FROM organization"))
            for row in result:
                print(f"  - {row[0]} ({row[1]})")
    except Exception as e:
        print(f"  Error: {e}")

if __name__ == "__main__":
    check_sqlite("qorebit-backend/qorebit.db")
    check_sqlite("qorebit-backend/app.db")
    check_sqlite("qorebit-backend/qorebit_db.db")
    
    # Check Postgres from ENV
    import dotenv
    dotenv.load_dotenv(".env")
    pg_user = os.getenv("POSTGRES_USER")
    pg_pass = os.getenv("POSTGRES_PASSWORD")
    pg_host = os.getenv("POSTGRES_SERVER")
    pg_port = os.getenv("POSTGRES_PORT", "5432")
    pg_db = os.getenv("POSTGRES_DB")
    
    if pg_user and pg_host:
        uri = f"postgresql+psycopg://{pg_user}:{pg_pass}@{pg_host}:{pg_port}/{pg_db}"
        check_postgres(uri)
