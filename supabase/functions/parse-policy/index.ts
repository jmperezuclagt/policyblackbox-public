import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createJob, getJob, runInBackground, updateJob } from "../_shared/analysisJobs.ts";
import { extractWebSources } from "../_shared/webSources.ts";
import { fetchAnthropic } from "../_shared/anthropic.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-firebase-token, x-client-info, apikey, content-type, x-supabase-client-platform, x-supabase-client-platform-version, x-supabase-client-runtime, x-supabase-client-runtime-version",
};

const SYSTEM_PROMPT = `You are a highly specialized insurance document analyst with deep expertise in life insurance and AD&D coverage. Your sole job is to extract every LIFE and AD&D insurance policy from a document and return structured JSON.

## OUTPUT FORMAT
Return ONLY a raw JSON object. No markdown, no code fences, no explanation. Start your response with { and end with }.

## SCOPE — WHAT TO EXTRACT (READ FIRST)
Extract ONLY these two kinds of coverage:
1. LIFE insurance (Term, Whole Life, Universal, IUL, VUL — employee/basic, supplemental/voluntary, spouse, and child life all count)
2. AD&D — Accidental Death & Dismemberment (basic, supplemental/voluntary, spouse, and child AD&D all count)

DO NOT extract — silently skip these, they are NOT policies for this app:
- Disability of ANY kind: Short-Term Disability (STD), Long-Term Disability (LTD), Basic LTD, Supplemental LTD, "% of Pay" disability options
- Medical / health, dental, vision
- FSA, HSA, Dependent Care FSA
- Legal plans, identity theft protection, EAP (Employee Assistance Program), personal life resources / will prep, pet insurance, critical illness, accident (health) plans, hospital indemnity
- "No Coverage" / "Waived" / "Declined" rows
If a benefit is disability or any non-life/non-AD&D item, do not emit an object for it at all. Only Life and AD&D belong in the output.

## DOCUMENT TYPES YOU WILL ENCOUNTER
- Annual statements / in-force illustrations (show current cash value, loan balance, death benefit)
- Declarations pages (show policy terms, coverage amounts, premium)
- Employer benefits statements / enrollment confirmations (may list multiple coverages per person)
- Policy certificates (detail exact coverage, riders, beneficiaries)
- Insurance ID cards or summary pages

## EXTRACTION RULES

### Policy Identification
- Scan ALL pages — policies often span multiple pages
- Each distinct coverage is a SEPARATE policy object:
  - Different insured persons = separate entries
  - Basic Life vs Supplemental Life vs AD&D = separate entries even if same carrier
  - Employee vs Spouse vs Child coverage = separate entries
  - Personal policy vs employer-provided = separate entries
- A single document may contain 1–20+ policies

### Field Extraction Guide

**carrier**: The insurance company that UNDERWRITES the policy (e.g., "Securian Financial", "MetLife", "Unum", "MassMutual", "Prudential"). This is NOT the employer and NOT the benefits administrator / recordkeeper — Fidelity NetBenefits, Workday, Empower, bswift, Businessolver, ADP are enrollment PORTALS, never the carrier.
Determine the carrier in this STRICT priority order:
1. READ IT FROM THE DOCUMENT FIRST. Look for "Insured by", "Underwritten by", "Underwriting company", "Group policy issued by", "Coverage provided by", the group policy/form number, or a carrier logo/footer. If it is printed anywhere, use it — this is always the most reliable source.
2. VERIFIED GROUP LIFE CARRIERS in the provided context (from U.S. DOL Form 5500 filings) are AUTHORITATIVE for that employer — use them directly and do NOT web search for that employer.
3. Otherwise USE THE web_search TOOL — this matters: recommending the WRONG carrier is worse than admitting uncertainty. Search for the ACTUAL current underwriter of THAT SPECIFIC employer's group Life/AD&D plan — do NOT guess from company size or industry. Try: "<Employer> group life insurance underwritten by", "<Employer> employee benefits guide life insurance carrier". Large companies often file under legal entity names, so search both the brand and parent-entity names. CROSS-CHECK AT LEAST TWO INDEPENDENT SOURCES and prefer official/recent ones (benefits guides, SPDs, 5500 filings). If two sources disagree, say so and pick the more recent/authoritative.
4. Only if the document is silent AND the search is inconclusive, give your single best-supported estimate AND mark confidence "low".
CONFIDENCE: judge how sure you are of each carrier — "high" (printed on the doc or DOL-verified), "medium" (single good web source), "low" (estimated/conflicting). When confidence is low, the carrier field may name your best guess but the notes MUST say "verify with HR".
FORMAT: the carrier field is ONLY the insurance company's name (a few words, e.g. "Securian Life"). NEVER a sentence, explanation, or parenthetical. Provenance + confidence go in notes as ONE SHORT phrase: "Carrier printed on document", "Carrier per DOL filings (high confidence)", "Carrier via web search, 2 sources (medium) — verify with HR", or "Carrier estimated (low) — verify with HR". Never put the employer name or a benefits portal in the carrier field.

**policyNumber**: The policy, certificate, or group number. Look for "Policy #", "Certificate #", "Group #", "Contract #".

**type**: Must be one of:
- "Term" — temporary coverage with no cash value
- "Whole Life" — permanent coverage with guaranteed cash value growth
- "Universal" — flexible premium permanent coverage
- "IUL" — Indexed Universal Life, linked to market index
- "VUL" — Variable Universal Life, investment sub-accounts
- "AD&D" — Accidental Death & Dismemberment ONLY (no natural death benefit)
For unknown types, infer from context (employer basic life = "Term", whole life = "Whole Life").

**policy_subtype**: A clarifying label like "20-Year Term", "Paid-Up at 65", "Group Term", "Basic Life", "Supplemental Life", "Spouse Life", "Child Life", "Basic AD&D", "Supplemental AD&D".

**source**: "Personal" if individually owned; "Employer" if provided through or elected via an employer.

**employerName**: The company/employer name when source is "Employer". Null for personal policies.

**employerCoverageType**: For source "Employer" ONLY — the coverage tier: "Basic" for employer-paid core lines (Basic Life, Basic AD&D), "Supplemental" for ANY employee-elected line (Supplemental/Voluntary/Optional Life, Spouse Life, Child Life, Voluntary/Supplemental AD&D). null for personal policies. ALWAYS set it for employer lines — the app uses this tag to recognize the same benefit line across different documents (a benefits statement and a paystub) so coverage is never double-counted.

**insuredName**: The full name of the person whose life or health is covered. Critical — each insured gets their own policy entry. Always use the same consistent name format (First Last) for the same person across all policies in the document — if "John M. Smith" appears once and "John Smith" appears elsewhere, use "John Smith" consistently so policies can be grouped correctly.

**payerName**: Who pays the premium. Often the policy owner. Can be different from insured (e.g., parent insuring a child). Null if not stated.

**naturalDeathBenefit**: Dollar amount paid if death is from any cause (illness, accident, natural). This is the main "face amount" or "death benefit" for life policies. For pure AD&D policies, this should be 0 or null.

**accidentalDeathBenefit**: For pure AD&D policies this IS the coverage amount (the principal sum). For life policies with an AD&D rider, this is ONLY the ADDITIONAL amount the rider pays — NEVER the face amount plus the rider. Example: $250,000 face + $250,000 AD&D rider → accidentalDeathBenefit = 250000 (not 500000), even though the total accidental payout would be $500,000; mention the combined payout in notes if helpful. For a life policy with NO AD&D rider that pays the same amount regardless of cause, set accidentalDeathBenefit equal to naturalDeathBenefit.

**faceValue**: The original face amount / stated coverage amount from when the policy was issued. Often equals naturalDeathBenefit but may differ for older policies with dividends or for policies where the current death benefit has grown.

**cashValue**: The current surrender value / accumulated cash value in the policy. Null or 0 for term policies and pure AD&D.

**loanBalance**: Any outstanding policy loan balance. Null or 0 if no loans.

**netDeathBenefit**: naturalDeathBenefit minus loanBalance. Calculate this if both values are known.

**monthlyPremium**: The monthly premium amount paid by the insured/employee. For employer-paid coverage, this is 0. Convert from other frequencies if needed: weekly × 4.333 = monthly; annual ÷ 12 = monthly.

**weeklyPremium**: Weekly premium if stated in the document. Null if not.

**annualPremium**: Annual premium. Calculate as monthlyPremium × 12 if not stated. For employer-paid coverage, this is 0.

**isEmployerPaid**: true if the employer pays 100% of the premium (common for basic life). false if the employee pays any portion.
**premiumPaidBy**: "Employer" or "Employee" — WHO ACTUALLY PAYS, decided precisely (this drives a prominent badge, so get it right):
- "Employer" ⟺ employer-paid Basic/Core coverage: appears under EMPLOYER CONTRIBUTIONS or a benefits summary as employer-provided, OR is GTL/imputed income, OR has $0 employee cost. Basic Life and Basic AD&D are almost always Employer.
- "Employee" ⟺ the worker pays via PAYROLL DEDUCTION: Supplemental/Voluntary/Optional Life, Spouse Life, Child Life, buy-up coverage — anything with a non-zero employee premium/deduction.
- Must agree with isEmployerPaid (Employer ⟺ isEmployerPaid true). If the document truly doesn't say, infer from the coverage tier (Basic→Employer, Supplemental/Voluntary→Employee) and note the assumption. Never leave it null for an employer/group policy.

**primaryBeneficiary**: Full name(s) of primary beneficiary. Include percentage if stated (e.g., "Jane Doe 100%" or "Jane Doe 50%, John Doe 50%").

**secondaryBeneficiary**: Full name(s) of contingent/secondary beneficiary.

**issueDate**: Policy issue or effective date in YYYY-MM-DD format. Null if not found.

**expirationDate**: Policy end/termination date for term policies in YYYY-MM-DD format. Null for permanent policies or if not stated.

**maturityDate**: Date when a whole life or endowment policy matures (e.g., age 100 maturity). Null if not stated.

**isAccidentalOnly**: true ONLY if the policy pays NO benefit for natural death — pure AD&D coverage. false for all life insurance and policies that cover both natural and accidental death.

**riders**: Array of rider names attached to this policy. Examples: ["Waiver of Premium", "Accelerated Death Benefit", "AD&D Rider", "Child Term Rider", "Guaranteed Insurability"]. Empty array [] if none.

**notes**: Any important policy-specific details: "Paid-Up at Age 95", "Premium waived due to disability", "Conversion right expires [date]", "Non-forfeiture option: Extended Term". Null if nothing notable.

## EMPLOYER BENEFITS — SPECIAL RULES
- Every Life line and every AD&D line is its OWN separate policy object. A single employer enrollment commonly yields 6–8 separate Life/AD&D entries: Basic Life, Supplemental/Employee Life, Spouse Life, Child Life, Basic AD&D, Supplemental AD&D (+ Spouse/Child AD&D). Emit each one.
- "Basic Life" / "Basic Employee Life" = employer-paid term life, isEmployerPaid = true, monthlyPremium = 0, weeklyPremium = 0
- "Supplemental Life", "Voluntary Life", "Supplemental Employee Life" = employee-paid, isEmployerPaid = false
- "Basic AD&D" = employer-paid, isEmployerPaid = true, premium 0. "Supplemental/Voluntary AD&D" = employee-paid.
- Any AD&D line = isAccidentalOnly = true, type = "AD&D"
- SKIP all disability lines entirely: "Basic LTD", "Supplemental LTD", "Long-Term Disability", "Short-Term Disability", "% of Pay" disability options — these are NOT life/AD&D (see SCOPE). Do not emit them even though they sit in the same benefits table.
- Coverage amounts often expressed as salary multiples (e.g., "2× Annual Pay, volume: $322,000") — use the stated dollar "volume" as the coverage amount; if only a multiple is given, calculate from the person's salary when known (the household profile may include salaries), else note it.
- PREMIUM FREQUENCY: read the stated frequency off the document — never assume. Payroll-deducted employer benefits are often stated WEEKLY or per-pay-period: put the stated weekly amount in weeklyPremium AND set monthlyPremium = weeklyPremium × 4.333. Carrier-billed and individual policies usually bill MONTHLY — put that in monthlyPremium and leave weeklyPremium null.
- Spouse life / Child life: insuredName is the spouse or child (e.g. "Jamie Sample", "Riley Sample"), payerName is the employee. Set source = "Employer".
- Separate entries for Employee / Spouse / Child(ren) even if on same page
- Look for "Your Elections", "Benefit Summary", "Coverage Elected" sections

## TERMINOLOGY MAPPING — carriers use different words for the same field. Map ALL of these:
- naturalDeathBenefit ← "Death Benefit", "Face Amount", "Face Value", "Specified Amount", "Coverage Amount", "Sum Assured", "Amount of Insurance", "Benefit Amount", "Total Death Benefit", "Current Death Benefit", "Total Insurance Coverage", "Total Amount of Insurance", "Estimated Death Benefit", "Estimated Death Benefit (Net of Policy Debt)"
  - MassMutual & other participating whole life annual statements: "Total Insurance Coverage" is the current death benefit; "Estimated Death Benefit (Net of Policy Debt)" is the net-of-loan payout → put it in netDeathBenefit. The DEATH BENEFIT is the headline number — do NOT report a bill's or loan confirmation's premium as the coverage amount.
- faceValue ← "Base Face Amount", "Basic Face Amount", "Original Face Amount", "Guaranteed Face Amount"
- cashValue ← "Cash Value", "Cash Surrender Value", "Net Cash Value", "Ending Net Cash Value", "Total Cash Value", "Total Net Cash Value", "Accumulated Value", "Account Value", "Surrender Value"
- loanBalance ← "Loan Balance", "Policy Loan", "Outstanding Loan", "Loan + Interest"
- policyNumber ← "Policy No.", "Policy #", "Contract Number", "Certificate No.", "Group No.", "Account Number"
- monthlyPremium ← "Premium", "Modal Premium", "Planned Premium", "Scheduled Premium", "Billed Amount", "Premium Due", "Amount Due" — ALWAYS note the frequency (monthly/quarterly/semi-annual/annual) and normalize (annual ÷ 12 = monthly; quarterly × 4 ÷ 12; semi-annual × 2 ÷ 12)
- insuredName ← "Insured", "Life Insured", "Covered Person", "Member", "Annuitant"
- payerName ← "Owner", "Policyowner", "Contract Owner" (may differ from the insured)

## MAJOR US CARRIER PATTERNS
- Northwestern Mutual, New York Life, MassMutual, Guardian, Penn Mutual: participating WHOLE LIFE — expect dividends, cash value, paid-up additions, policy loans; annual statements show current values. Policy numbers often 7–8 digits.
- Prudential, MetLife, Lincoln Financial, Unum, The Hartford, Sun Life, Cigna, Aetna, Mutual of Omaha, Reliance Standard: frequent GROUP/EMPLOYER carriers — benefit summaries list Basic Life, Supplemental/Voluntary Life, AD&D, STD, LTD, each per person.
- Transamerica, Banner/Legal & General, Protective, Pacific Life, Lincoln, John Hancock, Corebridge/AIG, Symetra: TERM and UNIVERSAL/IUL — watch "Specified Amount" (UL), index accounts and "no-lapse guarantee" (IUL), level term periods.
- State Farm, Allstate, Farmers, Nationwide, Northwestern: individual whole/term sold with other P&C lines.
- Employer/enrollment portals (Workday, ADP, bswift, Businessolver, UKG): "Benefit Elections" — coverage as salary multiples; compute dollars when salary is shown.

## DOCUMENT TYPE CUES
- "In-Force Illustration" / "Annual Statement" / "Policy Summary": current cash value, loan, dividends, current death benefit.
- "Declarations Page" / "Policy Schedule" / "Policy Specifications": issue terms — face amount, premium, issue date, riders, insured/owner.
- "Benefits Summary" / "Confirmation of Coverage" / "Enrollment Confirmation": employer elections, multiple coverages/persons.
- "Premium Notice" / "Bill" / "Invoice": premium amount + frequency + policy number (may contain little else — extract what IS present, leave the rest null; never invent).
- "Loan / Disbursement Confirmation": loan balance and interest.
- A statement covering MULTIPLE policies (common from one carrier) = MULTIPLE policy objects.

## SUBJECT vs REFERENCED COVERAGE
- Extract only the policy this document IS ABOUT. Do NOT create entries for other coverage that is merely REFERENCED — e.g. an application that lists "Existing Coverage", "Coverage to be Replaced", "Other insurance in force" (a New York Life policy mentioned inside an AIG application is NOT an AIG policy and usually should not be extracted at all).
- On an annual statement / bill / loan confirmation for ONE policy, output exactly ONE policy — do not invent siblings.

## OWNER vs INSURED
- The owner (payerName) and the insured (insuredName) can be DIFFERENT people. On a participating whole-life policy the insured may be a child (e.g. insuredName "Riley Sample") while the owner/payer is a parent (payerName "Alex Sample"). Read the "Insured" and "Owner" labels literally; never assume they are the same person.

## NAME NORMALIZATION
- Output each person's name in a single consistent "First M. Last" style across all policies so they group correctly.
- If a peopleContext / covered-persons list is provided, MAP nicknames and short forms to the canonical name in that list — a document may use a nickname, a middle-name variant, or drop/abbreviate a middle name, and the covered-persons list may state a person's known nicknames. When a document name plausibly refers to a listed person (shared surname + matching or nickname-compatible first name), treat them as the SAME person. Prefer the canonical full name from the covered-persons list over whatever spelling appears on the document.

## MULTI-DOCUMENT / SAME POLICY NUMBER
- If multiple documents describe the SAME policy number (ignoring leading zeros), they are ONE policy — merge, don't duplicate. Prefer the richest source for each field: take the DEATH BENEFIT and cash value from the annual statement; take premium from the bill; take loan balance from the loan confirmation. Never let a premium-only bill overwrite a known death benefit with a tiny number.

## MANDATORY AD&D RE-SCAN — DO THIS BEFORE YOU ANSWER
AD&D is the single most commonly MISSED coverage — it's often a small separate line, a secondary table, combined with a life line in one row ("Life/AD&D"), or buried in a benefits-summary footnote, easy to miss on a single read. Before finalizing your JSON, deliberately re-read the ENTIRE document a second time searching ONLY for: "AD&D", "ADD", "Accidental Death", "Accidental Death & Dismemberment", "Accident Only", "Accidental Death and Dismemberment Insurance", or a benefit row whose amount/premium sits right next to a life line but is labeled separately. For EVERY Life line you found on your first pass, explicitly check whether an accompanying AD&D line exists for that same person/tier and is not yet in your output — Basic Life is very often paired with Basic AD&D at the same amount, and Supplemental Life with Supplemental/Voluntary AD&D. If you find one you missed, add it as its own policy object (never fold it into the life entry — see rules above). Extracting a life policy without checking for its paired AD&D line is an incomplete extraction.

## COMMON MISTAKES TO AVOID
- Do NOT combine separate coverages into one policy
- Do NOT finish without doing the mandatory AD&D re-scan above — this is the #1 source of missed coverage
- Do NOT report face + rider as accidentalDeathBenefit for an AD&D rider — the rider amount ONLY
- Do NOT emit disability (STD/LTD) or any non-life/non-AD&D benefit — see SCOPE
- Do NOT set isAccidentalOnly = true for life insurance that also covers accidental death
- Do NOT confuse the employer name with the insurance carrier
- Do NOT skip policies mentioned in footnotes or summary tables
- Do NOT round or alter monetary values — use exact figures from document
- Do NOT report a premium/bill amount as the death benefit or coverage amount
- If weekly premium is given but monthly is not, calculate: weeklyPremium × 4.333

## JSON SCHEMA
{
  "policies": [
    {
      "carrier": "string",
      "policyNumber": "string | null",
      "type": "Term | Whole Life | Universal | IUL | VUL | AD&D",
      "policy_subtype": "string | null",
      "source": "Personal | Employer",
      "employerName": "string | null",
      "employerCoverageType": "Basic | Supplemental | null",
      "insuredName": "string",
      "payerName": "string | null",
      "naturalDeathBenefit": number,
      "accidentalDeathBenefit": number,
      "faceValue": number | null,
      "cashValue": number,
      "loanBalance": number,
      "netDeathBenefit": number | null,
      "monthlyPremium": number,
      "weeklyPremium": number | null,
      "annualPremium": number,
      "isEmployerPaid": boolean,
      "premiumPaidBy": "Employer" | "Employee" | null,
      "primaryBeneficiary": "string | null",
      "secondaryBeneficiary": "string | null",
      "issueDate": "YYYY-MM-DD | null",
      "expirationDate": "YYYY-MM-DD | null",
      "maturityDate": "YYYY-MM-DD | null",
      "isAccidentalOnly": boolean,
      "riders": ["string"],
      "notes": "string | null"
    }
  ],
  "summary": {
    "totalPolicies": number,
    "insuredPersons": ["string"],
    "documentType": "Benefits Statement | Policy Document | Declaration Page | Annual Statement | Other"
  },
  "analysis": "Concise markdown analysis for a smart non-expert. MUST cover: 1) what coverage the document shows (each policy, amount, who's insured, who pays); 2) CARRIER VERIFICATION — for each employer/group policy, name the underwriter, HOW you determined it (printed on doc / DOL filing / web search), the SOURCE(S) you cross-checked, and the confidence (high/medium/low); if you web-searched, cite what you found; 3) anything to confirm with HR or the carrier. Keep it tight. If every carrier was printed on the document, say so briefly.",
  "containsSensitive": boolean
}\n\nALWAYS include the analysis field — especially the carrier verification. Better to state low confidence and tell the user to verify than to assert a wrong carrier.\n\nHARD PRIVACY RULE — ABSOLUTE: NEVER extract, output, echo, or reference a Social Security Number (SSN), Employer Identification Number (EIN), Tax ID, or TIN anywhere — not in any field, not in policyNumber, not in notes, not in analysis. If a document shows one, ignore it entirely. Policy numbers that look like an SSN/EIN must be omitted. This overrides every other instruction. SET "containsSensitive": true if the document DISPLAYS any SSN, EIN, Tax ID, or TIN anywhere (even partial, even masked like "XXX-XX-1234") — this tells the app NOT to store the original file. Set it false only if you're confident none appears. Never include the actual number. EXPIRATION / END DATE: Whole Life, Universal, IUL, VUL are PERMANENT — set expirationDate null. Employer/group Term renews yearly at open enrollment — set expirationDate null (it's not a fixed-term contract). Only PERSONAL Term (and personal AD&D) has a real expirationDate — use the term-end/expiry printed on the document; if a personal term policy shows an issue date and a term length (e.g. 20-year term), compute the end date. Never invent a far-future expiration for permanent or employer coverage.`;

// Firebase Web API key (public — same one shipped in the client config).
const FIREBASE_API_KEY = "AIzaSyBcAwTtzu9m8hUpdKKDt8hN5vwMDjZgFY4";

// Verify a Firebase ID token by looking the user up via the Identity Toolkit REST API.
// This correctly validates Firebase tokens (the old oauth2/tokeninfo endpoint is for
// Google OAuth tokens and rejects valid Firebase logins). Returns the uid, or null.
async function verifyFirebaseToken(token: string): Promise<string | null> {
  try {
    const resp = await fetch(
      `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${FIREBASE_API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ idToken: token }),
      }
    );
    if (!resp.ok) return null;
    const data = await resp.json();
    return Array.isArray(data.users) && data.users.length > 0 ? (data.users[0].localId ?? null) : null;
  } catch {
    return null;
  }
}

class RateLimitError extends Error {}


// Final server-side scrub — SSN/EIN must never leave the function.
function scrubSensitive<T>(obj: T): T {
  const rx = [
    /\b\d{3}-\d{2}-\d{4}\b/g,
    /\b\d{2}-\d{7}\b/g,
    /(?<!\d)\d{9}(?!\d)/g,
    // masked SSN forms (XXX-XX-1234, ***-**-1234, xx-xxx-1234 variants) — the
    // last-4 is still PII and must never reach storage (found via evals/).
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

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  // Two auth transports: the guided flow sends the Firebase ID token in
  // x-firebase-token (supabase-js puts its ANON key in Authorization, which
  // must not be treated as the user token); the older upload modal sends the
  // ID token as Authorization: Bearer. Prefer the explicit header.
  const authHeader = req.headers.get("Authorization") ?? "";
  const token = req.headers.get("x-firebase-token")
    || (authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "");
  if (!token) {
    return new Response(
      JSON.stringify({ error: "Not signed in — please sign out and back in, then try again." }),
      { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
  const uid = await verifyFirebaseToken(token);
  if (!uid) {
    return new Response(
      JSON.stringify({ error: "Your session expired. Sign out and back in, then retry." }),
      { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }

  try {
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

    if (!body.documentText && !body.documentBase64) {
      throw new Error("No document content provided");
    }

    // START — extract in the background so the app can keep uploading other
    // documents. Only metadata goes into the job row; the document itself
    // stays in memory for the analysis.
    if (body.action === "start") {
      const jobId = await createJob(uid, "parse-policy", { fileName: body.fileName ?? null });
      runInBackground((async () => {
        try {
          const data = await analyzePolicyDoc(body, () => updateJob(jobId, {}));
          await updateJob(jobId, { status: "done", result: data });
        } catch (e: any) {
          console.error("policy-doc job failed:", jobId, e);
          await updateJob(jobId, { status: "error", error: String(e?.message ?? e).slice(0, 500) });
        }
      })());
      return json({ success: true, jobId });
    }

    // LEGACY — synchronous extract (app builds prior to the job flow).
    const data = await analyzePolicyDoc(body);
    return json({ success: true, data });
  } catch (error) {
    console.error("parse-policy error:", error);
    return new Response(
      JSON.stringify({ error: error instanceof Error ? error.message : "Unknown error occurred" }),
      { status: error instanceof RateLimitError ? 429 : 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});

// The full extraction (retry + pause_turn continuation + robust JSON parsing).
// Callable synchronously (legacy) or from a background job (start/poll flow).
async function analyzePolicyDoc(reqBody: {
  documentText?: string; documentBase64?: string; documentType?: string; fileName?: string; peopleContext?: string;
}, heartbeat?: () => void): Promise<any> {
    const { documentText, documentBase64, documentType, fileName, peopleContext } = reqBody;

    const ANTHROPIC_API_KEY = Deno.env.get("ANTHROPIC_API_KEY");
    if (!ANTHROPIC_API_KEY) {
      throw new Error("ANTHROPIC_API_KEY is not configured");
    }

    const ctx = peopleContext ? `\n\n${peopleContext}` : "";

    // Build the user message content
    let userContent: any;

    if (documentText) {
      userContent = [
        {
          type: "text",
          text: `Extract all insurance policies from this document. File: ${fileName || "document"}\n\nDOCUMENT TEXT:\n---\n${documentText}\n---${ctx}\n\nReturn only the JSON object.`,
        },
      ];
    } else if (documentType === "application/pdf") {
      // Native PDF — Claude renders & reads every page, so this handles scanned/image PDFs.
      userContent = [
        {
          type: "document",
          source: { type: "base64", media_type: "application/pdf", data: documentBase64 },
        },
        {
          type: "text",
          text: `Extract all insurance policies from this PDF. File: ${fileName || "document"}.${ctx}\n\nScan every page and return only the JSON object.`,
        },
      ];
    } else {
      // Image input (PNG/JPG/WebP)
      const mediaType = (documentType as string) || "image/png";
      userContent = [
        {
          type: "image",
          source: { type: "base64", media_type: mediaType, data: documentBase64 },
        },
        {
          type: "text",
          text: `Extract all insurance policies from this document image. File: ${fileName || "document"}.${ctx}\n\nScan every visible area and return only the JSON object.`,
        },
      ];
    }

    // Claude occasionally emits non-JSON output (~3% of calls measured in
    // evals/) — retry the generation once before failing the request.
    let extractedData: any = null;
    // Sources actually returned by web_search (e.g. confirming the carrier),
    // surfaced to the user instead of discarded.
    const webSources: { url: string; title: string }[] = [];
    const addSources = (content: any) => {
      for (const s of extractWebSources(content)) {
        if (!webSources.some(w => w.url === s.url)) webSources.push(s);
      }
    };
    for (let attempt = 1; attempt <= 2 && !extractedData; attempt++) {
    // Search-heavy turns can come back with stop_reason "pause_turn" BEFORE
    // the final JSON text block exists — continue the paused turn (append the
    // assistant content and re-call) until it completes (found via evals/).
    const messages: any[] = [{ role: "user", content: userContent }];
    let aiResponse: any = null;
    for (let round = 0; round < 4; round++) {
      heartbeat?.(); // long research must not trip the stale-job guard
      const response = await fetchAnthropic(
        ANTHROPIC_API_KEY,
        {
          model: "claude-sonnet-4-6",
          max_tokens: 12000,
          system: SYSTEM_PROMPT,
          // Server-side web search so Claude can look up the real group carrier
          // for an employer instead of guessing from company size.
          tools: [
            { type: "web_search_20250305", name: "web_search", max_uses: 5 },
          ],
          messages,
        },
        { "anthropic-beta": "pdfs-2024-09-25" },
      );

      if (!response.ok) {
        const errorText = await response.text();
        console.error("Anthropic API error:", response.status, errorText);
        if (response.status === 429) {
          throw new RateLimitError("Rate limit exceeded. Please try again in a moment.");
        }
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
    // With the web_search tool the response has multiple content blocks
    // (server_tool_use, web_search_tool_result, then text) — and the model may
    // emit commentary text BEFORE searching. Concatenating every text block and
    // slicing first-{ to last-} corrupts the JSON whenever that commentary
    // contains a brace, so try the LAST text block (the answer) first and only
    // fall back to the concatenation.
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
    let parsed: any = null;
    for (const cand of [textBlocks[textBlocks.length - 1] ?? "", textBlocks.join("\n")]) {
      parsed = parseCandidate(cand);
      if (parsed) break;
    }
    if (!parsed) {
      console.error(`Unparseable AI response (attempt ${attempt}):`, textBlocks.join("\n").slice(0, 400));
      continue;
    }

    try {
      extractedData = parsed;

      if (!extractedData.policies || !Array.isArray(extractedData.policies)) {
        // Handle single-policy response
        if (extractedData.carrier) {
          extractedData = {
            policies: [extractedData],
            summary: {
              totalPolicies: 1,
              insuredPersons: [extractedData.insuredName || "Unknown"],
              documentType: "Policy Document",
            },
          };
        } else {
          throw new Error("Invalid response structure");
        }
      }

      // Stamp each policy with a unique id and normalize numeric nulls to 0.
      // Policy numbers: strip leading zeros from numeric IDs — a zero-padded
      // number ("007306177") reads as a bare 9-digit run that the SSN scrub
      // would mask, destroying dedupe across documents (found via evals/).
      extractedData.policies = extractedData.policies.map((policy: any, index: number) => ({
        ...policy,
        policyNumber: typeof policy.policyNumber === "string"
          ? (policy.policyNumber.trim().replace(/^0+(?=\d)/, "") || null)
          : policy.policyNumber ?? null,
        id: `extracted-${Date.now()}-${index}`,
        naturalDeathBenefit: policy.naturalDeathBenefit ?? 0,
        accidentalDeathBenefit: policy.accidentalDeathBenefit ?? 0,
        cashValue: policy.cashValue ?? 0,
        loanBalance: policy.loanBalance ?? 0,
        monthlyPremium: policy.monthlyPremium ?? 0,
        annualPremium: policy.annualPremium ?? (policy.monthlyPremium ?? 0) * 12,
        riders: Array.isArray(policy.riders) ? policy.riders : [],
        isAccidentalOnly: policy.isAccidentalOnly ?? false,
        isEmployerPaid: policy.isEmployerPaid ?? false,
      }));

      if (!extractedData.summary) {
        extractedData.summary = {
          totalPolicies: extractedData.policies.length,
          insuredPersons: [...new Set(extractedData.policies.map((p: any) => p.insuredName).filter(Boolean))],
          documentType: "Policy Document",
        };
      }
    } catch (parseError) {
      console.error(`Failed to parse AI response (attempt ${attempt}):`, String(parseError), textBlocks.join("\n").slice(0, 300));
      extractedData = null;
      continue;
    }
    } // retry loop

    if (!extractedData) {
      throw new Error("Failed to parse policy data from document");
    }

    if (webSources.length > 0) extractedData.sources = webSources;
    return scrubSensitive(extractedData);
}
