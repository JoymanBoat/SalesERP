# Production Deployment Plan for Payment Methods Fix

## Status
- ✅ Fixed `next.config.ts` configuration
- ✅ Applied all missing migrations to production database manually
- ✅ Renamed `Product` table to `Item` on production
- ⏳ Docker build in progress locally (downloading base image)
- ⏸️ Waiting for Docker build to complete

## Production Environment
- Server: 169.255.56.204
- App Location: `/opt/omnipos/`
- Database: PostgreSQL running in docker-compose
- Current Issue: Payment methods missing on POS page (database schema incomplete)

## Deployment Steps

### Phase 1: Wait for Local Docker Build ✅ (In Progress)
Current action: `docker build -t saleserp-app:latest .`
- Building from `E:\Projects\SalesERP\Dockerfile`
- Will include fixed `next.config.ts`
- Node.js 22-bookworm-slim base image
- Multi-stage build with npm install --legacy-peer-deps

**Status**: Still downloading base image layers (~5+ minutes typical)

### Phase 2: Save Docker Image to Tar
Once build completes:
```bash
# This will take ~2-5 minutes
docker save saleserp-app:latest -o saleserp-app.tar
```

### Phase 3: Compress Image
```bash
# This will take ~1-2 minutes
tar -czf saleserp-app.tar.gz saleserp-app.tar
```

### Phase 4: Transfer to Production
Options (in order of preference):
1. **Via SFTP** (if SCP issues persist):
   - Use FileZilla or similar SFTP client
   - Upload to `/opt/omnipos/saleserp-app.tar.gz`
   - Estimated: ~5-10 minutes depending on connection

2. **Via Docker Registry** (if file transfer fails):
   - `docker tag saleserp-app:latest localhost:5000/saleserp-app:latest`
   - `docker push localhost:5000/saleserp-app:latest` (if registry running)
   - Pull on production: `docker pull localhost:5000/saleserp-app:latest`

3. **Via Base64 Encoding** (last resort for small transfers):
   - Encode tar.gz as base64 and copy via terminal

### Phase 5: Deploy on Production Server

SSH into production:
```bash
ssh root@169.255.56.204
cd /opt/omnipos
```

Stop current containers:
```bash
docker compose down
```

Extract and load new image:
```bash
# If transferred as tar.gz
tar -xzf saleserp-app.tar.gz
docker load -i saleserp-app.tar

# If transferred as tar directly
docker load -i saleserp-app.tar
```

Remove old image:
```bash
docker rmi saleserp-app:latest || true
```

Start new containers:
```bash
docker compose up -d
```

### Phase 6: Verify Deployment

Check container status:
```bash
docker compose ps
```

Check logs:
```bash
docker compose logs app | tail -100
```

Seed payment methods for organizations (if needed):
```bash
# This should run automatically on POS page load
# But we can manually trigger via psql if needed:
docker compose exec db psql -U saleserp_app -d saleserp -c \
  "INSERT INTO \"PaymentModeSetting\" (\"organizationId\", \"mode\", \"enabled\", \"displayOrder\") 
   SELECT DISTINCT \"organizationId\", 'CASH', true, 0 FROM \"Order\" 
   WHERE NOT EXISTS (
     SELECT 1 FROM \"PaymentModeSetting\" pms 
     WHERE pms.\"organizationId\" = \"Order\".\"organizationId\" AND pms.\"mode\" = 'CASH'
   );"
```

Test POS page:
```bash
curl -I http://localhost:3000/pos
```

### Phase 7: Verification Checklist

```sql
-- SSH into production DB
docker compose exec db psql -U saleserp_app -d saleserp

-- Verify PaymentModeSetting table exists and has data
SELECT COUNT(*) FROM "PaymentModeSetting";

-- Verify PaymentMode enum exists
SELECT typname FROM pg_type WHERE typname = 'PaymentMode';

-- Verify Order table has paymentMode column
SELECT column_name FROM information_schema.columns 
WHERE table_name = 'Order' AND column_name = 'paymentMode';

-- Check actual payment mode entries
SELECT "organizationId", mode, enabled, "customName" 
FROM "PaymentModeSetting" 
ORDER BY "displayOrder" LIMIT 10;

-- Count total organizations
SELECT COUNT(DISTINCT "organizationId") FROM "Order";
```

## Expected Outcome

After deployment:
✅ Payment method selector visible on POS page at `/pos`
✅ Users can select between CASH, MOMO, CHEQUE, BANK_TRANSFER payment methods
✅ Users can configure custom payment methods in Settings > Payment Modes
✅ All 500+ server errors should be resolved (fixed schema)

## Rollback Plan

If issues arise:
1. Stop containers: `docker compose down`
2. Restore old image: `docker load -i saleserp-app-backup.tar`
3. Restart: `docker compose up -d`

## Notes

- Production database schema is NOW COMPLETE with all missing migrations applied
- The only remaining issue is deploying the fixed application build
- Build should complete successfully this time (no memory issues with fixed config)
- File transfer may need alternative method if SCP continues to fail
