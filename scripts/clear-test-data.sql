-- Clear all test business data while preserving superuser account
-- Disables FK constraints, deletes in dependency order, then re-enables

-- Disable foreign key constraints temporarily
ALTER TABLE "Order" DISABLE TRIGGER ALL;
ALTER TABLE "Store" DISABLE TRIGGER ALL;
ALTER TABLE "OrganizationMembership" DISABLE TRIGGER ALL;

-- Get superuser IDs to keep their organizations
CREATE TEMP TABLE superuser_orgs AS
SELECT DISTINCT org.id 
FROM "Organization" org
JOIN "OrganizationMembership" om ON org.id = om."organizationId"
JOIN "User" u ON om."userId" = u.id
JOIN "PlatformAdmin" pa ON u.id = pa."userId";

-- Delete all data tied to organizations we're removing
DELETE FROM "Order" 
WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "Store" 
WHERE "organizationId" NOT IN (SELECT id FROM superuser_orgs);

DELETE FROM "Organization" 
WHERE id NOT IN (SELECT id FROM superuser_orgs);

-- Re-enable triggers
ALTER TABLE "Order" ENABLE TRIGGER ALL;
ALTER TABLE "Store" ENABLE TRIGGER ALL;
ALTER TABLE "OrganizationMembership" ENABLE TRIGGER ALL;

-- Clean up orphaned auth-related records
DELETE FROM "AuthToken" 
WHERE "userId" NOT IN (SELECT id FROM "User");

DELETE FROM "Session" 
WHERE "userId" NOT IN (SELECT id FROM "User");

DELETE FROM "Account" 
WHERE "userId" NOT IN (SELECT id FROM "User");

DELETE FROM "LoginThrottle" 
WHERE "expiresAt" < NOW();

-- Show results
SELECT 'Cleanup Complete!' as status;
SELECT COUNT(*) as organizations_remaining FROM "Organization";
SELECT COUNT(*) as users_remaining FROM "User";
SELECT COUNT(*) as stores_remaining FROM "Store";
