import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";

const PLAID_CLIENT_ID = Deno.env.get("PLAID_CLIENT_ID")!;
const PLAID_SECRET = Deno.env.get("PLAID_SECRET")!;
const PLAID_ENV = Deno.env.get("PLAID_ENV") ?? "sandbox";
const PLAID_BASE = `https://${PLAID_ENV}.plaid.com`;

const supabase = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
);

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const userId = await requireUid(req);
    const { publicToken, institutionName } = await req.json();
    if (!publicToken) {
      return new Response(JSON.stringify({ error: "Missing publicToken" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Exchange public token for access token
    const res = await fetch(`${PLAID_BASE}/item/public_token/exchange`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        client_id: PLAID_CLIENT_ID,
        secret: PLAID_SECRET,
        public_token: publicToken,
      }),
    });

    if (!res.ok) {
      throw new Error(`Token exchange failed: ${await res.text()}`);
    }

    const { access_token, item_id } = await res.json();

    // Store access token server-side in Supabase (never sent back to client)
    const { error: dbError } = await supabase
      .from("plaid_items")
      .upsert({
        user_id: userId,
        item_id,
        access_token,
        institution_name: institutionName ?? "Bank",
        created_at: new Date().toISOString(),
      }, { onConflict: "item_id" });

    if (dbError) throw new Error(`DB store failed: ${dbError.message}`);

    return new Response(JSON.stringify({ item_id, institution: institutionName }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("plaid-exchange-token error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
