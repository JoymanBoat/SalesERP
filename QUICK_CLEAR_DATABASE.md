# 🗑️ QUICK DATABASE CLEANUP - Clear All Business Data

**Keep**: Superuser account  
**Clear**: All business data (sales, products, customers, etc.)  
**Safety**: Automatic backup created before deletion  
**Time**: ~2-3 minutes  

---

## ⚡ Quick Command

SSH to your server and run:

```bash
cd /path/to/SalesERP && bash scripts/clear-business-data.sh
```

Then:
1. Review the cleanup plan
2. Type: `DELETE ALL DATA` (to confirm)
3. Wait for completion
4. Done! Database is clean, superuser intact

---

## 📋 What Gets Deleted

| Category | Deleted |
|----------|---------|
| Sales/Transactions | ✗ All |
| Products/Inventory | ✗ All |
| Customers/Suppliers | ✗ All |
| POS/Approvals | ✗ All |
| Expenses | ✗ All |
| Warehouses | ✗ All |
| Team/Staff | ✗ All |
| **Superuser Account** | **✓ Kept** |
| **Database Schema** | **✓ Kept** |
| **System Settings** | **✓ Kept** |

---

## ✅ What Happens

```
Step 1: Verify setup
Step 2: Create database backup (automatic)
Step 3: Display cleanup plan
Step 4: Confirm deletion (requires typing)
Step 5: Truncate all business data tables
Step 6: Verify superuser still exists
Step 7: Show summary
```

---

## 🔍 Verification

After cleanup, verify superuser exists:

```bash
docker compose exec db psql -U saleserp_app -d saleserp -c \
  "SELECT email, name FROM \"User\" WHERE superuser = true;"
```

Should show your superuser account.

---

## 🔄 Restore from Backup

If you change your mind:

```bash
# List backups
ls -la backups/saleserp-data-backup-*.sql.gz

# Restore specific backup
gunzip < backups/saleserp-data-backup-20261202_152812.sql.gz | \
  docker compose exec -T db psql -U saleserp_app -d saleserp
```

---

## 🧪 Test First (Optional)

```bash
# Dry run - shows what would happen
bash scripts/clear-business-data.sh . true
```

Shows plan without deleting anything.

---

## 🪟 From Windows

```powershell
.\scripts\Clear-BusinessData.ps1 -SSHHost "user@192.168.x.x" -RepoPath "/path/to/SalesERP"
```

---

## 📚 Full Documentation

See: `CLEAR_DATABASE.md` for complete details, troubleshooting, and scenarios.

---

## ⚠️ Important

✓ **Backup**: Automatic before every deletion  
✓ **Superuser**: Always preserved  
✓ **Reversible**: Can restore from backup  
✓ **Safe**: No schema changes, only data cleared  
✓ **Quick**: Takes ~2-3 minutes  

---

## 🎯 Next Steps After Cleanup

1. Login as superuser
2. Create new organization/store
3. Set up fresh products and categories
4. Add customers and suppliers
5. Configure settings
6. Ready for fresh start!

---

**Command to run:**
```bash
bash scripts/clear-business-data.sh
```

**Confirmation needed:**
```
Type 'DELETE ALL DATA' to confirm
```

**Location**: `scripts/clear-business-data.sh`  
**Backup**: `backups/` folder  
**Documentation**: `CLEAR_DATABASE.md`
