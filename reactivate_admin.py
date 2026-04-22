import os
import sys
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

def main():
    # Load environment variables
    load_dotenv(".env")
    
    pg_user = os.getenv("POSTGRES_USER")
    pg_pass = os.getenv("POSTGRES_PASSWORD")
    pg_host = os.getenv("POSTGRES_SERVER")
    pg_port = os.getenv("POSTGRES_PORT", "8081")
    pg_db = os.getenv("POSTGRES_DB")
    admin_email = os.getenv("FIRST_SUPERUSER", "admin@fgceosa.org")

    if not all([pg_user, pg_pass, pg_host, pg_db]):
        print("Error: Missing database credentials in .env file.")
        return

    # Construct the URI
    # Note: Using psycopg2 driver or similar. 
    # Since I'm not sure which drivers are installed in the environment, 
    # I'll try to connect using basic psycopg2-binary logic if available, 
    # or just use the URI if the system has it.
    uri = f"postgresql://{pg_user}:{pg_pass}@{pg_host}:{pg_port}/{pg_db}"
    
    print(f"Connecting to {pg_host}:{pg_port}...")
    
    try:
        engine = create_engine(uri)
        with engine.connect() as conn:
            # Check current status
            result = conn.execute(text("SELECT email, status, is_active FROM \"user\" WHERE email = :email"), {"email": admin_email}).fetchone()
            
            if not result:
                print(f"User {admin_email} not found in database.")
                return
            
            email, status, is_active = result
            print(f"Found user: {email} | Current Status: {status} | Is Active: {is_active}")
            
            if status == 'active' and is_active:
                print("User is already active.")
                return

            print(f"Reactivating {admin_email}...")
            # Update status and is_active
            conn.execute(text("UPDATE \"user\" SET status = 'active', is_active = true WHERE email = :email"), {"email": admin_email})
            conn.commit()
            
            print("Successfully reactivated admin account.")
            
    except Exception as e:
        print(f"Error: {e}")
        print("\nPossible solutions:")
        print("1. Ensure Postgres is running (e.g., check Docker or localhost:8081)")
        print("2. Check if psql is available and try: UPDATE \"user\" SET status = 'active', is_active = true WHERE email = 'admin@fgceosa.org';")

if __name__ == "__main__":
    main()
