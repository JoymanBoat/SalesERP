CREATE TYPE "StockApprovalType" AS ENUM ('ADJUSTMENT', 'COUNT', 'DAMAGE');
CREATE TYPE "StockApprovalStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED');

ALTER TABLE "InventoryLevel" ADD COLUMN "stockRevision" BIGINT NOT NULL DEFAULT 0;
CREATE FUNCTION increment_stock_revision() RETURNS trigger AS $$
BEGIN
  IF NEW."quantity" IS DISTINCT FROM OLD."quantity" THEN
    NEW."stockRevision" := OLD."stockRevision" + 1;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER "InventoryLevel_stock_revision"
BEFORE UPDATE ON "InventoryLevel"
FOR EACH ROW EXECUTE FUNCTION increment_stock_revision();

CREATE TABLE "StockApprovalRequest" (
  "id" TEXT NOT NULL,
  "organizationId" TEXT NOT NULL,
  "storeId" TEXT NOT NULL,
  "variantId" TEXT NOT NULL,
  "requestedById" TEXT,
  "decidedById" TEXT,
  "requestKey" TEXT NOT NULL,
  "payloadHash" TEXT NOT NULL,
  "type" "StockApprovalType" NOT NULL,
  "status" "StockApprovalStatus" NOT NULL DEFAULT 'PENDING',
  "quantity" INTEGER NOT NULL,
  "expectedQuantity" INTEGER,
  "stockRevision" BIGINT,
  "inventoryLevelId" TEXT,
  "reason" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "decidedAt" TIMESTAMP(3),
  CONSTRAINT "StockApprovalRequest_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "StockApprovalRequest_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "StockApprovalRequest_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES "Store"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "StockApprovalRequest_organizationId_variantId_fkey" FOREIGN KEY ("organizationId", "variantId") REFERENCES "ProductVariant"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "StockApprovalRequest_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT "StockApprovalRequest_decidedById_fkey" FOREIGN KEY ("decidedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT "StockApprovalRequest_details_check" CHECK (
    ("type" = 'COUNT' AND "quantity" >= 0 AND "expectedQuantity" IS NOT NULL AND "stockRevision" IS NOT NULL AND "inventoryLevelId" IS NOT NULL)
    OR ("type" = 'DAMAGE' AND "quantity" > 0 AND "expectedQuantity" IS NULL AND "stockRevision" IS NULL AND "inventoryLevelId" IS NULL)
    OR ("type" = 'ADJUSTMENT' AND "quantity" <> 0 AND "expectedQuantity" IS NULL AND "stockRevision" IS NULL AND "inventoryLevelId" IS NULL)
  ),
  CONSTRAINT "StockApprovalRequest_decision_check" CHECK (
    ("status" = 'PENDING' AND "decidedAt" IS NULL AND "decidedById" IS NULL)
    OR ("status" <> 'PENDING' AND "decidedAt" IS NOT NULL)
  )
);
CREATE UNIQUE INDEX "StockApprovalRequest_organizationId_requestKey_key" ON "StockApprovalRequest"("organizationId", "requestKey");
CREATE INDEX "StockApprovalRequest_organizationId_storeId_status_createdAt_idx" ON "StockApprovalRequest"("organizationId", "storeId", "status", "createdAt");
