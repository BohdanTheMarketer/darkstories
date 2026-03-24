-- Danetka – initial schema
-- Run this in your Supabase SQL editor to set up all required tables and RLS policies.

-- ──────────────────────────────────────────────────────────────────────────────
-- profiles
-- ──────────────────────────────────────────────────────────────────────────────
create table if not exists public.profiles (
    id                  uuid        primary key references auth.users (id) on delete cascade,
    name                text,
    surname             text,
    email               text,
    daily_streak        integer     not null default 0,
    last_active_date    date,
    is_premium          boolean     not null default false,
    premium_purchased_at timestamptz,
    created_at          timestamptz not null default now(),
    updated_at          timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "users_select_own_profile"
    on public.profiles for select
    using (auth.uid() = id);

create policy "users_insert_own_profile"
    on public.profiles for insert
    with check (auth.uid() = id);

create policy "users_update_own_profile"
    on public.profiles for update
    using (auth.uid() = id);

-- ──────────────────────────────────────────────────────────────────────────────
-- billing_records
-- ──────────────────────────────────────────────────────────────────────────────
create table if not exists public.billing_records (
    id              uuid        primary key default gen_random_uuid(),
    user_id         uuid        not null references public.profiles (id) on delete cascade,
    transaction_id  text        not null unique,
    product_id      text        not null,
    purchase_date   timestamptz not null default now(),
    amount          numeric(10, 2) not null,
    currency        text        not null default 'USD',
    created_at      timestamptz not null default now()
);

alter table public.billing_records enable row level security;

create policy "users_select_own_billing"
    on public.billing_records for select
    using (auth.uid() = user_id);

create policy "users_insert_own_billing"
    on public.billing_records for insert
    with check (auth.uid() = user_id);

-- ──────────────────────────────────────────────────────────────────────────────
-- puzzle_progress
-- ──────────────────────────────────────────────────────────────────────────────
create table if not exists public.puzzle_progress (
    id          uuid        primary key default gen_random_uuid(),
    user_id     uuid        not null references public.profiles (id) on delete cascade,
    puzzle_id   uuid        not null,
    solved      boolean     not null default false,
    viewed      boolean     not null default false,
    solved_at   timestamptz,
    created_at  timestamptz not null default now(),
    updated_at  timestamptz not null default now(),
    unique (user_id, puzzle_id)
);

alter table public.puzzle_progress enable row level security;

create policy "users_select_own_progress"
    on public.puzzle_progress for select
    using (auth.uid() = user_id);

create policy "users_insert_own_progress"
    on public.puzzle_progress for insert
    with check (auth.uid() = user_id);

create policy "users_update_own_progress"
    on public.puzzle_progress for update
    using (auth.uid() = user_id);

-- ──────────────────────────────────────────────────────────────────────────────
-- support_messages
-- ──────────────────────────────────────────────────────────────────────────────
create table if not exists public.support_messages (
    id          uuid        primary key default gen_random_uuid(),
    user_id     uuid        not null references public.profiles (id) on delete cascade,
    body        text        not null,
    created_at  timestamptz not null default now()
);

alter table public.support_messages enable row level security;

create policy "users_insert_own_support"
    on public.support_messages for insert
    with check (auth.uid() = user_id);

-- ──────────────────────────────────────────────────────────────────────────────
-- Auto-create profile row on auth.users insert
-- ──────────────────────────────────────────────────────────────────────────────
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.profiles (id, email)
    values (new.id, new.email)
    on conflict (id) do nothing;
    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute procedure public.handle_new_user();

-- ──────────────────────────────────────────────────────────────────────────────
-- updated_at auto-update
-- ──────────────────────────────────────────────────────────────────────────────
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

create trigger profiles_updated_at
    before update on public.profiles
    for each row execute procedure public.set_updated_at();

create trigger puzzle_progress_updated_at
    before update on public.puzzle_progress
    for each row execute procedure public.set_updated_at();
