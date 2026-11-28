import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type ZoneAction = "approve" | "reject" | "expire";

interface AdminZoneActionPayload {
  zone_id: string;
  action: ZoneAction;
  reason?: string;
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

    const actorId = userData.user.id;
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    // Verify caller has admin role
    const { data: profile, error: profErr } = await adminClient
      .from("profiles")
      .select("role")
      .eq("id", actorId)
      .maybeSingle();

    if (profErr || !profile || profile.role !== "admin") {
      await adminClient.from("audit_logs").insert({
        actor_id: actorId,
        action: "unauthorized_admin_zone_attempt",
        target_type: "risk_zones",
        details: { reason: "Caller is not an admin" },
      });
      return jsonResponse({ error: "Forbidden: admin access required" }, 403);
    }

    let payload: AdminZoneActionPayload;
    try {
      payload = await req.json();
    } catch {
      return jsonResponse({ error: "Body must be valid JSON" }, 400);
    }
    const zoneId = typeof payload.zone_id === "string" ? payload.zone_id.trim() : "";
    const action = payload.action;

    if (!zoneId) {
      return jsonResponse({ error: "zone_id is required" }, 400);
    }
    if (action !== "approve" && action !== "reject" && action !== "expire") {
      return jsonResponse({ error: "action must be 'approve', 'reject', or 'expire'" }, 400);
    }

    const { data: existingZone, error: zoneErr } = await adminClient
      .from("risk_zones")
      .select("id, status")
      .eq("id", zoneId)
      .maybeSingle();

    if (zoneErr || !existingZone) {
      return jsonResponse({ error: "Risk zone not found" }, 404);
    }

    const nextStatus =
      action === "approve" ? "approved" : action === "reject" ? "rejected" : "expired";
    const { data: updatedZone, error: updateErr } = await adminClient
      .from("risk_zones")
      .update({ status: nextStatus }) // data_version + updated_at are bumped by a DB trigger
      .eq("id", zoneId)
      .select("id, title, status, data_version, updated_at")
      .single();

    if (updateErr || !updatedZone) {
      return jsonResponse({ error: "Failed to update risk zone" }, 500);
    }

    await adminClient.from("audit_logs").insert({
      actor_id: actorId,
      action: `zone_${action}`,
      target_type: "risk_zones",
      target_id: zoneId,
      details: {
        previous_status: existingZone.status,
        new_status: nextStatus,
        data_version: updatedZone.data_version,
        reason: payload.reason ?? null,
      },
    });

    return jsonResponse({
      zone: updatedZone,
      audit_logged: true,
    }, 200);
  } catch (err) {
    console.error("admin-zone-action error:", err);
    return jsonResponse({ error: "Unexpected server error" }, 500);
  }
});