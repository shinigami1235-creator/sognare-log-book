-- Sognare Log Book: tables for syncing tablets and phones.
-- Everything is prefixed lb_ so it stays apart from the website's own tables.
-- Only accounts listed in lb_members can read or write the log.

create table if not exists public.lb_members (
  user_id uuid primary key references auth.users on delete cascade,
  name text,
  added_at timestamptz not null default now()
);

create or replace function public.lb_is_member() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.lb_members where user_id = auth.uid());
$$;

create table if not exists public.lb_entries (
  id text primary key,
  product text not null,
  mfg_date date not null,
  temper_date date not null,
  lot text not null,
  expiry date not null,
  encoder jsonb not null,
  supervisor jsonb,
  created_at timestamptz not null,
  client_updated_at timestamptz not null,
  deleted boolean not null default false,
  synced_at timestamptz not null default now(),
  updated_by uuid default auth.uid()
);

create table if not exists public.lb_people (
  id text primary key,
  name text not null,
  role text not null,
  sig text not null,
  pin_hash text not null default '',
  created_at timestamptz,
  client_updated_at timestamptz not null,
  deleted boolean not null default false,
  synced_at timestamptz not null default now(),
  updated_by uuid default auth.uid()
);

create table if not exists public.lb_products (
  name text primary key,
  client_updated_at timestamptz not null,
  deleted boolean not null default false,
  synced_at timestamptz not null default now(),
  updated_by uuid default auth.uid()
);

create index if not exists lb_entries_synced_at on public.lb_entries (synced_at);
create index if not exists lb_people_synced_at on public.lb_people (synced_at);
create index if not exists lb_products_synced_at on public.lb_products (synced_at);

-- Stamp every write with the server time, and ignore a write that is older than what is stored
-- (a tablet that was offline can't overwrite a newer change made on another device).
create or replace function public.lb_touch() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and new.client_updated_at < old.client_updated_at then
    return null;
  end if;
  new.synced_at := now();
  new.updated_by := auth.uid();
  return new;
end;
$$;

drop trigger if exists lb_entries_touch on public.lb_entries;
create trigger lb_entries_touch before insert or update on public.lb_entries for each row execute function public.lb_touch();
drop trigger if exists lb_people_touch on public.lb_people;
create trigger lb_people_touch before insert or update on public.lb_people for each row execute function public.lb_touch();
drop trigger if exists lb_products_touch on public.lb_products;
create trigger lb_products_touch before insert or update on public.lb_products for each row execute function public.lb_touch();

alter table public.lb_members enable row level security;
alter table public.lb_entries enable row level security;
alter table public.lb_people enable row level security;
alter table public.lb_products enable row level security;

drop policy if exists "members read own row" on public.lb_members;
create policy "members read own row" on public.lb_members for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "members use entries" on public.lb_entries;
create policy "members use entries" on public.lb_entries for all to authenticated using ((select public.lb_is_member())) with check ((select public.lb_is_member()));
drop policy if exists "members use people" on public.lb_people;
create policy "members use people" on public.lb_people for all to authenticated using ((select public.lb_is_member())) with check ((select public.lb_is_member()));
drop policy if exists "members use products" on public.lb_products;
create policy "members use products" on public.lb_products for all to authenticated using ((select public.lb_is_member())) with check ((select public.lb_is_member()));

-- Nothing for signed-out visitors; no hard deletes (entries are marked deleted instead).
revoke all on public.lb_members, public.lb_entries, public.lb_people, public.lb_products from anon;
revoke all on public.lb_members, public.lb_entries, public.lb_people, public.lb_products from authenticated;
grant select on public.lb_members to authenticated;
grant select, insert, update on public.lb_entries, public.lb_people, public.lb_products to authenticated;
revoke execute on function public.lb_is_member() from anon, public;
grant execute on function public.lb_is_member() to authenticated;
