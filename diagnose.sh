#!/bin/bash

# Diagnostic script to check database migration status

echo "=== Checking Docker Containers ==="
docker ps -a | grep qorebit

echo ""
echo "=== Checking Database Volumes ==="
docker volume ls | grep qorebit

echo ""
echo "=== Checking Prestart Logs ==="
docker compose logs prestart --tail=100

echo ""
echo "=== Checking Database Logs ==="
docker compose logs db --tail=50

echo ""
echo "=== Migration Files in app/alembic/versions ==="
ls -la qorebit-backend/app/alembic/versions/*.py | wc -l
echo "Total migration files found"

echo ""
echo "=== Latest Migration File ==="
ls -t qorebit-backend/app/alembic/versions/*.py | head -1
