#!/bin/bash

# This script will help diagnose the migration issue

echo "========================================="
echo "QOREBIT BACKEND MIGRATION DIAGNOSTICS"
echo "========================================="
echo ""

echo "1. Stopping all containers..."
docker compose down

echo ""
echo "2. Removing old volumes..."
docker volume rm qorebit_qorebit_app-db-data 2>/dev/null && echo "✓ Removed main DB volume" || echo "⚠ Main DB volume not found"
docker volume rm qorebit_qorebit_copilot-db-data 2>/dev/null && echo "✓ Removed copilot DB volume" || echo "⚠ Copilot DB volume not found"

echo ""
echo "3. Starting database container only..."
docker compose up -d db copilot-db

echo ""
echo "4. Waiting for database to be healthy (30 seconds)..."
sleep 30

echo ""
echo "5. Checking database health..."
docker compose ps db

echo ""
echo "6. Running prestart manually to see detailed errors..."
docker compose run --rm prestart

echo ""
echo "========================================="
echo "If you see errors above, please share them!"
echo "========================================="
