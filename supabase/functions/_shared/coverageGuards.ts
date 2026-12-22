// Deterministic sanity guards applied to AI-ESTIMATED policies (never to
// document-extracted ones — a real document is allowed to state whatever it
// states). Estimation math for life and AD&D runs independently (different
// rate tables / formulas), so it's possible for an estimate to accidentally
// produce Basic AD&D > Basic Life even though real-world group plans almost
// never work that way — Basic AD&D typically equals Basic Life unless a
// document explicitly says otherwise. Supplemental/Voluntary AD&D is exempt:
// employees can and do elect AD&D far above their basic life amount.

export function clampBasicAddToLife<T extends {
  insuredName?: string; employerCoverageType?: string; type?: string;
  isAccidentalOnly?: boolean; naturalDeathBenefit?: number; accidentalDeathBenefit?: number;
  notes?: string;
}>(policies: T[]): T[] {
  const lifeByPerson = new Map<string, number>();
  for (const p of policies) {
    if (p.employerCoverageType === "Basic" && p.type !== "AD&D" && !p.isAccidentalOnly) {
      const key = (p.insuredName || "").toLowerCase().trim();
      const life = p.naturalDeathBenefit || 0;
      if (key && life > 0) lifeByPerson.set(key, Math.max(lifeByPerson.get(key) ?? 0, life));
    }
  }
  for (const p of policies) {
    const isBasicAdd = p.employerCoverageType === "Basic" && (p.type === "AD&D" || p.isAccidentalOnly);
    if (!isBasicAdd) continue;
    const key = (p.insuredName || "").toLowerCase().trim();
    const lifeAmt = lifeByPerson.get(key);
    if (lifeAmt && (p.accidentalDeathBenefit || 0) > lifeAmt) {
      p.accidentalDeathBenefit = lifeAmt;
      p.notes = `${p.notes || ""} (Basic AD&D capped to match Basic Life — Basic AD&D typically equals Basic Life unless a document states otherwise.)`.trim();
    }
  }
  return policies;
}
