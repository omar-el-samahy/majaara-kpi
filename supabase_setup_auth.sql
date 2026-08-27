-- ============================================================
-- Majaara KPI System - Full Schema + AUTH (Sales + Tele-Sales)
-- Run ONCE in Supabase SQL Editor.
-- Covers 4 scorecards:
--   Sales Rep (100pt)  |  Sales Leader (110pt)
--   TeleSales Rep (105) | TeleSales Leader (75)
--
-- SECURITY: data is LOCKED DOWN. Only logged-in users
-- (authenticated via Supabase Auth) can read/write.
-- Anonymous requests get NO access.
-- ============================================================

-- ---------- EMPLOYEES ----------
-- department: 'sales' | 'telesales'
-- role: 'rep' | 'leader'
create table if not exists public.employees (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  department text not null default 'sales' check (department in ('sales','telesales')),
  role text not null check (role in ('rep','leader')),
  sales_target numeric not null default 0,          -- monthly revenue target (SAR)
  meetings_target numeric not null default 0,        -- monthly meetings target
  calls_target numeric not null default 0,           -- daily calls target (telesales)
  meetings_daily_target numeric not null default 0,  -- daily meetings target (telesales)
  cycle_target_days numeric,                         -- target sales cycle (sales rep only)
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------- ENTRIES ----------
-- One row per employee per day. Depending on role & department,
-- only the relevant columns are used (others stay NULL).
create table if not exists public.entries (
  id bigint generated always as identity primary key,
  employee_id uuid not null references public.employees(id) on delete cascade,
  entry_date date not null,

  -- Sales REP fields
  sales numeric,            -- revenue achieved (SAR)
  meetings integer,         -- meetings held
  deals integer,            -- deals closed
  cycle_days numeric,       -- avg sales cycle (days) - optional
  crm_done boolean,         -- CRM fully updated (rep) -> scored as %
  csat numeric,             -- avg customer rating 0-10

  -- Sales LEADER fields
  team_sales numeric,       -- team revenue
  leader_meetings integer,  -- meetings organized/supported
  team_meetings integer,    -- team total meetings
  team_deals integer,       -- team deals closed
  members_ok integer,       -- members achieving goals
  members_total integer,    -- total members
  crm_status text,          -- sales leader CRM: perfect|some|repeated|neglect
  initiative_status text,   -- leader initiative: success|failed|external|proposed|none

  -- TeleSales REP fields
  calls integer,            -- calls/messages today
  cold_leads integer,       -- cold leads handled
  warm_leads integer,       -- warm leads responded
  converted_leads integer,  -- converted to real customers
  response_time numeric,    -- response time (minutes)
  tele_crm_pct numeric,     -- CRM update % 0-100

  notes text,
  created_at timestamptz not null default now()
);

create index if not exists entries_emp_date_idx on public.entries (employee_id, entry_date);

-- ---------- ROW LEVEL SECURITY (LOCKED: authenticated only) ----------
-- Only logged-in users (Supabase Auth) can read/write. No anon access.
alter table public.employees enable row level security;
alter table public.entries enable row level security;

drop policy if exists "anon employees access" on public.employees;
drop policy if exists "employees auth access" on public.employees;
create policy "employees auth access" on public.employees
  for all to authenticated using (true) with check (true);

drop policy if exists "anon entries access" on public.entries;
drop policy if exists "entries auth access" on public.entries;
create policy "entries auth access" on public.entries
  for all to authenticated using (true) with check (true);

-- NOTE: This is LOCKED DOWN. Only users who sign in via Supabase Auth can
-- read/write data. The public anon key gets nothing. Use the index_auth.html
-- version of the dashboard with this setup. Re-running this file also removes
-- the old open anon policies.

-- ---------- SCORING HELPERS (optional, used by Edge Functions later) ----------
-- Kept as documentation/reference of the exact tier tables.

-- Sales Rep scorecard: Sales(40/35/25/15/10/5) Meetings(20/15/10/5/0)
--   Closure(20/15/10/5) Cycle(15/10/8/3) CRM(10/8/4/0) CSAT(10/8/5/3)
-- Sales Leader: Goal(30/25/20/15/5) LMeetings(20/15/10/5) Dev(20/15/10/5)
--   Closure(15/12/8/5) CRM(15/12/9/2) Initiative(10/7/5/3/0)
-- TeleSales Rep: Conv(30/25/20/15/10/5) Cold(20/15/10/5/0) Warm(20/15/10/5/0)
--   Response(10/8/5/3) CSAT(10/8/5/3) Activities(10/8/5/3) CRM(5/4/3/0)
-- TeleSales Leader: Goal(30/25/20/10) Dev(20/15/10/5) Time(10/8/5/3)
--   Tools(5/4/3/0) Initiative(10/7/5/3/0)

-- ---------- OPTIONAL: SEED EMPLOYEES ----------
-- Uncomment and run to pre-load your teams (or add them via the UI instead).
/*
insert into public.employees (name, department, role, sales_target, meetings_target, calls_target) values
  ('Abd El Rahman Taha', 'sales',     'leader', 20000, 35, 0),
  ('Salma Mohamed',      'telesales', 'rep',    0,     35, 50),
  ('Marwa Ragab',        'telesales', 'rep',    0,     35, 50),
  ('Rahma El Sayed',     'telesales', 'rep',    0,     35, 50),
  ('Samantha Sameh',     'telesales', 'rep',    0,     35, 50);
*/
