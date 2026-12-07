CREATE TYPE "PackagingTypeKind" AS ENUM ('UNIT', 'PACKAGE');

CREATE TABLE "PackagingType" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "kind" "PackagingTypeKind" NOT NULL,
    "name" TEXT NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT true,
    CONSTRAINT "PackagingType_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "PackagingType_name_check" CHECK (length(trim("name")) BETWEEN 1 AND 40)
);

CREATE UNIQUE INDEX "PackagingType_organizationId_kind_name_key" ON "PackagingType"("organizationId", "kind", "name");
ALTER TABLE "PackagingType" ADD CONSTRAINT "PackagingType_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;
