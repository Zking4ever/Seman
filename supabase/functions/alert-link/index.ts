import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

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

async function validateToken(
  adminClient: ReturnType<typeof createClient>,
  rawToken: string | null,
) {
  const token = rawToken?.trim();
  if (!token) {
    return { error: jsonResponse({ error: "alert_token is required" }, 400) };
  }

  const { data: recipient, error } = await adminClient
    .from("alert_recipients")
    .select("id, alert_id, response, responded_at, token_expires_at, token_revoked")
    .eq("alert_token", token)
    .maybeSingle();

  if (error || !recipient) {
    return { error: jsonResponse({ error: "Invalid alert token" }, 404) };
  }
  if (recipient.token_revoked) {
    return { error: jsonResponse({ error: "Alert token has been revoked" }, 403) };
  }
  if (recipient.token_expires_at && new Date(recipient.token_expires_at).getTime() < Date.now()) {
    return { error: jsonResponse({ error: "Alert token has expired" }, 403) };
  }

  const { data: alertRow, error: alertErr } = await adminClient
    .from("alerts")
    .select("id, status, created_at, closed_at")
    .eq("id", recipient.alert_id)
    .maybeSingle();

  if (alertErr || !alertRow) {
    return { error: jsonResponse({ error: "Associated alert not found" }, 404) };
  }
  if (alertRow.status === "closed") {
    return { error: jsonResponse({ error: "Alert is closed" }, 403) };
  }

  return { recipient, alertRow };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !serviceRoleKey) {
      return jsonResponse({ error: "Server configuration incomplete" }, 500);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    if (req.method === "GET") {
      const url = new URL(req.url);
      const checked = await validateToken(adminClient, url.searchParams.get("token"));
      if ("error" in checked) return checked.error;

      return jsonResponse({
        valid: true,
        alert: {
          id: checked.alertRow.id,
          status: checked.alertRow.status,
          created_at: checked.alertRow.created_at,
          closed_at: checked.alertRow.closed_at,
        },
        recipient: {
          response: checked.recipient.response,
          responded_at: checked.recipient.responded_at,
          expires_at: checked.recipient.token_expires_at,
        },
      }, 200);
    }

    if (req.method === "POST") {
      let body: Record<string, unknown>;
      try {
        body = await req.json();
      } catch {
        return jsonResponse({ error: "Body must be valid JSON" }, 400);
      }
      const rawToken = typeof body.token === "string"
        ? body.token
        : typeof body.alert_token === "string"
        ? body.alert_token
        : null;
      const checked = await validateToken(adminClient, rawToken);
      if ("error" in checked) return checked.error;

      if (body.response !== "on_my_way" && body.response !== "cannot_help") {
        return jsonResponse({ error: "response must be 'on_my_way' or 'cannot_help'" }, 400);
      }

      const nowIso = new Date().toISOString();
      const { error: updErr } = await adminClient
        .from("alert_recipients")
        .update({
          response: body.response,
          responded_at: nowIso,
        })
        .eq("id", checked.recipient.id);

      if (updErr) {
        return jsonResponse({ error: "Failed to record response" }, 500);
      }

      if (body.response === "on_my_way") {
        const { error: alertUpdateErr } = await adminClient
          .from("alerts")
          .update({ status: "acknowledged" })
          .eq("id", checked.alertRow.id)
          .eq("status", "active");
        if (alertUpdateErr) {
          return jsonResponse({ error: "Failed to acknowledge alert" }, 500);
        }
      }

      return jsonResponse({
        acknowledged: true,
        alert_id: checked.alertRow.id,
        response: body.response,
        responded_at: nowIso,
      }, 200);
    }

    return jsonResponse({ error: "Method not allowed" }, 405);
  } catch (err) {
    console.error("alert-link error:", err);
    return jsonResponse({ error: "Unexpected server error" }, 500);
  }
});