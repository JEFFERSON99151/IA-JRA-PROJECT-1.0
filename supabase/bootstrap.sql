-- Optional cloud backup schema for IA JRA PROJECT.
-- Run in the Supabase SQL Editor after creating a project.
-- Every row is owned by one authenticated Supabase user.

create table if not exists public.jra_user_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  backup jsonb not null default '{}'::jsonb
    check (jsonb_typeof(backup) = 'object'),
  updated_at timestamptz not null default now()
);

alter table public.jra_user_backups enable row level security;

revoke all on table public.jra_user_backups from anon;
grant select, insert, update, delete
  on table public.jra_user_backups to authenticated;

drop policy if exists "JRA users read own backup" on public.jra_user_backups;
create policy "JRA users read own backup"
  on public.jra_user_backups
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "JRA users insert own backup" on public.jra_user_backups;
create policy "JRA users insert own backup"
  on public.jra_user_backups
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "JRA users update own backup" on public.jra_user_backups;
create policy "JRA users update own backup"
  on public.jra_user_backups
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "JRA users delete own backup" on public.jra_user_backups;
create policy "JRA users delete own backup"
  on public.jra_user_backups
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);
