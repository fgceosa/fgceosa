#!/bin/bash

echo "=== Checking Prestart Container Logs ==="
docker compose logs prestart 2>&1

echo ""
echo "=== Checking Database Container Logs ==="
docker compose logs db --tail=30 2>&1

echo ""
echo "=== Checking if Database is Healthy ==="
docker compose ps 2>&1
