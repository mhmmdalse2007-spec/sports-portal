-- Sports Portal staging foundation
-- Apply ONLY in the dedicated Supabase staging project.
-- No production data is copied by this migration.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role text not null default 'student'
    check (role in ('admin','teacher','student')),
  halaqa_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.halaqas (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  teacher_user_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

alter table public.profiles
  add constraint profiles_halaqa_fk
  foreign key (halaqa_id) references public.halaqas(id) on delete set null;

create table if not exists public.tournaments (
  id text primary key,
  name text not null,
  sport text not null default '',
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- JSON payload is an interim compatibility layer for the existing static app.
-- Move individual records into normalized tables after the data audit.
create table if not exists public.tournament_payloads (
  tournament_id text primary key references public.tournaments(id) on delete cascade,
  payload jsonb not null,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table if not exists public.halaqa_messages (
  id uuid primary key default gen_random_uuid(),
  halaqa_id uuid not null references public.halaqas(id) on delete cascade,
  sender_user_id uuid not null references auth.users(id) on delete cascade,
  message text not null check (char_length(message) between 1 and 4000),
  created_at timestamptz not null default now()
);

create table if not exists public.objections (
  id uuid primary key default gen_random_uuid(),
  halaqa_id uuid not null references public.halaqas(id) on delete cascade,
  submitted_by uuid not null references auth.users(id) on delete cascade,
  subject text not null,
  details text not null,
  status text not null default 'open' check (status in ('open','reviewing','resolved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.current_user_role()
returns text language sql stable security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid()
$$;

create or replace function public.current_user_halaqa()
returns uuid language sql stable security definer
set search_path = public
as $$
  select halaqa_id from public.profiles where id = auth.uid()
$$;

alter table public.profiles enable row level security;
alter table public.halaqas enable row level security;
alter table public.tournaments enable row level security;
alter table public.tournament_payloads enable row level security;
alter table public.halaqa_messages enable row level security;
alter table public.objections enable row level security;

-- Users may read their own profile. Admin role is provisioned manually by a trusted
-- project owner; users cannot promote themselves through client-side updates.
create policy "profile read self or admin" on public.profiles
for select to authenticated
using (id = auth.uid() or public.current_user_role() = 'admin');

create policy "profile update self limited" on public.profiles
for update to authenticated
using (id = auth.uid())
with check (
  id = auth.uid()
  and role = (select p.role from public.profiles p where p.id = auth.uid())
  and halaqa_id is not distinct from (select p.halaqa_id from public.profiles p where p.id = auth.uid())
);

create policy "halaqa read own or admin" on public.halaqas
for select to authenticated
using (
  public.current_user_role() = 'admin'
  or id = public.current_user_halaqa()
  or teacher_user_id = auth.uid()
);

create policy "admin manage halaqas" on public.halaqas
for all to authenticated
using (public.current_user_role() = 'admin')
with check (public.current_user_role() = 'admin');

create policy "published tournaments public read" on public.tournaments
for select to anon, authenticated
using (is_published = true or public.current_user_role() = 'admin');

create policy "admin manage tournaments" on public.tournaments
for all to authenticated
using (public.current_user_role() = 'admin')
with check (public.current_user_role() = 'admin');

create policy "published payload public read" on public.tournament_payloads
for select to anon, authenticated
using (
  exists (
    select 1 from public.tournaments t
    where t.id = tournament_id and t.is_published = true
  )
  or public.current_user_role() = 'admin'
);

create policy "admin manage payloads" on public.tournament_payloads
for all to authenticated
using (public.current_user_role() = 'admin')
with check (public.current_user_role() = 'admin');

create policy "members read own halaqa messages" on public.halaqa_messages
for select to authenticated
using (
  public.current_user_role() = 'admin'
  or halaqa_id = public.current_user_halaqa()
);

create policy "members send to own halaqa" on public.halaqa_messages
for insert to authenticated
with check (
  sender_user_id = auth.uid()
  and halaqa_id = public.current_user_halaqa()
);

create policy "admin moderate messages" on public.halaqa_messages
for delete to authenticated
using (public.current_user_role() = 'admin');

create policy "submit objection for own halaqa" on public.objections
for insert to authenticated
with check (
  submitted_by = auth.uid()
  and halaqa_id = public.current_user_halaqa()
);

create policy "read own halaqa objections admin or submitter" on public.objections
for select to authenticated
using (
  public.current_user_role() = 'admin'
  or (submitted_by = auth.uid() and halaqa_id = public.current_user_halaqa())
);

create policy "admin manage objections" on public.objections
for update to authenticated
using (public.current_user_role() = 'admin')
with check (public.current_user_role() = 'admin');

grant usage on schema public to anon, authenticated;
grant select on public.tournaments, public.tournament_payloads to anon, authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, delete on public.halaqa_messages to authenticated;
grant select, insert, update on public.objections to authenticated;
grant select, insert, update, delete on public.halaqas to authenticated;
grant select, insert, update, delete on public.tournaments, public.tournament_payloads to authenticated;

-- IMPORTANT: Do not expose service_role keys in the browser.
-- Create the first admin profile from the SQL Editor only after the owner's
-- Auth user exists, e.g.:
-- insert into public.profiles (id, display_name, role)
-- values ('AUTH-USER-UUID', 'Portal Admin', 'admin');
