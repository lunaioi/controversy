-- Argument of the Day: Supabase database setup.
-- Paste this whole file into Supabase > SQL Editor > New query, then press Run.

create table if not exists public.votes (
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  question_id  text not null check (char_length(question_id) between 1 and 40),
  side         text not null check (side in ('a','b')),
  question_day date not null,
  live         boolean not null default false,
  created_at   timestamptz not null default now(),
  primary key (user_id, question_id)
);

alter table public.votes enable row level security;
grant select, insert on public.votes to authenticated;  -- the rules below still limit people to their own votes

-- People can only add and read their own votes. (Guests are signed in anonymously, so they count as "authenticated".)
drop policy if exists "insert own vote" on public.votes;
create policy "insert own vote" on public.votes
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "read own votes" on public.votes;
create policy "read own votes" on public.votes
  for select to authenticated using (user_id = auth.uid());

-- The server decides whether a vote was made on the day (this is what streaks use), so nobody can fake one.
create or replace function public.votes_set_live() returns trigger
language plpgsql as $$
begin
  if coalesce(current_setting('aotd.merging', true), '') = 'on' then return new; end if;  -- moving guest votes into an account
  new.user_id := auth.uid();
  new.live := abs(new.question_day - (now() at time zone 'Europe/London')::date) <= 1;
  new.created_at := now();
  return new;
end $$;

drop trigger if exists votes_set_live on public.votes;
create trigger votes_set_live before insert on public.votes
  for each row execute function public.votes_set_live();

-- Totals for the percentages. Everyone can see the counts, nobody can see who voted what.
create or replace function public.vote_counts(qids text[])
returns table (question_id text, side text, n bigint)
language sql stable security definer set search_path = public as $$
  select v.question_id, v.side, count(*)::bigint
  from public.votes v
  where v.question_id = any(qids[1:14])
  group by v.question_id, v.side
$$;

revoke all on function public.vote_counts(text[]) from public;
grant execute on function public.vote_counts(text[]) to anon, authenticated;

-- When a guest creates an account or logs in, their votes from this device move into the account, so the streak is kept.
create table if not exists public.vote_claims (
  token      uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.vote_claims enable row level security;  -- no policies: only the two functions below can use it

create or replace function public.make_claim() returns uuid
language plpgsql security definer set search_path = public as $$
declare t uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  delete from vote_claims where created_at < now() - interval '1 day';
  insert into vote_claims (user_id) values (auth.uid()) returning token into t;
  return t;
end $$;

create or replace function public.redeem_claim(t uuid) returns integer
language plpgsql security definer set search_path = public as $$
declare old uuid; moved integer := 0;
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
  perform set_config('aotd.merging', 'off', true);
  return moved;
end $$;

revoke all on function public.make_claim() from public;
revoke all on function public.redeem_claim(uuid) from public;
grant execute on function public.make_claim() to authenticated;
grant execute on function public.redeem_claim(uuid) to authenticated;
