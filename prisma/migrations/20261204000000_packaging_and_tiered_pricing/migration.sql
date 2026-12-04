-- CreateEnum SellMode
CREATE TYPE "SellMode" AS ENUM ('UNIT_ONLY', 'PACKAGE_ONLY', 'BOTH');

-- AlterTable ProductVariant
ALTER TABLE "ProductVariant"
ADD COLUMN "baseUnitName" TEXT NOT NULL DEFAULT 'unit',
ADD COLUMN "packageUnitName" TEXT,
ADD COLUMN "unitsPerPackage" INTEGER NOT NULL DEFAULT 1,
ADD COLUMN "sellMode" "SellMode" NOT NULL DEFAULT 'UNIT_ONLY',
ADD COLUMN "singleUnitPrice" DECIMAL(12,2);

-- Backfill singleUnitPrice from existing unitPrice
UPDATE "ProductVariant"
SET "singleUnitPrice" = "unitPrice"
WHERE "singleUnitPrice" IS NULL;

-- Make singleUnitPrice NOT NULL after backfill
ALTER TABLE "ProductVariant"
ALTER COLUMN "singleUnitPrice" SET NOT NULL;

-- Add validation constraints for ProductVariant packaging fields
ALTER TABLE "ProductVariant"
ADD CONSTRAINT "ProductVariant_unitsPerPackage_positive" CHECK ("unitsPerPackage" > 0),
ADD CONSTRAINT "ProductVariant_baseUnitName_not_empty" CHECK ("baseUnitName" != ''),
ADD CONSTRAINT "ProductVariant_packageUnitName_not_empty" CHECK ("packageUnitName" IS NULL OR "packageUnitName" != '');

-- AlterTable OrderItem
ALTER TABLE "OrderItem"
ADD COLUMN "packages" INTEGER,
ADD COLUMN "looseUnits" INTEGER,
ADD COLUMN "packageUnitName" TEXT,
ADD COLUMN "baseUnitName" TEXT,
ADD COLUMN "appliedTierMin" INTEGER,
ADD COLUMN "appliedTierPrice" DECIMAL(12,2);

-- Add validation constraints for OrderItem packaging fields
ALTER TABLE "OrderItem"
ADD CONSTRAINT "OrderItem_packages_non_negative" CHECK ("packages" IS NULL OR "packages" >= 0),
ADD CONSTRAINT "OrderItem_looseUnits_non_negative" CHECK ("looseUnits" IS NULL OR "looseUnits" >= 0),
ADD CONSTRAINT "OrderItem_appliedTierMin_positive" CHECK ("appliedTierMin" IS NULL OR "appliedTierMin" > 0);

-- CreateTable ProductPricingTier
CREATE TABLE "ProductPricingTier" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "variantId" TEXT NOT NULL,
    "minPackages" INTEGER NOT NULL,
    "maxPackages" INTEGER,
    "pricePerPackage" DECIMAL(12,2) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ProductPricingTier_pkey" PRIMARY KEY ("id")
);

-- Add foreign keys for ProductPricingTier
ALTER TABLE "ProductPricingTier" ADD CONSTRAINT "ProductPricingTier_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES "ProductVariant"("id") ON DELETE CASCADE;
ALTER TABLE "ProductPricingTier" ADD CONSTRAINT "ProductPricingTier_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE;

-- Add validation constraints for ProductPricingTier
ALTER TABLE "ProductPricingTier"
ADD CONSTRAINT "ProductPricingTier_minPackages_positive" CHECK ("minPackages" > 0),
ADD CONSTRAINT "ProductPricingTier_maxPackages_valid" CHECK ("maxPackages" IS NULL OR "maxPackages" > 0),
ADD CONSTRAINT "ProductPricingTier_maxPackages_gte_minPackages" CHECK ("maxPackages" IS NULL OR "maxPackages" >= "minPackages");

-- CreateIndex ProductPricingTier unique index
CREATE UNIQUE INDEX "ProductPricingTier_variantId_minPackages_key" ON "ProductPricingTier"("variantId", "minPackages");

-- CreateIndex ProductPricingTier lookup indexes
CREATE INDEX "ProductPricingTier_organizationId_variantId_idx" ON "ProductPricingTier"("organizationId", "variantId");
CREATE INDEX "ProductPricingTier_variantId_minPackages_idx" ON "ProductPricingTier"("variantId", "minPackages");
