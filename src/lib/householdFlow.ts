import { HouseholdPerson } from "@/hooks/useHousehold";

// The per-person questions that actually change the coverage estimate:
// employer (the whole answer) and pay (for salary-multiple plans). Job title is
// asked inline on the employer step for tiered plans. We DON'T ask government
// (derived from the DB), full-time, or union — none feed the coverage figure.
export type FieldKind = "employer" | "payType" | "payAmount";
export const FIELD_ORDER: FieldKind[] = ["employer", "payType", "payAmount"];

/**
 * Who gets asked the employer/pay questions: anyone but a child, once named.
 * Single source of truth so every flow (signup wizard, household modal, guided
 * setup) agrees on which people are "working adults" worth estimating.
 */
export const isWorkingAdult = (p: HouseholdPerson) =>
  p.relation !== "child" && !!p.name.trim();

/** Back-compat alias — the signup wizard historically called this name. */
export const isWizardEligible = isWorkingAdult;

/**
 * Build the flat list of per-person field steps for a set of people, in a stable
 * order (all of person A's questions, then person B's). Spouses/partners get
 * their own employer + pay steps automatically because they pass isWorkingAdult.
 *
 * `needsPay` — when provided, payType/payAmount are only added for people whose
 * employer plan is a salary multiple (or unknown). Flat $ plans skip pay entirely
 * so signup stays: name → employer → done.
 */
export function buildFieldSteps(
  people: HouseholdPerson[],
  needsPay?: Record<string, boolean>,
): Array<{ kind: FieldKind; personId: string }> {
  return people
    .filter(isWorkingAdult)
    .flatMap(p => {
      const askPay = needsPay ? !!needsPay[p.id] : true;
      const kinds: FieldKind[] = askPay ? FIELD_ORDER : ["employer"];
      return kinds.map(kind => ({ kind, personId: p.id }));
    });
}
