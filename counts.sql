-- Controversy: live player counters (home page + the corner of every game).
-- Paste this whole file into Supabase > SQL Editor > New query, then press Run. Safe to run more than once.
-- It only gives out totals. Nobody can see who played or what they answered.

create or replace function public.cv_counts()
returns table (game text, today bigint, total bigint)
language sql stable security definer set search_path = public as $$
  with d as (select (now() at time zone 'Europe/London')::date as t),
  a as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.votes),
  r as (select user_id, (created_at at time zone 'Europe/London')::date as day from public.ror_answers),
  b as (select * from a union all select * from r)
  select 'AOD'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from a
  union all
  select 'ROR'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from r
  union all
  select 'ALL'::text, count(distinct user_id) filter (where day = (select t from d)), count(distinct user_id) from b
$$;

revoke all on function public.cv_counts() from public;
grant execute on function public.cv_counts() to anon, authenticated;
