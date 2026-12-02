CREATE TABLE "ExpenseCategory" (
  "id" TEXT NOT NULL,
  "organizationId" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  CONSTRAINT "ExpenseCategory_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "ExpenseCategory_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX "ExpenseCategory_organizationId_name_key" ON "ExpenseCategory"("organizationId", "name");
INSERT INTO "ExpenseCategory" ("id", "organizationId", "name")
SELECT 'c' || md5("organizationId" || ':' || "category"), "organizationId", "category"
FROM "Expense" GROUP BY "organizationId", "category";
