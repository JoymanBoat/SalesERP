# Implementation Remaining Tasks

## Overview
This document outlines the remaining work to complete the SalesERP feature implementation.

---

## Task 7: Create Product Request Approval Actions (IN_PROGRESS)

### Objective
Server actions for sales people to submit product requests and for managers/owners to approve/reject them.

### Files to Create
1. `src/app/products/requests/actions.ts` - Server actions for:
   - `submitProductRequest` - Sales person submits a product to add
   - `submitStockRequest` - Sales person requests stock increase
   - `approveProductRequest` - Manager/Owner approves request
   - `rejectProductRequest` - Manager/Owner rejects request with reason

### Implementation Details

#### `submitProductRequest` Action
```typescript
Input:
- productName: string
- productSku: string
- baseUnitName: string (e.g., "Piece", "Kg")
- reason: string
- organizationId: string

Validation:
- User must be SALES_PERSON role
- Product with same SKU must not exist
- Must belong to organization

Output:
- Request created with PENDING status
- Audit log entry
- Returns { success: true, requestId: string }
```

#### `submitStockRequest` Action
```typescript
Input:
- variantId: string
- quantity: number
- reason: string
- storeId?: string
- organizationId: string

Validation:
- User must be SALES_PERSON role
- Variant must exist
- Quantity must be positive
- Must belong to organization

Output:
- Request created with PENDING status
- Audit log entry
- Returns { success: true, requestId: string }
```

#### `approveProductRequest` Action
```typescript
Input:
- requestId: string
- organizationId: string

Side Effects:
- Update request status to APPROVED
- Set decidedBy to current user
- Set decidedAt to now
- If ADD_PRODUCT: Create product with details from payload
- Audit log entry

Output:
- Returns { success: true, productId?: string }
```

#### `rejectProductRequest` Action
```typescript
Input:
- requestId: string
- reason: string
- organizationId: string

Side Effects:
- Update request status to REJECTED
- Set decidedBy to current user
- Set decidedAt to now
- Store rejection reason
- Audit log entry

Output:
- Returns { success: true }
```

### Validation & Security
- All actions must verify user organization
- Only SALES_PERSON can submit
- Only OWNER/MANAGER can approve/reject
- Use Zod schemas for input validation
- Audit log all changes
- Use idempotency keys for duplicate prevention

### Error Handling
- InvalidRequestError - Request not found or wrong status
- UnauthorizedError - User doesn't have permission
- ValidationError - Invalid input data
- DuplicateError - Product/request already exists

---

## Task 8: Create Product Request Approval UI (PENDING)

### Objective
Dashboard/page for managers to review pending product requests and approve/reject them.

### Pages to Create

#### 1. Product Requests Dashboard
**Location**: `/products/approvals` or `/requests/products`

```typescript
// Server Component
// src/app/products/approvals/page.tsx

Features:
- List all pending product requests
- Filter by status (PENDING, APPROVED, REJECTED)
- Filter by date range
- Filter by requester
- Search by product name/SKU
- Pagination (10 items per page)
- Quick approve/reject buttons
- Click to view details

Access Control:
- OWNER, MANAGER roles only
- Cannot see requests from other organizations
```

#### 2. Request Detail View
**Modal or Detail Page**: `/products/approvals/[requestId]`

```typescript
// Shows:
- Product/stock details
- Reason from requester
- Requested date
- Requester name and avatar
- Status and decision history (if decided)
- Approver name and date (if decided)
- Rejection reason (if rejected)
- Action buttons (Approve / Reject)
```

#### 3. Request Form Components
Create client components:
- `ProductRequestForm.tsx` - Form for sales people to submit product request
- `StockRequestForm.tsx` - Form for sales people to request stock increase
- `ApprovalActionButtons.tsx` - Approve/Reject buttons for managers
- `RequestHistoryCard.tsx` - Shows approval/rejection history

### UI/UX Details

#### Pending Requests List
```
┌─────────────────────────────────────────────────────┐
│ Product Approval Requests                 [+ Filter]│
├─────────────────────────────────────────────────────┤
│ Status: [All ▼] Requested by: [All ▼] [Search...]  │
├─────────────────────────────────────────────────────┤
│ 📦 Widget Pro (SKU: WP-001)        [Pending] ⏱ 2d  │
│    John Doe • Add Product                           │
│    [Review] [Approve] [Reject]                      │
├─────────────────────────────────────────────────────┤
│ 📦 Gadget XL (SKU: GX-005)         [Pending] ⏱ 1h  │
│    Jane Smith • Add 500 units                       │
│    [Review] [Approve] [Reject]                      │
├─────────────────────────────────────────────────────┤
│ ✓ Component Z (SKU: CZ-002)       [Approved] ✓ 1d  │
│    Bob Wilson • Add Product                         │
│    Approved by: Sarah Manager                       │
└─────────────────────────────────────────────────────┘
  [< Prev] [1] [2] [3] [Next >]
```

#### Status Badges
- `[Pending]` - Yellow/Orange badge with hourglass icon
- `[Approved]` - Green badge with checkmark
- `[Rejected]` - Red badge with X icon

#### Timeline Display
- Shows approval/rejection date
- Shows who made the decision
- Shows rejection reason (if rejected)

### Notification System
When a request is approved/rejected, optionally notify:
- Requester via in-app notification
- Store activity log entry
- Email notification (future enhancement)

### Statistics Dashboard (Optional)
Display on the page header:
- Total Pending Requests
- Approved This Month
- Rejection Rate
- Average Approval Time

---

## Task 9: Integration Testing (PENDING)

### Test Scenarios

#### Payment Mode Tests
```
✓ Payment modes dropdown displays only when multiple modes enabled
✓ Change calculation works correctly (Amount Received - Total Due)
✓ Change displays in green when positive
✓ Change displays in red when negative
✓ Transaction cannot complete with insufficient payment
✓ Payment mode is saved correctly on order
✓ Non-cash payment modes show correct UI
✓ Payment mode settings persist after page reload
✓ At least one payment mode must be enabled
✓ Display order affects dropdown order
```

#### Product Request Tests
```
✓ SALES_PERSON can submit product request
✓ SALES_PERSON can submit stock request
✓ Non-SALES_PERSON cannot submit requests
✓ OWNER can approve product requests
✓ MANAGER can approve product requests
✓ OWNER can reject with reason
✓ Approved product is created in database
✓ Stock increase creates inventory adjustment
✓ Requests show in approval dashboard
✓ Requests filter by status correctly
```

#### Access Control Tests
```
✓ Payment modes page (OWNER only)
✓ Product approvals page (OWNER/MANAGER only)
✓ Request submission (SALES_PERSON only)
✓ Cannot access other organization's requests
✓ Proper error messages for unauthorized access
```

#### Audit Logging Tests
```
✓ Payment mode changes logged
✓ Product requests logged
✓ Approval decisions logged
✓ Rejection logged with reason
✓ All changes show actor, timestamp
```

### Test Files to Create/Update
- `src/app/settings/payment-modes/__tests__/actions.test.ts`
- `src/app/products/requests/__tests__/actions.test.ts`
- `src/app/products/approvals/__tests__/page.test.tsx`
- `src/components/__tests__/pos-terminal.test.tsx`

### Manual Testing Checklist
- [ ] Test payment modes in browser
- [ ] Test product request flow end-to-end
- [ ] Test approval workflow
- [ ] Test on mobile/tablet
- [ ] Test keyboard navigation
- [ ] Test with different user roles
- [ ] Test with large datasets (pagination)
- [ ] Check performance with many payment modes

---

## Task 10: Database Clear Script (PENDING)

### Objective
Create a script to clear all business transaction data while preserving configurations and settings.

### Data to Keep
```
✓ Organizations and stores
✓ Users and roles
✓ PaymentModeSetting (payment mode configuration)
✓ Category (product categories)
✓ Tax and TaxRate (tax configurations)
✓ ProductPricingTier (pricing tier definitions)
✓ ProductVariantPackaging (packaging types)
✓ Subscription and SubscriptionFeature (license info)
✓ All audit logs (compliance)
```

### Data to Clear
```
✗ Order and OrderItem (all sales)
✗ InventoryCount (stock counts)
✗ InventoryAdjustment (stock movements)
✗ InventoryAdjustmentLine (details)
✗ CustomerTransaction (customer credits/debits)
✗ StockApprovalRequest (approval requests)
✗ PosApprovalRequest (POS approvals)
✗ ProductApprovalRequest (product requests)
✗ GiftCard (gift cards)
✗ Customer (customer data)
✗ CustomerNote (notes)
✗ DamagedProduct and DamagedProductLine (damage records)
✗ CustomerTransaction (loyalty points)
```

### Script Implementation

**File**: `scripts/clear-business-data.mjs`

```typescript
// Usage: node scripts/clear-business-data.mjs [organizationId] [--confirm]
// Or: node scripts/clear-business-data.mjs --all [--confirm]

Features:
- Interactive prompts to confirm deletion
- Shows statistics before deletion
- Displays count of records to be deleted
- Requires explicit --confirm flag
- Logs all deletions
- Rollback capability (transaction)
- Backup suggestion

Options:
  [organizationId]  - Clear data for specific organization
  --all             - Clear data for all organizations
  --confirm         - Skip confirmation prompts
  --dry-run         - Show what would be deleted without deleting
  --backup-first    - Create database backup before deletion

Output:
  - Summary of deleted records
  - Remaining configuration counts
  - Execution time
  - Status (success/error)
```

### Implementation Steps

1. **Connection**: Connect to PostgreSQL database
2. **Validation**: Verify organization(s) exist
3. **Preview**: Show record counts to delete
4. **Confirmation**: Ask user to confirm
5. **Backup** (optional): Create database backup
6. **Execute**: Delete records in proper order (respecting foreign keys)
   - Delete dependent tables first
   - Then delete parent records
7. **Verification**: Verify deletions
8. **Report**: Show statistics

### SQL Order (Respecting FK Constraints)
```sql
1. OrderItem (depends on Order)
2. Order (depends on Customer)
3. InventoryAdjustmentLine (depends on InventoryAdjustment)
4. InventoryAdjustment
5. InventoryCount
6. CustomerTransaction
7. StockApprovalRequest
8. PosApprovalRequest
9. ProductApprovalRequest
10. GiftCard
11. DamagedProductLine (depends on DamagedProduct)
12. DamagedProduct
13. CustomerNote (depends on Customer)
14. Customer
```

### Error Handling
- Database connection errors
- Insufficient permissions
- Orphaned foreign keys
- Transaction rollback on failure
- Detailed error messages

### Logging
```
[2024-01-15 14:23:45] Starting business data clear
[2024-01-15 14:23:45] Organization: Acme Corp (ID: org-123)
[2024-01-15 14:23:45] Records to delete:
                      - Orders: 1,250
                      - Customers: 523
                      - Transactions: 3,891
[2024-01-15 14:23:45] Proceeding with deletion...
[2024-01-15 14:23:47] Deleted: OrderItem (3,750 rows)
[2024-01-15 14:23:47] Deleted: Order (1,250 rows)
...
[2024-01-15 14:23:52] Completed successfully
[2024-01-15 14:23:52] Configurations preserved:
                      - Payment Modes: 4
                      - Tax Rates: 3
                      - Categories: 12
                      - Pricing Tiers: 5
```

### Safety Features
- **Dry-run mode**: Preview without deleting
- **Backup option**: Create snapshot before delete
- **Confirmation prompts**: Double-check before proceeding
- **Verification step**: Confirm deletions occurred
- **Rollback transaction**: On error, all changes undone
- **Detailed logging**: Track everything that happened

---

## Completion Criteria

### Task 7 (Product Request Actions)
- [ ] All 4 actions implemented and tested
- [ ] Input validation with Zod
- [ ] Proper error handling
- [ ] Audit logging for all changes
- [ ] TypeScript compilation succeeds
- [ ] No runtime errors in development

### Task 8 (Product Request UI)
- [ ] Request submission form works
- [ ] Approval dashboard displays requests
- [ ] Filter and search functionality works
- [ ] Approve/reject buttons function
- [ ] Status badges display correctly
- [ ] Proper access control enforced
- [ ] Responsive on mobile/tablet
- [ ] No console errors

### Task 9 (Integration Testing)
- [ ] All payment mode tests pass
- [ ] All product request tests pass
- [ ] Access control tests pass
- [ ] Audit logging verified
- [ ] Manual testing checklist completed

### Task 10 (Clear Script)
- [ ] Script runs without errors
- [ ] Correctly identifies records to delete
- [ ] Preserves all configuration data
- [ ] Creates backups (optional)
- [ ] Provides clear logging output
- [ ] Rollback works on errors
- [ ] Script documentation complete

---

## Priority & Dependencies

### High Priority (Core Functionality)
1. Task 7 - Product request actions (required for Task 8)
2. Task 8 - Product request UI (required for user workflow)

### Medium Priority (Testing & Quality)
3. Task 9 - Integration testing (quality assurance)

### Lower Priority (Maintenance)
4. Task 10 - Clear script (optional for data management)

### Dependency Chain
```
Task 7 (Actions)
    ↓
Task 8 (UI) ← Depends on Task 7
    ↓
Task 9 (Testing) ← Depends on Task 7 & 8
    
Task 10 (Clear Script) ← Independent
```

---

## Next Steps

1. Review this plan with the user
2. Confirm implementation approach
3. Begin Task 7: Product request actions
4. Proceed through tasks in priority order
5. Test thoroughly at each stage
6. Document any deviations from plan

