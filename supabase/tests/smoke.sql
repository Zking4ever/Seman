-- Semman database smoke test.
-- Runs inside a transaction and ROLLS BACK, so it leaves no data behind.
--
-- Local:   supabase db reset
--          psql "postgresql://postgres:postgres@127.0.0.1:54322/postgres" -v ON_ERROR_STOP=1 -f supabase/tests/smoke.sql
-- Hosted:  paste into the SQL editor and run (still rolls back).
--
-- Every check prints "PASS ...". The first failure raises an error and stops.

begin;

create or replace function pg_temp.as_user(u uuid) returns void
language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', u::text, true);
  perform set_config('request.jwt.claims',
    json_build_object('sub', u, 'role', 'authenticated')::text, true);
  set local role authenticated;
end;
$$;

do $$
declare
  alice uuid := gen_random_uuid();
  bob   uuid := gen_random_uuid();   -- alice's trusted contact (has an account)
  eve   uuid := gen_random_uuid();   -- stranger
  admin uuid := gen_random_uuid();
  tc_bob uuid;
  r jsonb; r2 jsonb;
  n int;
  v1 int; v2 int;
  tok text;
begin
  -- ---------- setup (as postgres) ----------
  insert into auth.users (id, aud, role, email, raw_user_meta_data) values
    (alice, 'authenticated', 'authenticated', 'alice@test.local', '{"display_name":"Alice","is_18_plus":"banana"}'),
    (bob,   'authenticated', 'authenticated', 'bob@test.local',   '{"display_name":"Bob","is_18_plus":"true"}'),
    (eve,   'authenticated', 'authenticated', 'eve@test.local',   '{}'),
    (admin, 'authenticated', 'authenticated', 'admin@test.local', '{}');
  update public.profiles set role = 'admin' where id = admin;
  raise notice 'PASS signup with malformed is_18_plus does not fail';

  select count(*) into n from public.notification_preferences where user_id = alice;
  assert n = 1, 'notification_preferences row should be auto-created';
  raise notice 'PASS notification_preferences auto-created';

  insert into public.trusted_contacts (owner_id, contact_user_id, name, phone)
  values (alice, bob, 'Bob', '+251900000001') returning id into tc_bob;

  -- ---------- create_alert_tx ----------
  r := public.create_alert_tx(alice, 'a-1', 7.06, 38.47, 'help',
        jsonb_build_array(
          jsonb_build_object('contact_id', tc_bob),
          jsonb_build_object('contact_user_id', eve),            -- NOT alice's contact -> ignored
          jsonb_build_object('contact_user_id', bob),            -- duplicate of bob -> collapsed
          null));
  assert (r->>'idempotent_replay')::boolean = false, 'first call is not a replay';
  assert (r->>'recipients_count')::int = 1, 'only alice''s own contact (once) is a recipient, got ' || (r->>'recipients_count');
  tok := r->'recipients'->0->>'alert_token';
  assert length(tok) = 64, 'token should be 64 hex chars';
  raise notice 'PASS create_alert_tx creates alert + exactly the caller''s own contact';

  r2 := public.create_alert_tx(alice, 'a-1', 7.06, 38.47, null, '[]'::jsonb);
  assert (r2->>'idempotent_replay')::boolean = true, 'second call should be replay';
  assert r2->'alert'->>'id' = r->'alert'->>'id', 'replay returns same alert';
  assert r2->'recipients'->0->>'alert_token' = tok, 'replay returns same token';
  raise notice 'PASS idempotent replay';

  r2 := public.create_alert_tx(eve, 'a-1', 1, 1, null, '[]'::jsonb);
  assert r2->'alert'->>'id' <> r->'alert'->>'id', 'same client_alert_id from another user must NOT leak alice''s alert';
  raise notice 'PASS idempotency is scoped per user';

  select count(*) into n from public.location_points where alert_id = (r->'alert'->>'id')::uuid;
  assert n = 1, 'initial location point stored';
  raise notice 'PASS initial location stored';

  for i in 1..9 loop
    perform public.create_alert_tx(alice, 'rl-' || i, 7, 38, null, '[]'::jsonb);
  end loop;                                   -- a-1 + 9 = 10 alerts
  begin
    perform public.create_alert_tx(alice, 'rl-over', 7, 38, null, '[]'::jsonb);
    raise exception 'rate limit did not trigger';
  exception when others then
    assert sqlerrm = 'rate_limit_exceeded', 'expected rate_limit_exceeded, got: ' || sqlerrm;
  end;
  raise notice 'PASS rate limit (11th alert in window rejected)';

  -- ---------- RLS: no recursion, right people see the right rows ----------
  perform pg_temp.as_user(bob);
  select count(*) into n from public.alerts;                 -- would raise "infinite recursion" before
  assert n = 1, 'bob should see exactly the 1 alert sent to him, got ' || n;
  raise notice 'PASS recipient can read alerts (no policy recursion)';
  select count(*) into n from public.location_points;
  assert n >= 1, 'recipient should see live location';
  select count(*) into n from public.profiles where id = alice;
  assert n = 1, 'recipient should see sender profile';
  raise notice 'PASS recipient sees location + sender name';

  begin
    update public.alert_recipients set alert_token = 'hacked';
    raise exception 'recipient could change alert_token';
  exception when insufficient_privilege then null; end;
  update public.alert_recipients set response = 'on_my_way', responded_at = now();
  raise notice 'PASS recipient can only set response, not token columns';
  reset role;

  perform pg_temp.as_user(eve);
  select count(*) into n from public.alerts where user_id = alice;
  assert n = 0, 'stranger must not see alice''s alerts';
  select count(*) into n from public.location_points where user_id = alice;
  assert n = 0, 'stranger must not see alice''s location';
  select count(*) into n from public.profiles where id = alice;
  assert n = 0, 'stranger must not see alice''s profile';
  raise notice 'PASS stranger sees nothing';
  reset role;

  perform pg_temp.as_user(alice);
  update public.alerts set status = 'closed' where client_alert_id = 'a-1';
  begin
    insert into public.alerts (client_alert_id, user_id) values ('direct', alice);
    raise exception 'user inserted an alert directly';
  exception when insufficient_privilege then null; end;
  raise notice 'PASS owner can close, cannot insert alerts directly';
  reset role;
  select count(*) into n from public.alerts where client_alert_id = 'a-1' and closed_at is not null;
  assert n = 1, 'closed_at should be set by trigger';
  raise notice 'PASS closed_at set automatically';

  -- ---------- incident reports ----------
  perform pg_temp.as_user(alice);
  begin
    insert into public.incident_reports (reporter_id, category, location)
    values (alice, 'harassment', 'SRID=4326;POINT(38.47 7.06)');
    insert into public.incident_reports (reporter_id, category, location, status)
    values (alice, 'harassment', 'SRID=4326;POINT(38.47 7.06)', 'approved');
    raise exception 'user self-approved a report';
  exception when insufficient_privilege or check_violation then null; end;
  raise notice 'PASS users cannot insert pre-approved reports';
  reset role;

  -- ---------- zone grouping ----------
  delete from public.incident_reports;
  insert into public.incident_reports (reporter_id, category, location, status) values
    (alice, 'theft', 'SRID=4326;POINT(38.4700 7.0600)', 'approved'),
    (alice, 'theft', 'SRID=4326;POINT(38.4710 7.0605)', 'approved'),
    (alice, 'theft', 'SRID=4326;POINT(38.4705 7.0610)', 'approved'),
    (alice, 'theft', 'SRID=4326;POINT(39.5000 8.5000)', 'approved'),   -- far away, alone
    (alice, 'noise', 'SRID=4326;POINT(38.4700 7.0600)', 'approved');   -- other category, alone
  n := public.group_candidate_zones();
  assert n = 1, 'exactly one candidate zone expected, got ' || n;
  select count(*) into n from public.risk_zones where category = 'theft' and status = 'candidate' and report_count = 3;
  assert n = 1, 'candidate with 3 reports';
  assert public.group_candidate_zones() = 0, 'second run changes nothing';
  raise notice 'PASS candidate zone grouping works and is stable';

  -- ---------- global versioning ----------
  select data_version into v1 from public.risk_zones where category = 'theft';
  insert into public.risk_zones (title, reason, status, category) values ('Z2', 'r', 'approved', 'x');
  select max(data_version) into v2 from public.risk_zones;
  assert v2 > v1, 'new zone must get a higher version than existing ones';
  raise notice 'PASS new rows always get a higher global data_version';

  -- ---------- lockdown ----------
  perform pg_temp.as_user(eve);
  begin
    perform public.group_candidate_zones();
    raise exception 'authenticated user could run group_candidate_zones';
  exception when insufficient_privilege then null; end;
  begin
    perform public.create_alert_tx(eve, 'x', 1, 1);
    raise exception 'authenticated user could call create_alert_tx directly';
  exception when insufficient_privilege then null; end;
  raise notice 'PASS maintenance + create_alert_tx not callable by clients';
  reset role;

  raise notice 'ALL CHECKS PASSED';
end;
$$;

rollback;
