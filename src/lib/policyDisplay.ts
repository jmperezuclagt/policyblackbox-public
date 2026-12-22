import type { Policy } from "@/lib/mockData";

const PERMANENT_TYPES = ["Whole Life", "Whole", "Universal", "IUL", "VUL"];

function fmtDate(d?: string): string | null {
  if (!d) return null;
  const dt = new Date(d);
  if (isNaN(dt.getTime())) return null;
  return dt.toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" });
}

/**
 * How a policy's term/end should read on a card:
 *  - Employer group coverage renews yearly at open enrollment (no fixed end).
 *  - Permanent (whole/universal) coverage never expires.
 *  - Personal term coverage has a real end date — flagged if it's missing.
 */
export function policyEndLabel(p: Policy): { label: string; value: string; warn?: boolean } | null {
  const isADD = p.isAccidentalOnly || p.type === "AD&D";

  if (p.source === "Employer") {
    return { label: "Renews", value: "Annually at open enrollment" };
  }

  if (PERMANENT_TYPES.includes(p.type)) {
    // Permanent policies don't expire; if a bogus date was extracted, ignore it.
    return { label: "Coverage", value: "Permanent — no expiration" };
  }

  // Personal term (or AD&D) — a real end date matters.
  if (p.type === "Term" || isADD) {
    const d = fmtDate(p.expirationDate);
    return d
      ? { label: "Expires", value: d }
      : { label: "Term end", value: "Add an end date", warn: true };
  }

  const d = fmtDate(p.expirationDate);
  return d ? { label: "Expires", value: d } : null;
}
