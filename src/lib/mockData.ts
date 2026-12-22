export interface PolicyDocument {
  name: string;
  /** Storage path — the source of truth. Access is always via an authenticated
   *  SDK fetch gated by Storage rules; we no longer persist a public URL. */
  path: string;
  /** Legacy: older docs stored a tokenized public URL. Kept for back-compat
   *  viewing; new uploads omit it. */
  url?: string;
  uploadedAt: string; // ISO date
}

export interface Policy {
  id: string;
  carrier: string;
  policyNumber?: string;
  type: "Term" | "Whole Life" | "Universal" | "IUL" | "VUL" | "AD&D";
  source: "Personal" | "Employer";
  employerName?: string;
  /** Employer policies: Basic = employer-paid group coverage; Supplemental = voluntary employee-paid. */
  employerCoverageType?: "Basic" | "Supplemental";
  /** Who pays the premium — set by paystub analysis. */
  premiumPaidBy?: "Employer" | "Employee";
  issueDate?: string;
  expirationDate?: string;
  deathBenefit: number;
  naturalDeathBenefit?: number;
  accidentalDeathBenefit?: number;
  addDeathBenefit?: number;
  cashValue?: number;
  loanBalance?: number;
  netDeathBenefit?: number;
  monthlyPremium: number;
  weeklyPremium?: number;
  annualPremium?: number;
  status: "Active" | "Lapsed" | "Expiring Soon";
  beneficiaries?: string[];
  primaryBeneficiary?: string;
  secondaryBeneficiary?: string;
  riders?: string[];
  insuredName: string;
  payerName?: string;
  isAccidentalOnly?: boolean;
  isEmployerPaid?: boolean;
  notes?: string;
  /** Link to the employer benefits page / SPD / PDF this figure was verified
   *  against, shown on the card so the estimate is traceable to its source. */
  sourceUrl?: string;
  /** The AI's written analysis (carrier verification, coverage math) saved at
   *  import time, so it stays viewable on the policy later. */
  analysis?: string;
  /** Source documents this policy was extracted from — the policy's paper trail. */
  documents?: PolicyDocument[];
}

export type InsuredPerson = "Alex J. Sample" | "Jamie R. Sample" | "Riley T. Sample" | "All";
export type CauseOfDeath = "Natural" | "Accidental";

export const mockPolicies: Policy[] = [
  // Alex J. Sample policies
  {
    id: "1",
    carrier: "MassMutual",
    policyNumber: "#7306177",
    type: "Whole Life",
    source: "Personal",
    deathBenefit: 126424.31,
    naturalDeathBenefit: 126424.31,
    accidentalDeathBenefit: 126424.31,
    cashValue: 23826.90,
    loanBalance: 5783.06,
    netDeathBenefit: 120641.25,
    monthlyPremium: 27.31,
    annualPremium: 327.72,
    status: "Active",
    insuredName: "Alex J. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Jamie Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "Paid-up at Age 95",
  },
  {
    id: "2",
    carrier: "American General / Corebridge",
    policyNumber: "#4179953697",
    type: "Term",
    source: "Personal",
    expirationDate: "2047-08-17",
    deathBenefit: 500000,
    naturalDeathBenefit: 500000,
    accidentalDeathBenefit: 500000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 40.14,
    annualPremium: 481.68,
    status: "Active",
    insuredName: "Alex J. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Jamie Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "30-year term from 2017",
  },
  {
    id: "3",
    carrier: "Group Basic Employee Life & AD&D",
    type: "Term",
    source: "Employer",
    employerName: "Acme Corporation",
    deathBenefit: 322000,
    naturalDeathBenefit: 322000,
    accidentalDeathBenefit: 644000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    isEmployerPaid: true,
    status: "Active",
    insuredName: "Alex J. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Jamie Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "2x Annual Pay - Company Paid",
  },
  {
    id: "4",
    carrier: "Group Supplemental Life & AD&D",
    type: "Term",
    source: "Employer",
    employerName: "Acme Corporation",
    deathBenefit: 966000,
    naturalDeathBenefit: 966000,
    accidentalDeathBenefit: 1610000,
    cashValue: 0,
    loanBalance: 0,
    weeklyPremium: 17.09,
    monthlyPremium: 74.06,
    annualPremium: 888.72,
    status: "Active",
    insuredName: "Alex J. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Jamie Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "6x Annual Pay",
  },
  {
    id: "5",
    carrier: "Group 2 Spouse Basic Life & AD&D",
    type: "Term",
    source: "Employer",
    employerName: "Second Employer Inc.",
    deathBenefit: 15000,
    naturalDeathBenefit: 15000,
    accidentalDeathBenefit: 30000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    isEmployerPaid: true,
    status: "Active",
    insuredName: "Alex J. Sample",
    payerName: "Jamie R. Sample",
    primaryBeneficiary: "Jamie Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "Coverage through Jamie's employer",
  },
  // Jamie R. Sample policies
  {
    id: "6",
    carrier: "American General / Corebridge",
    policyNumber: "#Pending",
    type: "Term",
    source: "Personal",
    expirationDate: "2047-08-17",
    deathBenefit: 500000,
    naturalDeathBenefit: 500000,
    accidentalDeathBenefit: 500000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 33.22,
    annualPremium: 398.64,
    status: "Active",
    insuredName: "Jamie R. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "30-year term",
  },
  {
    id: "7",
    carrier: "Group Spouse/DP Life",
    type: "Term",
    source: "Employer",
    employerName: "Acme Corporation",
    deathBenefit: 50000,
    naturalDeathBenefit: 50000,
    accidentalDeathBenefit: 50000,
    cashValue: 0,
    loanBalance: 0,
    weeklyPremium: 2.94,
    monthlyPremium: 12.74,
    annualPremium: 152.88,
    status: "Active",
    insuredName: "Jamie R. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "Tied to James's employment",
  },
  {
    id: "8",
    carrier: "Group 2 Basic Employee Life & AD&D",
    type: "Term",
    source: "Employer",
    employerName: "Second Employer Inc.",
    deathBenefit: 258000,
    naturalDeathBenefit: 258000,
    accidentalDeathBenefit: 516000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    isEmployerPaid: true,
    status: "Active",
    insuredName: "Jamie R. Sample",
    payerName: "Jamie R. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "Employer-paid basic coverage",
  },
  {
    id: "9",
    carrier: "Group 2 Supplemental Life & AD&D",
    type: "Term",
    source: "Employer",
    employerName: "Second Employer Inc.",
    deathBenefit: 1290000,
    naturalDeathBenefit: 1290000,
    accidentalDeathBenefit: 2580000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 81.27,
    annualPremium: 975.24,
    status: "Active",
    insuredName: "Jamie R. Sample",
    payerName: "Jamie R. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Riley Sample",
    notes: "$64.50 Life + $16.77 AD&D",
  },
  // Riley T. Sample policies
  {
    id: "10",
    carrier: "MassMutual",
    policyNumber: "#22233451",
    type: "Whole Life",
    source: "Personal",
    deathBenefit: 132023.08,
    naturalDeathBenefit: 132023.08,
    accidentalDeathBenefit: 132023.08,
    cashValue: 4678.46,
    loanBalance: 0,
    netDeathBenefit: 132023.08,
    monthlyPremium: 50.00,
    annualPremium: 600.00,
    status: "Active",
    insuredName: "Riley T. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Jamie Sample",
    notes: "Whole Life Legacy 65",
  },
  {
    id: "11",
    carrier: "Group Child Life",
    type: "Term",
    source: "Employer",
    employerName: "Acme Corporation",
    deathBenefit: 20000,
    naturalDeathBenefit: 20000,
    accidentalDeathBenefit: 20000,
    cashValue: 0,
    loanBalance: 0,
    weeklyPremium: 0.35,
    monthlyPremium: 1.52,
    annualPremium: 18.24,
    status: "Active",
    insuredName: "Riley T. Sample",
    payerName: "Alex J. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Jamie Sample",
    notes: "Tied to James's employment",
  },
  {
    id: "12",
    carrier: "Group 2 Child Basic Life & AD&D",
    type: "Term",
    source: "Employer",
    employerName: "Second Employer Inc.",
    deathBenefit: 15000,
    naturalDeathBenefit: 15000,
    accidentalDeathBenefit: 30000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    isEmployerPaid: true,
    status: "Active",
    insuredName: "Riley T. Sample",
    payerName: "Jamie R. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Jamie Sample",
    notes: "Employer-paid via Jamie",
  },
  {
    id: "13",
    carrier: "Group 2 Child Supplemental Life",
    type: "Term",
    source: "Employer",
    employerName: "Second Employer Inc.",
    deathBenefit: 15000,
    naturalDeathBenefit: 15000,
    accidentalDeathBenefit: 15000,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    isEmployerPaid: true,
    status: "Active",
    insuredName: "Riley T. Sample",
    payerName: "Jamie R. Sample",
    primaryBeneficiary: "Alex Sample",
    secondaryBeneficiary: "Jamie Sample",
    notes: "Employer-paid/Included",
  },
];

// --- Coverage payouts by cause of death --------------------------------------
// What a family actually receives depends on HOW the insured dies:
//  - Life insurance pays its death benefit on ANY death (natural or accidental).
//  - AD&D pays ONLY on accidental death — it stacks ON TOP of life insurance.
//  - Disability (LTD/STD) NEVER pays a death benefit — always excluded here.

export function isAccidentalOnlyPolicy(p: Policy): boolean {
  return !!p.isAccidentalOnly || p.type === "AD&D";
}

function isDisabilityPolicy(p: Policy): boolean {
  return /disability|\bltd\b|\bstd\b/i.test(String(p.type || ""));
}

/** Paid on a natural (non-accident) death: life insurance only — AD&D pays $0. */
export function naturalDeathPayout(p: Policy): number {
  if (isDisabilityPolicy(p) || isAccidentalOnlyPolicy(p)) return 0;
  return p.naturalDeathBenefit || p.deathBenefit || 0;
}

/** Paid on an accidental death: life pays its benefit AND AD&D pays on top. */
export function accidentalDeathPayout(p: Policy): number {
  if (isDisabilityPolicy(p)) return 0;
  if (isAccidentalOnlyPolicy(p)) return p.accidentalDeathBenefit || p.deathBenefit || 0;
  // A life policy pays on any cause — take the larger of the two fields so a
  // same-amount accidental figure is never double-counted. AD&D stacking comes
  // from the separate AD&D policy entries, not from inflating the life policy.
  return Math.max(p.naturalDeathBenefit || p.deathBenefit || 0, p.accidentalDeathBenefit || 0);
}

export function calculatePortfolioStats(
  policies: Policy[],
  causeOfDeath: CauseOfDeath = "Accidental"
) {
  // Guaranteed any-cause payout (life only) vs accidental payout (life + AD&D stack).
  const totalLifeCoverage = policies.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
  const totalAccidentalCoverage = policies.reduce((sum, p) => sum + accidentalDeathPayout(p), 0);

  const payoutFor = causeOfDeath === "Natural" ? naturalDeathPayout : accidentalDeathPayout;
  const grossDeathBenefit = causeOfDeath === "Natural" ? totalLifeCoverage : totalAccidentalCoverage;

  const totalLoans = policies.reduce((sum, p) => sum + (p.loanBalance || 0), 0);
  const netDeathBenefit = grossDeathBenefit - totalLoans;
  const totalCashValue = policies.reduce((sum, p) => sum + (p.cashValue || 0), 0);
  const availableCashValue = totalCashValue - totalLoans;
  const monthlyPremiums = policies.reduce((sum, p) => sum + p.monthlyPremium, 0);
  const annualPremiums = policies.reduce((sum, p) => sum + (p.annualPremium || p.monthlyPremium * 12), 0);
  const weeklyPremiums = policies.reduce((sum, p) => sum + (p.weeklyPremium || 0), 0);

  const employerCoverage = policies
    .filter((p) => p.source === "Employer")
    .reduce((sum, p) => sum + payoutFor(p), 0);

  const personalCoverage = policies
    .filter((p) => p.source === "Personal")
    .reduce((sum, p) => sum + payoutFor(p), 0);

  const expiringPolicies = policies.filter((p) => p.status === "Expiring Soon").length;

  // The extra layer paid only when death is accidental (pure AD&D coverage).
  const addBenefit = totalAccidentalCoverage - totalLifeCoverage;

  const employerPolicies = policies.filter((p) => p.source === "Employer").length;

  return {
    totalLifeCoverage,
    totalAccidentalCoverage,
    grossDeathBenefit,
    netDeathBenefit,
    totalLoans,
    totalCashValue,
    availableCashValue,
    monthlyPremiums,
    annualPremiums,
    weeklyPremiums,
    employerCoverage,
    personalCoverage,
    totalPolicies: policies.length,
    employerPolicies,
    expiringPolicies,
    employerRisk: grossDeathBenefit > 0 ? (employerCoverage / grossDeathBenefit) * 100 : 0,
    addBenefit,
  };
}

function toTitleCase(name: string): string {
  return name.toLowerCase().replace(/\b\w/g, c => c.toUpperCase());
}

export function getInsuredPersons(policies: Policy[]): string[] {
  const seen = new Map<string, string>();
  for (const p of policies) {
    if (!p.insuredName) continue;
    const key = p.insuredName.toLowerCase().trim();
    if (!seen.has(key)) seen.set(key, toTitleCase(p.insuredName.trim()));
  }
  return [...seen.values()];
}

export function getPayers(policies: Policy[]): string[] {
  const payers = [...new Set(policies.map(p => p.payerName).filter(Boolean))] as string[];
  return payers;
}

export function formatCurrency(value: number): string {
  return new Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
  }).format(value);
}
