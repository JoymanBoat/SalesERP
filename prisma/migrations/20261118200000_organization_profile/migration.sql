CREATE TABLE "OrganizationProfile" (
    "organizationId" TEXT NOT NULL,
    "address" TEXT,
    "phone" TEXT,
    "email" TEXT,
    "taxId" TEXT,
    "logo" BYTEA,
    "logoType" TEXT,

    CONSTRAINT "OrganizationProfile_pkey" PRIMARY KEY ("organizationId"),
    CONSTRAINT "OrganizationProfile_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
