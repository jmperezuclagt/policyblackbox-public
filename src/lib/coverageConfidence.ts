/**
 * Coverage knowledge tiers — how much we know about a person's employer Basic
 * Life / Basic AD&D before asking more questions or showing an estimate.
 *
 * Designed so signup asks the FEWEST questions that unlock the next tier:
 *   name → employer → (salary only if the plan is a multiple) → done.
 *
 * Coverage here means Basic Life and Basic AD&D. Supplemental is nice-to-have
 * and never required to climb tiers.
 *
 * 1  employer + coverage exists + types + covered people + amounts
 * 2  employer + coverage exists + types + covered people (no $ amount)
 * 3  employer + coverage exists + types (Basic Life / AD&D flags)
 * 4  employer + coverage exists (confirmed plan, no type/amount detail)
 * 5  employer known (in DB / filings) but no verified coverage fact yet
 * 6  nothing known
 */
export type CoverageKnowledgeTier = 1 | 2 | 3 | 4 | 5 | 6;

export interface CoverageKnowledge {
  tier: CoverageKnowledgeTier;
  label: string;
  /** Short UI blurb for the user. */
  summary: string;
  hasEmployer: boolean;
  hasCoverage: boolean;
  hasTypes: boolean;
  hasCoveredPeople: boolean;
  hasAmounts: boolean;
  coversBasicLife: boolean;
  coversBasicAdd: boolean;
  /** True when a salary (or hours) answer would unlock a real $ amount. */
  needsSalaryToSize: boolean;
}

const LABELS: Record<CoverageKnowledgeTier, string> = {
  1: "Full picture",
  2: "Who's covered",
  3: "Coverage types",
  4: "Coverage confirmed",
  5: "Employer matched",
  6: "Not yet known",
};

export function tierLabel(tier: CoverageKnowledgeTier): string {
  return LABELS[tier];
}

export interface ClassifyInput {
  employerMatched: boolean;
  /** Carrier or filing-backed evidence the employer offers group life. */
  coverageExists: boolean;
  coversBasicLife?: boolean;
  coversBasicAdd?: boolean;
  /** Spouse/child/dependent life known. */
  hasCoveredPeople?: boolean;
  /** Numeric basic-life amount (flat or sized multiple). */
  hasAmount?: boolean;
  /** Plan is a salary multiple and we don't have salary yet. */
  needsSalaryToSize?: boolean;
  /** resolved_source / confidence from master. */
  resolvedSource?: string | null;
  /**
   * Job-posting / careers-page checkbox signal ("Life Insurance" tag).
   * Can confirm coverage EXISTS + TYPE (tier ≤ 3) but NEVER amounts —
   * every board tested only lists benefits as tags, not $ figures.
   */
  jobPostingLife?: boolean;
  jobPostingAdd?: boolean;
}

/**
 * Map raw resolver signals → knowledge tier.
 * Prefer the highest tier the evidence supports; never invent covered people
 * or amounts that aren't in the data.
 */
export function classifyCoverageKnowledge(input: ClassifyInput): CoverageKnowledge {
  const hasEmployer = !!input.employerMatched;
  // Job posts can prove coverage exists + type, but not amounts / people.
  const jpLife = !!input.jobPostingLife;
  const jpAdd = !!input.jobPostingAdd;
  const hasCoverage = !!input.coverageExists || jpLife || jpAdd;
  const coversBasicLife = !!input.coversBasicLife || jpLife;
  const coversBasicAdd = !!input.coversBasicAdd || jpAdd;
  const hasTypes = coversBasicLife || coversBasicAdd;
  const hasCoveredPeople = !!input.hasCoveredPeople;
  // Never let a job-posting checkbox invent a dollar amount.
  const hasAmounts = !!input.hasAmount;
  const needsSalaryToSize = !!input.needsSalaryToSize;

  let tier: CoverageKnowledgeTier = 6;
  if (!hasEmployer) {
    tier = 6;
  } else if (!hasCoverage) {
    tier = 5;
  } else if (hasAmounts && hasTypes && hasCoveredPeople) {
    tier = 1;
  } else if (hasTypes && hasCoveredPeople) {
    tier = 2;
  } else if (hasTypes) {
    // Amount without explicit people still lands here (people unknown ≠ people absent).
    tier = hasAmounts ? 1 : 3;
  } else if (hasCoverage) {
    tier = 4;
  }

  // If we have an amount + types but no dependent info, treat as tier 1 for
  // employee Basic Life/AD&D (covered person = the employee by default).
  if (hasEmployer && hasCoverage && hasTypes && hasAmounts && !hasCoveredPeople) {
    tier = 1;
  }

  const summary = (() => {
    switch (tier) {
      case 1:
        return needsSalaryToSize
          ? "We know the plan formula — add pay to size your Basic Life & AD&D."
          : "We have your Basic Life & AD&D amounts from a verified source.";
      case 2:
        return "We know who the plan covers and the coverage types — amounts still open.";
      case 3:
        return "We know Basic Life / AD&D are offered — amounts not confirmed yet.";
      case 4:
        return "This employer offers group coverage — details still thin.";
      case 5:
        return "Employer matched to filings — coverage not verified yet.";
      default:
        return "We don't have an employer match yet.";
    }
  })();

  return {
    tier,
    label: LABELS[tier],
    summary,
    hasEmployer,
    hasCoverage,
    hasTypes,
    hasCoveredPeople: hasCoveredPeople || (tier === 1 && hasAmounts),
    hasAmounts,
    coversBasicLife,
    coversBasicAdd,
    needsSalaryToSize,
  };
}

/** Classify from a resolve_employer_benefit row + optional sized amount. */
export function classifyFromResolverRow(
  row: {
    carrier_name?: string | null;
    resolved_life?: string | null;
    resolved_source?: string | null;
    confidence?: string | null;
    covers_ltd?: boolean | null;
    covers_std?: boolean | null;
    v1_spouse_child?: string | null;
  } | null,
  opts: { employerMatched: boolean; amount?: number; needsSalaryToSize?: boolean } = {
    employerMatched: false,
  },
): CoverageKnowledge {
  if (!opts.employerMatched && !row) {
    return classifyCoverageKnowledge({ employerMatched: false, coverageExists: false });
  }
  const life = (row?.resolved_life || "").trim();
  const src = row?.resolved_source || null;
  const hasAmountText = !!life && !/^reported,\s*unverified/i.test(life);
  const amountKnown = (opts.amount != null && opts.amount > 0) || (hasAmountText && !opts.needsSalaryToSize);
  const coverageExists =
    !!row?.carrier_name ||
    !!life ||
    src === "web_v1" ||
    src === "web_v2" ||
    src === "confirmed_exists" ||
    src === "formula";
  // Basic Life implied whenever we have a life figure or a life carrier filing.
  const coversBasicLife = !!(life || row?.carrier_name || src === "formula" || src === "web_v1" || src === "web_v2");
  // AD&D: only claim when the life text mentions it, or we sized an AD&D line.
  const coversBasicAdd = /ad\s*&\s*d|accidental/i.test(life) || (opts.amount != null && opts.amount > 0 && coversBasicLife);
  const hasCoveredPeople = !!(row?.v1_spouse_child && String(row.v1_spouse_child).trim());

  return classifyCoverageKnowledge({
    employerMatched: opts.employerMatched || !!row,
    coverageExists,
    coversBasicLife,
    coversBasicAdd,
    hasCoveredPeople,
    hasAmount: amountKnown,
    needsSalaryToSize: !!opts.needsSalaryToSize,
    resolvedSource: src,
  });
}
