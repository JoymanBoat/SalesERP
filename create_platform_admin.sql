-- Create platform admin user account
INSERT INTO "User" (
  id, 
  email, 
  name, 
  "emailVerified", 
  "passwordHash", 
  "createdAt", 
  "updatedAt"
) VALUES (
  gen_random_uuid(),
  'joyman@rocketmail.com',
  'Platform Admin - Joyman',
  NOW(),
  -- This is bcrypt hash for password: "password123"
  '$2b$12$qYcPi.xECDrNqH.sxJZEKeS0eFtL1FsqNfwYV5H8sQNqKvR/9GxBu',
  NOW(),
  NOW()
)
ON CONFLICT (email) DO NOTHING;

-- Make this user a platform admin
INSERT INTO "PlatformAdmin" (userId, "createdAt")
SELECT id, NOW() FROM "User" 
WHERE email = 'joyman@rocketmail.com'
ON CONFLICT (userId) DO NOTHING;

-- Verify the account was created
SELECT 'Platform Admin Account Created Successfully' as status;
SELECT u.id, u.email, u.name, 
  CASE WHEN pa.userId IS NOT NULL THEN 'YES' ELSE 'NO' END as is_platform_admin
FROM "User" u
LEFT JOIN "PlatformAdmin" pa ON u.id = pa.userId
WHERE u.email = 'joyman@rocketmail.com';
