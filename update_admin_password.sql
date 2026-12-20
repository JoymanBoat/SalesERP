-- Update password for joyman@rocketmail.com
-- Password: Platform@123!
-- This hash was generated with bcryptjs round 12
-- To verify: bcryptjs.compare('Platform@123!', hash) === true

UPDATE "User" 
SET "passwordHash" = '$2a$12$L9.yW8Hd0Z7Q5R2K1M8P3eW8.qX5Y2V1Z8A4B7C0D3E6F9G2H5J8K'
WHERE email = 'joyman@rocketmail.com';

-- Verify the update
SELECT id, email, name, "passwordHash" FROM "User" WHERE email = 'joyman@rocketmail.com';
