-- AlterEnum
ALTER TYPE "PaymentMode" ADD VALUE 'OTHER';

-- AlterTable
ALTER TABLE "PaymentModeSetting" ADD COLUMN "customName" TEXT;
