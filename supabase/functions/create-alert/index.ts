import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// Body:
// {
//   client_alert_id: string,
//   latitude: number, longitude: number,
//   note?: string,
//   recipients?: [{ contact_id: uuid } | { contact_user_id: uuid }]   // max 25
// }
// Recipients are resolved server-side against the caller's OWN trusted_contacts.
// Response includes one alert_token per recipient so the app can build SMS links.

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

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401);
    }

    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }
    const callerId = userData.user.id;

    let payload: Record<string, unknown>;
    try {
      payload = await req.json();
    } catch {
      return jsonResponse({ error: "Body must be valid JSON" }, 400);
    }

    const clientAlertId = typeof payload.client_alert_id === "string"
      ? payload.client_alert_id.trim()
      : "";
    const latitude = payload.latitude;
    const longitude = payload.longitude;

    if (!clientAlertId || clientAlertId.length > 128) {
      return jsonResponse({ error: "Valid client_alert_id is required" }, 400);
    }
    if (
      typeof latitude !== "number" || typeof longitude !== "number" ||
      !Number.isFinite(latitude) || !Number.isFinite(longitude) ||
      latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180
    ) {
      return jsonResponse({ error: "Valid latitude and longitude are required" }, 400);
    }

    // Keep only well-formed recipient objects; the DB function validates ownership.
    const recipients = (Array.isArray(payload.recipients) ? payload.recipients : [])
      .slice(0, 25)
      .filter((r): r is Record<string, unknown> => typeof r === "object" && r !== null)
      .map((r) => ({
        contact_id: typeof r.contact_id === "string" ? r.contact_id : null,
        contact_user_id: typeof r.contact_user_id === "string" ? r.contact_user_id : null,
      }));

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const { data, error } = await adminClient.rpc("create_alert_tx", {
      p_user_id: callerId,
      p_client_alert_id: clientAlertId,
      p_latitude: latitude,
      p_longitude: longitude,
      p_note: typeof payload.note === "string" ? payload.note : null,
      p_recipients: recipients,
    });

    if (error) {
      if (error.message?.includes("rate_limit_exceeded")) {
        return jsonResponse({ error: "Rate limit exceeded. Try again shortly." }, 429);
      }
      if (error.code === "22P02") {
        return jsonResponse({ error: "Invalid recipient id format" }, 400);
      }
      console.error("create_alert_tx error:", error);
      return jsonResponse({ error: "Failed to create alert" }, 500);
    }

    // TODO: dispatch FCM push to recipients who have an fcm_token on trusted_contacts.
    return jsonResponse(data, data.idempotent_replay ? 200 : 201);
  } catch (err) {
    console.error("create-alert error:", err);
    return jsonResponse({ error: "Unexpected server error" }, 500);
  }
});