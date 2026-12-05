-- Controversy: the "Send a suggestion" box on the home page.
-- Paste this whole file into Supabase > SQL Editor > New query, then press Run. Safe to run more than once.
-- Anyone can SEND a suggestion. Nobody can read them through the website: only you, in Supabase > Table Editor > suggestions.

create table if not exists public.suggestions (
  id         bigint generated always as identity primary key,
  kind       text not null default 'other' check (kind in ('game','feature','other')),
  message    text not null check (char_length(btrim(message)) between 3 and 1000),
  contact    text check (contact is null or char_length(contact) <= 80),
  created_at timestamptz not null default now()
);

alter table public.suggestions enable row level security;
grant insert on public.suggestions to anon, authenticated;

drop policy if exists "anyone can send a suggestion" on public.suggestions;
create policy "anyone can send a suggestion" on public.suggestions
  for insert to anon, authenticated with check (true);

-- Stops the same person flooding the box: max 5 suggestions a minute in total from the site.
create or replace function public.suggestions_limit() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.suggestions where created_at > now() - interval '1 minute') >= 5 then
    raise exception 'Too many suggestions right now. Try again in a minute.';
  end if;
  new.created_at := now();
  return new;
end $$;

drop trigger if exists suggestions_limit on public.suggestions;
create trigger suggestions_limit before insert on public.suggestions
  for each row execute function public.suggestions_limit();
