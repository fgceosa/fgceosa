#!/bin/bash

echo "🔄 Restarting backend with new migration..."
echo ""

echo "1. Stopping containers..."
docker compose down

echo ""
echo "2. Starting containers..."
docker compose up -d

echo ""
echo "3. Waiting for services to start (10 seconds)..."
sleep 10

echo ""
echo "4. Checking container status..."
docker compose ps

echo ""
echo "5. Checking prestart logs..."
docker compose logs prestart --tail=50

echo ""
echo "6. Checking backend status..."
docker compose ps qorebit-backend
