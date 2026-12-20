# Platform Owner Interface - Access Instructions

## Account Created ✅

A platform admin account has been created for you:

| Field | Value |
|-------|-------|
| **Email** | joyman@rocketmail.com |
| **Password** | password123 |
| **Role** | Platform Administrator |

## How to Access

### 1. Login to Platform Owner Interface

**URL**: https://apps.omniposafrica.com/login

**Steps**:
1. Go to https://apps.omniposafrica.com/login
2. Enter email: `joyman@rocketmail.com`
3. Enter password: `password123`
4. Click "Sign In"

After login, you will see the **Platform Owner Dashboard**.

### 2. Platform Owner Interface - Main Features

**URL**: https://apps.omniposafrica.com/platform

Once logged in, you'll have access to:

#### A. **Packages** (`/platform/packages`)
- Create and manage subscription packages
- Define package features and tiers
- Set pricing for different subscription levels
- Create custom packages or modify existing ones

**Available Packages**:
- Starter - For small businesses
- Growth - For growing businesses  
- Enterprise - For large organizations

#### B. **Businesses** (`/platform/businesses`)
- Manage all organizations registered on the platform
- View subscription status for each business
- Manage business information and configurations
- Handle billing and payments

#### C. **Payments & Subscriptions** (`/platform/businesses/[organizationId]/payments`)
- Manage subscription payments
- Record manual payments
- Track payment status
- Activate/deactivate subscriptions

#### D. **Audit Logs** (`/platform/audit`)
- View all platform-level activities
- Track administrative actions
- Monitor subscription changes
- Audit trail for compliance

## First Time Setup Checklist

After login, complete these steps:

### ✅ 1. Verify Subscription Packages

**Location**: Platform Dashboard → Packages

```
Current Packages:
- Starter (Growth tier not configured)
- Growth  
- Enterprise
```

**Action**: Review and customize package pricing/features as needed.

### ✅ 2. Review Registered Organizations  

**Location**: Platform Dashboard → Businesses

**Current Stats**:
- 46 organizations registered
- Multiple subscription statuses
- Various store configurations

**Action**: Review organization subscription status and ensure all are properly configured.

### ✅ 3. Configure Payment Settings (Optional)

**Location**: Each Organization → Payments

**Action**: Set up payment processing if needed (automated billing, invoice generation, etc.)

### ✅ 4. Monitor Platform Activity

**Location**: Platform Dashboard → Audit

**Action**: Review recent administrative actions and subscription changes.

## Key Pages & Routes

| Feature | URL |
|---------|-----|
| Dashboard | `/platform` |
| Packages Management | `/platform/packages` |
| Organizations | `/platform/businesses` |
| Org Subscriptions | `/platform/businesses/[orgId]` |
| Org Payments | `/platform/businesses/[orgId]/payments` |
| Audit Log | `/platform/audit` |

## Password Change (Recommended)

After your first login, it's recommended to change your password:

1. Click your profile menu (top right)
2. Select "Account Settings"
3. Change password from `password123` to something secure
4. Save changes

## Troubleshooting

### Cannot Login
- Clear browser cache and cookies
- Verify email: `joyman@rocketmail.com`
- Verify password: `password123`
- Check if HTTPS is accessible: https://apps.omniposafrica.com/login

### Cannot See Platform Pages
- Verify you're logged in as the platform admin
- Confirm your user has the PlatformAdmin role in the database
- Check browser console for errors (F12 → Console tab)

### Payment Modes Not Showing
- Already fixed! All 184 payment modes have been seeded
- Each organization has: CASH, MOMO, CHEQUE, BANK_TRANSFER

## Related Features

- **Organization Management**: Switch to any organization to view their POS, inventory, etc.
- **Subscription Management**: Configure packages and manage organizational subscriptions
- **Billing**: Track and manage subscription payments
- **Audit**: Monitor all platform activities for compliance

## Support

If you encounter any issues:
1. Check the application logs: `docker compose logs app | tail -50`
2. Verify database: `docker exec omnipos-db-1 psql -U saleserp_admin -d saleserp -c "SELECT COUNT(*) FROM \"PlatformAdmin\";"`
3. Restart application: `docker compose restart app`

---

**Setup Date**: December 19, 2026  
**Status**: ✅ Ready to Use  
**All Data**: ✅ Restored from Production Backup
