import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// GET ?since_version=N
//
// Response:
// {
//   data_version: number,        // store this; send it back as since_version next time
//   has_more: boolean,           // true => call again with the new data_version
//   signed_payload: string,      // EXACT JSON string that was signed
//   signature: string,           // base64 Ed25519 signature over signed_payload bytes (UTF-8)
//   signature_alg: "Ed25519",
//   public_reports: [...]        // anonymized, NOT covered by the signature
// }
// signed_payload parses to { data_version, risk_zones, help_locations }.
// risk_zones with status "rejected" or "expired" are tombstones: delete them locally.
//
// Secret: DATA_SIGNING_PRIVATE_KEY = base64 PKCS8 Ed25519 key (see scripts/gen-signing-key.sh).
// The app ships only the PUBLIC key and verifies signature over signed_payload as-is.

const PAGE = 500;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function b64decode(b64: string): Uint8Array {
  return Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
}

function b64encode(bytes: Uint8Array): string {
  let s = "";
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s);
}

async function sign(privateKeyB64: string, message: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "pkcs8",
    b64decode(privateKeyB64),
    { name: "Ed25519" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign("Ed25519", key, new TextEncoder().encode(message));
  return b64encode(new Uint8Array(sig));
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "GET") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    const privateKey = Deno.env.get("DATA_SIGNING_PRIVATE_KEY");

    if (!supabaseUrl || !supabaseAnonKey || !serviceRoleKey || !privateKey) {
      return jsonResponse({ error: "Server configuration incomplete" }, 500);
    }

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401);
    }

    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userErr } = await userClient.auth.getUser();
    if (userErr || !userData.user) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    const url = new URL(req.url);
    const parsed = Number(url.searchParams.get("since_version") ?? 0);
    const sinceVersion = Number.isFinite(parsed) && parsed > 0 ? Math.floor(parsed) : 0;

    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    // Oldest-first pages so the client can resume from the highest version it received.
    const { data: zonesRaw, error: zonesErr } = await adminClient
      .from("risk_zones")
      .select(
        "id, title, reason, severity, status, area, center, report_count, latest_report_at, data_version, updated_at",
      )
      .in("status", ["approved", "rejected", "expired"]) // non-approved = tombstones
      .gt("data_version", sinceVersion)
      .order("data_version", { ascending: true })
      .limit(PAGE);
    if (zonesErr) return jsonResponse({ error: "Failed to load risk zones" }, 500);

    const { data: helpRaw, error: helpErr } = await adminClient
      .from("help_locations")
      .select("id, name, category, phone, location, data_version, updated_at")
      .gt("data_version", sinceVersion)
      .order("data_version", { ascending: true })
      .limit(PAGE);
    if (helpErr) return jsonResponse({ error: "Failed to load help locations" }, 500);

    let zones = zonesRaw ?? [];
    let help = helpRaw ?? [];

    // If either list was cut off, only return versions both lists fully cover.
    let cap = Number.POSITIVE_INFINITY;
    if (zones.length === PAGE) cap = Math.min(cap, zones[zones.length - 1].data_version);
    if (help.length === PAGE) cap = Math.min(cap, help[help.length - 1].data_version);
    const hasMore = Number.isFinite(cap);
    if (hasMore) {
      zones = zones.filter((z) => z.data_version <= cap);
      help = help.filter((h) => h.data_version <= cap);
    }

    const latestDataVersion = Math.max(
      sinceVersion,
      ...zones.map((z) => z.data_version ?? 0),
      ...help.map((h) => h.data_version ?? 0),
    );

    // Anonymized view only (never raw incident_reports)
    const { data: publicReports, error: repErr } = await adminClient
      .from("public_reports")
      .select("id, category, approx_location, created_at")
      .order("created_at", { ascending: false })
      .limit(200);
    if (repErr) return jsonResponse({ error: "Failed to load public reports" }, 500);

    const signedPayload = JSON.stringify({
      data_version: latestDataVersion,
      risk_zones: zones,
      help_locations: help,
    });
    const signature = await sign(privateKey, signedPayload);

    return jsonResponse({
      data_version: latestDataVersion,
      has_more: hasMore,
      signed_payload: signedPayload,
      signature_alg: "Ed25519",
      signature,
      public_reports: publicReports ?? [],
    }, 200);
  } catch (err) {
    console.error("sync-safety-data error:", err);
    return jsonResponse({ error: "Unexpected server error" }, 500);
  }
});