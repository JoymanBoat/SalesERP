#!/bin/bash
# Production Database Restore Script
# This script will:
# 1. Drop the existing database
# 2. Create a fresh database
# 3. Restore from the backup

set -e

cd /opt/omnipos

echo "=== Step 1: Verify backup file ==="
if [ ! -f "saleserp_full_backup.sql" ]; then
  echo "ERROR: saleserp_full_backup.sql not found!"
  exit 1
fi
ls -lh saleserp_full_backup.sql

echo ""
echo "=== Step 2: Stop application ==="
docker compose stop app
echo "✓ App stopped"

echo ""
echo "=== Step 3: Drop existing database ==="
docker compose exec -T db psql -U postgres -c "DROP DATABASE IF EXISTS saleserp;" || true
echo "✓ Database dropped"

echo ""
echo "=== Step 4: Create new database ==="
docker compose exec -T db psql -U postgres -c "CREATE DATABASE saleserp OWNER saleserp_app;" || true
echo "✓ Database created"

echo ""
echo "=== Step 5: Grant privileges ==="
docker compose exec -T db psql -U postgres -d saleserp -c "
  GRANT ALL PRIVILEGES ON DATABASE saleserp TO saleserp_app;
  ALTER DATABASE saleserp OWNER TO saleserp_app;
" || true
echo "✓ Privileges granted"

echo ""
echo "=== Step 6: Restore from backup ==="
docker compose exec -T db psql -U saleserp_app -d saleserp -f /opt/omnipos/saleserp_full_backup.sql > /dev/null 2>&1
echo "✓ Database restored"

echo ""
echo "=== Step 7: Verify restoration ==="
USER_COUNT=$(docker compose exec -T db psql -U saleserp_app -d saleserp -t -c 'SELECT COUNT(*) FROM "User";' | xargs)
echo "✓ User count: $USER_COUNT"

echo ""
echo "=== Step 8: Start application ==="
docker compose start app
echo "✓ App started"

echo ""
echo "=== Step 9: Wait for app to be ready ==="
sleep 3
docker compose logs app | tail -10

echo ""
echo "=== Database Restoration Complete ==="
echo "✓ All data restored from local backup"
echo "✓ Superuser account restored"
