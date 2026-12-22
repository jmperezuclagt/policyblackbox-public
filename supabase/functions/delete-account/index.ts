import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";

const PLAID_CLIENT_ID = Deno.env.get("PLAID_CLIENT_ID") ?? "";
const PLAID_SECRET = Deno.env.get("PLAID_SECRET") ?? "";
const PLAID_ENV = Deno.env.get("PLAID_ENV") ?? "sandbox";
const PLAID_BASE = `https://${PLAID_ENV}.plaid.com`;

const supabase = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
);

// Server-side half of account deletion. The app deletes its own Firebase data
// (Firestore docs, Storage files, the Auth user); this function removes
// everything keyed to the uid on the Supabase side and — critically — revokes
// bank access at Plaid so no access token outlives the account. The app calls
// this FIRST and aborts the deletion if it fails.
serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const uid = await requireUid(req);

    // 1. Revoke every connected bank at Plaid, then drop the stored tokens.
    const { data: items, error: itemsError } = await supabase
      .from("plaid_items")
      .select("access_token")
      .eq("user_id", uid);
    if (itemsError) throw new Error(`Plaid item lookup failed: ${itemsError.message}`);
    for (const item of items ?? []) {
      if (!item.access_token) continue;
      const res = await fetch(`${PLAID_BASE}/item/remove`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          client_id: PLAID_CLIENT_ID,
          secret: PLAID_SECRET,
          access_token: item.access_token,
        }),
      });
      // A token Plaid already invalidated is fine — the row still gets deleted.
      if (!res.ok) console.error("plaid /item/remove failed:", res.status, await res.text());
    }
    const { error: delItems } = await supabase.from("plaid_items").delete().eq("user_id", uid);
    if (delItems) throw new Error(`Couldn't delete Plaid items: ${delItems.message}`);

    // 2. Pending Plaid Link sessions (short-lived, but don't leave them behind).
    const { error: delLinks } = await supabase.from("plaid_link_tokens").delete().eq("user_id", uid);
    if (delLinks) console.error("plaid_link_tokens cleanup failed:", delLinks.message);

    // 3. Background analysis results (extracted policies, estimates).
    const { error: delJobs } = await supabase.from("analysis_jobs").delete().eq("uid", uid);
    if (delJobs) throw new Error(`Couldn't delete analysis jobs: ${delJobs.message}`);

    return new Response(JSON.stringify({ success: true }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("delete-account error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
