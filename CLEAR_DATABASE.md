# Clear Business Data - Database Cleanup Guide

**Purpose**: Remove all business data (sales, products, inventory, customers, etc.) while preserving the superuser account for a fresh start.

---

## 🚨 WARNING

This operation will **permanently delete** all business data:
- ❌ Sales and transactions
- ❌ Products and inventory
- ❌ Customers and suppliers
- ❌ POS data and approvals
- ❌ Expenses and receipts
- ❌ Team and staff assignments
- ❌ All related business records

**Preserved:**
- ✅ Superuser account and credentials
- ✅ Database structure and schema
- ✅ System settings and configurations
- ✅ User roles and permissions

**A backup is created automatically before deletion.**

---

## 📋 Before You Start

- [ ] Backup created and verified
- [ ] All users logged out
- [ ] No active transactions
- [ ] Database connectivity verified
- [ ] Backup storage confirmed

---

## 🚀 Usage

### Option 1: SSH Direct (Recommended)

```bash
# SSH to your server
ssh your_user@your_host

# Navigate to repo
cd /path/to/SalesERP

# Run cleanup script
bash scripts/clear-business-data.sh
```

**What it does:**
1. ✓ Creates automatic backup
2. ✓ Displays cleanup plan
3. ✓ Requires confirmation (`DELETE ALL DATA`)
4. ✓ Executes database cleanup
5. ✓ Verifies superuser still exists
6. ✓ Shows summary

**Time:** ~2-3 minutes

---

### Option 2: Dry Run (Test First)

**Test without making changes:**

```bash
bash scripts/clear-business-data.sh . true
```

Shows what would happen without deleting anything.

---

### Option 3: Windows PowerShell

**From your Windows machine:**

```powershell
.\scripts\Clear-BusinessData.ps1 -SSHHost "user@192.168.x.x" -RepoPath "/path/to/SalesERP"
```

**With options:**

```powershell
# Dry run
.\scripts\Clear-BusinessData.ps1 -SSHHost "user@192.168.x.x" -DryRun

# Skip backup (faster, more risky)
.\scripts\Clear-BusinessData.ps1 -SSHHost "user@192.168.x.x" -SkipBackup
```

---

## 📊 Data Cleared

### Tables Truncated:
- **Sales**: SalesLineItem, Sale, SafeBalance, Register
- **POS**: POSApprovalRequest, POSApprovalDecision, POSTerminalSession
- **Inventory**: Stock, StockCount, InventoryTransfer, InventorySnapshot
- **Products**: Product, ProductVariant, ProductVariantSnapshot, ProductCategory
- **Purchasing**: PurchaseOrder, PurchaseOrderLineItem, Supplier
- **Customers**: Customer, LoyaltyPoint, LoyaltyRedemption
- **Expenses**: Expense, ExpenseReceipt, ExpenseCategory
- **Invoices**: Invoice, GiftCard, GiftCardTransaction
- **Shipments**: InventoryShipment, InventoryShipmentLineItem, InventoryShipmentSettlement
- **Warehouse**: Warehouse, WarehouseStaff, WarehouseApprovalRequest, WarehouseApprovalDecision
- **Approvals**: ApprovalNotification, POSApprovalNotification
- **Subscriptions**: SubscriptionAccess, SubscriptionUsage, SubscriptionInvoice, SubscriptionAuditLog
- **Tax**: CustomTax, CustomTaxSnapshot, TaxSchedule
- **Team**: TeamInvitation, StaffAssignment, Store
- **Organizations**: Cleared except superuser's organization

---

## ✅ Verification After Cleanup

**Superuser should still exist:**

```bash
docker compose exec db psql -U saleserp_app -d saleserp -c \
  "SELECT email, superuser, name FROM \"User\" WHERE superuser = true;"
```

Expected output:
```
            email          | superuser |     name
---------------------------|-----------|---------------
 admin@omniposafrica.com    | t         | Administrator
(1 row)
```

---

## 🔄 Backup and Restore

### View Available Backups

```bash
ls -la backups/saleserp-data-backup-*.sql.gz
```

### Restore from Backup

**If you need to restore the data:**

```bash
# Restore from backup
gunzip < backups/saleserp-data-backup-20261202_152300.sql.gz | \
  docker compose exec -T db psql -U saleserp_app -d saleserp
```

**Warning**: This will overwrite the current database with the backed-up data.

---

## 🏁 After Cleanup - Next Steps

1. **Login as superuser:**
   - Email: Use your superuser email
   - Password: Your existing superuser password

2. **Create new organization:**
   - Menu → Organizations (if multi-org)
   - Or use existing empty organization

3. **Create new store:**
   - Settings → Stores → Add Store
   - Configure store settings

4. **Set up products:**
   - Products → Add Products
   - Create categories
   - Set up pricing

5. **Add team members:**
   - Settings → Team → Invite Users
   - Assign roles and permissions

6. **Configure settings:**
   - Company settings
   - Tax rules
   - Custom taxes
   - Expense categories

7. **Fresh start ready!**
   - Start accepting sales/transactions
   - Add customers
   - Set up suppliers

---

## ⚠️ Safety Considerations

1. **Automatic Backup**: Created before every cleanup
2. **Superuser Preserved**: Account remains intact
3. **Reversible**: Restore from backup anytime
4. **No Schema Changes**: Database structure unchanged
5. **Data Verification**: Superuser verified after cleanup

---

## 🆘 Troubleshooting

**Script fails to run:**

```bash
# Make script executable
chmod +x scripts/clear-business-data.sh

# Run with verbose output
bash -x scripts/clear-business-data.sh
```

**Database connection fails:**

```bash
# Check database status
docker compose ps db

# Verify database is running
docker compose logs db
```

**Need to cancel cleanup:**

- If script is waiting for confirmation: Don't type `DELETE ALL DATA`, press Ctrl+C
- If cleanup is running: Wait for it to complete (don't interrupt)
- After completion: Restore from backup if needed

**Superuser missing after cleanup:**

Restore from backup immediately:

```bash
gunzip < backups/saleserp-data-backup-XXXXXX.sql.gz | \
  docker compose exec -T db psql -U saleserp_app -d saleserp
```

---

## 📝 Script Details

### clear-business-data.sh
- **Language**: Bash
- **Runs on**: Linux/Unix/VPS
- **Mode**: Interactive (requires confirmation)
- **Options**: Dry-run mode available
- **Backup**: Automatic
- **Time**: ~2-3 minutes

### Clear-BusinessData.ps1
- **Language**: PowerShell
- **Runs on**: Windows (remote via SSH)
- **Mode**: Interactive (requires confirmation)
- **Options**: DryRun, SkipBackup
- **Requires**: SSH access to server
- **Time**: ~2-3 minutes (plus SSH overhead)

---

## 🎯 Common Scenarios

### Scenario 1: Clear and Start Fresh
```bash
bash scripts/clear-business-data.sh
# Then set up new data from scratch
```

### Scenario 2: Clear for Demo/Testing
```bash
bash scripts/clear-business-data.sh
# Then add demo data for testing
```

### Scenario 3: Reset to Clean State
```bash
# Dry run first
bash scripts/clear-business-data.sh . true

# If good, run for real
bash scripts/clear-business-data.sh
```

### Scenario 4: Restore Previous Data
```bash
# If you change your mind
gunzip < backups/saleserp-data-backup-LATEST.sql.gz | \
  docker compose exec -T db psql -U saleserp_app -d saleserp
```

---

## 📊 Backup Example

After running cleanup, backup file location:

```
backups/saleserp-data-backup-20261202_152812.sql.gz (1.2M)
```

Keep these backups safe in case you need to restore!

---

## ✨ Important Notes

✓ Superuser credentials remain unchanged  
✓ Database schema stays intact  
✓ All system settings preserved  
✓ Fully reversible with backup  
✓ No data loss with backup  
✓ Zero downtime (database stays online)  

---

**Ready to clean your database?**

```bash
bash scripts/clear-business-data.sh
```

---

**Backup Location**: `backups/saleserp-data-backup-*.sql.gz`  
**Superuser Verification**: Built-in checks  
**Restore Command**: Available in this guide  
**Safety**: 100% backed up and reversible
