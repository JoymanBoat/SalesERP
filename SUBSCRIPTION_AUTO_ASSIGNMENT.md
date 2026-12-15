# Subscription Auto-Assignment Implementation

## Overview
This implementation automatically assigns a free 30-day trial subscription to new businesses when they register, with automatic expiration after 30 days. Super users can manually assign subscriptions with custom durations.

## Changes Made

### 1. **Registration Endpoint** (`src/app/api/auth/register/route.ts`)
- Added automatic 30-day trial subscription creation when a new business registers
- Subscription is created atomically within the same transaction as the business, owner, store, and POS register
- Uses `trialExpiresAt()` from subscription-policy to calculate 30-day expiration

### 2. **Admin Action: Manual Subscription Assignment** (`src/app/platform/businesses/[organizationId]/payments/actions.ts`)
- New server action `assignSubscriptionManually()` allows super users to assign subscriptions
- Supports both TRIAL and PAID subscription types
- Allows custom duration (1-36500 days)
- For PAID subscriptions, requires selecting a package
- Validates all inputs and permissions
- Creates audit events for all assignments
- Transactions are locked to prevent race conditions

### 3. **Admin UI: Manual Subscription Assignment Form** (`src/app/platform/businesses/[organizationId]/payments/payment-forms.tsx`)
- New `ManualSubscriptionAssignmentForm` component
- Allows selection of subscription type (TRIAL or PAID)
- For PAID subscriptions, enables package selection
- Custom duration input (1-36500 days)
- Form validation and error handling

### 4. **Admin UI: Payments Page** (`src/app/platform/businesses/[organizationId]/payments/page.tsx`)
- Added "ADMIN TOOLS" section with manual subscription assignment form
- Displays alongside existing payment recording and activation interfaces

### 5. **Subscription Expiration Endpoint** (`src/app/api/subscriptions/expiration/route.ts`)
- Protected endpoint that finds and disables expired subscriptions
- Checks once per minute (via scheduler)
- Uses bearer token authorization with `SUBSCRIPTIONS_CRON_SECRET`
- Creates audit events for automatic expirations
- Processes up to 100 subscriptions per run
- Returns count of disabled subscriptions and any errors

### 6. **Subscription Expiration Scheduler** (`scripts/subscription-expiration-scheduler.mjs`)
- Background Node.js process that runs every minute
- Calls the expiration endpoint every 60 seconds
- Verifies `SUBSCRIPTIONS_CRON_SECRET` is configured
- Provides logging for monitoring

### 7. **Docker Compose** (`compose.yaml`)
- Added `subscription-expiration-scheduler` service
- Uses `scheduler` profile (opt-in)
- Configures `SUBSCRIPTIONS_CRON_SECRET` from environment
- Depends on healthy app service

### 8. **Environment Variables** (`.env.example`)
- Added `SUBSCRIPTIONS_CRON_SECRET` configuration
- Must be at least 32 bytes of random data
- Required for scheduler to authenticate with the app

### 9. **Tests** (`src/app/api/auth/register/route.test.ts`)
- Updated registration test to verify 30-day trial subscription is created
- Tests that subscription expires 30 days from registration time
- Verifies subscription is created atomically with all other business records

### 10. **Documentation** (`README.md`)
- Updated subscription section to describe automatic trial assignment
- Documented manual subscription assignment capability
- Added scheduler configuration instructions
- Noted that expired subscriptions are automatically disabled

## Workflow

### For New Businesses
1. Business registers at `/register`
2. During registration, a 30-day TRIAL subscription is automatically created
3. Business has unrestricted access for 30 days
4. After 30 days, subscription automatically expires and business enters read-only mode
5. Super users can manually assign a new subscription at `/platform/businesses/[id]/payments`

### For Super Users
1. Navigate to `/platform/businesses/[organizationId]/payments`
2. Scroll to "ADMIN TOOLS" section
3. Use "Assign subscription manually" form to:
   - Select TRIAL or PAID subscription type
   - For PAID: select a package
   - Enter custom duration in days
   - Submit to immediately activate subscription
4. All assignments are audited with full details

### For Automatic Expiration
1. Enable scheduler: `docker compose --profile scheduler up -d subscription-expiration-scheduler`
2. Scheduler runs every minute
3. Finds all subscriptions expired as of current time
4. Updates them to prevent further access
5. Creates audit events for each expiration
6. No manual intervention needed

## Configuration

### Required Environment Variables
```
SUBSCRIPTIONS_CRON_SECRET=<32+ random bytes, e.g., openssl rand -base64 32>
```

### Docker Deployment
```bash
# Enable scheduler
docker compose --profile scheduler up -d --build subscription-expiration-scheduler

# Check logs
docker compose logs subscription-expiration-scheduler

# Disable scheduler
docker compose --profile scheduler down subscription-expiration-scheduler
```

### Local Testing
1. Set `SUBSCRIPTIONS_CRON_SECRET` in `.env`
2. Run app: `npm run dev`
3. Test endpoint:
```bash
curl -X POST http://localhost:3000/api/subscriptions/expiration \
  -H "Authorization: Bearer <SUBSCRIPTIONS_CRON_SECRET>" \
  -H "Content-Type: application/json"
```

## Security Considerations
- Subscription expiration endpoint is protected by bearer token (`SUBSCRIPTIONS_CRON_SECRET`)
- Token must be at least 32 bytes to prevent brute force attacks
- Manual assignment is restricted to platform administrators only
- All subscription changes are audited with actor ID, action, and details
- Subscription operations use database row locks to prevent race conditions

## Backward Compatibility
- Existing businesses without subscriptions retain legacy access (unrestricted)
- No changes to existing subscription activation or payment recording
- Manual assignment can be used to migrate legacy businesses to paid plans
- Trial can only be started once per business (second trial requires manual assignment)

## Testing
All existing tests pass, including new registration test that verifies:
- Subscription is created with TRIAL kind
- Expiration is exactly 30 days from registration
- Subscription is created atomically with other business records
- All 429 tests in the suite pass successfully

## Monitoring
Watch for these audit events:
- `subscription.trial_activated` - User started trial
- `subscription.paid_activated` - User activated paid plan
- `subscription.assigned_manually` - Admin assigned subscription manually
- `subscription.expired_automatically` - Subscription expired (automatic)
- `subscription_payment.recorded` - Payment recorded
- `subscription_payment.voided` - Payment voided
