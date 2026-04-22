# FGCEOSA Local Development Guide

Follow these steps to run the complete system on your local machine.

## 1. Start the Database (Postgres & Adminer)
Run the following command in the root directory to start the database container in the background:

```bash
docker compose up -d
```
- **Database Port:** `8081` (Internal 5432)
- **View DB in Browser:** [http://localhost:5050](http://localhost:5050)
  - **System:** PostgreSQL
  - **Server:** `db`
  - **Username:** `fgceosa_admin`
  - **Password:** `fgceosa_secure_pass_2026`
  - **Database:** `fgceosa_db`

## 2. Run the Backend (FastAPI)
Open a new terminal and navigate to the backend directory:

```bash
cd fgceosa_backend
uv run alembic upgrade head  # Apply migrations once
uv run fastapi dev app/main.py --port 8000
```
- **API Documentation:** [http://localhost:8000/docs](http://localhost:8000/docs)

## 3. Run the Frontend (Next.js)
Open another terminal and navigate to the frontend directory:

```bash
cd fgceosa_frontend
npm install  # If you haven't yet
npm run dev
```
- **Platform URL:** [http://localhost:3000](http://localhost:3000)

## 👤 Admin Login
- **Email:** `admin@fgceosa.org`
- **Password:** `admin_fgceosa_2026`
