import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { corsHeaders } from "../_shared/firebaseAuth.ts";

// Semantic FALLBACK for the employer typeahead. The client hits the fast
// alias+trigram RPC first; only when that has no confident hit does it call this
// to embed the query (on-platform gte-small, 384-dim, no external key) and run a
// vector nearest-neighbour search via match_employer_semantic. Public, no auth —
// same as the primary RPC.

const SB_URL = Deno.env.get("SUPABASE_URL")!;
const SB_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
// deno-lint-ignore no-explicit-any
const model = new (globalThis as any).Supabase.ai.Session("gte-small");

const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  try {
    const { q, limit = 8 } = await req.json();
    const query = String(q ?? "").trim();
    if (query.length < 2) return json({ candidates: [] });

    // gte-small; normalize so cosine distance is meaningful.
    const embedding = await model.run(query, { mean_pool: true, normalize: true });

    const res = await fetch(`${SB_URL}/rest/v1/rpc/match_employer_semantic`, {
      method: "POST",
      headers: {
        apikey: SB_SERVICE_KEY,
        Authorization: `Bearer ${SB_SERVICE_KEY}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ query_embedding: embedding, p_limit: limit }),
    });
    const candidates = res.ok ? await res.json() : [];
    return json({ candidates });
  } catch (e) {
    // Never block the typeahead — a failed fallback just means no extra results.
    return json({ candidates: [], error: String(e) });
  }
});
