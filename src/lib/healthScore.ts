import { Policy, naturalDeathPayout } from "./mockData";
import { samePerson } from "./names";

export interface ScoreBreakdown {
  category: string;
  description: string;
  maxPoints: number;
  earnedPoints: number;
  deductions: number;
  tips: string[];
  icon: string;
}

export interface HealthScoreResult {
  finalScore: number;
  bucket: "Healthy" | "Unhealthy";
  bucketColor: "green" | "yellow" | "red";
  breakdown: ScoreBreakdown[];
  allTips: string[];
}

/**
 * @param personAge - age of the specific person being scored (undefined = full portfolio)
 *   Kids (<18) skip portability/continuity checks — parent-provided coverage is expected and fine.
 *   Adults 55+ get amplified portability warnings — re-qualifying after a job loss is hard at that age.
 */
export function calculateHealthScore(
  policies: Policy[],
  householdMembers: string[] = [],
  personAge?: number
): HealthScoreResult {
  policies = policies.filter(p => !/disability|\bltd\b|\bstd\b/i.test(String(p.type || "")));
  const breakdown: ScoreBreakdown[] = [];
  let totalDeductions = 0;

  const isChild = personAge !== undefined && personAge < 18;

  // --- 1. COVERAGE STAYS IN FORCE (35 PTS) ---
  const continuityResult = isChild
    ? childContinuityResult(policies)
    : calculateContinuityScore(policies);
  breakdown.push(continuityResult);
  totalDeductions += continuityResult.deductions;

  // --- 2. COVERAGE YOU OWN (30 PTS) ---
  const portabilityResult = isChild
    ? childPortabilityResult(policies)
    : calculatePortabilityScore(policies, personAge);
  breakdown.push(portabilityResult);
  totalDeductions += portabilityResult.deductions;

  // --- 3. VALUE FOR MONEY (20 PTS) ---
  const efficiencyResult = calculateEfficiencyScore(policies, isChild);
  breakdown.push(efficiencyResult);
  totalDeductions += efficiencyResult.deductions;

  // --- 4. INFO ON FILE (10 PTS) ---
  const integrityResult = calculateIntegrityScore(policies);
  breakdown.push(integrityResult);
  totalDeductions += integrityResult.deductions;

  // --- 5. EVERYONE PROTECTED (5 PTS) ---
  const householdResult = calculateHouseholdScore(policies, householdMembers);
  breakdown.push(householdResult);
  totalDeductions += householdResult.deductions;

  const finalScore = Math.max(0, Math.min(100, 100 - totalDeductions));

  const bucket: "Healthy" | "Unhealthy" = finalScore >= 70 ? "Healthy" : "Unhealthy";
  const bucketColor: "green" | "yellow" | "red" =
    finalScore >= 80 ? "green" :
    finalScore >= 50 ? "yellow" : "red";

  const allTips = breakdown.flatMap(b => b.tips);

  return { finalScore, bucket, bucketColor, breakdown, allTips };
}

/**
 * Household score = coverage-weighted blend of each member's individual score.
 *
 * Scoring the pooled portfolio directly can produce a household number LOWER
 * than every individual score (portfolio-wide checks fire once against the
 * whole pool), which reads as a contradiction. Blending guarantees the
 * household lands between its best and worst member, weighted by how much
 * coverage rides on each person. The only household-level adjustment kept is
 * the "Everyone Protected" deduction for uncovered members.
 *
 * The category breakdown still comes from the pooled portfolio — it's the
 * right lens for diagnostics — but the headline number is the blend.
 */
export function calculateBlendedHouseholdScore(
  policies: Policy[],
  people: { name: string; age?: number }[]
): HealthScoreResult {
  const memberNames = people.map(p => p.name);
  const pooled = calculateHealthScore(policies, memberNames);

  const perPerson = people
    .map(({ name, age }) => {
      const mine = policies.filter(p => samePerson(p.insuredName, name));
      if (mine.length === 0) return null;
      const coverage = mine.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
      return { score: calculateHealthScore(mine, [name], age).finalScore, coverage };
    })
    .filter(Boolean) as { score: number; coverage: number }[];

  if (perPerson.length === 0) return pooled;

  const totalWeight = perPerson.reduce((sum, p) => sum + p.coverage, 0);
  const blended = totalWeight > 0
    ? perPerson.reduce((sum, p) => sum + p.score * (p.coverage / totalWeight), 0)
    : perPerson.reduce((sum, p) => sum + p.score, 0) / perPerson.length;

  // Household-level adjustment: uncovered members still cost up to 5 points.
  const uncoveredDeduction = pooled.breakdown
    .find(b => b.category === "Everyone Protected")?.deductions ?? 0;

  const finalScore = Math.max(0, Math.min(100, Math.round(blended) - uncoveredDeduction));

  return {
    ...pooled,
    finalScore,
    bucket: finalScore >= 70 ? "Healthy" : "Unhealthy",
    bucketColor: finalScore >= 80 ? "green" : finalScore >= 50 ? "yellow" : "red",
  };
}

// Children are covered under parent plans — continuity checks don't apply.
function childContinuityResult(policies: Policy[]): ScoreBreakdown {
  const tips: string[] = [];
  const termExpiring = policies.filter(p => p.type === "Term" && p.expirationDate).some(p => {
    const daysLeft = Math.ceil((new Date(p.expirationDate!).getTime() - Date.now()) / 86400000);
    return daysLeft > 0 && daysLeft <= 365;
  });
  if (termExpiring) {
    tips.push("A policy covering this child expires within the year. Check whether it can be renewed, or if they'll be covered elsewhere as they age.");
  }
  return {
    category: "Coverage Stays in Force",
    description: "Will coverage continue without a gap as they get older?",
    maxPoints: 35,
    earnedPoints: 35,
    deductions: 0,
    tips,
    icon: "layers",
  };
}

// Children on parent employer plans — portability is a non-issue.
function childPortabilityResult(_policies: Policy[]): ScoreBreakdown {
  return {
    category: "Coverage You Own",
    description: "Is this coverage portable, or does it depend on a parent's job?",
    maxPoints: 30,
    earnedPoints: 30,
    deductions: 0,
    tips: ["Coverage through a parent's employer is normal and expected for a dependent. Review again when they enter the workforce."],
    icon: "briefcase",
  };
}

function calculateContinuityScore(policies: Policy[]): ScoreBreakdown {
  const maxPoints = 35;
  let deductions = 0;
  const tips: string[] = [];

  const termPolicies = policies.filter(p => p.type === "Term" && p.expirationDate);
  const benefitByYear: Record<number, number> = {};

  termPolicies.forEach(p => {
    if (p.expirationDate) {
      const expYear = new Date(p.expirationDate).getFullYear();
      benefitByYear[expYear] = (benefitByYear[expYear] || 0) + (p.naturalDeathBenefit || p.deathBenefit);
    }
  });

  const totalBenefit = policies.reduce((sum, p) => sum + (p.naturalDeathBenefit || p.deathBenefit), 0);

  const years = Object.keys(benefitByYear).map(Number).sort();
  for (let i = 0; i < years.length; i++) {
    let windowBenefit = 0;
    for (let j = i; j < years.length && years[j] <= years[i] + 2; j++) {
      windowBenefit += benefitByYear[years[j]];
    }
    if (windowBenefit > totalBenefit * 0.5) {
      deductions = 25;
      tips.push(
        "More than half your coverage ends around the same year. When it runs out, you'll need to buy new insurance at an older age — which costs significantly more, and might not even be available if your health has changed."
      );
      break;
    }
  }

  if (termPolicies.length > 0 && termPolicies.length < 3 && deductions < 25) {
    deductions += 10;
    tips.push(
      "You have just one or two policies. If one ends and you can't renew — say, after a health change — your family loses protection. Having policies with staggered end dates means you're never fully uncovered all at once."
    );
  }

  return {
    category: "Coverage Stays in Force",
    description: "Do your policies overlap so your family is never left without protection?",
    maxPoints,
    earnedPoints: maxPoints - deductions,
    deductions,
    tips,
    icon: "layers",
  };
}

function calculatePortabilityScore(policies: Policy[], personAge?: number): ScoreBreakdown {
  const maxPoints = 30;
  let deductions = 0;
  const tips: string[] = [];
  const olderAdult = personAge !== undefined && personAge >= 55;

  const totalBenefit = policies.reduce((sum, p) => sum + (p.naturalDeathBenefit || p.deathBenefit), 0);
  const employerBenefit = policies
    .filter(p => p.source === "Employer")
    .reduce((sum, p) => sum + (p.naturalDeathBenefit || p.deathBenefit), 0);
  const personalBenefit = totalBenefit - employerBenefit;
  const hasPersonal = personalBenefit > 0;
  const hasEmployer = employerBenefit > 0;

  const riskPercent = totalBenefit > 0 ? (employerBenefit / totalBenefit) * 100 : 0;

  const ageNote = olderAdult
    ? " At this stage of your career, qualifying for new coverage after a job loss is significantly harder and more expensive."
    : "";

  // Owning ANY personal coverage always earns partial credit — the zero score
  // is reserved for coverage that is 100% tied to a job. And a personal +
  // employer mix is the strongest position: employer coverage is usually free
  // or cheap, so stacking it on top of a personal base is pure upside.
  if (!hasPersonal && hasEmployer) {
    deductions = 30;
    tips.push(
      `All of your protection is tied to your job. If you're laid off, change careers, or your employer cuts benefits, your family loses every dollar of coverage overnight. Even a small personal policy would give you a permanent base.${ageNote}`
    );
  } else if (riskPercent > 60) {
    deductions = 15;
    tips.push(
      `Most of your protection is tied to your job — though the personal coverage you own is a solid start. Growing it would keep your family protected through any job change.${ageNote}`
    );
  } else if (riskPercent > 40) {
    deductions = 8;
    tips.push(
      `A meaningful share of your coverage only lasts as long as you keep this job. Even if you never plan to leave, companies change benefit plans all the time.${ageNote}`
    );
  } else if (riskPercent > 30) {
    deductions = 4;
    tips.push(
      `Some of your coverage is tied to employment. Worth keeping an eye on as your career or employer situation evolves.${ageNote}`
    );
  } else if (hasPersonal && hasEmployer) {
    tips.push(
      "Strong mix: your personal coverage stands on its own, and employer coverage stacks on top at little or no cost."
    );
  }

  return {
    category: "Coverage You Own",
    description: "How much of your protection is yours regardless of where you work?",
    maxPoints,
    earnedPoints: maxPoints - deductions,
    deductions,
    tips,
    icon: "briefcase",
  };
}

function calculateEfficiencyScore(policies: Policy[], isChild = false): ScoreBreakdown {
  const maxPoints = 20;
  let deductions = 0;
  const tips: string[] = [];

  const inefficientPolicies: string[] = [];

  policies.forEach(p => {
    if (p.monthlyPremium > 0 && (p.naturalDeathBenefit || p.deathBenefit) > 0) {
      const ratio = (p.monthlyPremium / (p.naturalDeathBenefit || p.deathBenefit)) * 1000000;
      if (ratio > 500) {
        inefficientPolicies.push(p.carrier);
      }
    }
  });

  if (inefficientPolicies.length > 2) {
    deductions = 15;
    tips.push(
      `You're paying more per dollar of coverage than you could on the open market across multiple policies (${inefficientPolicies.slice(0, 2).join(", ")} and others). A 30-minute insurance review might find the same protection for less.`
    );
  } else if (inefficientPolicies.length > 0) {
    deductions = 8;
    tips.push(
      `The ${inefficientPolicies[0]} policy costs more per dollar of coverage than a basic term policy would. Not necessarily wrong — but worth knowing.`
    );
  }

  const wholeLifeCount = policies.filter(p => p.type === "Whole Life").length;
  if (wholeLifeCount > 0 && deductions < 10) {
    if (isChild) {
      tips.push(
        "A whole life policy on a child locks in low rates and builds cash value over decades — often a smart move for long-term planning."
      );
    } else {
      tips.push(
        "Whole life costs more than term but never expires and grows cash value over time. It's not automatically bad — just make sure the tradeoff is intentional."
      );
    }
  }

  return {
    category: "Value for Money",
    description: "Are you paying a fair price per dollar of coverage?",
    maxPoints,
    earnedPoints: maxPoints - deductions,
    deductions,
    tips,
    icon: "calculator",
  };
}

function calculateIntegrityScore(policies: Policy[]): ScoreBreakdown {
  const maxPoints = 10;
  let deductions = 0;
  const tips: string[] = [];

  const requiredFields = ["carrier", "policyNumber", "type", "primaryBeneficiary", "issueDate"] as const;
  let missingCount = 0;
  let missingBeneficiary = false;

  policies.forEach(p => {
    requiredFields.forEach(field => {
      const value = p[field as keyof Policy];
      if (!value || value === "" || value === undefined) {
        missingCount++;
        if (field === "primaryBeneficiary") missingBeneficiary = true;
      }
    });
  });

  if (missingCount > 10) {
    deductions = 10;
    tips.push(
      "Several policies are missing key information — including who receives the payout. If something happened to you today, your family might not know who to call, and the insurer might not know who to pay. Takes about 10 minutes to fix."
    );
  } else if (missingCount > 5) {
    deductions = 6;
    if (missingBeneficiary) {
      tips.push(
        "Some policies are missing a beneficiary. This is the most important field — without it, your insurer might not know who gets the money, and claims can end up in probate."
      );
    } else {
      tips.push(
        "A few details are missing across your policies. Small gaps can cause real delays during a claim."
      );
    }
  } else if (missingCount > 0) {
    deductions = 3;
    tips.push(
      "Minor gaps in a few policies. Worth a quick review to make sure all beneficiaries are named and dates are filled in."
    );
  }

  return {
    category: "Info on File",
    description: "Is the key info filled in so your family can actually make a claim?",
    maxPoints,
    earnedPoints: maxPoints - deductions,
    deductions,
    tips,
    icon: "clipboard-check",
  };
}

function calculateHouseholdScore(policies: Policy[], householdMembers: string[]): ScoreBreakdown {
  const maxPoints = 5;
  let deductions = 0;
  const tips: string[] = [];

  const insuredPersons = new Set(policies.map(p => p.insuredName));
  const coveredCount = householdMembers.filter(member =>
    insuredPersons.has(member)
  ).length;

  if (coveredCount < householdMembers.length) {
    deductions = 5;
    const uncovered = householdMembers.filter(m => !insuredPersons.has(m));
    tips.push(
      `${uncovered.join(" and ")} ${uncovered.length === 1 ? "has" : "have"} no life insurance on record. Even if they don't bring in income, think about what childcare, eldercare, or other support they provide — and what it would cost to replace it.`
    );
  }

  return {
    category: "Everyone Protected",
    description: "Does everyone in your household have some coverage?",
    maxPoints,
    earnedPoints: maxPoints - deductions,
    deductions,
    tips,
    icon: "users",
  };
}
