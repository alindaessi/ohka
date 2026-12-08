-- Ohka : tables Supabase
-- À coller une seule fois dans Supabase > SQL Editor > New query, puis cliquer sur "Run".

create table if not exists public.counters (
  id          uuid primary key,
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  label       text not null,
  goal        integer not null default 0,
  count       integer not null default 0,
  started_at  timestamptz,
  updated_at  timestamptz not null default now(),
  deleted     boolean not null default false
);

create table if not exists public.counter_sessions (
  id          uuid primary key,
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  counter_id  uuid,
  label       text not null,
  count       integer not null default 0,
  goal        integer not null default 0,
  started_at  timestamptz,
  ended_at    timestamptz,
  updated_at  timestamptz not null default now(),
  deleted     boolean not null default false
);

create table if not exists public.chrono_sessions (
  id          uuid primary key,
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  label       text not null,
  started_at  timestamptz,
  ended_at    timestamptz,
  total_ms    bigint not null default 0,
  laps        jsonb not null default '[]'::jsonb,
  updated_at  timestamptz not null default now(),
  deleted     boolean not null default false
);

create index if not exists counters_sync         on public.counters (user_id, updated_at);
create index if not exists counter_sessions_sync on public.counter_sessions (user_id, updated_at);
create index if not exists chrono_sessions_sync  on public.chrono_sessions (user_id, updated_at);

-- Chaque utilisateur ne voit et ne modifie que ses propres données.
alter table public.counters         enable row level security;
alter table public.counter_sessions enable row level security;
alter table public.chrono_sessions  enable row level security;

drop policy if exists "own rows" on public.counters;
drop policy if exists "own rows" on public.counter_sessions;
drop policy if exists "own rows" on public.chrono_sessions;

create policy "own rows" on public.counters         for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own rows" on public.counter_sessions for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own rows" on public.chrono_sessions  for all using (user_id = auth.uid()) with check (user_id = auth.uid());
