-- Enable PostGIS for spatial distance and grouping functions
create extension if not exists postgis;

-- Helper function to automatically update `updated_at`
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- 1. PROFILES (1:1 with auth.users, includes 18+ confirmation and role)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  role text not null default 'user' check (role in ('user', 'admin')),
  is_18_plus boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger trg_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- Auto-create profile when a user signs up in Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_is_18 boolean;
begin
  v_is_18 := coalesce((new.raw_user_meta_data ->> 'is_18_plus')::boolean, false);
  insert into public.profiles (id, display_name, is_18_plus)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''), 'User'),
    v_is_18
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- 2. NOTIFICATION PREFERENCES
create table public.notification_preferences (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  push_enabled boolean not null default true,
  sms_enabled boolean not null default true,
  updated_at timestamptz not null default now()
);

create trigger trg_notif_prefs_updated_at
before update on public.notification_preferences
for each row execute function public.set_updated_at();

-- 3. TRUSTED CONTACTS
create table public.trusted_contacts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  contact_user_id uuid references public.profiles(id) on delete set null,
  name text not null,
  phone text not null,
  is_responder boolean not null default false,
  is_paused boolean not null default false,
  fcm_token text,
  created_at timestamptz not null default now()
);

create index idx_trusted_contacts_owner on public.trusted_contacts(owner_id);

-- 4. INCIDENT REPORTS (private raw submissions; public reads go through anonymized view)
create table public.incident_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  category text not null,
  notes text,
  location geography(Point, 4326) not null,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

create index idx_incident_reports_location on public.incident_reports using gist(location);
create index idx_incident_reports_created on public.incident_reports(created_at);

-- Anonymized public view: NO reporter_id, approximate coordinates only
create or replace view public.public_reports as
select
  id,
  category,
  st_snapToGrid(location::geometry, 0.002) as approx_location,
  created_at
from public.incident_reports
where status = 'approved';

-- 5. RISK ZONES & CANDIDATE ZONES
create table public.risk_zones (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  reason text not null,
  severity text not null default 'medium' check (severity in ('low', 'medium', 'high')),
  status text not null default 'candidate' check (status in ('candidate', 'approved', 'rejected', 'expired')),
  area geography(Polygon, 4326),
  center geography(Point, 4326),
  report_count int not null default 0,
  latest_report_at timestamptz,
  data_version int not null default 1,
  updated_at timestamptz not null default now()
);

create index idx_risk_zones_status on public.risk_zones(status);
create index idx_risk_zones_center on public.risk_zones using gist(center);

-- 6. HELP LOCATIONS
create table public.help_locations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  phone text,
  location geography(Point, 4326) not null,
  data_version int not null default 1,
  updated_at timestamptz not null default now()
);

-- 7. ALERTS, RECIPIENTS & LOCATION TRAILS
create table public.alerts (
  id uuid primary key default gen_random_uuid(),
  client_alert_id text not null unique, -- idempotency key from phone
  user_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'active' check (status in ('active', 'acknowledged', 'closed')),
  created_at timestamptz not null default now(),
  closed_at timestamptz
);

create index idx_alerts_user_created on public.alerts(user_id, created_at);

create table public.alert_recipients (
  id uuid primary key default gen_random_uuid(),
  alert_id uuid not null references public.alerts(id) on delete cascade,
  contact_id uuid references public.trusted_contacts(id) on delete set null,
  contact_user_id uuid references public.profiles(id) on delete set null,
  response text check (response in ('on_my_way', 'cannot_help')),
  responded_at timestamptz,
  alert_token text unique,
  token_expires_at timestamptz,
  token_revoked boolean not null default false
);

create table public.location_points (
  id uuid primary key default gen_random_uuid(),
  alert_id uuid not null references public.alerts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  location geography(Point, 4326) not null,
  recorded_at timestamptz not null default now()
);

create index idx_location_points_alert_time on public.location_points(alert_id, recorded_at);

-- 8. ZONE FEEDBACK & AUDIT LOGS
create table public.zone_feedback (
  id uuid primary key default gen_random_uuid(),
  zone_id uuid not null references public.risk_zones(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  is_accurate boolean not null,
  comment text,
  created_at timestamptz not null default now()
);

create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  action text not null,
  target_type text not null,
  target_id text,
  details jsonb,
  created_at timestamptz not null default now()
);

-- Simple rate-limit tracking table for Edge Functions
create table public.rate_limits (
  key text primary key,
  window_start timestamptz not null default now(),
  request_count int not null default 1
);