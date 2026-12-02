# 🚀 OmniPOS Africa - UPDATE NOW

**Live App**: https://apps.omniposafrica.com  
**New Features Ready**: Expenses, Warehouse Approvals, POS Approvals, Custom Taxes  
**Latest Commit**: 5dc2e7f  

---

## ⏱️ 2-Minute Update (Choose One)

### FASTEST: One-Line Update
SSH into your server and run this single command:

```bash
cd /path/to/SalesERP && bash scripts/update-omniposafrica.sh
```

✅ Handles everything: backup, pull, build, migrate, restart, verify

---

### STEP-BY-STEP: Manual Commands
SSH into your server:

```bash
# 1. Navigate to your app
cd /path/to/SalesERP

# 2. Backup database
mkdir -p backups
docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > backups/backup-$(date +%Y%m%d_%H%M%S).sql.gz

# 3. Pull latest code
git pull origin main

# 4. Build new images
docker compose build app migrate

# 5. Run migrations
docker compose run --rm migrate

# 6. Restart with new code
docker compose up -d --no-deps app

# 7. Verify
docker compose ps
curl https://apps.omniposafrica.com/api/health
```

✅ Full manual control

---

### FROM WINDOWS: Remote Update
On your Windows machine:

```powershell
# Update with defaults (creates backup, shows logs)
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@your-vps-ip"

# Dry run (shows what would happen)
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@your-vps-ip" -DryRun

# Skip backup (faster, less disk space)
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@your-vps-ip" -SkipBackup

# Show logs after update
.\scripts\Update-OmniposAfrica.ps1 -SSHHost "user@your-vps-ip" -ShowLogs
```

✅ Coordinated from Windows

---

## 📋 What Gets Updated

### New Features 🎉
- ✅ **Expenses Module** - Track business expenses with receipts
- ✅ **Warehouse Approvals** - Staff and inventory approval workflows
- ✅ **POS Approvals** - Transaction validation system
- ✅ **Custom Taxes** - Configure organization-specific tax rules
- ✅ **Company Settings** - Organization profile management
- ✅ **Expense Categories** - Custom expense categorization
- ✅ **Enhanced Inventory** - Improved shipment and transfer handling

### Database 🗄️
- 7 new migrations automatically applied
- Schema updates for new features
- Zero data loss (backup included)

### Application 📱
- 54 new files deployed
- UI improvements
- Performance optimizations
- Enhanced test coverage

---

## ✅ Post-Update Checklist

After running the update:

```bash
# 1. All services running?
docker compose ps

# Expected output:
# db        ... Up
# app       ... Up

# 2. App responding?
curl https://apps.omniposafrica.com/api/health
# Expected: 200 OK

# 3. No errors?
docker compose logs --tail=20 app
# Should show no ERROR lines

# 4. Try new features:
# - Login at https://apps.omniposafrica.com
# - Go to Expenses (new menu item)
# - Check Settings → Company Settings (new)
```

---

## 🔙 If You Need to Rollback

**Restore from backup:**
```bash
# List backups
ls -la backups/

# Restore one
gunzip < backups/omniposafrica-20261202_150800.sql.gz | \
  docker compose exec -T db psql -U saleserp_app -d saleserp

# Or rollback code
git log --oneline -5
git checkout PREVIOUS_HASH
docker compose build app migrate
docker compose run --rm migrate
docker compose up -d --no-deps app
```

**Still not working?**
- Check logs: `docker compose logs app`
- Review deployment guide: `DEPLOYMENT_HOSTAFRICA.md`
- Contact support with the error message

---

## 📊 Update Impact

| Aspect | Impact | Time |
|--------|--------|------|
| Database Migration | Schema changes (7 migrations) | 1-2 min |
| Docker Build | New images built | 2-3 min |
| Application Restart | App stops ~30 sec, restarts | <1 min |
| User Experience | Minimal - app stays mostly online | <1 min downtime |

---

## 🎯 Recommended Steps

**BEFORE UPDATE:**
- [ ] Backup created automatically (confirmed in script output)
- [ ] Notify users of brief maintenance window
- [ ] Have rollback plan ready
- [ ] Check disk space: `df -h`

**DURING UPDATE:**
- [ ] Run the update script
- [ ] Monitor output (should show green ✓ checkmarks)
- [ ] Wait for completion

**AFTER UPDATE:**
- [ ] Verify health check passes
- [ ] Test login and key features
- [ ] Review logs for any warnings
- [ ] Confirm users can access

---

## 🚀 Ready? Let's Go!

### SSH to your server:
```bash
ssh your_user@your_host
cd /path/to/SalesERP
bash scripts/update-omniposafrica.sh
```

### Monitor the output:
```
✓ Verifying setup...
✓ Docker and services verified
✓ Creating database backup...
✓ Pulling latest code from GitHub...
✓ Building Docker images...
✓ Applying database migrations...
✓ Restarting application...
✓ Update successful!
```

### Visit your app:
```
https://apps.omniposafrica.com
```

---

## 💡 Tips

**Update during low traffic**: Wednesday 2-4 AM is usually safe  
**Keep backups**: They're in `backups/` directory  
**Review logs**: `docker compose logs app` shows what's happening  
**Test features**: Try the new Expenses section first  

---

**Everything is ready! Your deployment at apps.omniposafrica.com is ready to be updated with amazing new features. Run the script and you'll be live in minutes!** 🎊

---

**Latest Commit**: 5dc2e7f  
**Branch**: main  
**Repository**: https://github.com/JoymanBoat/SalesERP  
**Updated**: 2026-12-02 15:08
