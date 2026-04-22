#!/bin/bash

# Script to reset the database and restart the backend
# This will delete all data in the database

echo "🔄 Stopping all containers..."
docker compose down

echo "🗑️  Removing database volumes..."
docker volume rm qorebit_qorebit_app-db-data 2>/dev/null || echo "Main DB volume not found or already removed"
docker volume rm qorebit_qorebit_copilot-db-data 2>/dev/null || echo "Copilot DB volume not found or already removed"

echo "🚀 Starting containers with fresh database..."
docker compose up --build -d

echo "📋 Following prestart logs..."
docker compose logs -f prestart
