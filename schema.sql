-- Chrono·Nav Live: team sync and accounts (phase 1)
-- Paste this whole file into Supabase > SQL Editor > New query, then click Run.
-- Safe to run again: it only creates what is missing and replaces the functions and rules.

-- ============================================================
-- 1. Tables
-- ============================================================

-- A company workspace.
create table if not exists public.orgs (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(name) between 1 and 80),
  seats       int  not null default 5 check (seats between 1 and 10000),  -- paid seats; billing updates this later
  created_by  uuid not null references auth.users(id) on delete restrict,
  created_at  timestamptz not null default now()
);

-- Who belongs to which company, and their role.
create table if not exists public.members (
  org_id        uuid not null references public.orgs(id) on delete cascade,
  user_id       uuid not null references auth.users(id) on delete cascade,
  role          text not null check (role in ('owner','admin','manager','employee')),
  display_name  text check (char_length(display_name) <= 80),
  email         text,
  joined_at     timestamptz not null default now(),
  primary key (org_id, user_id)
);
create index if not exists members_user_idx on public.members(user_id);

-- Invitations sent by owners and admins. The token is the secret part of the join link.
create table if not exists public.invites (
  id          uuid primary key default gen_random_uuid(),
  org_id      uuid not null references public.orgs(id) on delete cascade,
  email       text not null check (position('@' in email) > 1),
  role        text not null default 'employee' check (role in ('admin','manager','employee')),
  token       uuid not null unique default gen_random_uuid(),
  created_by  uuid not null references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  expires_at  timestamptz not null default now() + interval '14 days',
  accepted_at timestamptz,
  accepted_by uuid references auth.users(id) on delete set null
);
create index if not exists invites_org_idx on public.invites(org_id);

-- Synced app data: one row per item (an employee card, a time entry, a shift, a meeting, a project...).
-- Personal tabs (Focus, Habits, Sleep, Salah, Alarms...) are never stored here.
create table if not exists public.records (
  org_id      uuid not null references public.orgs(id) on delete cascade,
  module      text not null check (module in ('team','tracker','shifts','meetings','projects')),
  id          text not null check (char_length(id) between 1 and 100),
  owner_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data        jsonb not null default '{}'::jsonb,
  deleted     boolean not null default false,          -- soft delete, so offline devices learn about removals
  updated_at  timestamptz not null default now(),
  updated_by  uuid default auth.uid(),
  primary key (org_id, module, id),
  check (pg_column_size(data) < 200000)
);
create index if not exists records_sync_idx on public.records(org_id, module, updated_at);

-- ============================================================
-- 2. Helper functions (run with owner rights so security rules can use them without recursion)
-- ============================================================

create or replace function public.my_role(p_org uuid)
returns text language sql stable security definer set search_path = public as $$
  select role from public.members where org_id = p_org and user_id = auth.uid()
$$;

create or replace function public.is_member(p_org uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.members where org_id = p_org and user_id = auth.uid())
$$;

create or replace function public.is_manager(p_org uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.my_role(p_org) in ('owner','admin','manager'), false)
$$;

create or replace function public.is_admin(p_org uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.my_role(p_org) in ('owner','admin'), false)
$$;

-- Keep updated_at / updated_by honest on every change.
create or replace function public.touch_record()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  if tg_op = 'UPDATE' then new.owner_id := old.owner_id; end if;  -- the creator never changes
  return new;
end $$;

drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records
for each row execute function public.touch_record();

-- Seats come from billing only: the app can rename a company but never change its seats or creator.
create or replace function public.guard_org()
returns trigger language plpgsql as $$
begin
  if current_user in ('anon','authenticated') and (new.seats <> old.seats or new.created_by <> old.created_by) then
    raise exception 'Seats are changed through billing';
  end if;
  return new;
end $$;

drop trigger if exists orgs_guard on public.orgs;
create trigger orgs_guard before update on public.orgs
for each row execute function public.guard_org();

-- ============================================================
-- 3. Actions the app calls
-- ============================================================

-- Create a company; the caller becomes its owner.
create or replace function public.create_org(p_name text, p_display_name text default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare v_org uuid; v_email text;
begin
  if auth.uid() is null then raise exception 'Please sign in first'; end if;
  select email into v_email from auth.users where id = auth.uid();
  insert into public.orgs(name, created_by) values (trim(p_name), auth.uid()) returning id into v_org;
  insert into public.members(org_id, user_id, role, display_name, email)
    values (v_org, auth.uid(), 'owner', nullif(trim(coalesce(p_display_name, '')), ''), v_email);
  return v_org;
end $$;

-- Invite someone by email. Returns the token for the join link.
create or replace function public.create_invite(p_org uuid, p_email text, p_role text default 'employee')
returns uuid language plpgsql security definer set search_path = public as $$
declare v_token uuid; v_used int; v_seats int;
begin
  if not public.is_admin(p_org) then raise exception 'Only owners and admins can invite people'; end if;
  if p_role not in ('admin','manager','employee') then raise exception 'Unknown role'; end if;
  select seats into v_seats from public.orgs where id = p_org;
  select (select count(*) from public.members where org_id = p_org)
       + (select count(*) from public.invites where org_id = p_org and accepted_at is null and expires_at > now())
    into v_used;
  if v_used >= v_seats then raise exception 'All % seats are in use. Add seats to invite more people.', v_seats; end if;
  insert into public.invites(org_id, email, role, created_by)
    values (p_org, lower(trim(p_email)), p_role, auth.uid()) returning token into v_token;
  return v_token;
end $$;

-- Join a company from an invite link. The signed-in email must match the invite.
create or replace function public.accept_invite(p_token uuid, p_display_name text default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare v_inv public.invites; v_email text; v_members int; v_seats int;
begin
  if auth.uid() is null then raise exception 'Please sign in first'; end if;
  select * into v_inv from public.invites where token = p_token for update;
  if not found then raise exception 'This invite link is not valid'; end if;
  if v_inv.accepted_at is not null then raise exception 'This invite has already been used'; end if;
  if v_inv.expires_at < now() then raise exception 'This invite has expired. Ask for a new one.'; end if;
  select email into v_email from auth.users where id = auth.uid();
  if lower(v_email) <> v_inv.email then raise exception 'This invite was sent to a different email address'; end if;
  if public.is_member(v_inv.org_id) then
    update public.invites set accepted_at = now(), accepted_by = auth.uid() where id = v_inv.id;
    return v_inv.org_id;
  end if;
  select seats into v_seats from public.orgs where id = v_inv.org_id;
  select count(*) into v_members from public.members where org_id = v_inv.org_id;
  if v_members >= v_seats then raise exception 'This company has no free seats left'; end if;
  insert into public.members(org_id, user_id, role, display_name, email)
    values (v_inv.org_id, auth.uid(), v_inv.role, nullif(trim(coalesce(p_display_name, '')), ''), v_email);
  update public.invites set accepted_at = now(), accepted_by = auth.uid() where id = v_inv.id;
  return v_inv.org_id;
end $$;

-- Change someone's role (owners and admins). The owner's role can't be changed here.
create or replace function public.set_member_role(p_org uuid, p_user uuid, p_role text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(p_org) then raise exception 'Only owners and admins can change roles'; end if;
  if p_role not in ('admin','manager','employee') then raise exception 'Unknown role'; end if;
  if (select role from public.members where org_id = p_org and user_id = p_user) = 'owner' then
    raise exception 'The owner''s role cannot be changed'; end if;
  update public.members set role = p_role where org_id = p_org and user_id = p_user;
end $$;

-- Remove someone (owners and admins), or leave a company yourself. The owner can't be removed.
create or replace function public.remove_member(p_org uuid, p_user uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_user <> auth.uid() and not public.is_admin(p_org) then raise exception 'Only owners and admins can remove people'; end if;
  if (select role from public.members where org_id = p_org and user_id = p_user) = 'owner' then
    raise exception 'The owner cannot be removed'; end if;
  delete from public.members where org_id = p_org and user_id = p_user;
end $$;

-- ============================================================
-- 4. Security rules (row-level security): each company can only ever see its own data
-- ============================================================

alter table public.orgs    enable row level security;
alter table public.members enable row level security;
alter table public.invites enable row level security;
alter table public.records enable row level security;

-- Companies: members can read; owners and admins can rename. Creating goes through create_org().
drop policy if exists orgs_read   on public.orgs;
drop policy if exists orgs_update on public.orgs;
create policy orgs_read   on public.orgs for select using (public.is_member(id));
create policy orgs_update on public.orgs for update using (public.is_admin(id)) with check (public.is_admin(id));

-- Members: everyone in a company sees the member list; you can edit your own display name.
drop policy if exists members_read on public.members;
drop policy if exists members_self on public.members;
create policy members_read on public.members for select using (public.is_member(org_id));
create policy members_self on public.members for update using (user_id = auth.uid())
  with check (user_id = auth.uid() and role = public.my_role(org_id));

-- Invites: owners and admins see and cancel them. Creating and accepting go through the functions.
drop policy if exists invites_read   on public.invites;
drop policy if exists invites_delete on public.invites;
create policy invites_read   on public.invites for select using (public.is_admin(org_id));
create policy invites_delete on public.invites for delete using (public.is_admin(org_id));

-- Records:
--   managers, admins and owners read and write everything in their company;
--   employees read team and shifts, but only their own time-tracker entries and meetings, and no projects or invoices;
--   employees write only their own rows in team, tracker and meetings, and can clock in on the team card linked to them.
drop policy if exists records_read   on public.records;
drop policy if exists records_insert on public.records;
drop policy if exists records_update on public.records;
create policy records_read on public.records for select using (
  public.is_manager(org_id)
  or (public.is_member(org_id) and (module in ('team','shifts') or (module in ('tracker','meetings') and owner_id = auth.uid())))
);
create policy records_insert on public.records for insert with check (
  public.is_manager(org_id)
  or (public.is_member(org_id) and module in ('team','tracker','meetings') and owner_id = auth.uid())
);
create policy records_update on public.records for update using (
  public.is_manager(org_id)
  or (public.is_member(org_id) and module in ('team','tracker','meetings') and owner_id = auth.uid())
  or (public.is_member(org_id) and module = 'team' and data->>'userId' = auth.uid()::text)   -- clock in on your own card
) with check (
  public.is_manager(org_id)
  or (public.is_member(org_id) and module in ('team','tracker','meetings') and owner_id = auth.uid())
  or (public.is_member(org_id) and module = 'team' and data->>'userId' = auth.uid()::text)
);
-- No hard deletes from the app: it sets deleted = true so every device hears about it.

-- Table access for the app's signed-in users (the rules above still decide which rows they see).
-- Visitors who are not signed in get nothing.
grant usage on schema public to authenticated;
grant select, update         on public.orgs    to authenticated;
grant select, update         on public.members to authenticated;
grant select, delete         on public.invites to authenticated;
grant select, insert, update on public.records to authenticated;
revoke all on public.orgs, public.members, public.invites, public.records from anon;

-- Only signed-in users may call the actions.
revoke all on function public.create_org(text, text), public.create_invite(uuid, text, text), public.accept_invite(uuid, text),
  public.set_member_role(uuid, uuid, text), public.remove_member(uuid, uuid) from public, anon;
grant execute on function public.create_org(text, text), public.create_invite(uuid, text, text), public.accept_invite(uuid, text),
  public.set_member_role(uuid, uuid, text), public.remove_member(uuid, uuid) to authenticated;

-- ============================================================
-- 5. Live updates: changes to members and records reach every open device within about a second
-- ============================================================
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'records') then
      execute 'alter publication supabase_realtime add table public.records';
    end if;
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'members') then
      execute 'alter publication supabase_realtime add table public.members';
    end if;
  end if;
end $$;

-- Done. You should see "Success. No rows returned".
