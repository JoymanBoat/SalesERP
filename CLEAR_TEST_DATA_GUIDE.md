# Clear Test Data from Production - HostAfrica VPS Guide

## Overview
This guide will help you clear all dummy test business data from your production OmniPOS instance on HostAfrica while preserving your superuser account.

## Prerequisites
- SSH access to your HostAfrica VPS
- Database credentials (from .env file)
- Superuser account already created in the system

## ⚠️ WARNING
**This action is IRREVERSIBLE!** All business data will be permanently deleted:
- Organizations
- Stores
- Products & Categories
- Customers & Suppliers
- Orders & Transactions
- Inventory data
- Everything else tied to your organizations

**Only your superuser account will be preserved.**

---

## Option 1: Using the Cleanup Script (Recommended)

### Step 1: Connect to Your VPS

```bash
ssh root@your-vps-ip
# or
ssh username@your-vps-ip
```

### Step 2: Navigate to Application Directory

```bash
cd /path/to/saleserp
# Usually something like /var/www/saleserp or /home/username/saleserp
```

### Step 3: Run the Cleanup Script

```bash
# Make the script executable
chmod +x scripts/clear-production-data.mjs

# Run it with Node.js
node scripts/clear-production-data.mjs
```

### Step 4: Review and Confirm

The script will show:
1. ✅ Superuser account(s) that will be preserved
2. 📊 Current database statistics
3. ⚠️ Warning about irreversible deletion
4. 🗑️ Prompt for confirmation

**Type: `YES I UNDERSTAND`** to proceed

### Step 5: Verification

The script will display final statistics showing all business data has been cleared while your superuser account remains.

---

## Option 2: Using SQL Script Directly

### Step 1: Connect to PostgreSQL

```bash
# Using psql if installed on VPS
psql -U your_db_user -h localhost -d your_database_name

# Or via Docker if using Docker Compose
docker exec saleserp_postgres psql -U saleserp_user -d saleserp_db
```

### Step 2: Run the SQL Script

```sql
-- Copy and paste the content from scripts/clear-test-data.sql
-- Or run:
\i scripts/clear-test-data.sql
```

### Step 3: Verify Results

The script will display:
- SQL confirmation messages
- Final record counts
- Superuser account verification

---

## Option 3: Manual Database Cleanup via HostAfrica Panel

### Step 1: Log in to HostAfrica Panel
- Visit https://hosting.hostafrica.com (or your HostAfrica panel URL)
- Use your hosting credentials

### Step 2: Access Database Management
1. Find your database in the hosting panel
2. Click "Manage" or "PHPMyAdmin/Database Tools"
3. Select your database

### Step 3: Run Custom SQL Query
1. Click "SQL" or "Query" tab
2. Paste the SQL from `scripts/clear-test-data.sql`
3. Execute the query

### Step 4: Confirm Cleanup
Check the results to verify all business data is cleared

---

## Verification Steps

After running the cleanup, verify success:

### From VPS SSH:
```bash
# Check application still runs
npm run start
# OR
pm2 status

# Test the API
curl https://apps.omniposafrica.com/api/health

# Check you can login with superuser account
# Navigate to https://apps.omniposafrica.com/login
```

### From Browser:
1. Go to https://apps.omniposafrica.com
2. Log in with your superuser account
3. Verify:
   - ✅ You can access the dashboard
   - ✅ No organizations exist (or only expected ones)
   - ✅ No products/customers/orders visible
   - ✅ All features work normally

---

## What Gets Deleted

✅ **DELETED:**
- All Organizations
- All Stores
- All Products & Product Categories
- All Customers
- All Suppliers
- All Orders & Transactions
- All Purchase Orders
- All Inventory Data
- All Stock Movements
- All Promotional Data
- All Gift Cards (unless linked to users)
- All Expenses
- All Reports/Historical Data
- All Employee Invitations
- Orphaned sessions and auth tokens

✅ **PRESERVED:**
- User accounts (especially superuser)
- System settings
- Database structure
- Application code
- Configuration files

---

## Rollback (If Something Goes Wrong)

If cleanup fails or you need to restore:

### Option 1: Use VPS Backup
```bash
# Check available backups
ls -la ~/backups/

# Restore from backup (if you have one)
# Contact HostAfrica support for restoration
```

### Option 2: Restart with Fresh Data
```bash
# Reset database migrations
npm run db:deploy

# This will:
# - Recreate all tables
# - Keep existing data
# - You'll need to delete manually then
```

---

## Post-Cleanup Checklist

After successful cleanup:

- [ ] Verify all business data is cleared
- [ ] Superuser account works
- [ ] Application loads without errors
- [ ] Dashboard displays correctly
- [ ] Can create new organizations/stores
- [ ] Email notifications work
- [ ] API endpoints respond
- [ ] Backup recent code (if needed)

---

## Troubleshooting

### Script won't connect to database
```bash
# Check DATABASE_URL in .env
cat .env | grep DATABASE_URL

# Verify PostgreSQL is running
docker ps | grep postgres
# or
systemctl status postgresql
```

### "No superuser account found" error
```bash
# Create a superuser account first
# Either:
# 1. Register via UI and manually make them admin in database
# 2. Run SQL to add PlatformAdmin record

# SQL to add platform admin:
INSERT INTO "PlatformAdmin" ("userId", "createdAt")
SELECT id, NOW() FROM "User" WHERE email = 'your@email.com'
LIMIT 1;
```

### Database connection timeout
- Check firewall rules allow PostgreSQL
- Verify database credentials in .env
- Ensure database server is running
- Contact HostAfrica support if remote DB

### Application crashes after cleanup
```bash
# Check application logs
pm2 logs saleserp
# or
docker logs saleserp_app

# Restart application
npm run start
# or
pm2 restart saleserp
```

---

## Support

If you encounter issues:

1. **Check logs**: Review application and database logs
2. **Verify backup**: Ensure you have a backup if cleanup fails
3. **Contact support**: 
   - HostAfrica: support@hostafrica.com
   - Your admin: Check application error messages
4. **Revert from backup**: If needed, restore from your most recent backup

---

## Security Reminder

✅ **After cleanup:**
- Change all passwords
- Reset API keys
- Verify no sensitive test data remains
- Configure production settings:
  - Email providers
  - Payment gateways
  - SMS services
  - Backup schedules

---

## Questions?

Refer to the main README.md or check the deployment guide at DEPLOYMENT_HOSTAFRICA.md for more information about your production setup.
