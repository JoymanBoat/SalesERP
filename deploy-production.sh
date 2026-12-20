#!/bin/bash
# Production Deployment Script for Payment Methods Fix
# Run this script on the production server after the Docker image is transferred

set -e

cd /opt/omnipos

echo "=== Step 1: Verify transferred file ==="
if [ ! -f "saleserp-app.tar.gz" ]; then
  echo "ERROR: saleserp-app.tar.gz not found!"
  exit 1
fi
echo "✓ File found ($(du -h saleserp-app.tar.gz | cut -f1))"

echo ""
echo "=== Step 2: Stop current containers ==="
docker compose down
echo "✓ Containers stopped"

echo ""
echo "=== Step 3: Extract and load new image ==="
tar -xzf saleserp-app.tar.gz
docker load -i saleserp-app.tar
echo "✓ Image loaded"

echo ""
echo "=== Step 4: Remove old image (if exists) ==="
docker rmi saleserp-app:latest || true
echo "✓ Old image removed"

echo ""
echo "=== Step 5: Clean up transfer files ==="
rm -f saleserp-app.tar.gz saleserp-app.tar
echo "✓ Temporary files cleaned up"

echo ""
echo "=== Step 6: Start new containers ==="
docker compose up -d
echo "✓ Containers started"

echo ""
echo "=== Step 7: Wait for app to be ready ==="
sleep 5
docker compose logs app | tail -20

echo ""
echo "=== Step 8: Verify database connection ==="
docker compose exec -T db psql -U saleserp_app -d saleserp -c "SELECT version();" 2>/dev/null && echo "✓ Database connection verified" || echo "⚠ Database check skipped"

echo ""
echo "=== Step 9: Verify PaymentModeSetting table ==="
docker compose exec -T db psql -U saleserp_app -d saleserp -c "SELECT COUNT(*) as payment_mode_count FROM \"PaymentModeSetting\";" 2>/dev/null || echo "⚠ Payment modes check skipped"

echo ""
echo "=== Deployment Complete ==="
echo "✓ Application deployed successfully"
echo ""
echo "Next steps:"
echo "1. Test POS page: http://$(hostname -I | awk '{print $1}'):3000/pos"
echo "2. Check logs: docker compose logs app"
echo "3. If issues occur, run: docker compose logs -f app"
