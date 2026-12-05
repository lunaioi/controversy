-- Read the Room: extra database setup. Run this once in Supabase > SQL Editor > New query.
-- (Argument of the Day's tables stay exactly as they are.)

create table if not exists public.ror_answers (
  user_id      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  question_id  text not null check (char_length(question_id) between 1 and 40),
  value        smallint not null check (value between 0 and 100),
  question_day date not null,
  created_at   timestamptz not null default now(),
  primary key (user_id, question_id)
);

alter table public.ror_answers enable row level security;
grant select, insert on public.ror_answers to authenticated;  -- the rules below still limit people to their own answers

drop policy if exists "insert own answer" on public.ror_answers;
create policy "insert own answer" on public.ror_answers
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "read own answers" on public.ror_answers;
create policy "read own answers" on public.ror_answers
  for select to authenticated using (user_id = auth.uid());

create or replace function public.ror_set_owner() returns trigger
language plpgsql as $$
begin
  if coalesce(current_setting('aotd.merging', true), '') = 'on' then return new; end if;
  new.user_id := auth.uid();
  new.created_at := now();
  return new;
end $$;

drop trigger if exists ror_set_owner on public.ror_answers;
create trigger ror_set_owner before insert on public.ror_answers
  for each row execute function public.ror_set_owner();

-- Where the room landed: counts per 10% bucket, plus the total so the page can work out the average.
create or replace function public.ror_stats(qids text[])
returns table (question_id text, bucket int, n bigint, total bigint)
language sql stable security definer set search_path = public as $$
  select r.question_id, least(r.value / 10, 9)::int, count(*)::bigint, sum(r.value)::bigint
  from public.ror_answers r
  where r.question_id = any(qids[1:10])
  group by 1, 2
$$;

revoke all on function public.ror_stats(text[]) from public;
grant execute on function public.ror_stats(text[]) to anon, authenticated;

-- When a guest makes an account, move their Read the Room answers too (replaces the old version of this function).
create or replace function public.redeem_claim(t uuid) returns integer
language plpgsql security definer set search_path = public as $$
declare old uuid; moved integer := 0; moved2 integer := 0;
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
  perform set_config('aotd.merging', 'off', true);
  return moved + moved2;
end $$;

revoke all on function public.redeem_claim(uuid) from public;
grant execute on function public.redeem_claim(uuid) to authenticated;
