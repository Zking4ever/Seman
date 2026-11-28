-- =====================================================================
-- Semman review fixes. Apply AFTER the two existing migrations.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. GLOBAL DATA VERSION (fixes broken since_version sync)
--    Every insert/update on risk_zones / help_locations gets the next
--    value of ONE shared sequence, and updated_at is maintained.
-- ---------------------------------------------------------------------
create sequence if not exists public.data_version_seq;

create or replace function public.bump_data_version()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.data_version := nextval('public.data_version_seq');
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_risk_zones_version on public.risk_zones;
create trigger trg_risk_zones_version
before insert or update on public.risk_zones
for each row execute function public.bump_data_version();

drop trigger if exists trg_help_locations_version on public.help_locations;
create trigger trg_help_locations_version
before insert or update on public.help_locations
for each row execute function public.bump_data_version();

-- Re-number existing rows into the global sequence
update public.risk_zones set data_version = data_version;
update public.help_locations set data_version = data_version;

alter table public.risk_zones add column if not exists category text;

-- ---------------------------------------------------------------------
-- 1. NEW-USER TRIGGER: don't fail signup on bad metadata; create prefs
-- ---------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, is_18_plus)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''), 'User'),
    coalesce(lower(new.raw_user_meta_data ->> 'is_18_plus') = 'true', false)
  );
  insert into public.notification_preferences (user_id) values (new.id)
  on conflict do nothing;
  return new;
end;
$$;

-- is_18_plus is set once at signup; users cannot flip it afterwards
revoke update on public.profiles from authenticated;
grant update (display_name) on public.profiles to authenticated;

-- ---------------------------------------------------------------------
-- 2. RLS HELPER FUNCTIONS (SECURITY DEFINER = no policy recursion)
--    The original alerts <-> alert_recipients policies referenced each
--    other, which Postgres rejects with "infinite recursion".
-- ---------------------------------------------------------------------
create or replace function public.is_alert_owner(p_alert_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.alerts a
    where a.id = p_alert_id and a.user_id = (select auth.uid())
  );
$$;

create or replace function public.is_alert_recipient(p_alert_id uuid, p_active_only boolean default false)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.alert_recipients ar
    join public.alerts a on a.id = ar.alert_id
    where ar.alert_id = p_alert_id
      and ar.contact_user_id = (select auth.uid())
      and (not p_active_only or (
            a.status in ('active', 'acknowledged')
            and ar.token_revoked = false
            and (ar.token_expires_at is null or ar.token_expires_at > now())
          ))
  );
$$;

create or replace function public.can_see_alert_sender(p_sender uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.alert_recipients ar
    join public.alerts a on a.id = ar.alert_id
    where a.user_id = p_sender
      and ar.contact_user_id = (select auth.uid())
      and a.status in ('active', 'acknowledged')
      and ar.token_revoked = false
      and (ar.token_expires_at is null or ar.token_expires_at > now())
  );
$$;

revoke execute on function public.is_alert_owner(uuid) from public, anon;
revoke execute on function public.is_alert_recipient(uuid, boolean) from public, anon;
revoke execute on function public.can_see_alert_sender(uuid) from public, anon;
grant execute on function public.is_alert_owner(uuid) to authenticated;
grant execute on function public.is_alert_recipient(uuid, boolean) to authenticated;
grant execute on function public.can_see_alert_sender(uuid) to authenticated;

-- ---------------------------------------------------------------------
-- 3. ALERTS: created only through create_alert_tx (service role)
-- ---------------------------------------------------------------------
alter table public.alerts add column if not exists note text;

alter table public.alerts drop constraint if exists alerts_client_alert_id_key;
alter table public.alerts drop constraint if exists alerts_user_client_alert_id_key;
alter table public.alerts add constraint alerts_user_client_alert_id_key unique (user_id, client_alert_id);

drop policy if exists "Alert owner manages own alerts" on public.alerts;
drop policy if exists "Recipients read alerts sent to them" on public.alerts;

create policy "Owner reads own alerts"
on public.alerts for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Recipients read alerts sent to them"
on public.alerts for select to authenticated
using (public.is_alert_recipient(id));

-- Owner may only close their own alert ("I'm safe")
create policy "Owner closes own alert"
on public.alerts for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id and status = 'closed');

revoke insert, update, delete on public.alerts from authenticated;
grant update (status) on public.alerts to authenticated;

create or replace function public.set_alert_closed_at()
returns trigger
language plpgsql
as $$
begin
  if new.status = 'closed' and old.status <> 'closed' then
    new.closed_at := coalesce(new.closed_at, now());
  end if;
  return new;
end;
$$;

drop trigger if exists trg_alerts_closed_at on public.alerts;
create trigger trg_alerts_closed_at
before update on public.alerts
for each row execute function public.set_alert_closed_at();

-- ---------------------------------------------------------------------
-- 4. ALERT RECIPIENTS: owner reads; recipient may only set response
-- ---------------------------------------------------------------------
drop policy if exists "Alert owner manages alert recipients" on public.alert_recipients;

create policy "Owner reads alert recipients"
on public.alert_recipients for select to authenticated
using (public.is_alert_owner(alert_id));

revoke insert, update, delete on public.alert_recipients from authenticated;
grant update (response, responded_at) on public.alert_recipients to authenticated;

-- ---------------------------------------------------------------------
-- 5. LOCATION POINTS: owner trail + live view for recipients of active alerts
-- ---------------------------------------------------------------------
drop policy if exists "Alert owner manages own location points" on public.location_points;

create policy "Owner reads own location points"
on public.location_points for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Recipients read location of active alerts"
on public.location_points for select to authenticated
using (public.is_alert_recipient(alert_id, true));

create policy "Owner adds points to own open alert"
on public.location_points for insert to authenticated
with check (
  (select auth.uid()) = user_id
  and public.is_alert_owner(alert_id)
  and exists (select 1 from public.alerts a where a.id = alert_id and a.status <> 'closed')
);

create policy "Owner deletes own location points"
on public.location_points for delete to authenticated
using ((select auth.uid()) = user_id);

revoke update on public.location_points from authenticated;

-- ---------------------------------------------------------------------
-- 6. PROFILES: recipients of an active alert can see who is asking for help
-- ---------------------------------------------------------------------
drop policy if exists "Recipients read alert sender profile" on public.profiles;
create policy "Recipients read alert sender profile"
on public.profiles for select to authenticated
using (public.can_see_alert_sender(id));

-- ---------------------------------------------------------------------
-- 7. INCIDENT REPORTS: no self-approval; admins moderate; real public view
-- ---------------------------------------------------------------------
drop policy if exists "Users insert own incident reports" on public.incident_reports;
create policy "Users insert own pending incident reports"
on public.incident_reports for insert to authenticated
with check ((select auth.uid()) = reporter_id and status = 'pending');

drop policy if exists "Admins update incident reports" on public.incident_reports;
create policy "Admins update incident reports"
on public.incident_reports for update to authenticated
using (public.is_admin())
with check (public.is_admin());

revoke update on public.incident_reports from authenticated;
grant update (status) on public.incident_reports to authenticated;

-- The view is the ONLY public door to reports. It deliberately runs with
-- owner rights (so users can see everyone's approved reports) but exposes
-- only anonymized columns: coarse location, category, hour-level time.
create or replace view public.public_reports as
select
  id,
  category,
  st_snapToGrid(location::geometry, 0.002) as approx_location,
  date_trunc('hour', created_at) as created_at
from public.incident_reports
where status = 'approved';

alter view public.public_reports set (security_invoker = false);
revoke select on public.public_reports from anon;
grant select on public.public_reports to authenticated;

-- ---------------------------------------------------------------------
-- 8. RISK ZONES: changes only through the admin edge function
-- ---------------------------------------------------------------------
drop policy if exists "Admins insert risk zones" on public.risk_zones;
drop policy if exists "Admins update risk zones" on public.risk_zones;

-- ---------------------------------------------------------------------
-- 9. INDEXES / CONSTRAINTS
-- ---------------------------------------------------------------------
create index if not exists idx_alert_recipients_alert on public.alert_recipients(alert_id);
create index if not exists idx_alert_recipients_contact_user on public.alert_recipients(contact_user_id);
create index if not exists idx_location_points_user on public.location_points(user_id);
create index if not exists idx_help_locations_location on public.help_locations using gist(location);
create index if not exists idx_risk_zones_version on public.risk_zones(data_version);
create index if not exists idx_help_locations_version on public.help_locations(data_version);
create unique index if not exists uq_zone_feedback_zone_user on public.zone_feedback(zone_id, user_id);

-- ---------------------------------------------------------------------
-- 10. CREATE ALERT IN ONE TRANSACTION (+ atomic rate limit + idempotency)
--     Recipients are resolved against the CALLER'S OWN trusted_contacts.
-- ---------------------------------------------------------------------
create or replace function public.create_alert_tx(
  p_user_id uuid,
  p_client_alert_id text,
  p_latitude double precision,
  p_longitude double precision,
  p_note text default null,
  p_recipients jsonb default '[]'::jsonb,
  p_token_ttl interval default interval '24 hours'
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions, pg_temp
as $$
declare
  v_alert public.alerts%rowtype;
  v_key text := 'create_alert:' || p_user_id::text;
  v_count int;
  v_recips jsonb;
  v_replay boolean := true;
begin
  -- Idempotent replay (scoped to this user)
  select * into v_alert from public.alerts
  where user_id = p_user_id and client_alert_id = p_client_alert_id;

  if not found then
    -- Atomic fixed-window rate limit: 10 alerts / 10 minutes / user
    insert into public.rate_limits as rl (key, window_start, request_count)
    values (v_key, now(), 1)
    on conflict (key) do update set
      window_start = case when rl.window_start < now() - interval '10 minutes'
                          then now() else rl.window_start end,
      request_count = case when rl.window_start < now() - interval '10 minutes'
                           then 1 else rl.request_count + 1 end
    returning request_count into v_count;

    if v_count > 10 then
      raise exception 'rate_limit_exceeded';
    end if;

    insert into public.alerts (client_alert_id, user_id, status, note)
    values (p_client_alert_id, p_user_id, 'active', left(p_note, 500))
    on conflict (user_id, client_alert_id) do nothing
    returning * into v_alert;

    if v_alert.id is null then
      -- lost a race with a concurrent identical request: replay it
      select * into v_alert from public.alerts
      where user_id = p_user_id and client_alert_id = p_client_alert_id;
    else
      v_replay := false;
      insert into public.location_points (alert_id, user_id, location)
      values (
        v_alert.id, p_user_id,
        st_setsrid(st_makepoint(p_longitude, p_latitude), 4326)::geography
      );

      with req as (
        select (e ->> 'contact_id')::uuid as contact_id,
               (e ->> 'contact_user_id')::uuid as contact_user_id
        from jsonb_array_elements(coalesce(p_recipients, '[]'::jsonb)) with ordinality as t(e, n)
        where n <= 25 and jsonb_typeof(e) = 'object'
      ),
      picked as (
        select distinct tc.id, tc.contact_user_id
        from public.trusted_contacts tc
        join req on tc.id = req.contact_id
                 or (req.contact_id is null and tc.contact_user_id = req.contact_user_id)
        where tc.owner_id = p_user_id and not tc.is_paused
      )
      insert into public.alert_recipients
        (alert_id, contact_id, contact_user_id, alert_token, token_expires_at)
      select v_alert.id, p.id, p.contact_user_id,
             replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', ''),
             now() + p_token_ttl
      from picked p;
    end if;
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
           'contact_id', ar.contact_id,
           'alert_token', ar.alert_token,
           'expires_at', ar.token_expires_at)), '[]'::jsonb)
  into v_recips
  from public.alert_recipients ar
  where ar.alert_id = v_alert.id and not ar.token_revoked;

  return jsonb_build_object(
    'alert', jsonb_build_object(
      'id', v_alert.id,
      'client_alert_id', v_alert.client_alert_id,
      'status', v_alert.status,
      'created_at', v_alert.created_at),
    'recipients', v_recips,
    'recipients_count', jsonb_array_length(v_recips),
    'idempotent_replay', v_replay
  );
end;
$$;

revoke execute on function public.create_alert_tx(uuid, text, double precision, double precision, text, jsonb, interval)
  from public, anon, authenticated;
grant execute on function public.create_alert_tx(uuid, text, double precision, double precision, text, jsonb, interval)
  to service_role;

-- ---------------------------------------------------------------------
-- 11. CANDIDATE-ZONE GROUPING (real DBSCAN clustering, correct search_path)
--     Distances use ~111,320 m per degree: accurate near the equator
--     (Ethiopia), increasingly approximate at high latitudes.
--     Existing approved/rejected zones nearby suppress new candidates.
-- ---------------------------------------------------------------------
create or replace function public.group_candidate_zones(
  p_radius_meters double precision default 300.0,
  p_min_reports int default 3
)
returns int
language plpgsql
security definer
set search_path = public, extensions, pg_temp
as $$
declare
  rec record;
  v_id uuid;
  v_status text;
  v_changed int := 0;
begin
  for rec in
    select
      c.category,
      st_centroid(st_collect(c.geom))::geography as cluster_center,
      count(*)::int as rep_count,
      max(c.created_at) as latest_at
    from (
      select
        r.category,
        r.created_at,
        r.location::geometry as geom,
        st_clusterdbscan(r.location::geometry, p_radius_meters / 111320.0, p_min_reports)
          over (partition by r.category) as cid
      from public.incident_reports r
      where r.status = 'approved'
    ) c
    where c.cid is not null
    group by c.category, c.cid
  loop
    v_id := null;
    v_status := null;

    select z.id, z.status into v_id, v_status
    from public.risk_zones z
    where z.category = rec.category
      and z.status in ('candidate', 'approved', 'rejected')
      and z.center is not null
      and st_dwithin(z.center, rec.cluster_center, p_radius_meters)
    order by case z.status when 'approved' then 0 when 'rejected' then 1 else 2 end
    limit 1;

    if v_id is null then
      insert into public.risk_zones
        (title, reason, severity, status, category, center, area, report_count, latest_report_at)
      values (
        'Candidate Zone (' || rec.category || ')',
        'Grouped from ' || rec.rep_count || ' approved community reports within ~'
          || round(p_radius_meters)::text || 'm',
        'medium', 'candidate', rec.category,
        rec.cluster_center,
        st_buffer(rec.cluster_center, p_radius_meters),
        rec.rep_count, rec.latest_at
      );
      v_changed := v_changed + 1;
    elsif v_status = 'candidate' then
      update public.risk_zones
      set report_count = rec.rep_count,
          latest_report_at = rec.latest_at,
          center = rec.cluster_center,
          area = st_buffer(rec.cluster_center, p_radius_meters)
      where id = v_id and report_count is distinct from rec.rep_count;
      if found then
        v_changed := v_changed + 1;
      end if;
    end if;
  end loop;

  return v_changed;
end;
$$;

-- ---------------------------------------------------------------------
-- 12. LOCK DOWN MAINTENANCE FUNCTIONS + SCHEDULE THEM
-- ---------------------------------------------------------------------
revoke execute on function public.group_candidate_zones(double precision, int) from public, anon, authenticated;
revoke execute on function public.cleanup_closed_alert_trails() from public, anon, authenticated;
grant execute on function public.group_candidate_zones(double precision, int) to service_role;
grant execute on function public.cleanup_closed_alert_trails() to service_role;

do $$
begin
  create extension if not exists pg_cron;
  perform cron.schedule('semman-group-zones', '*/15 * * * *', 'select public.group_candidate_zones()');
  perform cron.schedule('semman-cleanup-trails', '17 * * * *', 'select public.cleanup_closed_alert_trails()');
exception when others then
  raise notice 'pg_cron not scheduled (%). Enable the pg_cron extension and schedule the two functions manually.', sqlerrm;
end;
$$;
