import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

interface AcknowledgePayload {
  alert_id?: string;
  alert_token?: string;
  response: "on_my_way" | "cannot_help";
}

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

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !supabaseAnonKey || !serviceRoleKey) {
      return jsonResponse({ error: "Server configuration incomplete" }, 500);
    }

    let body: AcknowledgePayload;
    try {
      body = await req.json();
    } catch {
      return jsonResponse({ error: "Body must be valid JSON" }, 400);
    }
    if (body.response !== "on_my_way" && body.response !== "cannot_help") {
      return jsonResponse({ error: "response must be 'on_my_way' or 'cannot_help'" }, 400);
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const nowIso = new Date().toISOString();

    let recipientRow: { id: string; alert_id: string } | null = null;

    // Path A: Token-based acknowledgment (for contacts via alert link)
    if (body.alert_token && body.alert_token.trim().length > 0) {
      const { data: tokenRec, error: tokenErr } = await adminClient
        .from("alert_recipients")
        .select("id, alert_id, token_expires_at, token_revoked")
        .eq("alert_token", body.alert_token.trim())
        .maybeSingle();

      if (tokenErr || !tokenRec) {
        return jsonResponse({ error: "Invalid alert token" }, 401);
      }
      if (tokenRec.token_revoked) {
        return jsonResponse({ error: "Alert token has been revoked" }, 403);
      }
      if (tokenRec.token_expires_at && new Date(tokenRec.token_expires_at).getTime() < Date.now()) {
        return jsonResponse({ error: "Alert token has expired" }, 403);
      }
      if (body.alert_id && body.alert_id !== tokenRec.alert_id) {
        return jsonResponse({ error: "Alert ID does not match token" }, 400);
      }

      const { data: tokenAlert, error: tokenAlertErr } = await adminClient
        .from("alerts")
        .select("status")
        .eq("id", tokenRec.alert_id)
        .maybeSingle();
      if (tokenAlertErr || !tokenAlert) {
        return jsonResponse({ error: "Associated alert not found" }, 404);
      }
      if (tokenAlert.status === "closed") {
        return jsonResponse({ error: "Alert is closed" }, 403);
      }

      recipientRow = { id: tokenRec.id, alert_id: tokenRec.alert_id };
    } else {
      // Path B: Authenticated user acknowledgment
      const authHeader = req.headers.get("Authorization");
      if (!authHeader || !body.alert_id) {
        return jsonResponse({ error: "Authorization and alert_id (or alert_token) are required" }, 401);
      }

      const userClient = createClient(supabaseUrl, supabaseAnonKey, {
        global: { headers: { Authorization: authHeader } },
      });
      const { data: userData, error: userErr } = await userClient.auth.getUser();
      if (userErr || !userData.user) {
        return jsonResponse({ error: "Unauthorized" }, 401);
      }

      const { data: userRec, error: recErr } = await adminClient
        .from("alert_recipients")
        .select("id, alert_id, token_expires_at, token_revoked")
        .eq("alert_id", body.alert_id)
        .eq("contact_user_id", userData.user.id)
        .maybeSingle();

      if (recErr || !userRec) {
        return jsonResponse({ error: "Recipient record not found for this alert" }, 404);
      }
      if (userRec.token_revoked) {
        return jsonResponse({ error: "Alert token has been revoked" }, 403);
      }
      if (userRec.token_expires_at && new Date(userRec.token_expires_at).getTime() < Date.now()) {
        return jsonResponse({ error: "Alert token has expired" }, 403);
      }

      const { data: alertRec, error: alertErr } = await adminClient
        .from("alerts")
        .select("status")
        .eq("id", body.alert_id)
        .maybeSingle();
      if (alertErr || !alertRec) {
        return jsonResponse({ error: "Alert not found" }, 404);
      }
      if (alertRec.status === "closed") {
        return jsonResponse({ error: "Alert is closed" }, 403);
      }

      recipientRow = userRec;
    }

    const { error: updateRecErr } = await adminClient
      .from("alert_recipients")
      .update({
        response: body.response,
        responded_at: nowIso,
      })
      .eq("id", recipientRow.id);

    if (updateRecErr) {
      return jsonResponse({ error: "Failed to save acknowledgment" }, 500);
    }

    if (body.response === "on_my_way") {
      const { error: alertUpdateErr } = await adminClient
        .from("alerts")
        .update({ status: "acknowledged" })
        .eq("id", recipientRow.alert_id)
        .eq("status", "active");
      if (alertUpdateErr) {
        return jsonResponse({ error: "Failed to acknowledge alert" }, 500);
      }
    }

    return jsonResponse({
      acknowledged: true,
      alert_id: recipientRow.alert_id,
      response: body.response,
      responded_at: nowIso,
    }, 200);
  } catch (err) {
    console.error("acknowledge-alert error:", err);
    return jsonResponse({ error: "Unexpected server error" }, 500);
  }
});