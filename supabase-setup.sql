-- CRYPTED OS 13.0 — Supabase Database & Row Level Security (RLS) Setup
-- Run this once in: Supabase Dashboard -> SQL Editor -> New Query -> Run

-- 1. User Profiles table (linked to auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (char_length(username) between 2 and 32),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Synced OS State table (one row per user, strict RLS)
create table if not exists public.user_os_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  prefs jsonb not null default '{}'::jsonb,
  files jsonb not null default '[]'::jsonb,
  notes jsonb not null default '[]'::jsonb,
  events jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Enable Row Level Security (MANDATORY — prevents any cross-user data leaks)
alter table public.profiles enable row level security;
alter table public.user_os_state enable row level security;

-- 4. Strict Per-User Policies
drop policy if exists "Users manage own profile" on public.profiles;
create policy "Users manage own profile"
  on public.profiles
  for all
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "Users manage own OS state" on public.user_os_state;
create policy "Users manage own OS state"
  on public.user_os_state
  for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 5. Auto-create profile row when a user signs up (reads username from signup metadata)
create or replace function public.handle_new_crypted_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  desired_name text;
begin
  desired_name := coalesce(nullif(trim(new.raw_user_meta_data->>'username'), ''), split_part(new.email, '@', 1));
  insert into public.profiles (id, username)
  values (new.id, left(desired_name, 32))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_crypted on auth.users;
create trigger on_auth_user_created_crypted
  after insert on auth.users
  for each row execute procedure public.handle_new_crypted_user();
