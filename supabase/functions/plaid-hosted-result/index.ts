import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";

const PLAID_CLIENT_ID = Deno.env.get("PLAID_CLIENT_ID")!;
const PLAID_SECRET = Deno.env.get("PLAID_SECRET")!;
const PLAID_ENV = Deno.env.get("PLAID_ENV") ?? "sandbox";

const PLAID_BASE = `https://${PLAID_ENV}.plaid.com`;

// After a Hosted Link session finishes, the public token isn't handed to the
// client — it has to be fetched server-side via /link/token/get.
serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const uid = await requireUid(req);
    const { linkToken } = await req.json();
    if (!linkToken) {
      return new Response(JSON.stringify({ error: "Missing linkToken" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Ownership check: the link token must have been issued to this user
    const ownRes = await fetch(
      `${Deno.env.get("SUPABASE_URL")}/rest/v1/plaid_link_tokens?link_token=eq.${encodeURIComponent(linkToken)}&user_id=eq.${encodeURIComponent(uid)}&select=id&limit=1`,
      {
        headers: {
          apikey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
          Authorization: `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!}`,
        },
      },
    );
    const owned = await ownRes.json();
    if (!Array.isArray(owned) || owned.length === 0) {
      return new Response(JSON.stringify({ error: "Unknown link token" }), {
        status: 403,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const res = await fetch(`${PLAID_BASE}/link/token/get`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        client_id: PLAID_CLIENT_ID,
        secret: PLAID_SECRET,
        link_token: linkToken,
      }),
    });
    if (!res.ok) {
      throw new Error(`Plaid link/token/get → ${res.status}: ${await res.text()}`);
    }

    const data = await res.json();
    const sessions = data.link_sessions ?? [];
    for (const session of sessions) {
      const results = session.results?.item_add_results ?? [];
      for (const result of results) {
        if (result.public_token) {
          return new Response(
            JSON.stringify({
              public_token: result.public_token,
              institution_name: result.institution?.name ?? null,
            }),
            { headers: { ...corsHeaders, "Content-Type": "application/json" } },
          );
        }
      }
    }

    // Session exists but no completed item — user abandoned or is mid-flow.
    return new Response(JSON.stringify({ public_token: null }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("plaid-hosted-result error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
