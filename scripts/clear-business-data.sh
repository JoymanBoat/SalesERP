#!/bin/bash
# Clear Business Data from SalesERP Database
# Preserves: Superuser account, system settings, roles, organizations (empty)
# Clears: Products, inventory, customers, suppliers, sales, POS data, transactions, etc.

set -e

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  SalesERP Database Cleanup Script          ║${NC}"
echo -e "${BLUE}║  Clear all business data, keep superuser   ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# Configuration
REPO_PATH="${1:-.}"
DRY_RUN="${2:-false}"

cd "$REPO_PATH"

echo -e "${YELLOW}[1/5] Verifying setup...${NC}"
if [ ! -f .env ]; then
    echo -e "${RED}✗ .env file not found${NC}"
    exit 1
fi

if ! docker compose ps db | grep -q "Up"; then
    echo -e "${RED}✗ Database container not running${NC}"
    echo "Start with: docker compose up -d db"
    exit 1
fi

echo -e "${GREEN}✓ Database verified${NC}"
echo ""

# Get database URL from .env
DB_URL=$(grep DATABASE_URL .env | cut -d'=' -f2 | tr -d '"')
DB_NAME=$(echo $DB_URL | grep -oP '(?<=/)[^?]*' | head -1)
DB_USER=$(echo $DB_URL | grep -oP '(?<=//)[^:]*')

echo "Database: $DB_NAME"
echo "User: $DB_USER"
echo ""

# Create backup
echo -e "${YELLOW}[2/5] Creating database backup...${NC}"
mkdir -p ./backups
BACKUP_FILE="./backups/saleserp-data-backup-$(date +%Y%m%d_%H%M%S).sql.gz"

if [ "$DRY_RUN" = "false" ]; then
    docker compose exec -T db pg_dump -U saleserp_app saleserp | gzip > "$BACKUP_FILE"
    echo -e "${GREEN}✓ Backup created: $BACKUP_FILE${NC}"
    du -h "$BACKUP_FILE"
else
    echo -e "${YELLOW}[DRY RUN] Would create backup${NC}"
fi
echo ""

# SQL cleanup script
CLEANUP_SQL='
-- Clear Business Data - Preserve Superuser and Settings
-- This script removes all business data while keeping the superuser account intact

DO $$ 
DECLARE
    v_superuser_id UUID;
BEGIN
    -- Find superuser ID
    SELECT id INTO v_superuser_id FROM "User" 
    WHERE "superuser" = true LIMIT 1;
    
    IF v_superuser_id IS NULL THEN
        RAISE NOTICE "No superuser found!";
    ELSE
        RAISE NOTICE "Found superuser: %", v_superuser_id;
    END IF;

    -- Disable foreign key constraints temporarily
    SET session_replication_role = replica;

    -- Clear transactional/operational data (keeping structure)
    
    -- Sales and transactions
    TRUNCATE TABLE "SalesLineItem" CASCADE;
    TRUNCATE TABLE "Sale" CASCADE;
    TRUNCATE TABLE "SafeBalance" CASCADE;
    TRUNCATE TABLE "Register" CASCADE;
    
    -- POS and approvals
    TRUNCATE TABLE "POSApprovalDecision" CASCADE;
    TRUNCATE TABLE "POSApprovalRequest" CASCADE;
    TRUNCATE TABLE "POSTerminalSession" CASCADE;
    
    -- Inventory and stock
    TRUNCATE TABLE "StockApprovalDecision" CASCADE;
    TRUNCATE TABLE "StockApprovalRequest" CASCADE;
    TRUNCATE TABLE "InventorySnapshot" CASCADE;
    TRUNCATE TABLE "InventoryTransfer" CASCADE;
    TRUNCATE TABLE "StockCount" CASCADE;
    TRUNCATE TABLE "Stock" CASCADE;
    
    -- Products and variants
    TRUNCATE TABLE "ProductVariantSnapshot" CASCADE;
    TRUNCATE TABLE "ProductVariant" CASCADE;
    TRUNCATE TABLE "ProductCategory" CASCADE;
    TRUNCATE TABLE "Product" CASCADE;
    
    -- Purchasing
    TRUNCATE TABLE "PurchaseOrderLineItem" CASCADE;
    TRUNCATE TABLE "PurchaseOrder" CASCADE;
    TRUNCATE TABLE "Supplier" CASCADE;
    
    -- Customers and loyalty
    TRUNCATE TABLE "LoyaltyRedemption" CASCADE;
    TRUNCATE TABLE "LoyaltyPoint" CASCADE;
    TRUNCATE TABLE "Customer" CASCADE;
    
    -- Expenses
    TRUNCATE TABLE "ExpenseReceipt" CASCADE;
    TRUNCATE TABLE "Expense" CASCADE;
    TRUNCATE TABLE "ExpenseCategory" CASCADE;
    
    -- Invoices and receipts
    TRUNCATE TABLE "Invoice" CASCADE;
    TRUNCATE TABLE "GiftCardTransaction" CASCADE;
    TRUNCATE TABLE "GiftCard" CASCADE;
    
    -- Shipments
    TRUNCATE TABLE "InventoryShipmentSettlement" CASCADE;
    TRUNCATE TABLE "InventoryShipmentLineItem" CASCADE;
    TRUNCATE TABLE "InventoryShipment" CASCADE;
    
    -- Warehouse
    TRUNCATE TABLE "WarehouseApprovalDecision" CASCADE;
    TRUNCATE TABLE "WarehouseApprovalRequest" CASCADE;
    TRUNCATE TABLE "WarehouseStaff" CASCADE;
    TRUNCATE TABLE "Warehouse" CASCADE;
    
    -- Approvals and notifications
    TRUNCATE TABLE "ApprovalNotification" CASCADE;
    TRUNCATE TABLE "POSApprovalNotification" CASCADE;
    
    -- Subscription and audit
    TRUNCATE TABLE "SubscriptionAuditLog" CASCADE;
    TRUNCATE TABLE "SubscriptionInvoice" CASCADE;
    TRUNCATE TABLE "SubscriptionUsage" CASCADE;
    TRUNCATE TABLE "SubscriptionAccess" CASCADE;
    TRUNCATE TABLE "Subscription" CASCADE;
    
    -- Tax and reporting
    TRUNCATE TABLE "CustomTaxSnapshot" CASCADE;
    TRUNCATE TABLE "CustomTax" CASCADE;
    TRUNCATE TABLE "TaxSchedule" CASCADE;
    
    -- Team and assignments
    TRUNCATE TABLE "StaffAssignment" CASCADE;
    TRUNCATE TABLE "TeamInvitation" CASCADE;
    
    -- Stores (clear but keep structure for superuser)
    TRUNCATE TABLE "Store" CASCADE;
    
    -- Organizations (keep one with superuser)
    DELETE FROM "Organization" WHERE id NOT IN (
        SELECT "organizationId" FROM "User" WHERE id = v_superuser_id
    );
    
    -- Re-enable foreign key constraints
    SET session_replication_role = default;

    RAISE NOTICE "Database cleanup completed successfully!";
    RAISE NOTICE "Superuser account preserved: %", v_superuser_id;
END $$;

-- Verify superuser still exists
SELECT "id", "email", "superuser" FROM "User" WHERE "superuser" = true;
'

# Display cleanup plan
echo -e "${YELLOW}[3/5] Cleanup Plan${NC}"
echo -e "${BLUE}Will clear the following:${NC}"
echo "   • Sales and transactions"
echo "   • POS terminals and sessions"
echo "   • Inventory and stock"
echo "   • Products and variants"
echo "   • Customers and loyalty"
echo "   • Suppliers and purchase orders"
echo "   • Expenses and receipts"
echo "   • Gift cards and invoices"
echo "   • Warehouse and approvals"
echo "   • Team and staff assignments"
echo "   • All business data"
echo ""
echo -e "${GREEN}Will preserve:${NC}"
echo "   • Superuser account and credentials"
echo "   • User roles and permissions"
echo "   • System settings"
echo "   • Database structure/schema"
echo ""

# Confirmation
if [ "$DRY_RUN" = "false" ]; then
    echo -e "${RED}⚠️  WARNING: This will permanently delete all business data!${NC}"
    echo -e "${RED}Superuser account will remain intact.${NC}"
    echo ""
    read -p "Type 'DELETE ALL DATA' to confirm: " confirmation
    echo ""
    
    if [ "$confirmation" != "DELETE ALL DATA" ]; then
        echo -e "${YELLOW}Cancelled.${NC}"
        exit 0
    fi
else
    echo -e "${YELLOW}[DRY RUN] Would display this confirmation${NC}"
fi

echo -e "${YELLOW}[4/5] Executing database cleanup...${NC}"

if [ "$DRY_RUN" = "false" ]; then
    echo "Running cleanup SQL..."
    docker compose exec -T db psql -U saleserp_app -d saleserp -c "$CLEANUP_SQL"
    echo -e "${GREEN}✓ Database cleanup completed${NC}"
else
    echo -e "${YELLOW}[DRY RUN] Would execute cleanup SQL${NC}"
fi

echo ""
echo -e "${YELLOW}[5/5] Verification${NC}"

if [ "$DRY_RUN" = "false" ]; then
    echo "Verifying superuser..."
    docker compose exec -T db psql -U saleserp_app -d saleserp -c \
        "SELECT email, superuser, name FROM \"User\" WHERE superuser = true;"
    
    echo ""
    echo "Data summary:"
    docker compose exec -T db psql -U saleserp_app -d saleserp -c \
        "SELECT schemaname, COUNT(*) as tables FROM pg_tables WHERE schemaname = 'public' GROUP BY schemaname;"
fi

echo ""
if [ "$DRY_RUN" = "false" ]; then
    echo -e "${GREEN}✅ Database cleanup successful!${NC}"
    echo ""
    echo "Summary:"
    echo "  • Backup: $BACKUP_FILE"
    echo "  • Data cleared: All business data"
    echo "  • Superuser: Preserved"
    echo "  • Database ready for fresh start"
    echo ""
    echo "Next steps:"
    echo "  1. Login to app with superuser account"
    echo "  2. Create new organization/store"
    echo "  3. Add team members"
    echo "  4. Set up products and categories"
    echo "  5. Configure settings"
else
    echo -e "${YELLOW}✓ [DRY RUN] Cleanup would be successful${NC}"
fi

echo ""
echo "Backup file: $BACKUP_FILE"
echo "To restore: gunzip < $BACKUP_FILE | docker compose exec -T db psql -U saleserp_app -d saleserp"
