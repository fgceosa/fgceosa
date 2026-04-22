-- Add platform:view_audit_logs permission to platform_admin role

-- First, get the IDs we need
WITH role_info AS (
    SELECT id FROM role WHERE name = 'platform_admin'
),
perm_info AS (
    SELECT id FROM permission WHERE name = 'platform:view_audit_logs'
)
-- Insert the role-permission mapping if it doesn't exist
INSERT INTO role_permission (role_id, permission_id, allowed)
SELECT r.id, p.id, true
FROM role_info r, perm_info p
WHERE NOT EXISTS (
    SELECT 1 FROM role_permission rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
);
