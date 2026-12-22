import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

// Temporary diagnostic: replays recent Link sessions (events + errors) from
// Plaid via /link/token/get. Delete after debugging.
const PLAID_CLIENT_ID = Deno.env.get("PLAID_CLIENT_ID")!;
const PLAID_SECRET = Deno.env.get("PLAID_SECRET")!;
const PLAID_ENV = Deno.env.get("PLAID_ENV") ?? "sandbox";
const PLAID_BASE = `https://${PLAID_ENV}.plaid.com`;

serve(async (req) => {
  const body = await req.json().catch(() => ({} as { action?: string; queries?: string[] }));

  // Which institutions (e.g. insurers) exist in Plaid's network, and with
  // which products?
  if (body.action === "inst" && Array.isArray(body.queries)) {
    const results: Record<string, unknown[]> = {};
    for (const q of body.queries.slice(0, 20)) {
      const r = await fetch(`${PLAID_BASE}/institutions/search`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          client_id: PLAID_CLIENT_ID,
          secret: PLAID_SECRET,
          query: q,
          country_codes: ["US"],
        }),
      });
      const data = await r.json();
      results[q] = (data.institutions ?? []).slice(0, 4).map((i: any) => ({
        name: i.name,
        id: i.institution_id,
        products: i.products,
        oauth: i.oauth,
      }));
    }
    return new Response(JSON.stringify(results, null, 1), {
      headers: { "Content-Type": "application/json" },
    });
  }

  const res = await fetch(
    `${Deno.env.get("SUPABASE_URL")}/rest/v1/plaid_link_tokens?select=created_at,link_token,hosted&order=created_at.desc&limit=6`,
    {
      headers: {
        apikey: Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
        Authorization: `Bearer ${Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!}`,
      },
    },
  );
  const rows = await res.json();
  const out = [];
  for (const row of rows) {
    const got = await fetch(`${PLAID_BASE}/link/token/get`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ client_id: PLAID_CLIENT_ID, secret: PLAID_SECRET, link_token: row.link_token }),
    });
    const data = await got.json();
    const sessions = (data.link_sessions ?? []).map((s: any) => ({
      started_at: s.started_at,
      finished_at: s.finished_at ?? null,
      events: (s.events ?? []).map((e: any) => ({ name: e.event_name, at: e.timestamp, ...(e.event_metadata ?? {}) })),
      item_add_results: (s.results?.item_add_results ?? []).map((r: any) => ({
        has_public_token: !!r.public_token,
        institution: r.institution?.name,
      })),
    }));
    out.push({ created_at: row.created_at, sessions });
  }
  return new Response(JSON.stringify(out, null, 1), {
    headers: { "Content-Type": "application/json" },
  });
});
