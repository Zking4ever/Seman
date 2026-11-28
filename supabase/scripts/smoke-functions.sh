#!/usr/bin/env bash
# Smoke test for the edge functions.
# Local:  supabase start && supabase functions serve --env-file .env   (other terminal)
#         SUPABASE_URL=http://127.0.0.1:54321 ANON_KEY=<anon key from `supabase status`> ./scripts/smoke-functions.sh
set -euo pipefail
: "${SUPABASE_URL:?}"; : "${ANON_KEY:?}"
EMAIL="smoke$(date +%s)@example.com"; PASS="Smoke-test-pass-123"
F="$SUPABASE_URL/functions/v1"
H=(-H "apikey: $ANON_KEY" -H "Content-Type: application/json")
say(){ printf '\n== %s\n' "$*"; }

say "1. sign up (also proves handle_new_user works with bad is_18_plus)"
TOKEN=$(curl -s "$SUPABASE_URL/auth/v1/signup" "${H[@]}" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASS\",\"data\":{\"display_name\":\"Smoke\",\"is_18_plus\":\"banana\"}}" \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["access_token"])')
A=(-H "Authorization: Bearer $TOKEN")
echo "got token ${TOKEN:0:12}..."

say "2. create-alert (expect 201, idempotent_replay:false)"
curl -s -w '\nHTTP %{http_code}\n' "$F/create-alert" "${H[@]}" "${A[@]}" \
  -d '{"client_alert_id":"smoke-1","latitude":7.06,"longitude":38.47}'

say "3. same request again (expect 200, idempotent_replay:true)"
curl -s -w '\nHTTP %{http_code}\n' "$F/create-alert" "${H[@]}" "${A[@]}" \
  -d '{"client_alert_id":"smoke-1","latitude":7.06,"longitude":38.47}'

say "4. bad coordinates (expect 400)"
curl -s -w '\nHTTP %{http_code}\n' "$F/create-alert" "${H[@]}" "${A[@]}" \
  -d '{"client_alert_id":"smoke-2","latitude":999,"longitude":38.47}'

say "5. rate limit: 12 new alerts quickly (expect 429 near the end)"
for i in $(seq 1 12); do
  printf 'alert %s -> ' "$i"
  curl -s -o /dev/null -w '%{http_code}\n' "$F/create-alert" "${H[@]}" "${A[@]}" \
    -d "{\"client_alert_id\":\"rl-$i-$RANDOM\",\"latitude\":7.06,\"longitude\":38.47}"
done

say "6. sync-safety-data (expect has_more:false, signature present)"
curl -s "$F/sync-safety-data?since_version=0" "${H[@]}" "${A[@]}" | python3 -c '
import sys,json; d=json.load(sys.stdin)
print({k:(v if k not in ("signed_payload","signature","public_reports") else "...") for k,v in d.items()})'

say "7. alert-link with a bogus token (expect 404)"
curl -s -w '\nHTTP %{http_code}\n' "$F/alert-link?token=nope" "${H[@]}"

say "8. admin-zone-action as a normal user (expect 403)"
curl -s -w '\nHTTP %{http_code}\n' "$F/admin-zone-action" "${H[@]}" "${A[@]}" \
  -d '{"zone_id":"00000000-0000-0000-0000-000000000000","action":"approve"}'
