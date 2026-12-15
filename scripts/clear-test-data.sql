-- Clear all test business data while preserving superuser account
-- Deletes in proper dependency order to avoid FK constraint violations

-- Identify superuser organizations to preserve
CREATE TEMP TABLE superuser_orgs AS
SELECT DISTINCT org.id 
FROM "Organization" org
JOIN "OrganizationMembership" om ON org.id = om."organizationId"
JOIN "User" u ON om."userId" = u.id
JOIN "PlatformAdmin" pa ON u.id = pa."userId";

-- Delete in dependency order (deepest dependencies first)
DELETE FROM "Payment" WHERE "orderId" IN 
  (SELECT id FROM "Order" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs));

DELETE FROM "Refund" WHERE "orderId" IN 
  (SELECT id FROM "Order" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs));

DELETE FROM "SaleReturn" WHERE "orderId" IN 
  (SELECT id FROM "Order" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs));

DELETE FROM "Order" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "PosApprovalRequest" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "StockApprovalRequest" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "InventoryMovement" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "InventoryLevel" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "CustomerLoyaltyTransaction" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "GiftCard" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "Customer" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "ProductVariant" WHERE "productId" IN 
  (SELECT id FROM "Product" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs));

DELETE FROM "Product" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "Category" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "PosRegisterAssignment" WHERE "membershipId" IN 
  (SELECT id FROM "OrganizationMembership" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs));

DELETE FROM "OrganizationStoreAssignment" WHERE "membershipId" IN 
  (SELECT id FROM "OrganizationMembership" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs));

DELETE FROM "OrganizationMembership" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "Store" WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "Organization" WHERE id NOT IN (SELECT id FROM superuser_orgs);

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
