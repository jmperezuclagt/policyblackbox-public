import { HouseholdPerson } from "@/hooks/useHousehold";
import { supabase } from "@/integrations/supabase/client";
import {
  CoverageKnowledge,
  classifyFromResolverRow,
} from "@/lib/coverageConfidence";

// Zero-network, zero-LLM first estimate — computed instantly from the
// signup wizard's structured answers (government?, job level, salaried vs
// hourly) instead of requiring a web-search research pass just to render
// something on first login. Mirrors the tier logic already validated in
// supabase/functions/estimate-benefits/index.ts's deterministic fallback
// (30-profile eval, 2026-07): flat $25k/$50k for public-sector by job
// level, flat $50k for private-sector — salary multiples are deliberately
// NOT used here (that was the actual bug that caused salary-echoed
// estimates; see estimate-benefits' SYSTEM_PROMPT for the full history).
//
// This is intentionally the LOW-confidence floor, same as the server-side
// fallback — "Re-run" (deep research, real web_search) stays available from
// Guided Setup to sharpen it once the user wants that, never blocking the
// instant path.

export interface DeterministicPolicy {
  carrier: string;
  type: "Term" | "AD&D";
  source: "Employer";
  employerName: string;
  employerCoverageType: "Basic";
  insuredName: string;
  payerName: string;
  naturalDeathBenefit: number;
  accidentalDeathBenefit: number;
  isAccidentalOnly: boolean;
  isEmployerPaid: boolean;
  premiumPaidBy: "Employer";
  monthlyPremium: number;
  annualPremium: number;
  policyNumber: null;
  primaryBeneficiary: null;
  confidence: "low" | "medium" | "high";
  notes: string;
  sourceUrl?: string;
  // Employer-offered disability, from DOL Form 5500 (offered-flag only, no
  // amount) — shown as informational, not as a coverage policy with a figure.
  offersLtd?: boolean;
  offersStd?: boolean;
  /** How complete our Basic Life / AD&D picture is (tiers 1–6). */
  knowledge?: CoverageKnowledge;
}

const UNCONFIRMED_CARRIER = "Group Life Carrier (unconfirmed)";

/** Too small/informal to assume group coverage exists at all — mirrors
 * estimate-benefits rule 4 (skip only on affirmative evidence, not mere
 * uncertainty). The wizard doesn't ask employee count, so this only fires
 * on the couple of unambiguous free-text signals a person might actually
 * type as their "employer." */
function looksTooSmallToEstimate(employer: string): boolean {
  return /^(self[\s-]?employed|freelance|gig|none|n\/a|unemployed)$/i.test(employer.trim());
}

export function computeDeterministicEstimate(person: HouseholdPerson): DeterministicPolicy[] {
  const employer = (person.employer || "").trim();
  if (!employer || looksTooSmallToEstimate(employer)) return [];

  const amount = person.isGovernment
    ? (person.jobLevel === "manager" || person.jobLevel === "director" ? 50000 : 25000)
    : 50000;

  const tierNote = person.isGovernment
    ? `public-sector Basic Life is typically a flat $25,000–$50,000 by job classification (rank-and-file vs managerial/supervisory) — showing the ${person.jobLevel === "manager" || person.jobLevel === "director" ? "managerial" : "rank-and-file"} tier`
    : "most private-sector Basic Life plans default to a flat $50,000 when the exact formula isn't yet confirmed";

  const note = () => `Estimated from your answers · ${tierNote} · carrier unconfirmed`;

  const base = {
    source: "Employer" as const,
    employerName: employer,
    employerCoverageType: "Basic" as const,
    insuredName: person.name,
    payerName: person.name,
    isEmployerPaid: true,
    premiumPaidBy: "Employer" as const,
    monthlyPremium: 0,
    annualPremium: 0,
    policyNumber: null,
    primaryBeneficiary: null,
    confidence: "low" as const,
  };

  return [
    {
      ...base,
      carrier: UNCONFIRMED_CARRIER,
      type: "Term",
      naturalDeathBenefit: amount,
      accidentalDeathBenefit: 0,
      isAccidentalOnly: false,
      notes: note(),
    },
    {
      ...base,
      carrier: UNCONFIRMED_CARRIER,
      type: "AD&D",
      naturalDeathBenefit: 0,
      accidentalDeathBenefit: amount,
      isAccidentalOnly: true,
      notes: note(),
    },
  ];
}

/**
 * Recommend the tier whose match_hint keywords best fit a free-text job title —
 * "counselor" → Academic Professionals, "police officer" → Public Safety, etc.
 * Returns the best-scoring tier (most keyword hits) or null when nothing matches,
 * so the UI can highlight it and the estimate can default to it. Shared by the
 * signup role picker and resolveEmployerEstimate so both agree.
 */
export function recommendTier<T extends { classification_label: string; match_hint?: string | null }>(
  tiers: T[], title?: string,
): T | null {
  const t = (title || "").toLowerCase().trim();
  if (!t || !tiers.length) return null;
  const titleWords = new Set(t.split(/[^a-z0-9]+/).filter(w => w.length >= 3));
  let best: T | null = null, bestScore = 0;
  for (const tier of tiers) {
    const phrases = (tier.match_hint || "").split("|").map(k => k.trim().toLowerCase()).filter(Boolean);
    let score = 0;
    for (const p of phrases) {
      if (p.length >= 3 && t.includes(p)) score += 2;                    // whole keyword/phrase present
      for (const w of p.split(/\s+/)) if (w.length >= 4 && titleWords.has(w)) score += 1; // word overlap
    }
    if (score > bestScore) { bestScore = score; best = tier; }
  }
  return best;
}

/** Same eligibility rule GuidedSetup already uses for who gets an estimate.
 * Salary is optional — flat $ plans size without it; multiples prompt for pay
 * in signup only when needed. */
export function isEligibleForEstimate(person: HouseholdPerson): boolean {
  return person.relation !== "child" && !!person.employer?.trim();
}

// Parse a free-text life figure ("2x salary (cap $1,000,000)" / "$50,000") into
// a dollar amount for this person's salary — mirrors the edge function.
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

/**
 * DB-backed instant estimate: one fast RPC (~0.3-0.9s) against the ~61k-employer
 * resolver, which is ALIAS-AWARE (YouTube->Google, Peacock->Comcast, etc.) and
 * never blank. Returns the REAL confidence — 'high' for a verified figure
 * (benefits page / SPD, with a source link), 'low' for a carrier-anchored estimate —
 * plus the actual DOL carrier. Falls back to the zero-network floor on any error
 * so signup never blocks. NO LLM, no job/poll round-trip.
 */
/** True when the plan formula needs pay to produce a real $ amount. */
export function lifeNeedsSalary(resolvedLife: string | null | undefined, formulaType?: string | null): boolean {
  if (formulaType === "salary_multiple") return true;
  const t = (resolvedLife || "").toLowerCase();
  return /\d+(\.\d+)?\s*x/.test(t) && !/\$\s*[\d,]+/.test(t.split("x")[0] || "");
}

/**
 * Peek at the employer DB row (no salary required) so signup can skip pay
 * questions when the plan is flat / already sized.
 */
export async function peekEmployerBenefit(employer: string, state?: string | null): Promise<{
  row: any | null;
  needsSalary: boolean;
  knowledge: CoverageKnowledge;
}> {
  const q = employer.trim();
  if (!q || looksTooSmallToEstimate(q)) {
    return {
      row: null,
      needsSalary: false,
      knowledge: classifyFromResolverRow(null, { employerMatched: false }),
    };
  }
  try {
    const { data } = await supabase.rpc("resolve_employer_benefit", {
      q,
      p_employees: null,
      p_state: state || null,
    });
    const r = Array.isArray(data) && data.length > 0 ? (data[0] as any) : null;
    let needsSalary = lifeNeedsSalary(r?.resolved_life);
    try {
      const { data: tierData } = await supabase.rpc("resolve_employer_tiers", {
        q, p_state: state || null,
      });
      const tiers = Array.isArray(tierData) ? tierData : [];
      if (tiers.some((t: any) => t.formula_type === "salary_multiple")) needsSalary = true;
    } catch { /* ignore */ }
    const knowledge = classifyFromResolverRow(r, {
      employerMatched: !!r,
      needsSalaryToSize: needsSalary,
      amount: needsSalary ? 0 : undefined,
    });
    return { row: r, needsSalary, knowledge };
  } catch {
    return {
      row: null,
      needsSalary: false,
      knowledge: classifyFromResolverRow(null, { employerMatched: false }),
    };
  }
}

export async function resolveEmployerEstimate(person: HouseholdPerson): Promise<DeterministicPolicy[]> {
  const employer = (person.employer || "").trim();
  if (!employer || looksTooSmallToEstimate(employer)) return [];
  try {
    const { data, error } = await supabase.rpc("resolve_employer_benefit", {
      q: employer,
      p_employees: null,
      p_state: person.workState || null,
    });
    const r = Array.isArray(data) && data.length > 0 ? (data[0] as any) : null;
    if (error || !r || !r.resolved_life) {
      const floor = computeDeterministicEstimate(person);
      const knowledge = classifyFromResolverRow(r, {
        employerMatched: !!r || !!employer,
        amount: floor[0]?.naturalDeathBenefit,
      });
      return floor.map(p => ({ ...p, knowledge }));
    }

    const salaryNum = parseFloat(String(person.salary ?? "").replace(/[^0-9.]/g, "")) || 0;

    // Tiered plans (CSU Faculty vs MPP, UT System bands, etc.): the right amount
    // depends on the person's role classification. Pull the employer's tiers; if
    // any exist, use the tier the user picked (person.employerTier) — or default
    // to the first/broadest tier when they haven't picked one yet.
    let tier: any = null;
    try {
      const { data: tierData } = await supabase.rpc("resolve_employer_tiers", {
        q: employer, p_state: person.workState || null,
      });
      const tiers = Array.isArray(tierData) ? tierData : [];
      if (tiers.length) {
        tier = tiers.find((t: any) => t.classification_label === person.employerTier)
          || recommendTier(tiers as any, person.title)   // fall back to title match
          || tiers[0];
      }
    } catch { /* tiers are an enhancement — fall back to the flat figure */ }

    let amount: number;
    let addAmount: number;
    if (tier) {
      amount = tier.formula_type === "salary_multiple" && tier.salary_multiple && salaryNum > 0
        ? Math.min(Math.round(salaryNum * Number(tier.salary_multiple)), tier.salary_cap || Number.MAX_SAFE_INTEGER)
        : (tier.flat_amount || 0);
      addAmount = tier.has_add ? (tier.add_amount ?? amount) : 0;
    } else {
      amount = parseLifeAmount(r.resolved_life, salaryNum);
      addAmount = amount;
    }
    // Couldn't compute a dollar amount — almost always a salary-MULTIPLE plan
    // (e.g. Disney "2× salary") with no salary entered yet. Do NOT collapse to
    // the generic floor when we actually KNOW the carrier: that throws away the
    // real, often verified carrier and mislabels it "Group Life Carrier
    // (unconfirmed)" — directly contradicting the verified badge the employer
    // typeahead just showed. Keep the carrier, size with the flat placeholder,
    // and flag that the exact figure needs a salary. Only fall back to the floor
    // when the carrier is genuinely unknown.
    let sizePendingSalary = false;
    if (amount <= 0) {
      if (!r.carrier_name) {
        const floor = computeDeterministicEstimate(person);
        const knowledge = classifyFromResolverRow(r, { employerMatched: true });
        return floor.map(p => ({ ...p, knowledge }));
      }
      amount = person.isGovernment
        ? (person.jobLevel === "manager" || person.jobLevel === "director" ? 50000 : 25000)
        : 50000;
      addAmount = amount;
      sizePendingSalary = true;
    }
    const confidence: "low" | "medium" | "high" =
      r.confidence === "high" ? "high" : r.confidence === "medium" ? "medium" : "low";
    const carrier = r.carrier_name || UNCONFIRMED_CARRIER;
    // Only web_v1 (a figure sourced off the employer's own benefits material)
    // counts as "sourced". web_v2 (levels.fyi crowdsourced) is not trustworthy —
    // the RPC no longer returns it as such, but guard here too.
    const verified = r.source === "web_v1";
    // Keep notes SHORT — one line. Details (source link, exact amounts) live on
    // the card UI / document upload, not in a wall of text.
    const roleBit = tier ? ` · ${tier.classification_label}${person.employerTier ? "" : " (assumed)"}` : "";
    const pendingBit = sizePendingSalary ? ` · ${r.resolved_life} — add salary to size` : "";
    const note = () =>
      (verified
        ? `Sourced · ${carrier}${roleBit}`
        : `Estimated · likely ${carrier}${roleBit}`) + pendingBit;
    const knowledge = classifyFromResolverRow(r, {
      employerMatched: true,
      amount: sizePendingSalary ? 0 : amount,
      needsSalaryToSize: sizePendingSalary,
    });
    const base = {
      source: "Employer" as const, employerName: employer, employerCoverageType: "Basic" as const,
      insuredName: person.name, payerName: person.name, isEmployerPaid: true,
      premiumPaidBy: "Employer" as const, monthlyPremium: 0, annualPremium: 0,
      policyNumber: null, primaryBeneficiary: null, confidence,
      offersLtd: !!r.covers_ltd, offersStd: !!r.covers_std,
      knowledge,
    };
    const sourceUrl = verified && r.source_url && !/bls\.gov/i.test(r.source_url) ? r.source_url : undefined;
    const out: DeterministicPolicy[] = [
      { ...base, carrier, type: "Term", naturalDeathBenefit: amount, accidentalDeathBenefit: 0, isAccidentalOnly: false, notes: note(), sourceUrl },
    ];
    if (addAmount > 0) {
      out.push({ ...base, carrier, type: "AD&D", naturalDeathBenefit: 0, accidentalDeathBenefit: addAmount, isAccidentalOnly: true, notes: note(), sourceUrl });
    }
    return out;
  } catch {
    return computeDeterministicEstimate(person);
  }
}
