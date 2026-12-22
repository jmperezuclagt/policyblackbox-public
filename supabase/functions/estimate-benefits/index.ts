import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { authErrorResponse, corsHeaders, requireUid } from "../_shared/firebaseAuth.ts";
import { clampBasicAddToLife } from "../_shared/coverageGuards.ts";
import { extractWebSources } from "../_shared/webSources.ts";

const ANTHROPIC_API_KEY = Deno.env.get("ANTHROPIC_API_KEY")!;

class RateLimitError extends Error {}
const SB_URL = Deno.env.get("SUPABASE_URL")!;
const SB_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

// Profile-only estimator: NO document — just employer + pay + age. Sibling of
// parse-paystub (which estimates from deduction lines); this one estimates from
// employer plan research alone, so it must be conservative about what it claims.
//
// Modes:
//   { action: "start", person, ... } → creates an analysis_jobs row, runs the
//     estimate in the background (EdgeRuntime.waitUntil), returns { jobId }
//     immediately — the app polls. This is the primary mode: generation can
//     exceed the ~60s WKWebView fetch timeout, so the app must never block on it.
//   { action: "poll", jobId }        → { status, result?, error? }
//   legacy (no action)               → synchronous generate (older app builds).
const SYSTEM_PROMPT = `You are Policy Blackbox's benefits researcher. You are given ONLY a person's profile — employer, base salary, job title, bonus %, age — with NO documents. Estimate the employer-provided life insurance this person MOST LIKELY has, from employer plan research.

BE FAST — the app is waiting. Web search is the slow step: use AT MOST 2 searches, and prefer zero:
- If the context gives a VERIFIED GROUP LIFE CARRIER (U.S. DOL Form 5500 filings) it is AUTHORITATIVE — use it with NO carrier search; spend your budget (if any) only on the coverage formula.
- Public-sector employers (government, university systems, school districts) don't appear in DOL filings, but their plans are PUBLIC: one search of the system-wide official benefits site (state HR portal, university system HR, federal OPM/FEGLI) confirms both the carrier and the coverage formula. Research the SYSTEM's plan, not the individual campus/office.
- If one search doesn't surface the coverage formula, STOP searching — emit the typical default (1× base salary) at "low"/"medium" confidence rather than searching more. A fast conservative estimate beats a slow perfect one.

RESEARCH THE EMPLOYER'S PLAN:
- One good search when needed: "<employer> employee benefits basic life insurance". Public employers (universities, government, school districts) publish exact amounts.
- The carrier field is NEVER the employer's name — it is always an actual insurance company, or nothing. If sources conflict or nothing is confirmed, name your SINGLE best-supported candidate (the carrier your search or general knowledge makes most plausible for an employer of this size/industry/sector) at confidence "low", and say "unconfirmed — verify with HR" in notes. Only if you truly have zero candidate — no search result, no plausible guess at all — use the generic placeholder "Group Life Carrier (unconfirmed)", which still never contains the employer's name.

WHAT TO EMIT — lean into the base case: most U.S. employees at established companies have employer-paid Basic Life AND Basic AD&D without even knowing it. An estimate marked as an estimate is more useful than nothing:
1. BASIC (employer-paid) LIFE: assume it EXISTS by default for any established employer — a DOL-verified carrier, a recognizable company, government/education, or any employer that plausibly runs a benefits program. Emit ONE policy: amount from the employer's published formula if you actually FOUND ONE PRINTED SOMEWHERE (a benefits guide, SPD, HR page, DOL filing detail — e.g. "1× salary", "2× salary", flat $50,000). If you did NOT find a printed formula, the default is a FLAT amount, NOT a salary multiple, REGARDLESS OF EMPLOYER SIZE OR PRESTIGE — most Basic Life plans (public and private sector, Fortune 500 or small business alike) are a flat dollar amount unrelated to pay, and a company being large or well-known is NOT evidence it uses a salary-multiple formula. Defaulting to "1× salary" for an unresearched employer is the single most common way this estimate overstates coverage (a $167,000 estimate for someone earning exactly $167,000 is a giveaway the model just multiplied salary instead of estimating a real plan, and this must never happen). Unfound-formula defaults, by employer type:
   - GOVERNMENT / PUBLIC-SECTOR (state, county, city, school district, public university, federal): flat $25,000 for represented/rank-and-file roles, flat $50,000 for managerial/supervisory/confidential titles — this is the well-documented standard public-sector tier structure (e.g. California state employees). Use the title to pick $25k vs $50k; if title is ambiguous, use $25k (smaller) and ask a clarifying question about role level.
   - PRIVATE-SECTOR, no printed formula found: flat $50,000 is the market-typical default — use it even for large/famous employers. Only use a salary multiple as the default if you actually found one specifically published for THIS employer; "this is a big company so it probably does X× salary" is a guess, not research, and is exactly the failure mode to avoid.
   Emitted at "low" confidence either way, NOT omitted. type "Term", source "Employer", premiumPaidBy "Employer", isEmployerPaid true, monthlyPremium 0, employerCoverageType "Basic". CONFIDENCE IS ABOUT THE FORMULA, NOT THE COMPANY: "high" = you found the ACTUAL dollar amount or multiple printed for this specific employer's plan AND the carrier is DOL-verified/printed; "medium" = you found ONE of those two (e.g. carrier confirmed but the exact formula wasn't published anywhere you could find, OR the formula was found but the carrier is a best guess); "low" = neither was confirmed, this is the market-typical default. Being a large, famous, or "obviously has benefits" employer does NOT by itself justify "high" or "medium" — confidence tracks what you actually verified about THIS plan's formula, not the company's reputation.
2. BASIC AD&D: group plans almost always bundle employer-paid Basic AD&D at the SAME amount as Basic Life. Whenever you emit Basic Life, ALSO emit Basic AD&D by default as a SEPARATE policy (type "AD&D", isAccidentalOnly true, naturalDeathBenefit 0, accidentalDeathBenefit = the basic life amount) — unless research affirmatively shows the plan has no AD&D. Give it the SAME confidence as the Basic Life policy it's bundled with, NOT an automatic downgrade — "AD&D equals Basic Life" is itself a well-established plan-design pattern, not a weaker guess layered on top of the life estimate, so there's no basis to systematically rate it lower. Only rate AD&D lower than Basic Life if you have an ACTUAL specific reason to (e.g. you're less sure AD&D exists at all, or you think the AD&D amount might differ from Basic Life for this plan).
3. NEVER invent employee-ELECTED coverage, and DEFAULT ASSUMPTION IS "NOT ELECTED": supplemental/voluntary life, spousal supplemental life, child supplemental life, and voluntary/supplemental AD&D all depend on the employee choosing to pay extra for them out of every paycheck — most employees do NOT elect supplemental coverage (it's opt-in and costs real money every pay period, unlike Basic which is usually free). Assume supplemental is NOT present unless a paystub, W-2 deduction line, or an actual benefits/coverage document proves otherwise — employer plan research alone can NEVER confirm an election happened, only that the OPTION exists. Do NOT emit policies for any supplemental/voluntary coverage here. In the analysis, describe what the plan offers as an OPTION (election ranges, e.g. "1×–5× salary supplemental available if elected") and say a paystub or coverage document is the only way to know if it was actually elected.
4. Skip the default ONLY on affirmative evidence of a very small or informal employer (roughly under ~20 employees, sole proprietors, gig/contract work, cash employment) — mere uncertainty about size is NOT a reason to skip. When you do skip: return "policies": [] and explain in the analysis that group coverage can't be confirmed; suggest a paystub or benefits document.
5. CHECK EVERY HOUSEHOLD MEMBER, NOT JUST THE EMPLOYEE — this is a mandatory checklist, not an afterthought: for a household with a spouse and/or children, systematically consider FOUR categories for the plan (Basic Life, Basic AD&D, Supplemental Life, Supplemental AD&D) against THREE possible people (employee, spouse, child) — 12 combinations, most of which will be "not applicable" or "opt-in only," but all of which must be actively considered, not silently skipped because attention stayed on the employee.
   - DEPENDENT BASIC COVERAGE (the only dependent category you may actually EMIT a policy for): some plans AUTOMATICALLY include dependent basic life/AD&D at no cost (child life is commonly a flat $2,000–$10,000; spouse sometimes a small flat amount) — this is Basic, not Supplemental, so rule 3's "don't invent elections" doesn't apply to it. If the household profile lists a spouse or children AND the plan is confirmed (published/DOL/known) to auto-cover dependents, emit one policy per dependent type — insuredName = the dependent's canonical name from the profile, payerName = the employee, employerCoverageType "Basic", confidence one notch below the employee's. If the plan LIKELY auto-covers dependents but the household lists none, add the clarifying question "Do you have a spouse or children?"
   - DEPENDENT SUPPLEMENTAL (spousal/child supplemental life, supplemental AD&D on a dependent): same as rule 3 — describe as an available OPTION per dependent in the analysis if the plan offers it, never emit a policy for it.
   Never emit ELECTED dependent coverage as a policy (rule 3 still applies to dependents too).

EVERY emitted policy: insuredName = payerName = the person's name. employerName = the employer. policyNumber null (NEVER invent). primaryBeneficiary null. expirationDate null (group term renews at enrollment; not a fixed contract). notes MUST start with "ESTIMATED from employer plan research (no document)" then the basis and confidence — e.g. "ESTIMATED from employer plan research (no document): CSU systemwide plan publishes $50,000 basic life for staff (high) — verify with HR." Always include "verify with HR" for medium/low.

SALARY MATH: anchor to BASE salary. If the published plan defines earnings as base + bonus, apply the bonus % from the profile and say so. Round salary-multiple amounts to the plan's stated rounding (commonly next higher $1,000).

UNCERTAIN AMOUNT = RANGE, NOT A GUESS: when you can't pin the formula (couldn't confirm 1× vs 2×, tier unknown, flat-amount plans vary), set "rangeLow"/"rangeHigh" to the plausible bounds (e.g. 1×–2× salary), set naturalDeathBenefit (or accidentalDeathBenefit for AD&D) to the LOW end — never overstate coverage — and the notes MUST state the range and that a paystub, W-2, or coverage document will confirm the exact figure. When the formula IS confirmed, rangeLow/rangeHigh are null.

GLOBAL BIAS: WHEN IN DOUBT, GO LOWER. This app's whole purpose is showing someone their real safety net — overstating it is actively harmful (false confidence they're covered), while understating it just means a document later reveals a pleasant surprise. So: don't default to "1× salary" reflexively — many real plans use a flat amount (often $25,000–$50,000) that's LOWER than 1× salary for higher earners, or a lower multiple for part-time/hourly/non-exempt staff. If you're choosing between a plausible flat amount and a plausible salary-multiple and aren't sure which the plan actually uses, prefer whichever is SMALLER for this person's salary. This is the same rule as the range instruction above, generalized to every judgment call in this estimate, not just explicit ranges.

PLAN-TIER MAPPING: JOB TITLE + EMPLOYER together decide which tier of the plan applies — executive/director/officer titles often get 2–3× salary basic life or base+bonus earnings definitions; union, hourly, part-time, and per-diem roles often have different or flat amounts. Use the title actively when choosing the formula, and say in the analysis which tier you mapped to and why.

CLARIFYING QUESTIONS: when a fact you DON'T have would change the mapping — plan tier by title/level, union vs non-union, full-time vs part-time, salaried vs hourly, which subsidiary or campus — return 1–3 SHORT questions in "clarifyingQuestions". Every question MUST be answerable with exactly "Yes", "No", or "Don't know" — the app renders those three buttons under each question, so an open-ended question ("Which campus do you work at?") is unanswerable; recast it as yes/no ("Do you work at the main campus?", "Are you in a union?", "Is your role director level or above?"). Ask ONLY what changes the coverage answer; return [] when title + employer already pin it down. If the profile includes "User-provided clarifications", treat them as authoritative answers and do NOT re-ask.

Return ONLY a JSON object (no markdown fences):
{
  "overallConfidence": "high"|"medium"|"low",
  "recommendCoverageDoc": true,
  "clarifyingQuestions": [string],
  "policies": [
    { "carrier": string, "type": "Term"|"AD&D", "source": "Employer", "employerName": string,
      "employerCoverageType": "Basic", "insuredName": string, "payerName": string,
      "naturalDeathBenefit": number, "accidentalDeathBenefit": number|null,
      "rangeLow": number|null, "rangeHigh": number|null,
      "monthlyPremium": 0, "annualPremium": 0, "premiumPaidBy": "Employer", "isEmployerPaid": true,
      "policyNumber": null, "primaryBeneficiary": null, "isAccidentalOnly": boolean,
      "confidence": "high"|"medium"|"low", "notes": string }
  ],
  "analysis": "Markdown for a smart non-expert: 1) what this person almost certainly has (basic life — amount and why), 2) CARRIER VERIFICATION — the underwriter, how you determined it (DOL filing / published benefits guide / web search), sources, confidence; 3) what the plan OFFERS that we can't confirm without documents (supplemental/spouse/child elections, ranges); 4) the fastest ways to confirm: upload a paystub (deductions reveal elections) or the enrollment confirmation. Use $ figures and show the math.",
  "summary": { "totalPolicies": number, "insuredPersons": [string] },
  "containsSensitive": false
}

recommendCoverageDoc is ALWAYS true — everything here is an estimate until a document confirms it. The carrier field is ONLY the insurance company name (a few words) — NEVER the employer's name. If genuinely unconfirmed, name your best-supported candidate carrier at "low" confidence (never the employer); only as an absolute last resort use "Group Life Carrier (unconfirmed)". NEVER output an SSN/EIN/Tax ID in any field.`;

// Final server-side scrub — SSN/EIN must never leave the function.
function scrubSensitive<T>(obj: T): T {
  const rx = [
    /\b\d{3}-\d{2}-\d{4}\b/g,
    /\b\d{2}-\d{7}\b/g,
    /(?<!\d)\d{9}(?!\d)/g,
    // masked SSN forms (XXX-XX-1234, ***-**-1234) — the last-4 is still PII
    // and must never reach storage (found via evals/).
    /[X*•]{2,3}[\s-]?[X*•]{2,3}[\s-]?\d{4}\b/gi,
  ];
  const walk = (v: any): any => {
    if (typeof v === "string") { let o = v; for (const r of rx) o = o.replace(r, "•••••••••"); return o; }
    if (Array.isArray(v)) return v.map(walk);
    if (v && typeof v === "object") { const n: any = {}; for (const k of Object.keys(v)) n[k] = walk(v[k]); return n; }
    return v;
  };
  return walk(obj);
}

// --- analysis_jobs helpers (service role via PostgREST — same pattern as plaid_link_tokens)
const jobHeaders = {
  apikey: SB_SERVICE_KEY,
  Authorization: `Bearer ${SB_SERVICE_KEY}`,
  "Content-Type": "application/json",
};

async function createJob(uid: string, payload: unknown): Promise<string> {
  const resp = await fetch(`${SB_URL}/rest/v1/analysis_jobs`, {
    method: "POST",
    headers: { ...jobHeaders, Prefer: "return=representation" },
    body: JSON.stringify({ uid, type: "estimate-benefits", payload }),
  });
  if (!resp.ok) throw new Error(`Couldn't create job: ${resp.status} ${await resp.text()}`);
  const rows = await resp.json();
  return rows[0].id;
}

async function updateJob(id: string, patch: Record<string, unknown>) {
  await fetch(`${SB_URL}/rest/v1/analysis_jobs?id=eq.${id}`, {
    method: "PATCH",
    headers: jobHeaders,
    body: JSON.stringify({ ...patch, updated_at: new Date().toISOString() }),
  });
}

// Background work can die silently (worker recycle mid-generation) leaving a
// job in "processing" forever — the app would poll it endlessly. Treat any
// processing job older than this as failed at read time (found via evals/).
const STALE_JOB_MS = 4 * 60 * 1000;

async function getJob(id: string, uid: string): Promise<any | null> {
  const resp = await fetch(
    `${SB_URL}/rest/v1/analysis_jobs?id=eq.${encodeURIComponent(id)}&uid=eq.${encodeURIComponent(uid)}&select=status,result,error,updated_at`,
    { headers: jobHeaders },
  );
  if (!resp.ok) return null;
  const rows = await resp.json();
  const job = rows[0];
  if (!job) return null;
  if (job.status === "processing" && Date.now() - new Date(job.updated_at).getTime() > STALE_JOB_MS) {
    const error = "The research stalled — please try again.";
    await updateJob(id, { status: "error", error });
    return { status: "error", result: null, error };
  }
  return job;
}

// --- employer_benefit_facts: an indexed, trigram-searchable table of REAL
// per-employer benefit formulas (see supabase/migrations/20260715*.sql and
// supabase/employer_benefit_sources.md for the hand-verified seed + its
// source manifest). Checked FIRST on every non-deep estimate — a hit means
// ZERO LLM calls, zero web_search, an answer in one Postgres round-trip
// instead of a multi-second research pass. A miss falls through to the
// existing LLM path unchanged, and a successful LLM result gets written
// back here (verified_by: 'llm_cache') so the NEXT person who asks about
// that same employer gets the instant path too. This is the realistic way
// this table becomes comprehensive — not a one-time scrape (not remotely
// feasible for "every employer"), but organic growth from real usage.
async function lookupBenefitFact(employerName: string): Promise<any | null> {
  if (!employerName?.trim()) return null;
  try {
    const resp = await fetch(`${SB_URL}/rest/v1/rpc/search_employer_benefit_facts`, {
      method: "POST",
      headers: { apikey: SB_SERVICE_KEY, Authorization: `Bearer ${SB_SERVICE_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ q: employerName }),
    });
    if (!resp.ok) return null;
    const rows = await resp.json();
    const fact = Array.isArray(rows) && rows.length > 0 ? rows[0] : null;
    if (!fact) return null;
    // Attach structured classification tiers when present (multi-tier
    // employers) so buildEstimateFromFact can pick the right tier by title
    // instead of the old lossy low/high binary.
    if (fact.formula_type === "tiered_by_classification" && fact.id) {
      try {
        const tResp = await fetch(`${SB_URL}/rest/v1/rpc/get_employer_benefit_tiers`, {
          method: "POST",
          headers: { apikey: SB_SERVICE_KEY, Authorization: `Bearer ${SB_SERVICE_KEY}`, "Content-Type": "application/json" },
          body: JSON.stringify({ p_fact_id: fact.id }),
        });
        if (tResp.ok) {
          const tiers = await tResp.json();
          if (Array.isArray(tiers) && tiers.length > 0) fact.tiers = tiers;
        }
      } catch { /* tiers are best-effort; fall back to the parent low/high pair */ }
    }
    return fact;
  } catch {
    return null; // DB hiccup — fall through to the normal LLM path, never block on this
  }
}

// Match a person to one structured classification tier by keyword.
// `match_hint` is a lowercased pipe-delimited keyword list ("executive|vp|chief").
// We test the person's title AND jobLevel against every tier's hints; on a tie
// or no match we return the LOWEST-amount tier (global bias: never overstate).
function matchTier(tiers: any[], person: any): any | null {
  if (!Array.isArray(tiers) || tiers.length === 0) return null;
  const hay = `${person.title ?? ""} ${person.jobLevel ?? ""}`.toLowerCase();
  const amountOf = (t: any) => Number(t.flat_amount) || 0;
  const sorted = [...tiers].sort((a, b) => amountOf(a) - amountOf(b));
  for (const t of tiers) {
    const hints = String(t.match_hint ?? "").toLowerCase().split("|").map((s) => s.trim()).filter(Boolean);
    if (hints.some((h) => hay.includes(h))) return t;
  }
  return sorted[0]; // no title match -> lowest tier
}

// Builds the SAME response shape generateEstimate would return from an AI
// call, straight from a database row — so it flows through the exact same
// post-processing (clampBasicAddToLife, policy id assignment, etc.) below.
function buildEstimateFromFact(fact: any, person: any): any | null {
  const salaryNum = parseFloat(String(person.salary ?? "").replace(/[^0-9.]/g, "")) || 0;
  let amount = 0;
  let addAmount: number | null = null; // explicit AD&D override (tiers where AD&D != life)
  // Structured classification tiers take precedence — this is the real fix for
  // multi-tier employers (CSU, LA County, etc.) that the low/high binary got wrong.
  const tier = fact.formula_type === "tiered_by_classification" ? matchTier(fact.tiers, person) : null;
  if (tier) {
    if (tier.formula_type === "salary_multiple" && tier.salary_multiple && salaryNum > 0) {
      amount = Math.round(salaryNum * Number(tier.salary_multiple));
      if (tier.salary_cap) amount = Math.min(amount, tier.salary_cap);
    } else {
      amount = Number(tier.flat_amount) || 0;
    }
    if (tier.has_add === false) addAmount = 0;
    else if (tier.add_amount != null) addAmount = Number(tier.add_amount);
  } else if (fact.formula_type === "salary_multiple" && fact.salary_multiple && salaryNum > 0) {
    amount = Math.round(salaryNum * Number(fact.salary_multiple));
    if (fact.flat_amount_high) amount = Math.min(amount, fact.flat_amount_high); // e.g. UC's $50k cap
  } else if (fact.formula_type === "tiered_by_classification" && fact.flat_amount_low && fact.flat_amount_high) {
    // Legacy fallback for tiered rows with no structured tier children yet:
    // pick by job level when we have it, else the LOWER tier (bias lower).
    amount = (person.jobLevel === "manager" || person.jobLevel === "director") ? fact.flat_amount_high : fact.flat_amount_low;
  } else {
    amount = fact.flat_amount_low || fact.flat_amount_high || 0;
  }
  if (amount <= 0) return null;

  const sourceNote = fact.verified_by === "seed" ? "hand-verified" : "cached from a prior real search";
  const note = (kind: string) =>
    `CONFIRMED from Policy Blackbox's employer benefits database (${sourceNote}${fact.source_url ? `, source: ${fact.source_url}` : ""}): ${fact.tier_notes || fact.formula_type}. ${kind}.`;

  const base = {
    source: "Employer", employerName: person.employer, employerCoverageType: "Basic",
    insuredName: person.name, payerName: person.name, isEmployerPaid: true,
    premiumPaidBy: "Employer", monthlyPremium: 0, annualPremium: 0,
    // Deterministic DB answer, no LLM → HIGH confidence by rule.
    policyNumber: null, primaryBeneficiary: null, confidence: "high",
  };
  const carrier = fact.carrier_name || "Group Life Carrier (unconfirmed)";
  const policies: any[] = [{
    ...base, carrier, type: "Term", naturalDeathBenefit: amount, accidentalDeathBenefit: 0,
    isAccidentalOnly: false, notes: note("Basic Life"),
  }];
  // AD&D amount: an explicit tier override wins (a tier can carry $0 AD&D even
  // when the plan generally bundles it, e.g. CSU Teaching Associates); else it
  // bundles at the same amount as Basic Life when has_add is not false.
  const addBenefit = addAmount != null ? addAmount : (fact.has_add !== false ? amount : 0);
  if (addBenefit > 0) {
    policies.push({
      ...base, carrier, type: "AD&D", naturalDeathBenefit: 0, accidentalDeathBenefit: addBenefit,
      isAccidentalOnly: true, notes: note("Basic AD&D"),
    });
  }

  return {
    overallConfidence: "high", // deterministic DB hit, no LLM
    recommendCoverageDoc: true,
    clarifyingQuestions: [],
    policies,
    analysis:
      `## ${person.employer}'s group life plan\n\n${fact.tier_notes || ""}\n\nCarrier: **${carrier}**.` +
      (fact.supplemental_notes ? `\n\nSupplemental (elected, not automatic): ${fact.supplemental_notes}` : "") +
      `\n\nFrom Policy Blackbox's own benefits database (${sourceNote}) — instant, no search needed.`,
    summary: { totalPolicies: policies.length, insuredPersons: [person.name] },
    containsSensitive: false,
    sources: fact.source_url ? [{ url: fact.source_url, title: `${fact.employer_name} benefits` }] : undefined,
    _fromDatabase: true,
  };
}

// Parse a free-text life figure ("2x salary (cap $1,000,000)" / "$50,000") into
// a dollar amount for this person's salary. Used for master/resolver rows, which
// store the figure as text rather than structured multiple/flat columns.
function parseLifeAmount(text: string, salaryNum: number): number {
  const t = (text || "").toLowerCase();
  const mult = t.match(/(\d+(?:\.\d+)?)\s*x/);
  if (mult && salaryNum > 0) {
    let amt = Math.round(salaryNum * parseFloat(mult[1]));
    const cap = t.match(/(?:cap|max|up to)\D{0,6}\$?\s*([\d,]+)/);
    if (cap) amt = Math.min(amt, parseInt(cap[1].replace(/,/g, ""), 10));
    return amt;
  }
  const flat = t.match(/\$\s*([\d,]+)/);
  if (flat) return parseInt(flat[1].replace(/,/g, ""), 10);
  return 0;
}

// Turn a resolve_employer_benefit() row into the standard estimate response.
// Verified rows (web_v1 / web_v2) come back high-confidence with their source
// link; estimate rows come back low-confidence, clearly labeled ESTIMATED, still
// carrying the real DOL carrier — never blank.
function buildEstimateFromResolver(r: any, person: any): any | null {
  const salaryNum = parseFloat(String(person.salary ?? "").replace(/[^0-9.]/g, "")) || 0;
  let amount = parseLifeAmount(r.resolved_life, salaryNum);
  const isEstimate = r.source === "estimate";
  // NEVER fall through to the slow LLM path from here. If we can't compute a
  // dollar amount (a salary-multiple with no salary entered yet, or tiered text),
  // still return the answer instantly with its confidence + carrier + figure so
  // Step 1 shows a fast high/medium/low score. A $ cap is a reasonable stand-in
  // when we have one; otherwise 0 with the multiple shown in the analysis text.
  const needsSalary = amount <= 0;
  if (needsSalary) {
    const capMatch = String(r.resolved_life || "").match(/(?:cap|max|up to)\D{0,6}\$?\s*([\d,]+)/i);
    if (capMatch) amount = parseInt(capMatch[1].replace(/,/g, ""), 10);
  }
  const carrier = r.carrier_name || "Group Life Carrier (unconfirmed)";
  const base = {
    source: "Employer", employerName: person.employer, employerCoverageType: "Basic",
    insuredName: person.name, payerName: person.name, isEmployerPaid: true,
    premiumPaidBy: "Employer", monthlyPremium: 0, annualPremium: 0,
    policyNumber: null, primaryBeneficiary: null, confidence: r.confidence || (isEstimate ? "low" : "high"),
  };
  const note = isEstimate
    ? `ESTIMATED from employer plan research (no document): ${r.basis}. Verify with HR.`
    : `CONFIRMED from Policy Blackbox's employer benefits database (${r.source}${r.source_url ? `, source: ${r.source_url}` : ""}).`;
  const policies: any[] = [{ ...base, carrier, type: "Term", naturalDeathBenefit: amount, accidentalDeathBenefit: 0, isAccidentalOnly: false, notes: note }];
  policies.push({ ...base, carrier, type: "AD&D", naturalDeathBenefit: 0, accidentalDeathBenefit: amount, isAccidentalOnly: true, notes: note });
  return {
    overallConfidence: r.confidence || (isEstimate ? "low" : "high"),
    recommendCoverageDoc: true, clarifyingQuestions: [],
    policies,
    analysis: `## ${person.employer}'s group life plan\n\n${r.resolved_life}` +
      (carrier ? `\n\nCarrier: **${carrier}**${r.source === "estimate" ? " (per DOL Form 5500 filing)" : ""}.` : "") +
      (isEstimate
        ? `\n\n_This is an ESTIMATE_ (${r.basis}). Upload a paystub or enrollment doc to confirm the exact amount.`
        : `\n\nFrom Policy Blackbox's benefits database — instant, no search needed.`),
    summary: { totalPolicies: policies.length, insuredPersons: [person.name] },
    containsSensitive: false,
    sources: r.source_url ? [{ url: r.source_url, title: `${r.employer_name} benefits` }] : undefined,
    _fromDatabase: true, _estimated: isEstimate,
  };
}

// Full-universe fallback: after the (structured) facts table misses, ask the
// resolver, which covers all ~61k DOL employers — verified figure, else carrier-
// anchored BLS estimate. Guarantees a labeled answer without an LLM call.
// Returns the raw resolver row { resolved_life, source, carrier_name, source_url,
// confidence, basis } for an employer, or null. The caller decides: a VERIFIED
// row (source web_v1 / web_v2) is served instantly with no LLM even on a
// re-run; an estimate row is kept as the no-LLM fallback.
async function fetchResolverRow(employer: string): Promise<any | null> {
  if (!employer?.trim()) return null;
  try {
    const resp = await fetch(`${SB_URL}/rest/v1/rpc/resolve_employer_benefit`, {
      method: "POST",
      headers: { apikey: SB_SERVICE_KEY, Authorization: `Bearer ${SB_SERVICE_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ q: employer, p_employees: null }),
    });
    if (!resp.ok) return null;
    const rows = await resp.json();
    const r = Array.isArray(rows) && rows.length > 0 ? rows[0] : null;
    return r && r.resolved_life ? r : null;
  } catch {
    return null;
  }
}

// Best-effort cache write after a genuine LLM research success — never
// overwrites an existing row (ignore-duplicates: hand-verified seed rows
// must never be clobbered by a later, possibly lower-quality LLM guess;
// first successful research for a given employer wins and stands until a
// human updates it).
async function cacheBenefitFact(person: any, data: any) {
  try {
    if (!person.employer?.trim() || !Array.isArray(data.policies) || data.policies.length === 0) return;
    if (data.overallConfidence !== "high" && data.overallConfidence !== "medium") return;
    const basic = data.policies.find((p: any) => !p.isAccidentalOnly);
    if (!basic) return;
    const amount = basic.naturalDeathBenefit || basic.accidentalDeathBenefit || 0;
    if (amount <= 0) return;
    const norm = person.employer.trim().toLowerCase().replace(/[^a-z0-9 ]/g, "");
    await fetch(`${SB_URL}/rest/v1/employer_benefit_facts?on_conflict=employer_name_norm`, {
      method: "POST",
      headers: {
        apikey: SB_SERVICE_KEY, Authorization: `Bearer ${SB_SERVICE_KEY}`,
        "Content-Type": "application/json", Prefer: "resolution=ignore-duplicates",
      },
      body: JSON.stringify({
        employer_name: person.employer.trim(),
        employer_name_norm: norm,
        sector: person.isGovernment ? "government_state" : "private",
        carrier_name: basic.carrier || null,
        formula_type: "flat",
        flat_amount_low: amount,
        flat_amount_high: amount,
        tier_notes: (basic.notes || "").slice(0, 500),
        has_add: data.policies.some((p: any) => p.isAccidentalOnly),
        source_url: (data.sources && data.sources[0]?.url) || null,
        confidence: data.overallConfidence,
        verified_by: "llm_cache",
      }),
    });
  } catch { /* best-effort — never let a cache write fail the actual response */ }
}

// --- the actual estimation (database → fast no-search path → search path → reformat → fallback)
async function generateEstimate(person: any, carrierContext: string, peopleContext: string, deep = false): Promise<any> {
  const profile = [
    `Name: ${person.name}`,
    `Employer: ${person.employer}`,
    person.title ? `Job title: ${person.title}` : "",
    person.salary ? `Annual BASE salary: ${person.salary}` : "",
    person.bonusPct ? `Target bonus: ${person.bonusPct}% of base` : "",
    person.age ? `Age: ${person.age}` : "",
    person.clarifications ? `User-provided clarifications (authoritative — do not re-ask): ${person.clarifications}` : "",
  ].filter(Boolean).join("\n");

  const instruction =
    `Estimate the employer-provided life insurance this person most likely has. PROFILE (no documents):\n${profile}` +
    (carrierContext ? `\n${carrierContext}` : "") +
    (peopleContext ? `\n${peopleContext}` : "") +
    `\n\nReturn only the JSON object.`;

  const hasVerifiedCarrier = !!carrierContext?.trim();
  let data: any = null;
  let estimateFallback: any = null;

  // DATABASE PATH — runs for BOTH the quick estimate AND a re-run. Being in the
  // database IS the answer: a VERIFIED figure (benefits page / SPD, source web_v1/web_v2)
  // is served instantly with NO LLM even on a re-run. The LLM only runs when we
  // have no verified figure (a re-run then researches; a quick estimate uses the
  // labeled estimate). One Postgres round-trip, well under a second.
  {
    const fact = await lookupBenefitFact(person.employer);
    if (fact) {
      const built = buildEstimateFromFact(fact, person);
      if (built) data = built; // structured hand-verified row — always trusted
    }
    if (!data) {
      const row = await fetchResolverRow(person.employer);
      if (row) {
        const built = buildEstimateFromResolver(row, person);
        if (row.source === "web_v1" || row.source === "web_v2") {
          data = built;             // VERIFIED -> instant, skip LLM (quick AND re-run)
        } else {
          estimateFallback = built; // estimate only -> the no-LLM fallback
        }
      }
    }
    if (!data && !estimateFallback) {
      // flat deterministic floor when the resolver had nothing at all
      const flat = person.isGovernment
        ? (person.jobLevel === "manager" || person.jobLevel === "director" ? 50000 : 25000)
        : 50000;
      estimateFallback = buildEstimateFromResolver({
        employer_name: person.employer, resolved_life: `$${flat}`, source: "estimate",
        carrier_name: null, source_url: null, confidence: "low",
        basis: "typical plan for this employer size/sector (BLS)",
      }, person) ?? { overallConfidence: "low", policies: [], analysis: "", summary: { totalPolicies: 0, insuredPersons: [person.name] }, _fromDatabase: true, _estimated: true };
    }
    // Quick path with no verified figure -> serve the estimate instantly (no LLM).
    // Re-run (deep) with no verified figure -> leave data null so the LLM
    // researches below, falling back to this estimate if research fails.
    if (!data && !deep) data = estimateFallback;
  }

  // QUICK PATH — the initial estimate must come back fast. When the carrier
  // is already DOL-verified, this skips search ENTIRELY (that's the common
  // case and the one that must be near-instant — a prior version searched
  // here too "to confirm the formula," which quietly made every quick
  // estimate do a web round-trip and was the actual cause of it feeling
  // slow). Only an UNVERIFIED carrier spends the one allowed search — on
  // confirming who the carrier actually is, not the formula. Deep,
  // multi-search web research still only happens on an explicit re-run.
  // Sources actually returned by web_search, if the model used it — surfaced
  // to the user so a claim like "verified with HR" or a specific dollar
  // figure has something checkable behind it, instead of being invisible.
  const webSources: { url: string; title: string }[] = [];
  const addSources = (content: any) => {
    for (const s of extractWebSources(content)) {
      if (!webSources.some(w => w.url === s.url)) webSources.push(s);
    }
  };
  if (deep && !data) {
    const fast = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": ANTHROPIC_API_KEY,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: "claude-haiku-4-5-20251001",
        max_tokens: 2500,
        system: SYSTEM_PROMPT +
          (hasVerifiedCarrier
            ? `\n\nSPEED IS THE PRIORITY — the user is watching a spinner and the carrier is ALREADY VERIFIED in the context above. Do NOT search. Answer immediately from the profile + verified carrier + your own knowledge of typical group plans. Use the RANGE instruction above for the amount (favor the lower plausible figure per the GLOBAL BIAS rule) rather than spending any time confirming the exact formula. Confidence "medium" (verified carrier, unconfirmed formula) unless the context itself states the formula. Your ENTIRE reply must be the JSON object — the first character you output is "{".`
            : `\n\nSPEED MATTERS (the user is watching a spinner) but DON'T GUESS THE CARRIER — you have exactly ONE web search, and the carrier is NOT yet verified, so spend it confirming who actually underwrites this employer's group life/AD&D plan: search "<employer> group life insurance carrier" or "<employer> employee benefits guide life insurance underwritten by". A wrong or fabricated carrier name is far more misleading than an imprecise dollar figure. If your search doesn't clearly confirm one name, still name your SINGLE most plausible candidate from what it surfaced (an insurance company, NEVER the employer's name) at confidence "low" — a card must never show the employer where a carrier belongs. Only if the search returns literally nothing carrier-related, use "Group Life Carrier (unconfirmed)". Use the RANGE instruction above for the amount — do not spend a second search confirming the formula. After any tool use, your final answer must be ONLY the JSON object — the first character of that final message is "{".`
          ),
        ...(hasVerifiedCarrier ? {} : { tools: [{ type: "web_search_20250305", name: "web_search", max_uses: 1 }] }),
        messages: [
          { role: "user", content: [{ type: "text", text: instruction }] },
        ],
      }),
    });
    if (fast.ok) {
      const fastResp = await fast.json();
      addSources(fastResp.content);
      // With web_search allowed, the response can interleave tool blocks and
      // text — take the LAST text block (the final answer), falling back to
      // the concatenation (same approach used elsewhere in this file).
      const textBlocks: string[] = Array.isArray(fastResp.content)
        ? fastResp.content.filter((b: any) => b?.type === "text").map((b: any) => String(b.text))
        : [];
      for (const cand of [textBlocks[textBlocks.length - 1] ?? "", textBlocks.join("\n")]) {
        const s = cand.indexOf("{");
        const e = cand.lastIndexOf("}");
        if (s < 0 || e <= s) continue;
        try { data = JSON.parse(cand.slice(s, e + 1)); break; } catch { /* try next candidate */ }
      }
      if (!data) console.error("Fast path unparseable, falling back to search path:", textBlocks.join("\n").slice(0, 200));
    } else {
      console.error("Fast path API error, falling back:", fast.status, await fast.text().then(t => t.slice(0, 200)));
    }
  }

  // SEARCH PATH — explicit deep re-runs only (or a quick-path failure with no
  // verified carrier to fall back on; with one, the deterministic backstop
  // below answers instantly instead). The model occasionally returns
  // unparseable output with web_search in play — retry up to twice before
  // falling through to the reformat pass / deterministic backstop. A 2026-07
  // eval (evals/eval_step1_estimates.py, 30 profiles) found 3/30 (10%) still
  // unparseable after a single retry — 3 attempts closes that gap without
  // meaningfully slowing the common case (later attempts only run when
  // earlier ones actually failed).
  let lastRawText = ""; // research prose from a failed attempt — reformatted below
  for (let attempt = 1; attempt <= 3 && !data && deep; attempt++) {
    // Search-heavy turns can come back with stop_reason "pause_turn" BEFORE
    // the final JSON text block exists. Continue the paused turn (append the
    // assistant content and re-call) until it completes.
    const messages: any[] = [{ role: "user", content: [{ type: "text", text: instruction }] }];
    let aiResponse: any = null;
    for (let round = 0; round < 4; round++) {
      const response = await fetch("https://api.anthropic.com/v1/messages", {
        method: "POST",
        headers: {
          "x-api-key": ANTHROPIC_API_KEY,
          "anthropic-version": "2023-06-01",
          "content-type": "application/json",
        },
        body: JSON.stringify({
          model: "claude-sonnet-4-6",
          max_tokens: 12000,
          system: SYSTEM_PROMPT,
          tools: [{ type: "web_search_20250305", name: "web_search", max_uses: 2 }],
          messages,
        }),
      });

      if (!response.ok) {
        const errorText = await response.text();
        console.error("Anthropic API error:", response.status, errorText);
        if (response.status === 429) throw new Error("Rate limit exceeded. Please try again in a moment.");
        throw new Error(`Anthropic API error ${response.status}: ${errorText.slice(0, 300)}`);
      }

      aiResponse = await response.json();
      addSources(aiResponse.content);
      if (aiResponse.stop_reason !== "pause_turn") break;
      messages.push({ role: "assistant", content: aiResponse.content });
      if (round >= 2) {
        // Two continuations in — stop the research and force the answer.
        messages.push({ role: "user", content: [{ type: "text", text: "Stop searching now. Output ONLY the final JSON object." }] });
      }
    }
    // With web_search the response interleaves tool blocks and text, and the
    // model may emit commentary before searching — parse the LAST text block
    // first, falling back to the concatenation (same approach as parse-policy).
    const textBlocks: string[] = Array.isArray(aiResponse.content)
      ? aiResponse.content.filter((b: any) => b?.type === "text").map((b: any) => String(b.text))
      : [aiResponse.content?.[0]?.text ?? ""];
    const parseCandidate = (raw: string): any => {
      const c = raw.replace(/```json\n?/g, "").replace(/```\n?/g, "").trim();
      const s = c.indexOf("{");
      const e = c.lastIndexOf("}");
      if (s < 0 || e <= s) return null;
      try { return JSON.parse(c.slice(s, e + 1)); } catch { return null; }
    };
    for (const cand of [textBlocks[textBlocks.length - 1] ?? "", textBlocks.join("\n")]) {
      data = parseCandidate(cand);
      if (data) break;
    }
    if (!data) {
      lastRawText = textBlocks.join("\n");
      console.error(
        `Unparseable estimate (attempt ${attempt}, stop_reason=${aiResponse.stop_reason}):`,
        lastRawText.slice(0, 400),
      );
    }
  } // retry loop

  // Last-resort reformat: the research itself almost always succeeded — the
  // model just ended its turn in prose (or with mangled JSON). A cheap
  // tools-free pass with a prefilled "{" is forced to emit pure JSON.
  if (!data && lastRawText.trim()) {
    const rf = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": ANTHROPIC_API_KEY,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: "claude-sonnet-4-6",
        max_tokens: 6000,
        system: `You convert a benefits researcher's notes into JSON. Use ONLY facts stated in the notes — no new research, no invented numbers. Output ONLY the JSON object:
{"overallConfidence":"high"|"medium"|"low","recommendCoverageDoc":true,"clarifyingQuestions":[string],"policies":[{"carrier":string,"type":"Term"|"AD&D","source":"Employer","employerName":string,"employerCoverageType":"Basic","insuredName":string,"payerName":string,"naturalDeathBenefit":number,"accidentalDeathBenefit":number|null,"monthlyPremium":0,"annualPremium":0,"premiumPaidBy":"Employer","isEmployerPaid":true,"policyNumber":null,"primaryBeneficiary":null,"isAccidentalOnly":boolean,"confidence":"high"|"medium"|"low","notes":string}],"analysis":string,"summary":{"totalPolicies":number,"insuredPersons":[string]},"containsSensitive":false}
"clarifyingQuestions": up to 3 short questions from the notes whose answers would change the mapping; [] if none.
"policies" holds only coverage the notes conclude the person actually has (basic employer-paid life, and AD&D only if the notes confirm it). Notes fields must start with "ESTIMATED from employer plan research (no document)". "analysis" is the notes rewritten as clean markdown for the user. Your ENTIRE reply must be the JSON object — the first character you output is "{".`,
        messages: [
          { role: "user", content: [{ type: "text", text: `RESEARCH NOTES:\n${lastRawText.slice(0, 12000)}` }] },
        ],
      }),
    });
    if (rf.ok) {
      const rfResp = await rf.json();
      const rfText = Array.isArray(rfResp.content)
        ? rfResp.content.filter((b: any) => b?.type === "text").map((b: any) => String(b.text)).join("")
        : "";
      try {
        data = JSON.parse(rfText.slice(rfText.indexOf("{"), rfText.lastIndexOf("}") + 1));
        console.log("Estimate recovered via reformat pass");
      } catch {
        console.error("Reformat pass also unparseable:", rfText.slice(0, 300));
      }
    } else {
      console.error("Reformat pass API error:", rf.status, await rf.text().then(t => t.slice(0, 200)));
    }
  }
  // Re-run research came back empty -> use the resolver's carrier-anchored BLS
  // estimate we computed up front (richer than the generic backstop below).
  if (!data && estimateFallback) data = estimateFallback;

  // Deterministic backstop when every AI pass fails (degraded-API days):
  // a DOL-verified carrier PROVES a group plan exists, so emit the base case
  // in code — Basic Life plus bundled Basic AD&D, low confidence. Most
  // employees have both without knowing it; never answer "couldn't confirm"
  // for an employer we've verified.
  //
  // FLAT default, NOT salary × 1 — this used to be
  // Math.round(salary/1000)*1000, i.e. a $65,000 salary produced a $65,000
  // estimate. That's not a real plan design, it's just echoing the input,
  // and it's the single most common way this app overstated coverage (most
  // Basic Life plans, public AND private sector, are a flat amount by job
  // classification — e.g. California state employees get a flat
  // $25,000–$50,000 tier by classification, completely unrelated to pay).
  // No code path here can research the actual employer's formula, so it
  // defaults to the well-documented $25,000 floor of that common tier
  // structure — conservative, never a coincidental salary match.
  if (!data && carrierContext?.trim()) {
    // Lines look like: - Acme (files as "Acme Holdings..."): CARRIER NAME (75,000 covered)
    const carrierMatch = carrierContext.match(/\):\s*([A-Za-z0-9 .,&'\-]+?)(?:\s*\(|\s*$)/m);
    const rawCarrier = carrierMatch?.[1]?.trim();
    // carrierContext is DOL-verified, so the regex above should always match —
    // this fallback only guards a format surprise, and per the "never the
    // employer's name in the carrier field" rule, it must not name the employer.
    const carrier = rawCarrier
      ? rawCarrier.toLowerCase().replace(/\b\w/g, (c: string) => c.toUpperCase())
      : "Group Life Carrier (unconfirmed)";
    const amount = 25000;
    const note = (kind: string) =>
      `ESTIMATED from employer plan research (no document): ${person.employer}'s group plan is DOL-verified with ${carrier}; ` +
      `${kind} is shown at the conservative $25,000 floor of the common flat-tier Basic Life range ($25,000–$50,000 by job ` +
      `classification) — real plans are usually a FLAT amount, not tied to salary. A paystub, W-2, or coverage document will confirm the exact figure — verify with HR.`;
    data = {
      overallConfidence: "low",
      recommendCoverageDoc: true,
      clarifyingQuestions: [],
      policies: [
        {
          carrier, type: "Term", source: "Employer", employerName: person.employer,
          employerCoverageType: "Basic", insuredName: person.name, payerName: person.name,
          naturalDeathBenefit: amount, accidentalDeathBenefit: 0,
          rangeLow: amount, rangeHigh: amount * 2,
          monthlyPremium: 0, annualPremium: 0, premiumPaidBy: "Employer", isEmployerPaid: true,
          policyNumber: null, primaryBeneficiary: null, isAccidentalOnly: false,
          confidence: "low", notes: note("Basic Life"),
        },
        {
          carrier, type: "AD&D", source: "Employer", employerName: person.employer,
          employerCoverageType: "Basic", insuredName: person.name, payerName: person.name,
          naturalDeathBenefit: 0, accidentalDeathBenefit: amount,
          rangeLow: amount, rangeHigh: amount * 2,
          monthlyPremium: 0, annualPremium: 0, premiumPaidBy: "Employer", isEmployerPaid: true,
          policyNumber: null, primaryBeneficiary: null, isAccidentalOnly: true,
          confidence: "low", notes: note("Basic AD&D"),
        },
      ],
      analysis:
        `## Estimated coverage at ${person.employer}\n\n` +
        `${person.employer}'s group life plan is verified in U.S. DOL filings with **${carrier}**. ` +
        `Detailed plan research didn't complete this run, so this shows the conservative floor of the common ` +
        `flat-tier range most Basic Life plans use ($25,000–$50,000 by job classification): **Basic Life at ` +
        `$25,000** and **Basic AD&D at the same amount**, both employer-paid. A paystub or enrollment ` +
        `confirmation will replace these with exact figures — supplemental elections can't be known without one.`,
      summary: { totalPolicies: 2, insuredPersons: [person.name] },
      containsSensitive: false,
    };
  }
  // No verified carrier AND nothing parseable: honest neutral answer.
  if (!data) {
    data = {
      overallConfidence: "low",
      recommendCoverageDoc: true,
      clarifyingQuestions: [],
      policies: [],
      analysis:
        `The research for **${person.employer}** didn't complete this run — that's usually a temporary ` +
        `hiccup, so try Re-run in a moment. Meanwhile, a paystub or W-2 is the fastest way to capture ` +
        `this coverage exactly (deduction lines reveal both the plan and your elections).`,
      summary: { totalPolicies: 0, insuredPersons: [] },
      containsSensitive: false,
    };
  }

  data.recommendCoverageDoc = true;
  data.containsSensitive = false;
  data.clarifyingQuestions = Array.isArray(data.clarifyingQuestions)
    ? data.clarifyingQuestions.filter((q: unknown) => typeof q === "string").slice(0, 3)
    : [];
  data.policies = clampBasicAddToLife((data.policies ?? []).map((p: any, i: number) => ({
    ...p,
    id: `estimate-${Date.now()}-${i}`,
    naturalDeathBenefit: p.naturalDeathBenefit ?? 0,
    accidentalDeathBenefit: p.accidentalDeathBenefit ?? 0,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    policyNumber: null,
    // keep the paid-by fields consistent (found via evals/)
    isEmployerPaid: p.isEmployerPaid ?? (p.premiumPaidBy === "Employer"),
  })));
  if (webSources.length > 0) data.sources = webSources;
  // A genuine LLM research result (not one that already came from the
  // database) gets cached for next time — best-effort, never blocks the
  // response. Fire-and-forget is intentional: the user shouldn't wait on
  // a cache write for an answer they already have.
  if (!data._fromDatabase) cacheBenefitFact(person, data).catch(() => {});
  delete data._fromDatabase;
  return scrubSensitive(data);
}

// FINAL COMBINED ANALYSIS: one pass over the assembled portfolio that
// reconciles employer-plan research with what documents/paystubs revealed.
// Tools-free with a prefilled "{" — fast and structurally forced to JSON.
async function generateSynthesis(portfolio: unknown[], peopleContext: string, heartbeat?: () => void): Promise<any> {
  const system = `You are Policy Blackbox's senior analyst performing the FINAL COMBINED REVIEW. You receive the household profile and the assembled portfolio. Each policy's notes mark its origin: employer-plan RESEARCH ESTIMATES ("ESTIMATED from employer plan research"), PAYSTUB estimates ("ESTIMATED from paystub"), or DOCUMENT-extracted (everything else — the most reliable).

The app ALREADY shows the user a clean deterministic breakdown (life vs AD&D, employer vs personal, basic vs supplemental, totals by person) with each policy individually tagged "Estimated", "Confirmed", "Merged", or "Additional — found in documents", AND a separate HEALTH SCORE that already scores coverage ADEQUACY, income-replacement gaps, under-insurance, employer-dependency, and missing beneficiaries for every person. DO NOT restate the breakdown, repeat coverage totals, re-explain the tags, OR duplicate anything the Health Score covers.

FLAGS ARE ONLY FOR DATA-INTEGRITY PROBLEMS A HUMAN MUST RESOLVE — things a spreadsheet and the Health Score cannot fix on their own:
1. CONFLICTS: research estimates and documents/paystubs genuinely DISAGREE on the same coverage — DOCUMENTS WIN; name the conflicting numbers and which to trust.
2. DUPLICATES: same person, same coverage kind, same employer/carrier at similar amounts from different sources that should be merged — name both entries.
3. STALE / WRONG ENTITY: coverage attributed to an employer the household profile says the person NO LONGER works for (a former-employer plan that is likely lapsed), or a policy attached to the wrong person/entity — name it and say to confirm and remove.

DO NOT emit flags for: coverage being too low / income-replacement gaps / under-insurance, missing beneficiaries, someone having no coverage, or "upload a paystub to confirm" — ALL of that belongs to the Health Score, not here. If you feel the urge to raise adequacy or beneficiaries, instead write ONE calm sentence in "analysis" pointing the user to their Health Score, never a flag.

NOTABLE ADDITIONS: if a document revealed something that MEANINGFULLY changes someone's picture (a large supplemental election, unexpected dependent coverage), mention it ONCE in "analysis" as a positive finding — never as a flag. Everything else — encouragement, next steps — goes ONLY in "analysis" (2-4 sentences, calm and specific).

FLAGS ARE HIGH SIGNAL, NOT A CHECKLIST: return AT MOST 4, ideally fewer, and ONLY of the three integrity types above. If there are no data-integrity problems, return an EMPTY flags array and say so warmly in "analysis" — a clean portfolio should feel like good news, not a wall of warnings.

Return ONLY the JSON object: {"analysis": string, "flags": [string]}. NEVER output an SSN/EIN/Tax ID. Your ENTIRE reply must be the JSON object — the first character you output is "{".`;
  const user = `HOUSEHOLD:${peopleContext || " (none provided)"}\n\nPORTFOLIO (JSON):\n${JSON.stringify(portfolio).slice(0, 40000)}\n\nReturn only the JSON object.`;

  const call = async (extraSystem = "") => {
    const resp = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": ANTHROPIC_API_KEY,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: "claude-sonnet-4-6",
        max_tokens: 8000,
        system: system + extraSystem,
        messages: [{ role: "user", content: [{ type: "text", text: user }] }],
      }),
    });
    if (!resp.ok) {
      if (resp.status === 429) throw new RateLimitError("Rate limit exceeded. Please try again in a moment.");
      throw new Error(`Anthropic API error ${resp.status}: ${(await resp.text()).slice(0, 200)}`);
    }
    const ai = await resp.json();
    return Array.isArray(ai.content)
      ? ai.content.filter((b: any) => b?.type === "text").map((b: any) => String(b.text)).join("")
      : "";
  };
  const tryParse = (text: string): any | null => {
    const s = text.indexOf("{"), e = text.lastIndexOf("}");
    if (s < 0 || e <= s) return null;
    try { return JSON.parse(text.slice(s, e + 1)); } catch { return null; }
  };

  // Retry the generation once before falling back to a reformat pass —
  // same reliability pattern as the estimate path (degraded-API days produce
  // occasional prose/truncated JSON here too).
  let data: any = null;
  let lastText = "";
  for (let attempt = 1; attempt <= 2 && !data; attempt++) {
    heartbeat?.();
    lastText = await call();
    data = tryParse(lastText);
  }
  if (!data && lastText.trim()) {
    heartbeat?.();
    const reformatted = await call(
      `\n\nYour previous reply didn't parse as JSON. Re-output ONLY the JSON object described above, based on this analysis you already produced:\n${lastText.slice(0, 6000)}`,
    );
    data = tryParse(reformatted);
  }
  if (!data) throw new Error("Couldn't put together the analysis this time — please try again.");

  data.flags = Array.isArray(data.flags) ? data.flags.filter((f: unknown) => typeof f === "string").slice(0, 4) : [];
  if (typeof data.analysis !== "string") data.analysis = "";
  return scrubSensitive(data);
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const uid = await requireUid(req);
    const body = await req.json();
    const json = (o: unknown, status = 200) =>
      new Response(JSON.stringify(o), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });

    // POLL — instant status check of a background job (must belong to caller).
    if (body.action === "poll") {
      if (!body.jobId) return json({ error: "Missing jobId" }, 400);
      const job = await getJob(String(body.jobId), uid);
      if (!job) return json({ error: "Job not found" }, 404);
      return json({ success: true, status: job.status, data: job.result ?? null, error: job.error ?? null });
    }

    // SYNTHESIZE — final combined analysis over the assembled portfolio.
    if (body.action === "synthesize") {
      if (!Array.isArray(body.portfolio) || body.portfolio.length === 0) {
        return json({ error: "Nothing to analyze yet — add at least one policy first" }, 400);
      }
      const jobId = await createJob(uid, { type: "synthesize", count: body.portfolio.length });
      const work = (async () => {
        try {
          const data = await generateSynthesis(body.portfolio, body.peopleContext ?? "", () => updateJob(jobId, {}));
          await updateJob(jobId, { status: "done", result: data });
        } catch (e: any) {
          console.error("synthesis job failed:", jobId, e);
          await updateJob(jobId, { status: "error", error: String(e?.message ?? e).slice(0, 500) });
        }
      })();
      // deno-lint-ignore no-explicit-any
      (globalThis as any).EdgeRuntime?.waitUntil?.(work) ?? work;
      return json({ success: true, jobId });
    }

    const { person, carrierContext, peopleContext } = body;
    if (!person?.name || !person?.employer) {
      return json({ error: "Missing person name or employer" }, 400);
    }

    // START — respond with a job id immediately; generation continues in the
    // background so the app's fetch (60s WKWebView cap) never times out.
    if (body.action === "start") {
      const jobId = await createJob(uid, { employer: person.employer, name: person.name });
      const work = (async () => {
        try {
          const data = await generateEstimate(person, carrierContext ?? "", peopleContext ?? "", body.deep === true);
          await updateJob(jobId, { status: "done", result: data });
        } catch (e: any) {
          console.error("estimate job failed:", jobId, e);
          await updateJob(jobId, { status: "error", error: String(e?.message ?? e).slice(0, 500) });
        }
      })();
      // deno-lint-ignore no-explicit-any
      (globalThis as any).EdgeRuntime?.waitUntil?.(work) ?? work;
      return json({ success: true, jobId });
    }

    // LEGACY — synchronous generate (app builds prior to the job flow).
    const data = await generateEstimate(person, carrierContext ?? "", peopleContext ?? "");
    return json({ success: true, data });
  } catch (err: any) {
    const authRes = authErrorResponse(err);
    if (authRes) return authRes;
    console.error("estimate-benefits error:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
