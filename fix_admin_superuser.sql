-- Fix: Set is_superuser=true for admin@qorebit.com
-- This will allow the user to bypass all permission checks

UPDATE "user"
SET is_superuser = true
WHERE email = 'admin@qorebit.com';

-- Verify the update
SELECT 
    email,
    full_name,
    is_superuser,
    status,
    account_type
FROM "user"
WHERE email = 'admin@qorebit.com';
