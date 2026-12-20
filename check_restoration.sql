-- Check which table exists
SELECT table_name FROM information_schema.tables 
WHERE table_name IN ('Product', 'Item') 
AND table_schema = 'public'
ORDER BY table_name;

-- Check Organization count
SELECT COUNT(*) as organization_count FROM "Organization";

-- Check User email (to verify superuser restored)
SELECT email, role FROM "User" LIMIT 5;
