# Quick Start: Clear Production Test Data

## 🎯 Goal
Remove all dummy test business data from https://apps.omniposafrica.com while keeping your superuser account.

## ✅ Prerequisites
- ✅ You have superuser account credentials
- ✅ SSH access to HostAfrica VPS
- ✅ Database is PostgreSQL
- ✅ Application deployed successfully

## 🚀 Quick Steps

### Step 1: SSH into Your VPS
```bash
ssh root@YOUR_VPS_IP
# Replace YOUR_VPS_IP with your actual IP
```

### Step 2: Navigate to Application
```bash
cd /path/to/saleserp
# Usually /var/www/saleserp or similar
```

### Step 3: Run Cleanup Script
```bash
node scripts/clear-production-data.mjs
```

### Step 4: Confirm Deletion
When prompted, type:
```
YES I UNDERSTAND
```

### Step 5: Verify Success
```bash
# Check application still runs
curl https://apps.omniposafrica.com/api/health

# Should return: {"status":"ok"}
```

## 📋 What Happens

**BEFORE:**
```
Organizations:  3+ (test companies)
Stores:         5+ (test stores)
Products:       100+ (dummy products)
Customers:      50+ (test data)
Orders:         1000+ (test transactions)
Users:          3+ (all accounts)
```

**AFTER:**
```
Organizations:  0 (all test data cleared)
Stores:         0
Products:       0
Customers:      0
Orders:         0
Users:          1-2 (superuser only)
```

## ⚠️ IMPORTANT
- **CANNOT be undone** - Choose carefully!
- **Creates no backup** - You said dummy data only
- **Fast execution** - Usually completes in seconds
- **Preserves superuser** - You keep access

## ✨ After Cleanup
1. ✅ Login at https://apps.omniposafrica.com
2. ✅ Create new organization for production
3. ✅ Add stores and products
4. ✅ Invite team members
5. ✅ Start using for real business!

## 🆘 If Something Goes Wrong

### Script won't run
```bash
# Check if Node is installed
node --version

# Check if .env file exists
cat .env

# Make sure you're in the right directory
pwd
```

### Database won't connect
```bash
# Check database credentials
cat .env | grep DATABASE_URL

# Test connection
psql $DATABASE_URL -c "SELECT version();"
```

### Need to cancel
- Press Ctrl+C before confirming
- Nothing will be deleted until you type "YES I UNDERSTAND"

## 📞 Need Help?

1. **Check the full guide**: `cat CLEAR_TEST_DATA_GUIDE.md`
2. **Review the script**: `cat scripts/clear-production-data.mjs`
3. **Check logs**: `pm2 logs saleserp`

---

**You're ready to transition to production! 🎉**
