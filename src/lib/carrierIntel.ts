// Static third-party intel about carriers and market pricing.
// Ratings are AM Best financial strength ratings (public information),
// snapshotted 2025 — they change rarely; update this table when they do.

export type StrengthRating = "A++" | "A+" | "A" | "A-" | "B++" | "B+" | "B" | "C++";

export interface CarrierStrength {
  rating: StrengthRating;
  label: string; // AM Best's own descriptor
}

const RATING_LABELS: Record<StrengthRating, string> = {
  "A++": "Superior",
  "A+": "Superior",
  "A": "Excellent",
  "A-": "Excellent",
  "B++": "Good",
  "B+": "Good",
  "B": "Fair",
  "C++": "Marginal",
};

// Carrier name fragment → AM Best rating. Lowercase fragments, first match wins.
// Same matching strategy as CarrierLogo.
const CARRIER_RATINGS: [string, StrengthRating][] = [
  ["new york life", "A++"],
  ["nylife", "A++"],
  ["northwestern mutual", "A++"],
  ["massmutual", "A++"],
  ["mass mutual", "A++"],
  ["massachusetts mutual", "A++"],
  ["guardian", "A++"],
  ["state farm", "A++"],
  ["usaa", "A++"],
  ["tiaa", "A++"],
  ["teachers insurance", "A++"],
  ["metlife", "A+"],
  ["met life", "A+"],
  ["metropolitan life", "A+"],
  ["metropolitan", "A+"],
  ["prudential", "A+"],
  ["john hancock", "A+"],
  ["pacific life", "A+"],
  ["principal", "A+"],
  ["nationwide", "A+"],
  ["mutual of omaha", "A+"],
  ["united of omaha", "A+"],
  ["protective", "A+"],
  ["banner life", "A+"],
  ["legal & general", "A+"],
  ["legal and general", "A+"],
  ["securian", "A+"],
  ["minnesota life", "A+"],
  ["penn mutual", "A+"],
  ["primerica", "A+"],
  ["hartford", "A+"],
  ["allstate", "A+"],
  ["sun life", "A+"],
  ["national life", "A+"],
  ["midland national", "A+"],
  ["north american", "A+"],
  ["equitable", "A"],
  ["axa", "A"],
  ["transamerica", "A"],
  ["lincoln financial", "A"],
  ["lincoln benefit", "A"],
  ["voya", "A"],
  ["american general", "A"],
  ["aig", "A"],
  ["corebridge", "A"],
  ["unum", "A"],
  ["globe life", "A"],
  ["gerber", "A"],
  ["sbli", "A"],
  ["savings bank life", "A"],
  ["american national", "A"],
  ["foresters", "A"],
  ["cigna", "A"],
  ["aetna", "A"],
  ["american family", "A"],
  ["farmers", "A"],
  ["american united", "A"],
  ["cuna mutual", "A"],
  ["cmfg", "A"],
  ["ohio national", "A-"],
  ["assurity", "A-"],
  ["colonial penn", "A-"],
  ["fidelity life", "A-"],
  ["american equity", "A-"],
  ["genworth", "C++"],
];

export function getCarrierStrength(carrier: string): CarrierStrength | null {
  const lower = carrier.toLowerCase();
  for (const [fragment, rating] of CARRIER_RATINGS) {
    if (lower.includes(fragment)) {
      return { rating, label: RATING_LABELS[rating] };
    }
  }
  return null;
}

// ── Term life market benchmark ───────────────────────────────────────────────
// Typical monthly premium for a $500K, 20-year level term policy for a
// non-smoker in good health (blended male/female market averages, 2025).
const TERM_BENCHMARK_500K: [minAge: number, maxAge: number, monthly: number][] = [
  [18, 29, 21],
  [30, 34, 23],
  [35, 39, 27],
  [40, 44, 37],
  [45, 49, 55],
  [50, 54, 85],
  [55, 59, 135],
  [60, 64, 225],
  [65, 75, 400],
];

/**
 * Estimate the typical monthly premium for a term policy of `deathBenefit`
 * dollars at the insured's current age. Returns null outside supported ages.
 */
export function benchmarkTermMonthly(age: number, deathBenefit: number): number | null {
  for (const [min, max, monthly] of TERM_BENCHMARK_500K) {
    if (age >= min && age <= max) {
      return Math.round(monthly * (deathBenefit / 500_000));
    }
  }
  return null;
}

// ── Employer coverage tier inference ────────────────────────────────────────
// Basic = employer-paid group coverage; Supplemental = voluntary employee-paid.
// Order: explicit tag → subtype/notes wording → employer-paid flag → premium.
export function inferEmployerCoverageType(p: {
  source?: string;
  employerCoverageType?: "Basic" | "Supplemental";
  isEmployerPaid?: boolean;
  policy_subtype?: string | null;
  notes?: string;
  monthlyPremium?: number;
  weeklyPremium?: number;
  annualPremium?: number;
}): "Basic" | "Supplemental" | null {
  if (p.source !== "Employer") return null;
  if (p.employerCoverageType) return p.employerCoverageType;

  const label = `${p.policy_subtype ?? ""} ${p.notes ?? ""}`.toLowerCase();
  if (/supplemental|voluntary|optional|employee[- ]paid/.test(label)) return "Supplemental";
  if (/\bbasic\b|employer[- ]paid|non[- ]?contributory/.test(label)) return "Basic";

  if (p.isEmployerPaid) return "Basic";
  const paysPremium =
    (p.monthlyPremium ?? 0) > 0 || (p.weeklyPremium ?? 0) > 0 || (p.annualPremium ?? 0) > 0;
  // You don't pay for basic group life; if payroll deducts a premium, it's supplemental.
  return paysPremium ? "Supplemental" : "Basic";
}

// ── Coverage adequacy ────────────────────────────────────────────────────────
// Standard planner rule of thumb: 10× annual income in life coverage.
export const COVERAGE_MULTIPLE = 10;

export function parseSalary(salary?: string): number | null {
  if (!salary) return null;
  const n = parseFloat(salary.replace(/[^0-9.]/g, ""));
  if (!isFinite(n) || n <= 0) return null;
  // Treat small numbers as "in thousands" shorthand, e.g. "85" → 85,000
  return n < 1000 ? n * 1000 : n;
}
