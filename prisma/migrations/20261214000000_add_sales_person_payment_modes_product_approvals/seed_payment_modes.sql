-- Insert default CASH payment mode for all existing organizations
INSERT INTO "PaymentModeSetting" (id, "organizationId", mode, enabled, "displayOrder", "createdAt", "updatedAt")
SELECT
  concat('paymode-', "id", '-CASH') as id,
  "id" as "organizationId",
  'CASH' as mode,
  true as enabled,
  0 as "displayOrder",
  NOW() as "createdAt",
  NOW() as "updatedAt"
FROM "Organization"
WHERE NOT EXISTS (
  SELECT 1 FROM "PaymentModeSetting"
  WHERE "organizationId" = "Organization"."id"
);
