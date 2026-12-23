-- unADHD — Supabase schema for accounts + Pro entitlement.
-- Run this once in your Supabase project: SQL Editor ▸ New query ▸ paste ▸ Run.
--
-- SECURITY NOTE: `is_pro` is READ-ONLY to the client. A signed-in user can read
-- their own Pro flag but can NEVER set it (otherwise anyone could grant themselves
-- Pro). It is flipped only by the server — a later step that verifies the Apple
-- (and, later, Google / Stripe) purchase and writes is_pro with the service_role
-- key. For now you can toggle it by hand in Table Editor to test cross-device Pro.

-- One profile row per auth user.
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  is_pro      boolean not null default false,
  updated_at  timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- A user may READ only their own profile. No client UPDATE/INSERT on purpose —
-- is_pro is server-controlled.
drop policy if exists "read own profile" on public.profiles;
create policy "read own profile" on public.profiles
  for select using (auth.uid() = id);

-- Auto-create a profile (is_pro = false) whenever a new user signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id) values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- NEXT (queue sync, a later PR): an `intents` table the user can read/write for
-- their own rows, synced across devices. Sketch, not required yet:
--
-- create table public.intents (
--   id uuid primary key default gen_random_uuid(),
--   user_id uuid not null references auth.users(id) on delete cascade,
--   title text not null,
--   target text not null,
--   done boolean not null default false,
--   position int not null default 0,
--   updated_at timestamptz not null default now()
-- );
-- alter table public.intents enable row level security;
-- create policy "own intents" on public.intents
--   for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
