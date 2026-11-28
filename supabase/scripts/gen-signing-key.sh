#!/usr/bin/env bash
# Generates an Ed25519 key pair for signing sync data.
#   PRIVATE (secret, server only):  supabase secrets set DATA_SIGNING_PRIVATE_KEY=<value>
#   PUBLIC  (ship inside the app):  32 raw bytes, base64
set -euo pipefail
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
openssl genpkey -algorithm ed25519 -out "$tmp"
echo "DATA_SIGNING_PRIVATE_KEY=$(openssl pkcs8 -topk8 -nocrypt -in "$tmp" -outform DER | base64 | tr -d '\n')"
echo "PUBLIC_KEY_B64=$(openssl pkey -in "$tmp" -pubout -outform DER | tail -c 32 | base64 | tr -d '\n')"
