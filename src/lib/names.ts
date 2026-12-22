// Person-name comparison that sees through middle names/initials, punctuation,
// and case: "James Perez" === "JAMES M. PEREZ". Single tokens match as first
// names (nicknames): "Matt" === "Matt Perez".

export function normalizeName(s: string): string {
  return s.toLowerCase().replace(/[^a-z0-9]/g, "");
}

export function nameTokens(s: string): string[] {
  return s.toLowerCase().replace(/[^a-z\s]/g, " ").split(/\s+/).filter(t => t.length > 1);
}

/**
 * A policy has exactly ONE owner. Extracted documents sometimes emit joint
 * strings ("James & Sarah", "James and Sarah") — keep only the first person.
 */
export function singleOwner(s?: string): string | undefined {
  if (!s) return undefined;
  const first = s.split(/\s*(?:&|,|\band\b)\s*/i)[0]?.trim();
  return first || undefined;
}

export function samePerson(a?: string, b?: string): boolean {
  if (!a || !b) return false;
  if (normalizeName(a) === normalizeName(b)) return true;
  const ta = nameTokens(a), tb = nameTokens(b);
  if (ta.length === 0 || tb.length === 0) return false;
  if (ta.length === 1 || tb.length === 1) return ta[0] === tb[0];
  return ta[0] === tb[0] && ta[ta.length - 1] === tb[tb.length - 1];
}
