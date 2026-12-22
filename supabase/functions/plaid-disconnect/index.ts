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

// Disconnecting a bank must actually revoke access: /item/remove invalidates
// the access token at Plaid, then the stored token is deleted from the DB.
serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const userId = await requireUid(req);
    const { itemId } = await req.json();
    if (!itemId) {
      return new Response(JSON.stringify({ error: "Missing itemId" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: item, error: findError } = await supabase
      .from("plaid_items")
      .select("access_token")
      .eq("user_id", userId)
      .eq("item_id", itemId)
      .maybeSingle();
    if (findError) throw new Error(`DB lookup failed: ${findError.message}`);

    if (item?.access_token) {
      const res = await fetch(`${PLAID_BASE}/item/remove`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          client_id: PLAID_CLIENT_ID,
          secret: PLAID_SECRET,
          access_token: item.access_token,
        }),
      });
      if (!res.ok) {
        // Token may already be invalid at Plaid — still delete our record.
        console.error("plaid /item/remove failed:", res.status, await res.text());
      }
    }

    const { error: delError } = await supabase
      .from("plaid_items")
      .delete()
      .eq("user_id", userId)
      .eq("item_id", itemId);
    if (delError) throw new Error(`DB delete failed: ${delError.message}`);

    return new Response(JSON.stringify({ removed: true }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("plaid-disconnect error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
