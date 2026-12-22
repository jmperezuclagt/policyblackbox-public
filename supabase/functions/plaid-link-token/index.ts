import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";

const PLAID_CLIENT_ID = Deno.env.get("PLAID_CLIENT_ID")!;
const PLAID_SECRET = Deno.env.get("PLAID_SECRET")!;
const PLAID_ENV = Deno.env.get("PLAID_ENV") ?? "sandbox";

// redirect_uri is only used for app-to-app OAuth (e.g. Chase) and must be a
// registered https URL; Plaid's dashboard rejects custom schemes. Points at
// the plaid-oauth-redirect function, which 302s into the app.
const MOBILE_REDIRECT_URI = Deno.env.get("PLAID_MOBILE_REDIRECT_URI") ??
  `${Deno.env.get("SUPABASE_URL")}/functions/v1/plaid-oauth-redirect`;
// completion_redirect_uri closes the Hosted Link browser session when Link
// finishes. Per Plaid docs it needs no registration, so the app scheme goes
// straight to Plaid with no intermediate page.
const COMPLETION_REDIRECT_URI = Deno.env.get("PLAID_COMPLETION_REDIRECT_URI") ??
  "policyblackbox://plaid-oauth";
const WEB_REDIRECT_URI = Deno.env.get("PLAID_WEB_REDIRECT_URI");

const PLAID_BASE = `https://${PLAID_ENV}.plaid.com`;

// Best-effort record of issued tokens so /link/token/get can be used to
// inspect session outcomes and errors later.
async function recordToken(userId: string, linkToken: string, hosted: boolean) {
  try {
    await fetch(`${Deno.env.get("SUPABASE_URL")}/rest/v1/plaid_link_tokens`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        apikey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
        Authorization: `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!}`,
      },
      body: JSON.stringify({ user_id: userId, link_token: linkToken, hosted }),
    });
    // Retention policy: link-token records are kept for 90 days
    const cutoff = new Date(Date.now() - 90 * 24 * 3600 * 1000).toISOString();
    await fetch(
      `${Deno.env.get("SUPABASE_URL")}/rest/v1/plaid_link_tokens?created_at=lt.${cutoff}`,
      {
        method: "DELETE",
        headers: {
          apikey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
          Authorization: `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!}`,
        },
      },
    );
  } catch (err) {
    console.error("recordToken failed:", err);
  }
}

async function createLinkToken(body: Record<string, unknown>) {
  const res = await fetch(`${PLAID_BASE}/link/token/create`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  if (!res.ok) {
    throw new Error(`Plaid link/token/create → ${res.status}: ${await res.text()}`);
  }
  return res.json();
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const userId = await requireUid(req);
    const { platform } = await req.json();

    const baseBody: Record<string, unknown> = {
      client_id: PLAID_CLIENT_ID,
      secret: PLAID_SECRET,
      client_name: "Policy Blackbox",
      user: { client_user_id: userId },
      products: ["transactions"],
      transactions: { days_requested: 730 },
      country_codes: ["US"],
      language: "en",
    };

    const isMobile = platform === "ios" || platform === "android";
    let hostedError: string | null = null;

    if (isMobile) {
      // Hosted Link: the whole flow (including bank OAuth) runs in the system
      // browser on plaid.com, then redirects back into the app. This is the
      // only way OAuth banks (Wells Fargo, Chase, …) work from a webview app.
      try {
        const data = await createLinkToken({
          ...baseBody,
          redirect_uri: MOBILE_REDIRECT_URI,
          hosted_link: {
            completion_redirect_uri: COMPLETION_REDIRECT_URI,
            is_mobile_app: true,
            url_lifetime_seconds: 900,
          },
        });
        await recordToken(userId, data.link_token, true);
        return new Response(
          JSON.stringify({ link_token: data.link_token, hosted_link_url: data.hosted_link_url }),
          { headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      } catch (err) {
        // Most likely the redirect URI isn't registered in the Plaid dashboard
        // yet. Fall back to a plain token so non-OAuth banks keep working.
        console.error("hosted link token failed, falling back to plain token:", err);
        hostedError = err instanceof Error ? err.message : String(err);
      }
    }

    if (!isMobile && WEB_REDIRECT_URI) {
      baseBody.redirect_uri = WEB_REDIRECT_URI;
    }

    const data = await createLinkToken(baseBody);
    await recordToken(userId, data.link_token, false);
    return new Response(JSON.stringify({ link_token: data.link_token, hosted_error: hostedError }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("plaid-link-token error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
