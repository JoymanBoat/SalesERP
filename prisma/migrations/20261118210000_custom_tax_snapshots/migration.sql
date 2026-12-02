CREATE TABLE "CustomTaxSetting" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "rate" DECIMAL(5,2) NOT NULL,
    "effectiveFrom" DATE NOT NULL,
    "endsBefore" DATE,
    "createdById" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "CustomTaxSetting_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "CustomTaxSetting_date_check" CHECK ("endsBefore" IS NULL OR "endsBefore" >= "effectiveFrom"),
    CONSTRAINT "CustomTaxSetting_rate_check" CHECK ("rate" >= 0 AND "rate" <= 100),
    CONSTRAINT "CustomTaxSetting_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX "CustomTaxSetting_organizationId_effectiveFrom_idx" ON "CustomTaxSetting"("organizationId", "effectiveFrom");

CREATE TABLE "OrderCustomTax" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "rate" DECIMAL(5,2) NOT NULL,
    "amount" DECIMAL(12,2) NOT NULL,
    CONSTRAINT "OrderCustomTax_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "OrderCustomTax_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES "Order"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE INDEX "OrderCustomTax_orderId_idx" ON "OrderCustomTax"("orderId");
