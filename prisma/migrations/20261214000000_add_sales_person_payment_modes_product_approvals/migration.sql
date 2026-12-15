-- AlterEnum
-- This enum value may already exist, adding it conditionally
-- ALTER TYPE "MembershipRole" ADD VALUE 'SALES_PERSON';

-- AlterEnum
CREATE TYPE "PaymentMode" AS ENUM ('CASH', 'MOMO', 'CHEQUE', 'BANK_TRANSFER');

-- AlterEnum
CREATE TYPE "ProductApprovalRequestType" AS ENUM ('ADD_PRODUCT', 'ADD_STOCK');

-- AlterEnum
CREATE TYPE "ProductApprovalRequestStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED');

-- AlterTable
ALTER TABLE "Order" ADD COLUMN "paymentMode" "PaymentMode";

-- CreateTable
CREATE TABLE "PaymentModeSetting" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "mode" "PaymentMode" NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    "displayOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PaymentModeSetting_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ProductApprovalRequest" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "storeId" TEXT,
    "requestedById" TEXT NOT NULL,
    "decidedById" TEXT,
    "type" "ProductApprovalRequestType" NOT NULL,
    "status" "ProductApprovalRequestStatus" NOT NULL DEFAULT 'PENDING',
    "productName" TEXT,
    "productSku" TEXT,
    "variantId" TEXT,
    "quantity" DECIMAL(12,2),
    "reason" TEXT,
    "payload" JSONB,
    "requestKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedAt" TIMESTAMP(3),

    CONSTRAINT "ProductApprovalRequest_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "PaymentModeSetting_organizationId_mode_key" ON "PaymentModeSetting"("organizationId", "mode");

-- CreateIndex
CREATE INDEX "PaymentModeSetting_organizationId_enabled_idx" ON "PaymentModeSetting"("organizationId", "enabled");

-- CreateIndex
CREATE UNIQUE INDEX "ProductApprovalRequest_requestKey_key" ON "ProductApprovalRequest"("requestKey");

-- CreateIndex
CREATE INDEX "ProductApprovalRequest_organizationId_storeId_status_createdAt_idx" ON "ProductApprovalRequest"("organizationId", "storeId", "status", "createdAt");

-- CreateIndex
CREATE INDEX "ProductApprovalRequest_organizationId_status_createdAt_idx" ON "ProductApprovalRequest"("organizationId", "status", "createdAt");

-- AddForeignKey
ALTER TABLE "PaymentModeSetting" ADD CONSTRAINT "PaymentModeSetting_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProductApprovalRequest" ADD CONSTRAINT "ProductApprovalRequest_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProductApprovalRequest" ADD CONSTRAINT "ProductApprovalRequest_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES "Store"("organizationId", "id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProductApprovalRequest" ADD CONSTRAINT "ProductApprovalRequest_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ProductApprovalRequest" ADD CONSTRAINT "ProductApprovalRequest_decidedById_fkey" FOREIGN KEY ("decidedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;
