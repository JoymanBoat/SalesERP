-- Clear all test business data
-- Use session_replication_role to disable ALL triggers including FK constraints

-- Disable ALL triggers (including FK constraints)
SET session_replication_role = replica;

-- Delete all data
DELETE FROM "Payment";
DELETE FROM "Refund";
DELETE FROM "SaleReturn";
DELETE FROM "Order";
DELETE FROM "PosApprovalRequest";
DELETE FROM "StockApprovalRequest";
DELETE FROM "InventoryMovement";
DELETE FROM "InventoryLevel";
DELETE FROM "CustomerLoyaltyTransaction";
DELETE FROM "GiftCard";
DELETE FROM "Customer";
DELETE FROM "ProductVariant";
DELETE FROM "Product";
DELETE FROM "Category";
DELETE FROM "PosRegisterAssignment";
DELETE FROM "OrganizationStoreAssignment";
DELETE FROM "OrganizationMembership";
DELETE FROM "Store";
DELETE FROM "StockTransfer";
DELETE FROM "StockShipment";
DELETE FROM "StockShipmentRequest";
DELETE FROM "PurchaseOrder";
DELETE FROM "SupplierInvoice";
DELETE FROM "SupplierInvoicePayment";
DELETE FROM "SupplierCreditNote";
DELETE FROM "SupplierReturn";
DELETE FROM "SupplierFollowUp";
DELETE FROM "PosRegister";
DELETE FROM "RegisterShift";
DELETE FROM "Promotion";
DELETE FROM "PromotionProduct";
DELETE FROM "Expense";
DELETE FROM "ExpenseCategory";
DELETE FROM "AuditLog";
DELETE FROM "InAppNotification";
DELETE FROM "EmployeeInvitation";
DELETE FROM "SubscriptionPayment";
DELETE FROM "ProductPricingTier";
DELETE FROM "PackagingType";
DELETE FROM "PaymentModeSetting";
DELETE FROM "ProductApprovalRequest";
DELETE FROM "OrganizationProfile";
DELETE FROM "OrganizationSubscription";
DELETE FROM "Organization";

-- Re-enable all triggers
SET session_replication_role = default;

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
