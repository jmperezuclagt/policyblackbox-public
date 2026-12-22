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

// Known insurance carrier names. Matched with word boundaries (so "aig"
// matches "AIG INSURANCE" but never "campaign"). Multi-word entries match
// across any whitespace.
const CARRIER_PATTERNS = [
  // Big life carriers and their transaction-name variants
  "new york life", "nyl", "nylife", "nylim",
  "metlife", "met life", "brighthouse",
  "prudential", "pruco",
  "northwestern mutual", "nwm",
  "massmutual", "mass mutual",
  "principal life", "principal financial",
  "guardian life", "the guardian", "guardian ins",
  "transamerica",
  "lincoln financial", "lincoln benefit", "lincoln natl", "lincoln national",
  "sun life",
  "nationwide",
  "state farm",
  "allstate",
  "john hancock",
  "aig", "american general", "corebridge", "valic",
  "pacific life",
  "penn mutual",
  "banner life", "legal & general", "legal and general",
  "protective life", "protective ins",
  "securian", "minnesota life",
  "unum",
  "cigna",
  "axa", "equitable",
  "voya",
  "genworth",
  "mutual of omaha", "united of omaha",
  "north american company", "north american life",
  "american national",
  "globe life",
  "united american",
  "colonial penn", "colonial life",
  "gerber life",
  "sbli", "savings bank life",
  // More life / annuity carriers
  "primerica",
  "midland national",
  "national life group", "national life ins",
  "foresters",
  "americo",
  "assurity",
  "lafayette life",
  "ohio national",
  "symetra",
  "fidelity & guaranty", "fidelity and guaranty", "f&g annuities",
  "kansas city life",
  "security mutual",
  "william penn",
  "aaa life",
  "liberty national", "torchmark",
  "physicians mutual",
  "sagicor",
  "trustage", "cmfg life",
  "western & southern", "western and southern", "western-southern",
  "usaa life", "usaa ins",
  "amica",
  "erie insurance", "erie ins",
  "auto-owners",
  "thrivent",
  "knights of columbus", "koc insurance",
  "modern woodmen",
  "woodmen of the world", "woodmenlife",
  // Digital-first life insurers
  "ethos life", "ethos ins",
  "ladder life", "ladderlife",
  "bestow",
  "haven life",
  "fabric by gerber", "fabric ins",
  "lemonade life",
];

// Escape regex specials, then require word boundaries so short names ("aig",
// "axa") never match inside unrelated words.
const CARRIER_REGEXES = CARRIER_PATTERNS.map(
  p =>
    new RegExp(
      `\\b${p.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/\s+/g, "\\s+")}\\b`,
      "i",
    ),
);

// Generic patterns that suggest insurance (used only if carrier pattern doesn't match)
const GENERIC_PATTERNS = [
  /\blife ins(urance)?\b/i,
  /\bterm life\b/i,
  /\bwhole life\b/i,
  /\binsur(ance)?\b.*\blife\b/i,
];

type Frequency = "weekly" | "biweekly" | "monthly" | "annual" | "unknown";

interface DetectedPremium {
  merchantName: string;
  amount: number;
  frequency: Frequency;
  lastDate: string;
  occurrences: number;
  category: string;
  // The raw `amount` is whatever cadence `frequency` says it is — these three
  // are always the same premium normalized to each cadence, so the client
  // never has to guess "$50/wk" means "$217/mo" itself. `unknown` frequency
  // (fewer than 2 sightings) is treated as monthly for normalization, since
  // that's the most common real-world cadence for a first-seen charge.
  weeklyAmount: number;
  monthlyAmount: number;
  annualAmount: number;
}

// Convert a single amount + its observed cadence into all three cadences.
function normalizeCadence(amount: number, frequency: Frequency): Pick<DetectedPremium, "weeklyAmount" | "monthlyAmount" | "annualAmount"> {
  const annual =
    frequency === "weekly" ? amount * 52 :
    frequency === "biweekly" ? amount * 26 :
    frequency === "annual" ? amount :
    amount * 12; // monthly or unknown
  return {
    weeklyAmount: Math.round((annual / 52) * 100) / 100,
    monthlyAmount: Math.round((annual / 12) * 100) / 100,
    annualAmount: Math.round(annual * 100) / 100,
  };
}

function detectInsuranceTransaction(name: string, merchantName: string): boolean {
  const haystack = `${name} ${merchantName}`;
  if (CARRIER_REGEXES.some(r => r.test(haystack))) return true;
  return GENERIC_PATTERNS.some(r => r.test(haystack));
}

// Recurring payments in these Plaid categories are almost never insurance —
// keep them out of the "possible premiums" menu to cut noise.
const CANDIDATE_EXCLUDED_CATEGORIES = new Set([
  "FOOD_AND_DRINK", "TRANSPORTATION", "TRAVEL", "ENTERTAINMENT",
  "GENERAL_MERCHANDISE", "PERSONAL_CARE", "RENT_AND_UTILITIES",
  "HOME_IMPROVEMENT", "INCOME", "TRANSFER_IN", "TRANSFER_OUT",
  "BANK_FEES", "LOAN_PAYMENTS",
]);

function inferFrequency(dates: string[]): Frequency {
  if (dates.length < 2) return "unknown";
  const sorted = [...dates].sort();
  const gaps: number[] = [];
  for (let i = 1; i < sorted.length; i++) {
    const a = new Date(sorted[i - 1]);
    const b = new Date(sorted[i]);
    gaps.push((b.getTime() - a.getTime()) / (1000 * 60 * 60 * 24));
  }
  const avg = gaps.reduce((s, g) => s + g, 0) / gaps.length;
  if (avg < 10) return "weekly";
  if (avg < 20) return "biweekly";
  if (avg < 45) return "monthly";
  if (avg > 300) return "annual";
  return "unknown";
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const userId = await requireUid(req);
    const { mode } = await req.json().catch(() => ({} as { mode?: string }));

    // Fetch all Plaid items for this user
    const { data: items, error: dbErr } = await supabase
      .from("plaid_items")
      .select("access_token, institution_name")
      .eq("user_id", userId);

    if (dbErr) throw new Error(dbErr.message);
    if (!items || items.length === 0) {
      return new Response(JSON.stringify({ premiums: [], banks: [] }), {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const endDate = new Date().toISOString().split("T")[0];
    const startDate = new Date(Date.now() - 730 * 24 * 60 * 60 * 1000)
      .toISOString()
      .split("T")[0];

    // Two tiers, aggregated across all connected banks and keyed by merchant:
    //   insurance — carrier name match or bank-categorized as insurance
    //   other     — everything else, later filtered down to genuinely
    //               recurring payments and offered as selectable candidates
    interface Bucket { entries: { date: string; amount: number }[]; raw: string; category: string; insurance: boolean }
    const buckets = new Map<string, Bucket>();
    // mode === "all": also return the raw outflow list so the user can browse
    // and hand-pick specific transactions in the app.
    const rawTransactions: { date: string; name: string; amount: number; category: string; bank: string }[] = [];

    for (const item of items) {
      let offset = 0;
      let total = Infinity;

      while (offset < total) {
        const res = await fetch(`${PLAID_BASE}/transactions/get`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            client_id: PLAID_CLIENT_ID,
            secret: PLAID_SECRET,
            access_token: item.access_token,
            start_date: startDate,
            end_date: endDate,
            options: { count: 500, offset, include_personal_finance_category: true },
          }),
        });

        if (!res.ok) break;
        const data = await res.json();
        total = data.total_transactions ?? 0;

        for (const tx of data.transactions ?? []) {
          // Only outflows (positive = money leaving account in Plaid's convention),
          // and nothing under $5 — real premiums aren't micro-charges.
          if (tx.amount < 5) continue;
          const name = tx.name ?? "";
          const merchant = tx.merchant_name ?? "";
          const key = (merchant || name).toLowerCase().trim();
          if (!key) continue;

          if (mode === "all") {
            rawTransactions.push({
              date: tx.date,
              name: merchant || name,
              amount: tx.amount,
              category: tx.personal_finance_category?.primary ?? "",
              bank: item.institution_name,
            });
          }

          const pfcPrimary = (tx.personal_finance_category?.primary ?? "").toUpperCase();
          const pfcDetailed = (tx.personal_finance_category?.detailed ?? "").toUpperCase();
          const isInsurance =
            pfcDetailed.includes("INSURANCE") ||
            pfcPrimary.includes("INSURANCE") ||
            detectInsuranceTransaction(name, merchant);

          if (!isInsurance && CANDIDATE_EXCLUDED_CATEGORIES.has(pfcPrimary)) continue;

          const bucket = buckets.get(key) ?? {
            entries: [],
            raw: merchant || name,
            category: tx.personal_finance_category?.primary ?? (isInsurance ? "Insurance" : "Other"),
            insurance: false,
          };
          bucket.insurance ||= isInsurance;
          bucket.entries.push({ date: tx.date, amount: tx.amount });
          buckets.set(key, bucket);
        }

        offset += (data.transactions?.length ?? 0);
        if (offset >= total) break;
      }
    }

    // A payment stream is "recurring" when it hit 2+ times on a plausible
    // cadence (5–400 day median gap). Amount consistency is guaranteed by
    // clustering below.
    const isRecurring = (entries: { date: string; amount: number }[]): boolean => {
      if (entries.length < 2) return false;
      const dates = entries.map(e => new Date(e.date).getTime()).sort((a, b) => a - b);
      const gaps: number[] = [];
      for (let i = 1; i < dates.length; i++) gaps.push((dates[i] - dates[i - 1]) / 86_400_000);
      const median = gaps.sort((a, b) => a - b)[Math.floor(gaps.length / 2)];
      return median >= 5 && median <= 400;
    };

    // Split one merchant's history into distinct payment streams by amount —
    // two policies paid to the same carrier (e.g. $45/mo and $120/mo, both to
    // AIG) must surface as two rows, never merge into one.
    const clusterByAmount = (entries: { date: string; amount: number }[]) => {
      const sorted = [...entries].sort((a, b) => a.amount - b.amount);
      const clusters: { date: string; amount: number }[][] = [];
      for (const e of sorted) {
        const cur = clusters[clusters.length - 1];
        if (cur && e.amount <= cur[0].amount * 1.15) cur.push(e);
        else clusters.push([e]);
      }
      return clusters;
    };

    const toDetected = (b: Bucket, cluster: { date: string; amount: number }[]): DetectedPremium => {
      const sorted = [...cluster].sort((x, y) => x.date.localeCompare(y.date));
      const amount = sorted[sorted.length - 1].amount; // most recent charge
      const frequency = inferFrequency(sorted.map(e => e.date));
      return {
        merchantName: b.raw,
        amount,
        frequency,
        lastDate: sorted[sorted.length - 1].date,
        occurrences: cluster.length,
        category: b.category,
        ...normalizeCadence(amount, frequency),
      };
    };

    const premiums: DetectedPremium[] = [];
    const candidates: DetectedPremium[] = [];
    for (const [, b] of buckets) {
      if (b.entries.length === 0) continue;
      for (const cluster of clusterByAmount(b.entries)) {
        if (b.insurance) {
          premiums.push(toDetected(b, cluster));
        } else if (isRecurring(cluster)) {
          candidates.push(toDetected(b, cluster));
        }
      }
    }

    // Most recent payment first; cap the candidate menu at 50 rows.
    premiums.sort((a, b) => b.lastDate.localeCompare(a.lastDate));
    candidates.sort((a, b) => b.lastDate.localeCompare(a.lastDate));

    const banks = items.map(i => i.institution_name);

    if (mode === "all") {
      rawTransactions.sort((a, b) => b.date.localeCompare(a.date));
      return new Response(
        JSON.stringify({ premiums, candidates: candidates.slice(0, 50), banks, transactions: rawTransactions.slice(0, 1000) }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    return new Response(JSON.stringify({ premiums, candidates: candidates.slice(0, 50), banks }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("plaid-transactions error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
