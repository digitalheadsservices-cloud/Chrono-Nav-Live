-- ============================================================
-- Chrono·Nav Live — billing (14-day trial, paid seats through Paddle, read-only after the trial)
-- Run once in Supabase: SQL Editor → New query → paste → Run. Safe to run again.
-- ============================================================

-- 1. Billing details on each company. Only billing (the Paddle webhook) changes these, never the app.
alter table public.orgs add column if not exists trial_ends        timestamptz not null default (now() + interval '14 days');
alter table public.orgs add column if not exists sub_status        text;          -- Paddle: active, trialing, past_due, paused, canceled
alter table public.orgs add column if not exists billing_interval  text;          -- month or year
alter table public.orgs add column if not exists current_period_end timestamptz;
alter table public.orgs add column if not exists paddle_customer_id text;
alter table public.orgs add column if not exists paddle_subscription_id text;
alter table public.orgs add column if not exists paddle_event_at timestamptz;     -- newest Paddle event applied (events can arrive out of order)
alter table public.orgs alter column seats set default 50;                       -- room to try it with the whole team

-- Companies that existed before billing start their 14-day trial today, with trial seats.
-- (adding the column above already gave each of them a trial ending 14 days from now)
update public.orgs set seats = greatest(seats, 50) where sub_status is null;

-- 2. Is the company's shared workspace active? (in its trial, or paying; Paddle keeps retrying past-due cards)
create or replace function public.org_active(p_org uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.orgs o where o.id = p_org
                 and (o.sub_status in ('active','trialing','past_due') or o.trial_ends > now()));
$$;
revoke all on function public.org_active(uuid) from public, anon;
grant execute on function public.org_active(uuid) to authenticated;

-- 3. The app can rename a company, nothing else on it.
create or replace function public.guard_org()
returns trigger language plpgsql as $$
begin
  if current_user in ('anon','authenticated') and (
       new.seats <> old.seats or new.created_by <> old.created_by
    or new.trial_ends is distinct from old.trial_ends or new.sub_status is distinct from old.sub_status
    or new.billing_interval is distinct from old.billing_interval or new.current_period_end is distinct from old.current_period_end
    or new.paddle_customer_id is distinct from old.paddle_customer_id or new.paddle_subscription_id is distinct from old.paddle_subscription_id
    or new.paddle_event_at is distinct from old.paddle_event_at) then
    raise exception 'Seats and billing are changed through billing';
  end if;
  return new;
end $$;

-- 4. Read-only after the trial: everyone can still read, nobody can add or change shared data until the company pays.
drop policy if exists records_insert on public.records;
drop policy if exists records_update on public.records;
create policy records_insert on public.records for insert with check (
  public.org_active(org_id) and (
    public.is_manager(org_id)
    or (public.is_member(org_id) and module in ('team','tracker','meetings') and owner_id = auth.uid())
  )
);
create policy records_update on public.records for update using (
  public.is_manager(org_id)
  or (public.is_member(org_id) and module in ('team','tracker','meetings') and owner_id = auth.uid())
  or (public.is_member(org_id) and module = 'team' and data->>'userId' = auth.uid()::text)
) with check (
  public.org_active(org_id) and (
    public.is_manager(org_id)
    or (public.is_member(org_id) and module in ('team','tracker','meetings') and owner_id = auth.uid())
    or (public.is_member(org_id) and module = 'team' and data->>'userId' = auth.uid()::text)
  )
);

-- 5. New companies get trial seats; invites need an active workspace and a free seat.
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

create or replace function public.create_invite(p_org uuid, p_email text, p_role text default 'employee')
returns uuid language plpgsql security definer set search_path = public as $$
declare v_token uuid; v_used int; v_seats int;
begin
  if not public.is_admin(p_org) then raise exception 'Only owners and admins can invite people'; end if;
  if not public.org_active(p_org) then raise exception 'The free trial has ended. Choose a plan in Work → Company to invite people.'; end if;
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

-- 6. Let every device hear about plan changes straight away.
do $$ begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and tablename = 'orgs') then
    execute 'alter publication supabase_realtime add table public.orgs';
  end if;
end $$;
