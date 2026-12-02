CREATE TABLE "PosApprovalRequest" (
  "id" TEXT NOT NULL PRIMARY KEY,
  "organizationId" TEXT NOT NULL,
  "storeId" TEXT NOT NULL,
  "registerId" TEXT NOT NULL,
  "orderId" TEXT NOT NULL,
  "requestedById" TEXT NOT NULL REFERENCES "User"("id") ON DELETE RESTRICT,
  "decidedById" TEXT REFERENCES "User"("id") ON DELETE SET NULL,
  "type" TEXT NOT NULL CHECK ("type" IN ('REFUND', 'RETURN', 'VOID')),
  "status" TEXT NOT NULL DEFAULT 'PENDING' CHECK ("status" IN ('PENDING', 'APPROVED', 'REJECTED')),
  "payload" JSONB NOT NULL,
  "requestKey" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "decidedAt" TIMESTAMP(3),
  FOREIGN KEY ("organizationId", "storeId", "orderId") REFERENCES "Order"("organizationId", "storeId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY ("organizationId", "storeId", "registerId") REFERENCES "PosRegister"("organizationId", "storeId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "PosApprovalRequest_organizationId_requestKey_key" ON "PosApprovalRequest"("organizationId", "requestKey");
CREATE INDEX "PosApprovalRequest_organizationId_storeId_status_createdAt_idx" ON "PosApprovalRequest"("organizationId", "storeId", "status", "createdAt");
