-- Encrypted: extra database setup. Run this once in Supabase > SQL Editor > New query.
-- Safe to run more than once. The other games stay exactly as they are.

create table if not exists public.enc_plays (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  puzzle_id  text not null check (char_length(puzzle_id) between 1 and 20),
  play_day   date not null,
  solved     boolean not null,
  wrong      smallint not null default 0 check (wrong between 0 and 99),
  secs       numeric(5,2) not null check (secs between 0 and 999),
  score      smallint not null check (score between 0 and 1000),
  created_at timestamptz not null default now(),
  primary key (user_id, puzzle_id)
);

alter table public.enc_plays enable row level security;
grant select, insert on public.enc_plays to authenticated;   -- the rules below still limit people to their own rows

drop policy if exists "insert own play" on public.enc_plays;
create policy "insert own play" on public.enc_plays
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "read own plays" on public.enc_plays;
create policy "read own plays" on public.enc_plays
  for select to authenticated using (user_id = auth.uid());

-- The server starts its own 30-second clock when the message lands, so the leaderboard can't be faked.
create table if not exists public.enc_starts (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  puzzle_id  text not null check (char_length(puzzle_id) between 1 and 20),
  started_at timestamptz not null default now(),
  primary key (user_id, puzzle_id)
);
alter table public.enc_starts enable row level security;   -- no policies: only enc_begin can write here

create or replace function public.enc_begin(pid text) returns void
language sql security definer set search_path = public as $$
  insert into enc_starts (user_id, puzzle_id) select auth.uid(), pid where auth.uid() is not null
  on conflict (user_id, puzzle_id) do nothing
$$;
revoke all on function public.enc_begin(text) from public;
grant execute on function public.enc_begin(text) to authenticated;

-- The server works out the time and score itself: 1000 points, draining over 30 seconds, minus 50 per wrong guess.
create or replace function public.enc_set_owner() returns trigger
language plpgsql security definer set search_path = public as $$
declare st timestamptz;
begin
  if coalesce(current_setting('aotd.merging', true), '') = 'on' then return new; end if;
  new.user_id := auth.uid();
  new.created_at := now();
  select started_at into st from enc_starts where user_id = auth.uid() and puzzle_id = new.puzzle_id;
  if st is not null then
    -- allow 2 seconds for slow internet, but never less than the time the phone counted
    new.secs := least(999, greatest(new.secs, extract(epoch from now() - st) - 2));
    if new.secs > 32 then new.solved := false; end if;
  else
    new.secs := greatest(new.secs, 15);
  end if;
  new.secs := round(least(999, greatest(0, new.secs)), 2);
  new.wrong := least(99, greatest(0, new.wrong));
  if not new.solved then
    new.score := 0;
  else
    new.score := greatest(0, round(1000 * (1 - least(30, new.secs) / 30)) - 50 * new.wrong);
  end if;
  return new;
end $$;

drop trigger if exists enc_set_owner on public.enc_plays;
create trigger enc_set_owner before insert on public.enc_plays
  for each row execute function public.enc_set_owner();

-- "You beat X% of players" and how many cracked today's message.
create or replace function public.enc_stats(pid text, s int)
returns table (below bigint, total bigint, solved bigint)
language sql stable security definer set search_path = public as $$
  select count(*) filter (where p.score < s)::bigint, count(*)::bigint, count(*) filter (where p.solved)::bigint
  from public.enc_plays p where p.puzzle_id = pid
$$;
revoke all on function public.enc_stats(text, int) from public;
grant execute on function public.enc_stats(text, int) to anon, authenticated;

-- Leaderboard points: now includes Encrypted (10 for playing + score / 20, first message of each day).
create or replace function public.lb_points()
returns table (user_id uuid, username text, points bigint, joined timestamptz)
language sql stable security definer set search_path = public as $$
  select p.user_id, p.username,
    10
    + case when p.shared_at is not null then 50 else 0 end
    + coalesce((select 10 * count(distinct (v.created_at at time zone 'Europe/London')::date)
                from votes v where v.user_id = p.user_id and v.created_at >= p.created_at), 0)
    + coalesce((select 10 * count(*) from (
                  select 1 from ror_answers r where r.user_id = p.user_id and r.created_at >= p.created_at
                  group by (r.created_at at time zone 'Europe/London')::date having count(*) >= 5) d), 0)
    + coalesce((select sum(10 + d.score / 10) from (
                  select distinct on ((o.created_at at time zone 'Europe/London')::date) o.score from otm_plays o
                  where o.user_id = p.user_id and o.created_at >= p.created_at
                  order by (o.created_at at time zone 'Europe/London')::date, o.created_at) d), 0)
    + coalesce((select sum(10 + d.score / 20) from (
                  select distinct on ((w.created_at at time zone 'Europe/London')::date) w.score from wst_plays w
                  where w.user_id = p.user_id and w.created_at >= p.created_at
                  order by (w.created_at at time zone 'Europe/London')::date, w.created_at) d), 0)
    + coalesce((select sum(10 + d.score / 20) from (
                  select distinct on ((e.created_at at time zone 'Europe/London')::date) e.score from enc_plays e
                  where e.user_id = p.user_id and e.created_at >= p.created_at
                  order by (e.created_at at time zone 'Europe/London')::date, e.created_at) d), 0),
    p.created_at
  from profiles p
$$;
revoke all on function public.lb_points() from public, anon, authenticated;

-- Live player counters: now counts Encrypted too.
create or replace function public.cv_counts()
returns table (game text, today bigint, total bigint)
language sql stable security definer set search_path = public as $$
  with d as (select (now() at time zone 'Europe/London')::date as t),
  a as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.votes),
  r as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.ror_answers),
  o as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.otm_plays),
  w as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.wst_plays),
  e as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.enc_plays),
  b as (select * from a union all select * from r union all select * from o union all select * from w union all select * from e)
  select 'AOD'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from a
  union all
  select 'ROR'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from r
  union all
  select 'OTM'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from o
  union all
  select 'WST'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from w
  union all
  select 'ENC'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from e
  union all
  select 'ALL'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from b
$$;
revoke all on function public.cv_counts() from public;
grant execute on function public.cv_counts() to anon, authenticated;

-- When a guest makes an account, move their Encrypted plays too.
create or replace function public.redeem_claim(t uuid) returns integer
language plpgsql security definer set search_path = public as $$
declare old uuid; moved integer := 0; moved2 integer := 0; moved3 integer := 0; moved4 integer := 0; moved5 integer := 0;
begin
  if auth.uid() is null then return 0; end if;
  delete from vote_claims where token = t and created_at > now() - interval '1 hour' returning user_id into old;
  if old is null or old = auth.uid() then return 0; end if;
  if not exists (select 1 from auth.users where id = old and is_anonymous) then return 0; end if;
  perform set_config('aotd.merging', 'on', true);
  insert into votes (user_id, question_id, side, question_day, live, created_at)
    select auth.uid(), question_id, side, question_day, live, created_at from votes where user_id = old
    on conflict (user_id, question_id) do nothing;
  get diagnostics moved = row_count;
  delete from votes where user_id = old;
  insert into ror_answers (user_id, question_id, value, question_day, created_at)
    select auth.uid(), question_id, value, question_day, created_at from ror_answers where user_id = old
    on conflict (user_id, question_id) do nothing;
  get diagnostics moved2 = row_count;
  delete from ror_answers where user_id = old;
  insert into otm_plays (user_id, puzzle_id, play_day, solved, fact_n, secs, score, hint, created_at)
    select auth.uid(), puzzle_id, play_day, solved, fact_n, secs, score, hint, created_at from otm_plays where user_id = old
    on conflict (user_id, puzzle_id) do nothing;
  get diagnostics moved3 = row_count;
  delete from otm_plays where user_id = old;
  insert into wst_plays (user_id, case_id, play_day, solved, got_how, got_why, wrong, hints, secs, score, created_at)
    select auth.uid(), case_id, play_day, solved, got_how, got_why, wrong, hints, secs, score, created_at from wst_plays where user_id = old
    on conflict (user_id, case_id) do nothing;
  get diagnostics moved4 = row_count;
  delete from wst_plays where user_id = old;
  insert into enc_plays (user_id, puzzle_id, play_day, solved, wrong, secs, score, created_at)
    select auth.uid(), puzzle_id, play_day, solved, wrong, secs, score, created_at from enc_plays where user_id = old
    on conflict (user_id, puzzle_id) do nothing;
  get diagnostics moved5 = row_count;
  delete from enc_plays where user_id = old;
  perform set_config('aotd.merging', 'off', true);
  return moved + moved2 + moved3 + moved4 + moved5;
end $$;
revoke all on function public.redeem_claim(uuid) from public;
grant execute on function public.redeem_claim(uuid) to authenticated;
