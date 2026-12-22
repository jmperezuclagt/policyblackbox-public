import jsPDF from "jspdf";
import type { Policy } from "@/lib/mockData";
import type { HouseholdPerson } from "@/hooks/useHousehold";
import { PDF_COLORS, brandHeader, brandFooters, exportPdf } from "@/lib/pdfBrand";

const fmtMoney = (n?: number) =>
  n && n > 0 ? `$${Math.round(n).toLocaleString()}` : "—";

// Build the portfolio PDF and return its base64 (no data: prefix) — used to
// email a copy to a designated executor.
export async function buildPortfolioPdfBase64(policies: Policy[], household: HouseholdPerson[]): Promise<string> {
  const doc = renderPortfolioDoc(policies, household);
  return doc.output("datauristring").split(",")[1];
}

/**
 * Family Insurance Portfolio report — the document a spouse or estate
 * attorney needs: every policy grouped by insured person, with carrier,
 * policy number, benefit, premium, and beneficiaries, plus totals.
 */
export async function exportPortfolioPdf(policies: Policy[], household: HouseholdPerson[]): Promise<void> {
  const doc = renderPortfolioDoc(policies, household);
  await exportPdf(doc, `PolicyBlackbox-Portfolio-${new Date().toISOString().slice(0, 10)}.pdf`);
}

function renderPortfolioDoc(policies: Policy[], household: HouseholdPerson[]): jsPDF {
  const doc = new jsPDF({ unit: "mm", format: "letter" });
  const pageWidth = doc.internal.pageSize.getWidth();
  const pageHeight = doc.internal.pageSize.getHeight();
  const margin = 14;
  const bottomLimit = pageHeight - 18;

  let y = brandHeader(
    doc,
    "Family Insurance Portfolio",
    `Generated ${new Date().toLocaleDateString("en-US", { year: "numeric", month: "long", day: "numeric" })} · ${policies.length} ${policies.length === 1 ? "policy" : "policies"}`,
  );

  const ensureRoom = (needed: number) => {
    if (y + needed > bottomLimit) {
      doc.addPage();
      y = 16;
    }
  };

  // ── Summary band ─────────────────────────────────────────────────────────
  const active = policies.filter(p => p.status !== "Lapsed");
  const totalCoverage = active.reduce((s, p) => s + (p.deathBenefit || 0), 0);
  const totalAnnual = active.reduce((s, p) => s + (p.annualPremium || (p.monthlyPremium || 0) * 12), 0);
  const netCash = active.reduce((s, p) => s + (p.cashValue || 0) - (p.loanBalance || 0), 0);

  const cells: [string, string][] = [
    ["Total Coverage", fmtMoney(totalCoverage)],
    ["Annual Premiums", fmtMoney(totalAnnual)],
    ["Net Cash Value", fmtMoney(netCash)],
  ];
  const cellW = (pageWidth - margin * 2 - 8) / 3;
  cells.forEach(([label, value], i) => {
    const x = margin + i * (cellW + 4);
    doc.setFillColor(246, 246, 246);
    doc.roundedRect(x, y, cellW, 18, 2, 2, "F");
    doc.setFontSize(8);
    doc.setTextColor(...PDF_COLORS.muted);
    doc.text(label.toUpperCase(), x + 4, y + 6);
    doc.setFontSize(13);
    doc.setFont("helvetica", "bold");
    doc.setTextColor(...PDF_COLORS.text);
    doc.text(value, x + 4, y + 14);
    doc.setFont("helvetica", "normal");
  });
  y += 26;

  // ── Policies grouped by insured person ───────────────────────────────────
  const order = household.map(h => h.name).filter(Boolean);
  const groups = new Map<string, Policy[]>();
  for (const p of policies) {
    const key = p.insuredName || "Unassigned";
    groups.set(key, [...(groups.get(key) ?? []), p]);
  }
  const sortedNames = [...groups.keys()].sort((a, b) => {
    const ia = order.findIndex(n => n.toLowerCase() === a.toLowerCase());
    const ib = order.findIndex(n => n.toLowerCase() === b.toLowerCase());
    return (ia === -1 ? 99 : ia) - (ib === -1 ? 99 : ib);
  });

  // Within a person, policies bucket by where the coverage comes from:
  // personal policies first, then workplace coverage split basic/supplemental.
  const bucketOf = (p: Policy): string => {
    if (p.source !== "Employer") return "Personal Coverage";
    if (p.employerCoverageType === "Basic") return "Workplace — Basic (employer-paid)";
    if (p.employerCoverageType === "Supplemental") return "Workplace — Supplemental (employee-paid)";
    return "Workplace Coverage";
  };
  const BUCKET_ORDER = [
    "Personal Coverage",
    "Workplace — Basic (employer-paid)",
    "Workplace — Supplemental (employee-paid)",
    "Workplace Coverage",
  ];

  for (const name of sortedNames) {
    const list = groups.get(name)!;
    ensureRoom(14);
    doc.setFontSize(12);
    doc.setFont("helvetica", "bold");
    doc.setTextColor(...PDF_COLORS.orange);
    doc.text(name, margin, y);
    doc.setFont("helvetica", "normal");
    doc.setFontSize(9);
    doc.setTextColor(...PDF_COLORS.muted);
    const personCoverage = list.reduce((s, p) => s + (p.deathBenefit || 0), 0);
    doc.text(`${list.length} ${list.length === 1 ? "policy" : "policies"} · ${fmtMoney(personCoverage)} coverage`, pageWidth - margin, y, { align: "right" });
    y += 3;
    doc.setDrawColor(...PDF_COLORS.light);
    doc.line(margin, y, pageWidth - margin, y);
    y += 5;

    const buckets = new Map<string, Policy[]>();
    for (const p of list) buckets.set(bucketOf(p), [...(buckets.get(bucketOf(p)) ?? []), p]);
    const orderedBuckets = BUCKET_ORDER.filter(b => buckets.has(b));

    for (const bucket of orderedBuckets) {
    const inBucket = buckets.get(bucket)!;
    ensureRoom(10);
    doc.setFontSize(9);
    doc.setFont("helvetica", "bold");
    doc.setTextColor(...PDF_COLORS.muted);
    const bucketTotal = inBucket.reduce((s, p) => s + (p.deathBenefit || 0), 0);
    doc.text(bucket.toUpperCase(), margin, y);
    doc.setFont("helvetica", "normal");
    doc.text(fmtMoney(bucketTotal), pageWidth - margin, y, { align: "right" });
    y += 5;

    for (const p of inBucket) {
      ensureRoom(24);
      doc.setFontSize(10.5);
      doc.setFont("helvetica", "bold");
      doc.setTextColor(...PDF_COLORS.text);
      const title = `${p.carrier}${p.type ? ` — ${p.type}` : ""}${p.source === "Employer" && p.employerName ? ` (via ${p.employerName})` : p.source === "Employer" ? " (Employer)" : ""}`;
      doc.text(title, margin, y);
      doc.setFontSize(10.5);
      doc.text(fmtMoney(p.deathBenefit), pageWidth - margin, y, { align: "right" });
      y += 5;

      doc.setFont("helvetica", "normal");
      doc.setFontSize(8.5);
      doc.setTextColor(...PDF_COLORS.muted);
      const details: string[] = [];
      if (p.policyNumber) details.push(`Policy #${p.policyNumber}`);
      if (p.status) details.push(p.status);
      const premium = p.monthlyPremium
        ? `${fmtMoney(p.monthlyPremium)}/mo`
        : p.annualPremium
        ? `${fmtMoney(p.annualPremium)}/yr`
        : null;
      if (premium) details.push(`Premium ${premium}`);
      if (p.cashValue) details.push(`Cash value ${fmtMoney(p.cashValue)}`);
      if (p.loanBalance) details.push(`Loan ${fmtMoney(p.loanBalance)}`);
      if (details.length) { doc.text(details.join("   ·   "), margin, y); y += 4; }
      const bene: string[] = [];
      if (p.primaryBeneficiary) bene.push(`Beneficiary: ${p.primaryBeneficiary}`);
      if (p.secondaryBeneficiary) bene.push(`Contingent: ${p.secondaryBeneficiary}`);
      if (bene.length) { doc.text(bene.join("   ·   "), margin, y); y += 4; }
      y += 3;
    }
    y += 2;
    }
    y += 4;
  }

  brandFooters(doc);
  return doc;
}
