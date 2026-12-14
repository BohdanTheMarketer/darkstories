-- Real "how many people played" numbers for the home screen and story pages.
-- The app records one row each time a game starts (no user id, no device id),
-- and reads only totals per story through story_play_counts().
-- Apply in the Supabase SQL editor (or `supabase db push`). Until it is applied the app
-- simply hides the counters.

create table if not exists public.story_plays (
    id          bigint generated always as identity primary key,
    puzzle_id   uuid        not null,
    category    text        not null,
    played_at   timestamptz not null default now()
);

create index if not exists story_plays_puzzle_idx on public.story_plays (puzzle_id);

-- Nobody reads or writes the table directly; only the two functions below touch it.
alter table public.story_plays enable row level security;

create or replace function public.record_story_play(p_puzzle_id uuid, p_category text)
returns void
language sql
security definer
set search_path = public
as $$
    insert into public.story_plays (puzzle_id, category)
    values (p_puzzle_id, left(p_category, 40));
$$;

create or replace function public.story_play_counts()
returns table (puzzle_id uuid, category text, plays bigint)
language sql
stable
security definer
set search_path = public
as $$
    select puzzle_id, min(category) as category, count(*) as plays
    from public.story_plays
    group by puzzle_id;
$$;

revoke all on function public.record_story_play(uuid, text) from public;
revoke all on function public.story_play_counts() from public;
grant execute on function public.record_story_play(uuid, text) to anon, authenticated;
grant execute on function public.story_play_counts() to anon, authenticated;
