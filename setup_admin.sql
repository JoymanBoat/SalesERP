-- Check if user exists
SELECT id, email, name FROM "User" WHERE email = 'joyman@rocketmail.com';

-- If not, insert it
INSERT INTO "User" (id, email, name, "emailVerified", "passwordHash", "createdAt", "updatedAt")
VALUES (
  gen_random_uuid(),
  'joyman@rocketmail.com',
  'Platform Admin',
  NOW(),
  '$2b$12$qYcPi.xECDrNqH.sxJZEKeS0eFtL1FsqNfwYV5H8sQNqKvR/9GxBu',
  NOW(),
  NOW()
)
ON CONFLICT (email) DO UPDATE SET "updatedAt" = NOW()
RETURNING id, email;

-- Now make them a platform admin
INSERT INTO "PlatformAdmin" (userId, "createdAt")
SELECT id FROM "User" WHERE email = 'joyman@rocketmail.com'
ON CONFLICT (userId) DO NOTHING
RETURNING userId;

-- Verify
SELECT COUNT(*) FROM "PlatformAdmin";
