-- ==========================================
-- 1. ADMIN HELPER FUNCTION
-- ==========================================
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

-- ==========================================
-- 2. ENABLE ROW LEVEL SECURITY ON ALL TABLES
-- ==========================================
alter table public.profiles enable row level security;
alter table public.notification_preferences enable row level security;
alter table public.trusted_contacts enable row level security;
alter table public.incident_reports enable row level security;
alter table public.risk_zones enable row level security;
alter table public.help_locations enable row level security;
alter table public.alerts enable row level security;
alter table public.alert_recipients enable row level security;
alter table public.location_points enable row level security;
alter table public.zone_feedback enable row level security;
alter table public.audit_logs enable row level security;
alter table public.rate_limits enable row level security;

-- ==========================================
-- 3. PROFILES & ROLE PROTECTION
-- ==========================================
create policy "Users can read own profile"
on public.profiles for select
to authenticated
using (auth.uid() = id);

create policy "Users can update own profile"
on public.profiles for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

-- Prevent authenticated users from changing their own `role` column
revoke update on public.profiles from authenticated;
grant update (display_name, is_18_plus) on public.profiles to authenticated;
grant select on public.profiles to authenticated;

-- ==========================================
-- 4. NOTIFICATION PREFERENCES
-- ==========================================
create policy "Users manage own notification preferences"
on public.notification_preferences for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- ==========================================
-- 5. TRUSTED CONTACTS
-- ==========================================
create policy "Users manage own trusted contacts"
on public.trusted_contacts for all
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

-- ==========================================
-- 6. INCIDENT REPORTS & ANONYMIZED PUBLIC VIEW
-- ==========================================
-- Users can insert and view their own submitted reports
create policy "Users insert own incident reports"
on public.incident_reports for insert
to authenticated
with check (auth.uid() = reporter_id);

create policy "Users read own incident reports"
on public.incident_reports for select
to authenticated
using (auth.uid() = reporter_id);

-- Admins can read incident reports for moderation/candidate-zone review
create policy "Admins read incident reports"
on public.incident_reports for select
to authenticated
using (public.is_admin());

-- Ensure public_reports view runs with caller privileges (not owner bypass)
alter view public.public_reports set (security_invoker = true);
grant select on public.public_reports to anon, authenticated;

-- ==========================================
-- 7. RISK ZONES & HELP LOCATIONS
-- ==========================================
-- Authenticated users can read approved zones; admins can read all zones
create policy "Read approved risk zones or all if admin"
on public.risk_zones for select
to authenticated
using (status = 'approved' or public.is_admin());

-- Only admins can insert/update/delete risk zones directly from client/admin API
create policy "Admins insert risk zones"
on public.risk_zones for insert
to authenticated
with check (public.is_admin());

create policy "Admins update risk zones"
on public.risk_zones for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

-- Authenticated users can read help locations
create policy "Authenticated users read help locations"
on public.help_locations for select
to authenticated
using (true);

-- ==========================================
-- 8. ALERTS, RECIPIENTS & LOCATION POINTS
-- ==========================================
-- Alert owner manages own alerts; linked contact can read alerts they received
create policy "Alert owner manages own alerts"
on public.alerts for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Recipients read alerts sent to them"
on public.alerts for select
to authenticated
using (
  exists (
    select 1 from public.alert_recipients ar
    where ar.alert_id = alerts.id
      and ar.contact_user_id = auth.uid()
  )
);

-- Alert owner manages recipient rows; recipient contact can read/acknowledge their own row
create policy "Alert owner manages alert recipients"
on public.alert_recipients for all
to authenticated
using (
  exists (
    select 1 from public.alerts a
    where a.id = alert_recipients.alert_id
      and a.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.alerts a
    where a.id = alert_recipients.alert_id
      and a.user_id = auth.uid()
  )
);

create policy "Recipient can read and respond to own recipient record"
on public.alert_recipients for select
to authenticated
using (contact_user_id = auth.uid());

create policy "Recipient can update response on own recipient record"
on public.alert_recipients for update
to authenticated
using (contact_user_id = auth.uid())
with check (contact_user_id = auth.uid());

-- Location points: ONLY alert owner can read/write their own points.
-- Intentionally NO policy granting admins read access to live alert locations.
create policy "Alert owner manages own location points"
on public.location_points for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- ==========================================
-- 9. ZONE FEEDBACK & AUDIT LOGS
-- ==========================================
create policy "Users insert own zone feedback"
on public.zone_feedback for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Users read own zone feedback"
on public.zone_feedback for select
to authenticated
using (auth.uid() = user_id);

-- Audit logs: readable only by admins; inserts handled via service role / SECURITY DEFINER
create policy "Admins read audit logs"
on public.audit_logs for select
to authenticated
using (public.is_admin());

-- ==========================================
-- 10. CANDIDATE-ZONE GROUPING FUNCTION (~300m, min 3 reports)
-- ==========================================
create or replace function public.group_candidate_zones(
  p_radius_meters double precision default 300.0,
  p_min_reports int default 3
)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  rec record;
  v_created_or_updated int := 0;
  v_existing_id uuid;
begin
  -- Find clusters of approved reports within p_radius_meters having at least p_min_reports
  for rec in
    select
      r.category,
      st_centroid(st_collect(r.location::geometry))::geography as cluster_center,
      count(*)::int as rep_count,
      max(r.created_at) as latest_at
    from public.incident_reports r
    where r.status = 'approved'
      and exists (
        select 1
        from public.incident_reports r2
        where r2.status = 'approved'
          and r2.category = r.category
          and st_dwithin(r.location, r2.location, p_radius_meters)
      )
    group by r.category, st_snapToGrid(r.location::geometry, 0.003)
    having count(*) >= p_min_reports
  loop
    select id into v_existing_id
    from public.risk_zones
    where status = 'candidate'
      and center is not null
      and st_dwithin(center, rec.cluster_center, p_radius_meters)
    limit 1;

    if v_existing_id is null then
      insert into public.risk_zones (
        title,
        reason,
        severity,
        status,
        center,
        area,
        report_count,
        latest_report_at,
        data_version
      )
      values (
        'Candidate Zone (' || rec.category || ')',
        'Grouped from ' || rec.rep_count || ' approved community reports within ~' || round(p_radius_meters)::text || 'm',
        'medium',
        'candidate',
        rec.cluster_center,
        st_buffer(rec.cluster_center, p_radius_meters)::geography,
        rec.rep_count,
        rec.latest_at,
        1
      );
      v_created_or_updated := v_created_or_updated + 1;
    else
      update public.risk_zones
      set
        report_count = rec.rep_count,
        latest_report_at = rec.latest_at,
        center = rec.cluster_center,
        area = st_buffer(rec.cluster_center, p_radius_meters)::geography,
        data_version = data_version + 1
      where id = v_existing_id;
      v_created_or_updated := v_created_or_updated + 1;
    end if;
  end loop;

  return v_created_or_updated;
end;
$$;

-- ==========================================
-- 11. DELETE ALERT TRAILS 24 HOURS AFTER CLOSE
-- ==========================================
create or replace function public.cleanup_closed_alert_trails()
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted_count int;
begin
  delete from public.location_points lp
  using public.alerts a
  where lp.alert_id = a.id
    and a.status = 'closed'
    and a.closed_at is not null
    and a.closed_at < (now() - interval '24 hours');

  get diagnostics v_deleted_count = row_count;
  return v_deleted_count;
end;
$$;