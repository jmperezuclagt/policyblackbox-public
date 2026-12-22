import type { HouseholdPerson } from "@/hooks/useHousehold";

/**
 * Build the rich context block sent to the extraction model. It gives Claude:
 *  - canonical names to normalize every insured/owner to (kills duplicate people)
 *  - each person's employer, so the correct GROUP CARRIER can be inferred
 *  - marriage/parent relationships, so "Spouse Life" / "Child Life" lines map to the right person
 */
export function buildPeopleContext(people: HouseholdPerson[]): string {
  const named = people.filter(p => p.name?.trim());
  if (named.length === 0) return "";

  const self = named.find(p => p.relation === "self");
  const selfName = self?.name?.trim();

  const lines = named.map(p => {
    const bits: string[] = [`- ${p.name.trim()}`];
    if (p.relation === "self") bits.push("— the account holder (self)");
    else if (p.relation === "spouse") bits.push(selfName ? `— spouse of ${selfName}` : "— spouse of the account holder");
    else if (p.relation === "child") bits.push(selfName ? `— child of ${selfName}` : "— child of the account holder");
    if (p.nicknames?.trim()) bits.push(`; also called ${p.nicknames.trim()}`);
    if (p.employer?.trim()) bits.push(`; employer: ${p.employer.trim()}`);
    if (p.title?.trim()) bits.push(`; job title: ${p.title.trim()}`);
    if (p.salary?.trim()) bits.push(`; annual BASE salary: ${p.salary.trim()}`);
    if (p.payType === "hourly" && p.hourlyRate?.trim()) bits.push(`; paid HOURLY at $${p.hourlyRate.trim()}/hr × ${p.hoursPerWeek?.trim() || "40"} hrs/wk (annual salary above is annualized from this — plans for hourly workers often use flat amounts or 1× annualized pay)`);
    if (p.bonusPct?.trim()) bits.push(`; target bonus: ${p.bonusPct.trim()}% of base`);
    if (p.age?.trim()) bits.push(`; age ${p.age.trim()}`);
    return bits.join(" ");
  });

  return `\n\nHOUSEHOLD PROFILE (authoritative — use to normalize names, infer group carriers, and map dependent coverage):
${lines.join("\n")}

HOW TO USE THIS PROFILE:
- NAME NORMALIZATION: map every insured name and owner name on the documents to EXACTLY ONE canonical name above when they clearly refer to the same person (match nicknames, middle initials, and case). Output the canonical name.
- CARRIER INFERENCE: for an employer benefits / enrollment document, the Life and AD&D lines are underwritten by that employer's GROUP carrier. Use the person's employer above to infer the most likely carrier when it is not printed, and add the "verify with HR" note.
- DEPENDENT MAPPING: on an employee's enrollment, a "Spouse Life" / "Spouse AD&D" line insures that employee's SPOUSE (insuredName = the spouse's canonical name, payerName = the employee). A "Child Life" / "Child AD&D" line insures their CHILD. Use the relationships above to fill the correct insuredName.
- ANCHOR COVERAGE TO SALARY: employer group life is almost always defined as a MULTIPLE OF PAY, not a flat dollar amount. Basic Life is commonly 1× base salary (some plans a flat $25k–$50k); Supplemental/Voluntary Life is typically elected in 1×–5× base salary increments; spouse/child life are usually flat amounts. When a coverage or disability line is stated as a multiple or percent of pay ("2× Annual Pay", "1× Salary", "60% of salary") and no dollar figure is printed, COMPUTE the amount from that person's BASE salary above (round to the plan's increment) and show the math in notes. If the plan defines covered "earnings" as base + bonus (common for senior/commissioned roles), use base + (base × bonus%) from the profile and say so. If salary is unknown, state the multiple and that the dollar amount can't be sized until salary is provided.`;
}
