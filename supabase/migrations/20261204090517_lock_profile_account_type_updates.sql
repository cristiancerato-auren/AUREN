-- Prevent authenticated users from promoting their own profile to admin.
-- Users may edit only their own public profile details; account_type is server-managed.
REVOKE UPDATE ON TABLE public.profiles FROM authenticated;
GRANT UPDATE (full_name, phone) ON TABLE public.profiles TO authenticated;
