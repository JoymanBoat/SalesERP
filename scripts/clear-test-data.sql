-- Clear all test business data
-- Since superuser has no organization memberships, we can delete all organizations
-- This will cascade through all business data

-- Delete in dependency order to avoid FK constraint violations
DELETE FROM "Payment" WHERE "orderId" IN (SELECT id FROM "Order");
DELETE FROM "Refund" WHERE "orderId" IN (SELECT id FROM "Order");
DELETE FROM "SaleReturn" WHERE "orderId" IN (SELECT id FROM "Order");
DELETE FROM "Order";
DELETE FROM "PosApprovalRequest";
DELETE FROM "StockApprovalRequest";
DELETE FROM "InventoryMovement";
DELETE FROM "InventoryLevel";
DELETE FROM "CustomerLoyaltyTransaction";
DELETE FROM "GiftCard";
DELETE FROM "Customer";
DELETE FROM "ProductVariant" WHERE "productId" IN (SELECT id FROM "Product");
DELETE FROM "Product";
DELETE FROM "Category";
DELETE FROM "PosRegisterAssignment";
DELETE FROM "OrganizationStoreAssignment";
DELETE FROM "OrganizationMembership";
DELETE FROM "Store";
DELETE FROM "Organization";

-- Clean up orphaned auth-related records
DELETE FROM "AuthToken" WHERE "userId" NOT IN (SELECT id FROM "User");
DELETE FROM "Session" WHERE "userId" NOT IN (SELECT id FROM "User");
DELETE FROM "Account" WHERE "userId" NOT IN (SELECT id FROM "User");
DELETE FROM "LoginThrottle" WHERE "expiresAt" < NOW();

-- Show results
SELECT 'Cleanup Complete!' as status;
SELECT COUNT(*) as organizations FROM "Organization";
SELECT COUNT(*) as users FROM "User";
SELECT COUNT(*) as stores FROM "Store";
