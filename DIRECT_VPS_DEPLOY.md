# Direct VPS Deployment - Help Page Fix

## Quick Deploy to Production (apps.omniposafrica.com)

The Docker image has been successfully built locally and committed to GitHub. Now deploy to the production VPS.

### VPS Details
- **Host:** vm135paxu.omniposafrica.com
- **IP:** 169.255.56.204
- **Service ID:** 209930
- **Status:** Active

### Deployment Steps

#### Step 1: SSH into the VPS
```bash
ssh root@169.255.56.204
# or
ssh root@vm135paxu.omniposafrica.com
```

#### Step 2: Navigate to Repository
```bash
cd /path/to/SalesERP
# or if cloning fresh:
git clone https://github.com/JoymanBoat/SalesERP.git
cd SalesERP
```

#### Step 3: Pull Latest Changes
```bash
git fetch origin
git pull origin main
```

Verify the help page fix is included:
```bash
git log -1 --oneline
# Should show: bdbe308 fix: resolve help page loading issue on production server
```

#### Step 4: Verify Changes
```bash
# Check the help page component was updated
cat src/app/help/page.tsx | grep "getManualContent"

# Check new API route exists
ls -la src/app/help/manual-content/

# Check manual file is in public folder
ls -la public/USER_MANUAL.md
```

#### Step 5: Build Docker Image on VPS
```bash
# If using docker compose:
docker compose build app

# Or build directly:
docker build -f Dockerfile.prod -t saleserp:latest .
```

This will take 3-5 minutes. The build output should show:
- Node dependencies installed
- Prisma client generated
- Next.js built successfully
- Final image created

#### Step 6: Create Database Backup (Safety First)
```bash
# Back up current database before deploying
mkdir -p ./backups
docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > ./backups/saleserp-pre-help-fix-$(date +%Y%m%d_%H%M%S).sql.gz

# Verify backup
ls -lh ./backups/saleserp-pre-help-fix*.sql.gz
```

#### Step 7: Restart Application
```bash
# Stop the current app container
docker compose stop app

# Start with new build
docker compose up -d app

# Wait for it to start
sleep 3

# Check status
docker compose ps
docker logs $(docker compose ps -q app) | tail -20
```

#### Step 8: Verify Deployment
```bash
# Check if app is running
docker compose ps | grep app
# Should show: app ... Up

# Check health endpoint (if available)
docker compose exec app curl -f http://localhost:3000/health 2>/dev/null || echo "Health check not available"

# Wait a few seconds and try again if not ready
sleep 5
docker compose logs app | tail -10
```

### Post-Deployment Testing

#### From the VPS Console
```bash
# Test help page loads internally
docker compose exec app curl -s http://localhost:3000/help | grep -o "Help and user manual" && echo "✓ Help page loads"

# Test API endpoint
docker compose exec app curl -s http://localhost:3000/help/manual-content | grep -o "content" && echo "✓ API endpoint works"
```

#### From External Browser
1. Visit https://apps.omniposafrica.com/help
2. Wait for the page to load (may take 5-10 seconds on first load)
3. Verify:
   - ✅ Help page title displays
   - ✅ Quick-start cards visible
   - ✅ Full manual content displays below
   - ✅ "Download PDF manual" button works
   - ✅ No red error messages

#### Check Logs
```bash
# Monitor logs for errors
docker compose logs -f app

# Look for any errors related to manual content
docker compose logs app | grep -i "manual\|error\|fail"

# Should NOT see:
# "Failed to read USER_MANUAL.md"
# "Cannot find module"
# "ENOENT: no such file"
```

### If Deployment Fails

#### Rollback to Previous Version
```bash
# Stop the app
docker compose stop app

# Go back to previous commit
git log --oneline | head -5
git checkout PREVIOUS_COMMIT_HASH

# Rebuild with old code
docker compose build app
docker compose up -d app

# Monitor logs
docker compose logs -f app
```

#### Check Database
If the database seems to have issues:
```bash
# Check database status
docker compose ps db

# See database logs
docker compose logs db

# Restore from backup if needed
gunzip < ./backups/saleserp-pre-help-fix-*.sql.gz | docker compose exec -T db psql -U saleserp_app -d saleserp
```

#### Debug File Access
```bash
# Verify manual file exists in running container
docker compose exec app ls -la /app/public/USER_MANUAL.md

# Check file size
docker compose exec app wc -l /app/public/USER_MANUAL.md

# Try reading it from API route
docker compose exec app node -e "
const fs = require('fs');
const path = require('path');
try {
  const manual = fs.readFileSync(path.join(process.cwd(), 'public', 'USER_MANUAL.md'), 'utf8');
  console.log('✓ File read successfully');
  console.log('Size:', manual.length, 'bytes');
  console.log('First 100 chars:', manual.substring(0, 100));
} catch(e) {
  console.error('✗ Error:', e.message);
}
"
```

### Success Indicators

✅ Help page loads without errors
✅ Manual content displays inline  
✅ No CORS or 404 errors in browser console
✅ No "Failed to read" errors in server logs
✅ PDF download works
✅ Page responds within 3 seconds

### Monitoring After Deployment

Watch the logs for 5-10 minutes:
```bash
docker compose logs -f app
```

Look for:
- Successful startup
- Request logging (GET /help requests)
- No repeated error messages
- Stable container status

### Need Help?

Check these files for details:
- `HELP_PAGE_PRODUCTION_FIX_SUMMARY.md` - Quick overview of the fix
- `HELP_PAGE_ARCHITECTURE.md` - Detailed architecture diagrams
- `DEPLOYMENT_CHECKLIST_HELP_PAGE.md` - Full verification checklist
- `HELP_PAGE_FIX.md` - Technical implementation details

### Commit Info

```
Commit: bdbe308
Author: Copilot
Date: 2026-12-22

fix: resolve help page loading issue on production server

Changes:
- API endpoint for /help/manual-content
- Help page updated to fetch via HTTP
- USER_MANUAL.md added to public folder
- Error handling and graceful fallback
```

---

**Important:** Do NOT merge this to other branches before verifying it works on production.
