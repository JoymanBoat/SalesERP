CREATE TYPE "LocationType" AS ENUM ('SHOP', 'WAREHOUSE');
ALTER TYPE "MembershipRole" ADD VALUE 'WAREHOUSE_STAFF';
ALTER TABLE "Store" ADD COLUMN "type" "LocationType" NOT NULL DEFAULT 'SHOP';
ALTER TABLE "SubscriptionPackage" ADD COLUMN "maxWarehouses" INTEGER DEFAULT 1;
ALTER TABLE "SubscriptionPackage" ADD CONSTRAINT "SubscriptionPackage_maxWarehouses_check" CHECK ("maxWarehouses" IS NULL OR "maxWarehouses" > 0);

CREATE TABLE "StockShipment" (
  "id" TEXT NOT NULL,
  "organizationId" TEXT NOT NULL,
  "fromStoreId" TEXT NOT NULL,
  "toStoreId" TEXT NOT NULL,
  "createdById" TEXT,
  "reason" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "StockShipment_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "StockShipment_different_locations_check" CHECK ("fromStoreId" <> "toStoreId"),
  CONSTRAINT "StockShipment_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "StockShipment_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT "StockShipment_organizationId_fromStoreId_fkey" FOREIGN KEY ("organizationId", "fromStoreId") REFERENCES "Store"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "StockShipment_organizationId_toStoreId_fkey" FOREIGN KEY ("organizationId", "toStoreId") REFERENCES "Store"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "StockShipment_organizationId_id_key" ON "StockShipment"("organizationId", "id");
CREATE INDEX "StockShipment_organizationId_fromStoreId_createdAt_idx" ON "StockShipment"("organizationId", "fromStoreId", "createdAt");
CREATE INDEX "StockShipment_organizationId_toStoreId_createdAt_idx" ON "StockShipment"("organizationId", "toStoreId", "createdAt");

CREATE TABLE "StockShipmentItem" (
  "id" TEXT NOT NULL,
  "organizationId" TEXT NOT NULL,
  "shipmentId" TEXT NOT NULL,
  "variantId" TEXT NOT NULL,
  "quantity" INTEGER NOT NULL,
  "receivedQuantity" INTEGER NOT NULL DEFAULT 0,
  "lostQuantity" INTEGER NOT NULL DEFAULT 0,
  CONSTRAINT "StockShipmentItem_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "StockShipmentItem_quantities_check" CHECK ("quantity" > 0 AND "receivedQuantity" >= 0 AND "lostQuantity" >= 0 AND "receivedQuantity"::BIGINT + "lostQuantity"::BIGINT <= "quantity"),
  CONSTRAINT "StockShipmentItem_organizationId_shipmentId_fkey" FOREIGN KEY ("organizationId", "shipmentId") REFERENCES "StockShipment"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "StockShipmentItem_organizationId_variantId_fkey" FOREIGN KEY ("organizationId", "variantId") REFERENCES "ProductVariant"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "StockShipmentItem_shipmentId_variantId_key" ON "StockShipmentItem"("shipmentId", "variantId");

CREATE TABLE "StockShipmentRequest" (
  "organizationId" TEXT NOT NULL,
  "key" TEXT NOT NULL,
  "actorId" TEXT NOT NULL,
  "payloadHash" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "StockShipmentRequest_pkey" PRIMARY KEY ("organizationId", "key"),
  CONSTRAINT "StockShipmentRequest_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
