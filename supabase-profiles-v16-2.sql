-- CRYPTED OS 16.2 — Profiles (Avatar, Bio, Protected Roles) + Glowing Owner/Admin/Staff Banners
-- Run this once in: Supabase Dashboard -> SQL Editor -> New Query -> Run

-- 1. Add avatar_url, bio, role & favorite_os to public.profiles (safe if columns already exist)
alter table public.profiles add column if not exists avatar_url text not null default '';
alter table public.profiles add column if not exists bio text not null default '';
alter table public.profiles add column if not exists role text not null default 'member'
  check (role in ('member', 'staff', 'admin', 'owner'));
alter table public.profiles add column if not exists favorite_os text not null default 'crypted';

-- 2. Allow anyone (logged-in or guest) to READ public profile cards (avatar, bio, role, username)
--    so Global Chat & Leaderboards can display glowing Owner/Admin/Staff banners & avatars.
alter table public.profiles enable row level security;

drop policy if exists "Users manage own profile" on public.profiles;
drop policy if exists "Anyone can view public profiles" on public.profiles;
create policy "Anyone can view public profiles" on public.profiles
  for select using (true);

drop policy if exists "Users insert own profile as member" on public.profiles;
create policy "Users insert own profile as member" on public.profiles
  for insert with check (auth.uid() = id and role = 'member');

-- SECURITY: Users can update their own avatar/bio/favorite_os, NEVER escalate their own role!
drop policy if exists "Users update own profile without role change" on public.profiles;
create policy "Users update own profile without role change" on public.profiles
  for update
  using (auth.uid() = id)
  with check (
    auth.uid() = id
    and role = (select p.role from public.profiles p where p.id = auth.uid())
  );

-- 3. GRANT YOURSELF OWNER ROLE (uncomment & replace YOUR_USERNAME with your exact username):
-- update public.profiles set role = 'owner' where lower(username) = lower('YOUR_USERNAME');

-- Example for Staff / Admin later:
-- update public.profiles set role = 'admin' where lower(username) = lower('FRIEND_USERNAME');
-- update public.profiles set role = 'staff' where lower(username) = lower('MOD_USERNAME');
