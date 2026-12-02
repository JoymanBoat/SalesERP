# Quick Update Guide - OmniPOS Africa

**Current Status**: App running at https://apps.omniposafrica.com  
**Update Action**: Pull latest features and redeploy  
**Latest Commit**: 0b5ed9b  

---

## 🚀 Update Your Running Deployment

### Option 1: Automated SSH Update (Easiest)

**SSH into your server and run:**

```bash
# Navigate to your SalesERP directory
cd /path/to/SalesERP

# Run the update script
bash scripts/update-omniposafrica.sh
```

**What it does:**
1. ✓ Verifies Docker and services
2. ✓ Creates database backup (./backups/)
3. ✓ Pulls latest code from GitHub
4. ✓ Builds new Docker images
5. ✓ Runs database migrations
6. ✓ Restarts application
7. ✓ Verifies health endpoint

**Time:** ~5-10 minutes

---

### Option 2: Manual SSH Commands

**SSH to your server:**
```bash
ssh your_user@your_host
```

**Navigate to repo:**
```bash
cd /path/to/SalesERP
```

**Create backup:**
```bash
mkdir -p backups
docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > backups/omniposafrica-$(date +%Y%m%d_%H%M%S).sql.gz
```

**Pull latest code:**
```bash
git fetch origin main
git pull origin main
```

**Build and deploy:**
```bash
# Build images
docker compose build app migrate

# Run migrations
docker compose up -d db
docker compose run --rm migrate

# Start app with latest code
docker compose up -d --no-deps app
```

**Verify:**
```bash
# Check services
docker compose ps

# Health check
curl https://apps.omniposafrica.com/api/health
# Should return: HTTP 200 OK

# View logs
docker compose logs -f app
```

---

### Option 3: Windows PowerShell (Coordinating from Windows)

**Run from Windows machine:**

```powershell
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@192.168.x.x" -RepoPath "/path/to/SalesERP"
```

**With options:**
```powershell
# Dry run (shows what would happen)
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@192.168.x.x" -DryRun

# Skip backup
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@192.168.x.x" -SkipBackup

# Show logs after update
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@192.168.x.x" -ShowLogs
```

---

## 🔄 What's New in This Update

| Feature | Status |
|---------|--------|
| Expenses Management | ✓ New |
| Warehouse Approvals | ✓ New |
| POS Approvals | ✓ New |
| Custom Taxes | ✓ New |
| Company Settings | ✓ New |
| Expense Categories | ✓ New |
| Inventory Improvements | ✓ Enhanced |
| Notifications | ✓ Scheduler |

---

## ⚠️ Important Notes

1. **Database Backup**: The script creates automatic backups before update
2. **Migrations**: Any schema changes are applied automatically
3. **Zero Downtime**: App stays online during most of the update
4. **Rollback**: Backups available in `./backups/` directory

---

## 🆘 If Something Goes Wrong

**Check logs:**
```bash
docker compose logs app          # Application logs
docker compose logs migrate       # Migration logs
docker compose logs db            # Database logs
```

**Restart services:**
```bash
docker compose restart app
```

**Restore from backup:**
```bash
# List backups
ls -la backups/

# Restore specific backup
gunzip < backups/omniposafrica-20261202_150800.sql.gz | docker compose exec -T db psql -U saleserp_app -d saleserp
```

**Rollback to previous commit:**
```bash
git log --oneline -5           # Find previous commit
git checkout PREVIOUS_HASH
docker compose build app migrate
docker compose run --rm migrate
docker compose up -d --no-deps app
```

---

## ✅ Post-Update Verification

```bash
# 1. Check all services running
docker compose ps
# Expected: db, app all showing "Up"

# 2. Test health endpoint
curl https://apps.omniposafrica.com/api/health
# Expected: HTTP 200 OK

# 3. Test application features
# - Login and navigate to Expenses (new)
# - Check Settings → Company Settings (new)
# - Try POS approvals if configured

# 4. Monitor logs
docker compose logs --tail=100 app
# Should show: "ready - started server on..." without errors
```

---

## 📊 Update Summary

```
Before: 
  - Code from previous commit
  - Old feature set

After:
  - Latest code (commit 0b5ed9b)
  - 7 new database migrations applied
  - 54 new files deployed
  - New features activated
  - Application restarted with updates
```

---

## 🎯 Recommended Update Time

- **Best time**: During low-traffic period (avoid business hours)
- **Duration**: 5-10 minutes
- **Downtime**: <1 minute (app restart only)
- **Backup**: Automatic (stored in backups/)

---

## 📞 Support

If you need help:
1. Check `DEPLOYMENT_HOSTAFRICA.md` for troubleshooting
2. Review `docker compose logs` for error details
3. Restore from backup if needed (backups/ folder)

---

**Next Step**: Run the update script on your server! 🚀

```bash
bash scripts/update-omniposafrica.sh
```
