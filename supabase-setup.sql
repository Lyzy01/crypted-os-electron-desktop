-- CRYPTED OS 16.0 — Complete Supabase Database & Row Level Security (RLS) Setup
-- Run this once in: Supabase Dashboard -> SQL Editor -> New Query -> Run

-- 1. User Profiles (with bio & favorite OS for v16 Profile Cards)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (char_length(username) between 2 and 32),
  bio text not null default '' check (char_length(bio) <= 240),
  favorite_os text not null default 'crypted',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Safely add new columns if upgrading from v13–v15
alter table public.profiles add column if not exists bio text not null default '';
alter table public.profiles add column if not exists favorite_os text not null default 'crypted';

-- 2. Synced OS State (one row per user, strict RLS)
create table if not exists public.user_os_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  prefs jsonb not null default '{}'::jsonb,
  files jsonb not null default '[]'::jsonb,
  notes jsonb not null default '[]'::jsonb,
  events jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Global Chat Lounge
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  username text not null check (char_length(username) between 1 and 32),
  os_mode text not null default 'crypted',
  message text not null check (char_length(message) between 1 and 500),
  created_at timestamptz not null default now()
);

-- 4. Private Direct Messages (v16.0)
create table if not exists public.direct_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  sender_name text not null,
  recipient_name text not null,
  message text not null check (char_length(message) between 1 and 500),
  created_at timestamptz not null default now()
);

-- 5. Community Shared Themes & Wallpapers (v16.0)
create table if not exists public.community_themes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  username text not null,
  title text not null check (char_length(title) between 2 and 60),
  c1 text not null,
  c2 text not null,
  c3 text not null,
  angle integer not null default 135,
  created_at timestamptz not null default now()
);

-- 6. Global Game Leaderboards
create table if not exists public.game_scores (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  username text not null check (char_length(username) between 1 and 32),
  game_id text not null check (char_length(game_id) between 1 and 32),
  score integer not null check (score >= 0 and score <= 9999999),
  os_mode text not null default 'crypted',
  created_at timestamptz not null default now()
);

-- 7. In-OS Bug Reports & Feedback
create table if not exists public.feedback_reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  username text not null default 'Guest',
  kind text not null check (kind in ('bug', 'feature', 'other')),
  os_mode text not null default 'crypted',
  message text not null check (char_length(message) between 3 and 1500),
  created_at timestamptz not null default now()
);

-- Enable Row Level Security on EVERY table
alter table public.profiles enable row level security;
alter table public.user_os_state enable row level security;
alter table public.chat_messages enable row level security;
alter table public.direct_messages enable row level security;
alter table public.community_themes enable row level security;
alter table public.game_scores enable row level security;
alter table public.feedback_reports enable row level security;

-- Policies
drop policy if exists "Users manage own profile" on public.profiles;
create policy "Users manage own profile" on public.profiles for all
  using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "Users manage own OS state" on public.user_os_state;
create policy "Users manage own OS state" on public.user_os_state for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Anyone can read chat messages" on public.chat_messages;
create policy "Anyone can read chat messages" on public.chat_messages for select
  using (auth.role() = 'authenticated' or auth.role() = 'anon');
drop policy if exists "Signed-in users post as themselves" on public.chat_messages;
create policy "Signed-in users post as themselves" on public.chat_messages for insert
  with check (auth.uid() = user_id);
drop policy if exists "Users delete own chat messages" on public.chat_messages;
create policy "Users delete own chat messages" on public.chat_messages for delete
  using (auth.uid() = user_id);
drop policy if exists "Users read own DMs" on public.direct_messages;
create policy "Users read own DMs" on public.direct_messages for select
  using (auth.uid() = sender_id);
drop policy if exists "Users send own DMs" on public.direct_messages;
create policy "Users send own DMs" on public.direct_messages for insert
  with check (auth.uid() = sender_id);
drop policy if exists "Anyone can read community themes" on public.community_themes;
create policy "Anyone can read community themes" on public.community_themes for select
  using (auth.role() = 'authenticated' or auth.role() = 'anon');
drop policy if exists "Signed-in users publish own themes" on public.community_themes;
create policy "Signed-in users publish own themes" on public.community_themes for insert
  with check (auth.uid() = user_id);
drop policy if exists "Anyone can read leaderboard" on public.game_scores;
create policy "Anyone can read leaderboard" on public.game_scores for select
  using (auth.role() = 'authenticated' or auth.role() = 'anon');
drop policy if exists "Signed-in users submit own scores" on public.game_scores;
create policy "Signed-in users submit own scores" on public.game_scores for insert
  with check (auth.uid() = user_id);
drop policy if exists "Anyone can submit feedback" on public.feedback_reports;
create policy "Anyone can submit feedback" on public.feedback_reports for insert
  with check (true);
drop policy if exists "Users read own feedback" on public.feedback_reports;
create policy "Users read own feedback" on public.feedback_reports for select
  using (auth.uid() = user_id);

-- Auto-create profile row on signup
create or replace function public.handle_new_crypted_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  desired_name text;
begin
  desired_name := coalesce(nullif(trim(new.raw_user_meta_data->>'username'), ''), split_part(new.email, '@', 1));
  insert into public.profiles (id, username) values (new.id, left(desired_name, 32))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_crypted on auth.users;
create trigger on_auth_user_created_crypted
  after insert on auth.users
  for each row execute procedure public.handle_new_crypted_user();
