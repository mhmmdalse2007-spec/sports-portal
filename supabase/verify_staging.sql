-- Run after staging_schema.sql in Supabase SQL Editor.
-- Expected: all six tables exist, RLS enabled, and policies are present.

select
  c.relname as table_name,
  c.relrowsecurity as rls_enabled
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname in (
    'profiles','halaqas','tournaments',
    'tournament_payloads','halaqa_messages','objections'
  )
order by c.relname;

select
  tablename,
  policyname,
  cmd,
  roles
from pg_policies
where schemaname = 'public'
  and tablename in (
    'profiles','halaqas','tournaments',
    'tournament_payloads','halaqa_messages','objections'
  )
order by tablename, policyname;

-- Must return zero rows: no user may be provisioned as admin accidentally.
select id, display_name, role, halaqa_id
from public.profiles
order by created_at desc;
