-- Check user permissions and roles for admin@qorebit.com

-- 1. Check if user exists and their is_superuser status
SELECT 
    id,
    email,
    full_name,
    is_superuser,
    status,
    account_type
FROM "user"
WHERE email = 'admin@qorebit.com';

-- 2. Check user's roles
SELECT 
    u.email,
    r.name as role_name,
    r.description
FROM "user" u
JOIN user_role ur ON u.id = ur.user_id
JOIN role r ON ur.role_id = r.id
WHERE u.email = 'admin@qorebit.com';

-- 3. Check permissions for platform_super_admin role
SELECT 
    r.name as role_name,
    p.name as permission_name,
    rp.allowed
FROM role r
JOIN role_permission rp ON r.id = rp.role_id
JOIN permission p ON rp.permission_id = p.id
WHERE r.name = 'platform_super_admin'
AND p.name = 'platform:view_audit_logs';

-- 4. Check if user has the specific permission through their roles
SELECT DISTINCT
    u.email,
    p.name as permission_name,
    rp.allowed
FROM "user" u
JOIN user_role ur ON u.id = ur.user_id
JOIN role r ON ur.role_id = r.id
JOIN role_permission rp ON r.id = rp.role_id
JOIN permission p ON rp.permission_id = p.id
WHERE u.email = 'admin@qorebit.com'
AND p.name = 'platform:view_audit_logs';
