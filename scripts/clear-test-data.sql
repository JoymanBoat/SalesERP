-- Clear Test Data Script for Production Migration
-- Keeps superuser account(s) and clears all business data
-- WARNING: This deletes all organizations and their related data

-- First, identify superuser (platform admin)
-- Platform admins are users with a PlatformAdmin record

-- Delete all organizations (cascade will handle related data)
-- This will cascade delete all business data including:
-- - Stores
-- - Products, Categories
-- - Customers, Suppliers
-- - Orders, PurchaseOrders
-- - Inventory data
-- - Memberships (but keep User records)
-- - Everything else tied to Organization

DELETE FROM "Organization" 
WHERE id NOT IN (
  -- Keep organizations if any user in it is a platform admin
  SELECT DISTINCT org.id 
  FROM "Organization" org
  JOIN "OrganizationMembership" om ON org.id = om."organizationId"
  JOIN "User" u ON om."userId" = u.id
  JOIN "PlatformAdmin" pa ON u.id = pa."userId"
);

-- Clean up any remaining data not cascaded
-- Remove orphaned auth tokens
DELETE FROM "AuthToken" 
WHERE "userId" NOT IN (SELECT id FROM "User");

-- Remove orphaned sessions
DELETE FROM "Session" 
WHERE "userId" NOT IN (SELECT id FROM "User");

-- Remove orphaned accounts (OAuth/social login)
DELETE FROM "Account" 
WHERE "userId" NOT IN (SELECT id FROM "User");

-- Remove login throttle entries (cleanup)
DELETE FROM "LoginThrottle" 
WHERE "expiresAt" < NOW();

-- Verify superuser accounts still exist
SELECT id, email, name, (SELECT COUNT(*) FROM "PlatformAdmin" WHERE "userId" = "User".id) as is_platform_admin
FROM "User" 
WHERE id IN (SELECT "userId" FROM "PlatformAdmin")
OR email LIKE '%admin%'
ORDER BY "createdAt" DESC;

-- Show final statistics
SELECT 
  'Organizations' as table_name, COUNT(*) as count FROM "Organization"
UNION ALL
SELECT 'Users', COUNT(*) FROM "User"
UNION ALL
SELECT 'Stores', COUNT(*) FROM "Store"
UNION ALL
SELECT 'Products', COUNT(*) FROM "Product"
UNION ALL
SELECT 'Customers', COUNT(*) FROM "Customer"
UNION ALL
SELECT 'Orders', COUNT(*) FROM "Order"
ORDER BY table_name;
