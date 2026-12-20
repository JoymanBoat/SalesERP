#!/bin/bash
# Apply all pending migrations to production database

set -e

cd /opt/omnipos

echo "=== Stopping app to prevent connection issues ==="
docker compose stop app
sleep 2

echo ""
echo "=== Running Prisma migrations ==="
docker compose exec -T migrate npm run db:deploy 2>&1 || true

echo ""
echo "=== Starting app ==="
docker compose start app

echo ""
echo "=== Waiting for readiness ==="
sleep 5

echo ""
echo "=== Checking app status ==="
docker compose logs app | tail -10

echo ""
echo "=== Done ==="
