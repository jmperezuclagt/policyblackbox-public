import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { corsHeaders } from "../_shared/firebaseAuth.ts";

// One-time / incremental backfill: embed employer_benefit_master.employer_name
// into name_embedding with on-platform gte-small. Call repeatedly until the
// response reports remaining: 0 (each call processes one batch, ~a few seconds).
//
//   curl -X POST "$SB_URL/functions/v1/embed-employers" \
//     -H "Authorization: Bearer $SERVICE_ROLE_KEY" -d '{"batch":200}'
//
// Re-runnable and idempotent: only rows with a NULL embedding are touched, so a
// crash or a newly-inserted employer is picked up on the next call.

const SB_URL = Deno.env.get("SUPABASE_URL")!;
const SB_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
// deno-lint-ignore no-explicit-any
const model = new (globalThis as any).Supabase.ai.Session("gte-small");

const H = { apikey: SB_SERVICE_KEY, Authorization: `Bearer ${SB_SERVICE_KEY}`, "Content-Type": "application/json" };
const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  try {
    // gte-small is memory-heavy in the edge worker — batches >~10 hit
    // WORKER_RESOURCE_LIMIT, so keep this small and loop. shard/shards let N
    // workers run in parallel over disjoint id slices (worker k: id % shards = k).
    const { batch = 10, shard = 0, shards = 1 } = await req.json().catch(() => ({}));

    const rows: Array<{ id: number; employer_name: string }> = await fetch(
      `${SB_URL}/rest/v1/rpc/embed_todo`,
      { method: "POST", headers: H, body: JSON.stringify({ p_batch: batch, p_shard: shard, p_shards: shards }) },
    ).then((r) => r.json());

    let processed = 0;
    for (const row of rows) {
      const name = (row.employer_name ?? "").trim();
      if (!name) continue;
      const embedding = await model.run(name, { mean_pool: true, normalize: true });
      await fetch(`${SB_URL}/rest/v1/employer_benefit_master?id=eq.${row.id}`, {
        method: "PATCH",
        headers: { ...H, Prefer: "return=minimal" },
        body: JSON.stringify({ name_embedding: embedding }),
      });
      processed++;
    }

    // How many still need embedding, so the caller knows when to stop.
    const head = await fetch(
      `${SB_URL}/rest/v1/employer_benefit_master?name_embedding=is.null&select=id`,
      { headers: { ...H, Prefer: "count=exact", Range: "0-0" } },
    );
    const remaining = Number((head.headers.get("content-range") ?? "*/0").split("/")[1]) || 0;

    return json({ processed, remaining });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
