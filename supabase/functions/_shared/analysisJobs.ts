// Background analysis jobs (analysis_jobs table): long AI work runs after the
// edge function has responded — the app starts a job, gets the id instantly,
// and polls. WKWebView kills fetches at ~60s, so nothing user-facing may block
// on generation. Service-role via PostgREST, same pattern as plaid_link_tokens.

const SB_URL = Deno.env.get("SUPABASE_URL")!;
const SB_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const jobHeaders = {
  apikey: SB_SERVICE_KEY,
  Authorization: `Bearer ${SB_SERVICE_KEY}`,
  "Content-Type": "application/json",
};

export async function createJob(uid: string, type: string, payload: unknown): Promise<string> {
  const resp = await fetch(`${SB_URL}/rest/v1/analysis_jobs`, {
    method: "POST",
    headers: { ...jobHeaders, Prefer: "return=representation" },
    body: JSON.stringify({ uid, type, payload }),
  });
  if (!resp.ok) throw new Error(`Couldn't create job: ${resp.status} ${await resp.text()}`);
  const rows = await resp.json();
  return rows[0].id;
}

export async function updateJob(id: string, patch: Record<string, unknown>) {
  await fetch(`${SB_URL}/rest/v1/analysis_jobs?id=eq.${id}`, {
    method: "PATCH",
    headers: jobHeaders,
    body: JSON.stringify({ ...patch, updated_at: new Date().toISOString() }),
  });
}

// Background work can die silently (worker recycle mid-generation) leaving a
// job in "processing" forever — the app would poll it endlessly. Treat any
// processing job older than this as failed at read time (found via evals/).
const STALE_MS = 4 * 60 * 1000;

export async function getJob(id: string, uid: string): Promise<{ status: string; result: unknown; error: string | null } | null> {
  const resp = await fetch(
    `${SB_URL}/rest/v1/analysis_jobs?id=eq.${encodeURIComponent(id)}&uid=eq.${encodeURIComponent(uid)}&select=status,result,error,updated_at`,
    { headers: jobHeaders },
  );
  if (!resp.ok) return null;
  const rows = await resp.json();
  const job = rows[0];
  if (!job) return null;
  if (job.status === "processing" && Date.now() - new Date(job.updated_at).getTime() > STALE_MS) {
    const error = "The analysis stalled — please try again.";
    await updateJob(id, { status: "error", error });
    return { status: "error", result: null, error };
  }
  return job;
}

/** Run `work` after the response is sent; falls back to a floating promise. */
export function runInBackground(work: Promise<unknown>) {
  // deno-lint-ignore no-explicit-any
  (globalThis as any).EdgeRuntime?.waitUntil?.(work) ?? work;
}
