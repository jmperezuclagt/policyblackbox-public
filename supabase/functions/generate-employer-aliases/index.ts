import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { corsHeaders } from "../_shared/firebaseAuth.ts";

// LLM alias generator — NOT hardcoded rules. For each employer (highest headcount
// first) it asks the model "what would a real person type to find THIS employer?"
// and feeds the answers through insert_safe_aliases, which enforces the safety
// invariant in SQL. Resumable: call until remaining: 0.
//
//   curl -X POST "$SB/functions/v1/generate-employer-aliases" \
//     -H "Authorization: Bearer $SERVICE_ROLE_KEY" -d '{"batch":30}'

const SB_URL = Deno.env.get("SUPABASE_URL")!;
const SB_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const ANTHROPIC_API_KEY = Deno.env.get("ANTHROPIC_API_KEY")!;

const H = { apikey: SB_SERVICE_KEY, Authorization: `Bearer ${SB_SERVICE_KEY}`, "Content-Type": "application/json" };
const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

const PROMPT = (rows: Array<{ n: string; name: string; state: string | null; sector: string | null }>) => `
You reverse-engineer employer search aliases. For each employer below, list EVERY
distinct term a real US employee might TYPE to find THAT exact employer — and only
that one. Be thorough: a well-known company commonly has 5-10 valid aliases.

Include all that apply:
- acronyms / initialisms (e.g. "ge", "jpm")
- stock ticker symbols (e.g. "aapl", "msft")
- brands, products, apps, teams, or divisions that file under this legal entity
  (a sports team under its holding LLC, a studio/network under its parent, a
  product like "instagram" under Meta, "aws" under Amazon, "hulu" under Disney)
- campus / subsidiary / DBA names that roll up to it
- former names and pre-merger names
- common short forms, informal names ("the X company", "X corp/inc/co")
- realistic misspellings and phonetic variants

EXCLUDE only: truly generic words; terms that plausibly fit a DIFFERENT employer
(ambiguous brand words shared across companies — e.g. "delta", "apex"); and the
employer's own exact name. When a term clearly and uniquely points to THIS
employer, INCLUDE it — lean toward inclusion for unambiguous variants.

Return STRICT JSON: an object mapping each employer's "id" to an array of
lowercase alias strings. No prose.

Employers:
${JSON.stringify(rows.map(r => ({ id: r.n, name: r.name, state: r.state, sector: r.sector })))}
`.trim();

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  try {
    const { batch = 30 } = await req.json().catch(() => ({}));

    // Atomically CLAIM a disjoint batch (marks aliases_generated=true + FOR UPDATE
    // SKIP LOCKED), so any number of concurrent workers never collide.
    const rows: Array<{ employer_name_norm: string; employer_name: string; sector: string | null }> =
      await fetch(`${SB_URL}/rest/v1/rpc/claim_alias_batch`, {
        method: "POST", headers: H, body: JSON.stringify({ p_batch: batch }),
      }).then(r => r.json());

    if (!Array.isArray(rows) || !rows.length) return json({ processed: 0, inserted: 0, remaining: 0 });

    const compact = rows.map(r => ({ n: r.employer_name_norm, name: r.employer_name, state: null, sector: r.sector }));

    const resp = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: { "x-api-key": ANTHROPIC_API_KEY, "anthropic-version": "2023-06-01", "Content-Type": "application/json" },
      body: JSON.stringify({
        model: "claude-haiku-4-5-20251001",
        max_tokens: 4096,
        messages: [{ role: "user", content: PROMPT(compact) }],
      }),
    });
    const data = await resp.json();
    const text = data?.content?.[0]?.text ?? "{}";
    let map: Record<string, string[]> = {};
    try { map = JSON.parse(text.slice(text.indexOf("{"), text.lastIndexOf("}") + 1)); } catch { map = {}; }

    // Flatten to {alias, canonical} pairs; SQL enforces the safety invariant.
    const pairs: Array<{ alias: string; canonical: string }> = [];
    for (const r of rows) {
      for (const a of (map[r.employer_name_norm] ?? [])) {
        if (typeof a === "string" && a.trim()) pairs.push({ alias: a.trim(), canonical: r.employer_name_norm });
      }
    }

    let inserted = 0;
    if (pairs.length) {
      const ins = await fetch(`${SB_URL}/rest/v1/rpc/insert_safe_aliases`, {
        method: "POST", headers: H, body: JSON.stringify({ pairs }),
      });
      inserted = ins.ok ? Number(await ins.json()) || 0 : 0;
    }

    // (Rows were already marked done atomically by claim_alias_batch.)
    const head = await fetch(
      `${SB_URL}/rest/v1/employer_benefit_master?aliases_generated=eq.false&select=employer_name_norm`,
      { headers: { ...H, Prefer: "count=exact", Range: "0-0" } },
    );
    const remaining = Number((head.headers.get("content-range") ?? "*/0").split("/")[1]) || 0;

    return json({ processed: rows.length, inserted, remaining });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
