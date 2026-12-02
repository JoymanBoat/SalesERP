CREATE TABLE "Expense" (
  "id" TEXT NOT NULL,
  "organizationId" TEXT NOT NULL,
  "storeId" TEXT NOT NULL,
  "createdById" TEXT,
  "requestKey" TEXT NOT NULL,
  "payloadHash" TEXT NOT NULL,
  "date" DATE NOT NULL,
  "description" TEXT NOT NULL,
  "category" TEXT NOT NULL,
  "amount" DECIMAL(12,2) NOT NULL,
  "note" TEXT,
  "receipt" BYTEA,
  "receiptType" TEXT,
  "revision" INTEGER NOT NULL DEFAULT 0,
  "voidedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Expense_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Expense_amount_check" CHECK ("amount" > 0),
  CONSTRAINT "Expense_receipt_check" CHECK (("receipt" IS NULL AND "receiptType" IS NULL) OR ("receipt" IS NOT NULL AND "receiptType" IN ('image/png', 'image/jpeg', 'application/pdf'))),
  CONSTRAINT "Expense_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Expense_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES "Store"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "Expense_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "Expense_organizationId_requestKey_key" ON "Expense"("organizationId", "requestKey");
CREATE INDEX "Expense_organizationId_storeId_date_id_idx" ON "Expense"("organizationId", "storeId", "date", "id");
