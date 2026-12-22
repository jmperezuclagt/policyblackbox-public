import { useCallback, useEffect, useRef, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { AlertCircle, ArrowLeft, Briefcase, Check, ChevronDown, Loader2, RefreshCw, ShieldCheck, Sparkles, User } from "lucide-react";
import { auth, db } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import { doc, getDoc, setDoc, serverTimestamp } from "firebase/firestore";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { Reveal } from "@/components/Reveal";
import { AnimatedCurrency } from "@/components/AnimatedCurrency";
import { buildPeopleContext } from "@/lib/peopleContext";
import { invokePlaid } from "@/lib/plaidApi";
import { Markdown } from "@/components/Markdown";
import { Policy, formatCurrency } from "@/lib/mockData";
import { samePerson } from "@/lib/names";
import { cn } from "@/lib/utils";
import { useToast } from "@/hooks/use-toast";
import { groupKeyFor } from "@/components/dashboard/PolicyGroupedByInsured";

// Deterministic (no-AI) breakdown — the same categorization the Policies page
// uses (groupKeyFor/CATEGORY_ORDER), so "why do the totals add up this way"
// is always answerable without waiting on or trusting a model. Life and AD&D
// are summed separately (different payout triggers).
function sumByLifeAndAdd(policies: Policy[]) {
  let life = 0, add = 0;
  for (const p of policies) {
    if (p.type === "AD&D") add += p.accidentalDeathBenefit ?? 0;
    else life += p.naturalDeathBenefit ?? p.deathBenefit ?? 0;
  }
  return { life, add };
}

// Where a policy's numbers came from — set by the guided flow (see notes
// prefixes in GuidedSetup.tsx). "confirmed" covers documents, bank matches,
// and manual entry alike (anything that isn't a still-open estimate).
type Provenance = "estimateResearch" | "estimatePaystub" | "merged" | "confirmed" | "additional";

function provenanceOf(p: Policy): Exclude<Provenance, "additional"> {
  const n = p.notes || "";
  if (/^CONFIRMED — replaced an earlier estimate/i.test(n)) return "merged";
  if (/ESTIMATED from employer plan research/i.test(n)) return "estimateResearch";
  if (/ESTIMATED from paystub/i.test(n)) return "estimatePaystub";
  return "confirmed";
}

// A "confirmed" policy is reclassified as "additional" when documents turned
// up coverage the Step 1 estimate never anticipated for this person — e.g. a
// supplemental election, a spouse/child policy, or a personal policy. Step 1
// deliberately never guesses elected coverage, so these are pure upside the
// estimate couldn't have found; calling them out (instead of lumping them in
// with plain "Confirmed") is how the final picture visibly factors in
// whatever documents added beyond the starting estimate.
function classifyProvenance(p: Policy, siblings: Policy[]): Provenance {
  const base = provenanceOf(p);
  if (base !== "confirmed") return base;
  const tier = groupKeyFor(p, "tier");
  const isAdd = p.type === "AD&D";
  const hasEstimateSibling = siblings.some(s =>
    s !== p &&
    (provenanceOf(s) === "estimateResearch" || provenanceOf(s) === "estimatePaystub" || provenanceOf(s) === "merged") &&
    groupKeyFor(s, "tier") === tier &&
    (s.type === "AD&D") === isAdd
  );
  return hasEstimateSibling ? "confirmed" : "additional";
}

const PROVENANCE_LABEL: Record<Provenance, string> = {
  estimateResearch: "Estimated (Step 1)",
  estimatePaystub: "Estimated (paystub)",
  merged: "Confirmed — merged 2 sources",
  confirmed: "Confirmed",
  additional: "Additional — found in documents",
};
const PROVENANCE_CLASS: Record<Provenance, string> = {
  estimateResearch: "border-warning/40 text-warning bg-warning/5",
  estimatePaystub: "border-warning/40 text-warning bg-warning/5",
  merged: "border-primary/40 text-primary bg-primary/5",
  confirmed: "border-accent/40 text-accent bg-accent/5",
  additional: "border-sky-500/40 text-sky-500 bg-sky-500/5",
};

interface PersonRow { name: string; policies: Policy[]; life: number; add: number; owners: string[] }

function personBreakdown(policies: Policy[], canonicalNames: string[]): PersonRow[] {
  const buckets: Record<string, Policy[]> = {};
  const order: string[] = [];
  for (const p of policies) {
    const raw = (p.insuredName || "").trim();
    if (!raw) continue;
    let display = canonicalNames.find(n => samePerson(n, raw)) ?? order.find(d => samePerson(d, raw));
    if (!display) { display = raw; order.push(display); }
    (buckets[display] ??= []).push(p);
  }
  return order.map(name => {
    const pols = buckets[name];
    const owners = [...new Set(pols.map(p => p.payerName?.trim()).filter((o): o is string => !!o && !samePerson(o, name)))];
    return { name, policies: pols, owners, ...sumByLifeAndAdd(pols) };
  });
}

// One policy's category chip: Basic/Supplemental/Personal + Life/AD&D.
function policyLabel(p: Policy): string {
  const tier = groupKeyFor(p, "tier"); // "Basic (employer-paid)" | "Supplemental (you pay)" | "Personal"
  const kind = p.type === "AD&D" ? "AD&D" : "Life";
  const short = tier.startsWith("Basic") ? "Basic" : tier.startsWith("Supplemental") ? "Supplemental" : "Personal";
  return `${short} ${kind}`;
}

// The payoff page of guided setup: one aggregated, reconciled reading of
// everything gathered — employer research, paystubs/W-2s, policy documents,
// bank findings. The user reviews it, then picks/merges on the portfolio
// screens (which carry the existing merge tooling).

interface FinalAnalysis {
  status: "running" | "done" | "error";
  analysis?: string;
  flags?: string[];
  error?: string;
  jobId?: string;
  // What the reconciliation pass corrected on THIS run, in plain language —
  // persisted (not just a toast) so it's still visible next time you look,
  // not just for the few seconds after it happens.
  recalibrations?: string[];
}

// Corrects EXISTING saved policies before analysis — "Re-run" must fix real
// data, not just re-narrate over stale numbers. Three things it repairs, all
// carried over from before matching guardrails existed:
//  1. An estimate left coexisting with a confirmed/merged policy for the same
//     person+tier+kind (should have been replaced, wasn't, so it's double-
//     counted) — the estimate is deleted, the confirmed number stands alone.
//  2. TWO confirmed/merged entries for the same person+carrier+amount+kind —
//     the exact same real policy extracted twice (uploaded the same document
//     twice, or a paystub and a benefits letter tagged it under different
//     tier labels so the original tier-based dedupe missed it). Keeps the
//     richer record (more populated fields), deletes the other.
//  3. An ESTIMATED Basic AD&D figure exceeding that person's Basic Life
//     amount (independent rate-table math can drift) — clamped down to match.
// Never touches document-extracted "Personal" data on anything but true
// duplicates, and always resolves toward the LOWER total — worst case is
// underestimating, never over.
async function reconcilePortfolio(
  policies: Policy[],
  canonicalNames: string[],
  updatePolicy: (id: string, updates: Partial<Policy>) => Promise<void>,
  removePolicies: (ids: string[]) => Promise<void>,
): Promise<{ policies: Policy[]; removed: number; clamped: number; notes: string[] }> {
  // Firestore writes fire below, but the corrected array returned here is
  // computed in-memory so the analysis that follows never depends on React
  // state having caught up with those writes yet. `notes` is a human-readable
  // log of every correction — this is what the page shows persistently, since
  // a toast disappears and isn't reviewable later.
  let removed = 0, clamped = 0;
  const notes: string[] = [];
  const toRemove: string[] = [];
  const canon = (p: Policy) => {
    const raw = (p.insuredName || "").trim();
    return raw ? (canonicalNames.find(n => samePerson(n, raw)) || raw).toLowerCase() : "";
  };
  const groups = new Map<string, Policy[]>(); // key: person|tier|kind
  for (const p of policies) {
    const name = canon(p);
    if (!name) continue;
    const tier = groupKeyFor(p, "tier");
    const kind = p.type === "AD&D" ? "add" : "life";
    const key = `${name}|${tier}|${kind}`;
    (groups.get(key) ?? groups.set(key, []).get(key)!).push(p);
  }
  for (const group of groups.values()) {
    if (group.length < 2) continue;
    const estimates = group.filter(p => provenanceOf(p) === "estimateResearch" || provenanceOf(p) === "estimatePaystub");
    const confirmed = group.filter(p => provenanceOf(p) === "confirmed" || provenanceOf(p) === "merged");
    // A confirmed/merged entry supersedes any lingering estimate for the
    // exact same person+tier+kind — that estimate should have been replaced.
    if (confirmed.length > 0) {
      for (const est of estimates) {
        toRemove.push(est.id);
        const amt = est.type === "AD&D" ? est.accidentalDeathBenefit : (est.naturalDeathBenefit ?? est.deathBenefit);
        notes.push(`Removed a leftover estimate for ${est.insuredName || "someone"} (${policyLabel(est)}, ${formatCurrency(amt || 0)}) — a confirmed figure from your documents already covers this.`);
      }
    }
  }

  // Duplicate REAL data: same person, same carrier, same kind, same dollar
  // amount — grouped WITHOUT tier (tier labels can differ across documents
  // for the exact same benefit line, which is exactly what let this slip
  // past the tier-keyed pass above).
  const dupeGroups = new Map<string, Policy[]>();
  for (const p of policies) {
    if (toRemove.includes(p.id)) continue;
    const prov = provenanceOf(p);
    if (prov !== "confirmed" && prov !== "merged") continue;
    const name = canon(p);
    if (!name) continue;
    const kind = p.type === "AD&D" ? "add" : "life";
    const amount = kind === "add" ? (p.accidentalDeathBenefit ?? 0) : (p.naturalDeathBenefit ?? p.deathBenefit ?? 0);
    if (amount <= 0) continue;
    const carrier = (p.carrier || "").trim().toLowerCase();
    const key = `${name}|${carrier}|${kind}|${amount}`;
    (dupeGroups.get(key) ?? dupeGroups.set(key, []).get(key)!).push(p);
  }
  const richness = (p: Policy) => Object.values(p).filter(v => v !== null && v !== undefined && v !== "" && v !== 0).length;
  for (const group of dupeGroups.values()) {
    if (group.length < 2) continue;
    const sorted = [...group].sort((a, b) => richness(b) - richness(a));
    for (const extra of sorted.slice(1)) {
      toRemove.push(extra.id);
      const amt = extra.type === "AD&D" ? extra.accidentalDeathBenefit : (extra.naturalDeathBenefit ?? extra.deathBenefit);
      notes.push(`Merged a duplicate: ${extra.insuredName || "someone"}'s ${extra.carrier || "carrier"} ${policyLabel(extra)} (${formatCurrency(amt || 0)}) was on file twice — kept one copy.`);
    }
  }

  if (toRemove.length > 0) {
    await removePolicies(toRemove);
    removed = toRemove.length;
  }

  // Corrected in place so the RETURNED array reflects every fix immediately —
  // callers never have to wait for React state to catch up with the writes.
  const survivors = policies.filter(p => !toRemove.includes(p.id));
  const lifeByPerson = new Map<string, number>();
  for (const p of survivors) {
    if (groupKeyFor(p, "tier").startsWith("Basic") && p.type !== "AD&D" && !p.isAccidentalOnly) {
      const raw = (p.insuredName || "").trim();
      if (!raw) continue;
      const name = (canonicalNames.find(n => samePerson(n, raw)) || raw).toLowerCase();
      const life = p.naturalDeathBenefit ?? p.deathBenefit ?? 0;
      if (life > 0) lifeByPerson.set(name, Math.max(lifeByPerson.get(name) ?? 0, life));
    }
  }
  const clampWrites: Promise<void>[] = [];
  for (const p of survivors) {
    const prov = provenanceOf(p);
    const isEstimate = prov === "estimateResearch" || prov === "estimatePaystub";
    const isBasicAdd = groupKeyFor(p, "tier").startsWith("Basic") && (p.type === "AD&D" || p.isAccidentalOnly);
    if (!isEstimate || !isBasicAdd) continue;
    const raw = (p.insuredName || "").trim();
    const name = (canonicalNames.find(n => samePerson(n, raw)) || raw).toLowerCase();
    const lifeAmt = lifeByPerson.get(name);
    if (lifeAmt && (p.accidentalDeathBenefit ?? 0) > lifeAmt) {
      const before = p.accidentalDeathBenefit ?? 0;
      p.accidentalDeathBenefit = lifeAmt;
      p.notes = `${p.notes || ""} (Corrected on full-picture review: Basic AD&D can't exceed Basic Life without a document confirming it — capped to match.)`.trim();
      clampWrites.push(updatePolicy(p.id, { accidentalDeathBenefit: p.accidentalDeathBenefit, notes: p.notes }));
      notes.push(`Capped ${p.insuredName || "someone"}'s Basic AD&D from ${formatCurrency(before)} to ${formatCurrency(lifeAmt)} — Basic AD&D can't exceed Basic Life without a document confirming it.`);
      clamped++;
    }
  }
  await Promise.all(clampWrites);
  return { policies: survivors, removed, clamped, notes };
}

export default function FullPicture() {
  const navigate = useNavigate();
  const location = useLocation();
  const { policies, isLoading: policiesLoading, updatePolicy, removePolicies } = usePolicies();
  const { household } = useHousehold();
  const { toast } = useToast();
  const [uid, setUid] = useState<string | null>(null);
  const [state, setState] = useState<FinalAnalysis | null>(null);
  const [booted, setBooted] = useState(false);
  const pollingFor = useRef<string | null>(null);

  useEffect(() => onAuthStateChanged(auth, u => setUid(u?.uid ?? null)), []);

  const persist = useCallback((fa: FinalAnalysis) => {
    if (!uid) return;
    setDoc(doc(db, "users", uid, "profile", "guidedSetup"),
      { finalAnalysis: JSON.parse(JSON.stringify(fa)), updatedAt: serverTimestamp() }, { merge: true },
    ).catch(() => { /* non-fatal */ });
  }, [uid]);

  const apply = useCallback((fa: FinalAnalysis) => {
    setState(fa);
    persist(fa);
  }, [persist]);

  const poll = useCallback(async (jobId: string, recalibrations?: string[]) => {
    if (pollingFor.current === jobId) return;
    pollingFor.current = jobId;
    try {
      for (let i = 0; i < 45; i++) {
        await new Promise(r => setTimeout(r, 4000));
        const { data: p } = await invokePlaid("estimate-benefits", { action: "poll", jobId });
        if (p?.status === "done") {
          apply({ status: "done", analysis: p.data?.analysis ?? "", flags: p.data?.flags ?? [], jobId, recalibrations });
          return;
        }
        if (p?.status === "error") throw new Error(p.error || "Analysis failed");
      }
      throw new Error("Timed out");
    } catch (e) {
      apply({ status: "error", error: e instanceof Error ? e.message : "Analysis failed", jobId, recalibrations });
    } finally {
      pollingFor.current = null;
    }
  }, [apply]);

  const run = useCallback(async () => {
    if (policies.length === 0) return;
    setState({ status: "running" });
    try {
      // Fix the ACTUAL saved data first — not just the narrative — so a
      // Re-run after these guardrails shipped repairs portfolios built
      // before they existed, not just future ones.
      const canonicalNames = household.people.map(h => h.name);
      const { policies: corrected, removed, clamped, notes: recalNotes } = await reconcilePortfolio(policies, canonicalNames, updatePolicy, removePolicies);
      if (removed > 0 || clamped > 0) {
        toast({
          title: "Corrected some numbers",
          description: "See 'What we recalibrated' below for the details.",
        });
      }
      const portfolio = corrected.map(p => ({
        carrier: p.carrier, type: p.type, source: p.source,
        employerName: p.employerName ?? null, employerCoverageType: p.employerCoverageType ?? null,
        insuredName: p.insuredName ?? null, payerName: p.payerName ?? null,
        naturalDeathBenefit: p.naturalDeathBenefit ?? p.deathBenefit ?? 0,
        accidentalDeathBenefit: p.accidentalDeathBenefit ?? 0,
        monthlyPremium: p.monthlyPremium ?? 0, annualPremium: p.annualPremium ?? 0,
        premiumPaidBy: p.premiumPaidBy ?? null, primaryBeneficiary: p.primaryBeneficiary ?? null,
        notes: (p.notes || "").slice(0, 200),
      }));
      const { data: res, error } = await invokePlaid("estimate-benefits", {
        action: "synthesize", portfolio, peopleContext: buildPeopleContext(household.people),
      });
      if (error || !res?.success || !res?.jobId) throw new Error(error?.message || res?.error || "Couldn't start");
      apply({ status: "running", jobId: res.jobId, recalibrations: recalNotes });
      poll(res.jobId, recalNotes);
    } catch (e) {
      apply({ status: "error", error: e instanceof Error ? e.message : "Couldn't start the analysis" });
    }
  }, [apply, household.people, policies, poll, updatePolicy, removePolicies, toast]);

  // Boot: router state (just launched from the checklist) → saved doc.
  // NEVER auto-runs — analysis only happens from an explicit tap.
  useEffect(() => {
    if (!uid || booted || policiesLoading) return;
    setBooted(true);
    const fromNav = (location.state as any)?.jobId as string | undefined;
    if (fromNav) {
      setState({ status: "running", jobId: fromNav });
      poll(fromNav);
      return;
    }
    (async () => {
      try {
        const snap = await getDoc(doc(db, "users", uid, "profile", "guidedSetup"));
        const saved = snap.exists() ? (snap.data() as any).finalAnalysis as FinalAnalysis | undefined : undefined;
        if (saved?.status === "done" || saved?.status === "error") { setState(saved); return; }
        if (saved?.status === "running" && saved.jobId) { setState(saved); poll(saved.jobId); return; }
      } catch { /* show the run prompt */ }
      // No saved analysis: show the explicit run prompt (state stays null).
    })();
  }, [uid, booted, policiesLoading, location.state, poll]);

  return (
    <div className="min-h-screen bg-background">
      <div className="max-w-2xl mx-auto px-4 pb-10 space-y-5" style={{ paddingTop: "max(2rem, calc(env(safe-area-inset-top) + 0.75rem))" }}>
        <div className="flex items-center justify-between">
          <button
            onClick={() => navigate("/guided-setup")}
            className="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-foreground transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            Checklist
          </button>
          <Button
            size="sm"
            variant="ghost"
            className="text-muted-foreground"
            disabled={state?.status === "running" || policies.length === 0}
            onClick={run}
          >
            <RefreshCw className="w-3.5 h-3.5 mr-1.5" />Re-run
          </Button>
        </div>

        <div>
          <h1 className="font-display text-2xl font-bold">Your full picture</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Everything combined — employer research, documents, and bank findings, reconciled into one reading.
          </p>
        </div>

        {!state && !policiesLoading && policies.length > 0 && (
          <div className="rounded-2xl border border-border p-6 text-center space-y-3">
            <Sparkles className="w-7 h-7 text-primary mx-auto" />
            <p className="text-sm text-muted-foreground max-w-sm mx-auto">
              Ready when you are — one pass cross-checks your {policies.length}{" "}
              {policies.length === 1 ? "policy" : "policies"} against your household and reconciles
              estimates with documents.
            </p>
            <Button variant="gold" onClick={run}>
              <Sparkles className="w-4 h-4 mr-2" />Run the analysis
            </Button>
          </div>
        )}

        {state?.status === "running" && (
          <div className="rounded-2xl border border-primary/30 bg-primary/5 p-6 flex items-center gap-4">
            <Loader2 className="w-6 h-6 text-primary animate-spin shrink-0" />
            <div>
              <p className="text-base font-semibold text-foreground">Unifying everything…</p>
              <p className="text-sm text-muted-foreground mt-0.5">
                Cross-checking {policies.length} {policies.length === 1 ? "policy" : "policies"} against your household —
                usually under a minute. This keeps running even if you leave.
              </p>
            </div>
          </div>
        )}

        {state?.status === "error" && (
          <div className="rounded-2xl border border-border p-6 text-center space-y-3">
            <AlertCircle className="w-7 h-7 text-muted-foreground mx-auto" />
            <div>
              <p className="text-sm font-medium text-foreground">Couldn't finish that analysis</p>
              <p className="text-sm text-muted-foreground mt-1">Usually a momentary hiccup — this almost always works on a retry.</p>
            </div>
            <Button variant="gold" onClick={run}>
              <RefreshCw className="w-4 h-4 mr-2" />Try again
            </Button>
          </div>
        )}

        {state?.status === "done" && (() => {
          // Headline numbers first — the analysis text is there when wanted,
          // not a wall you land on.
          const { life: lifeTotal, add: addTotal } = sumByLifeAndAdd(policies);
          const people = new Set(policies.map(p => (p.insuredName || "").toLowerCase().trim()).filter(Boolean)).size;
          const personRows = personBreakdown(policies, household.people.map(h => h.name));
          // Full provenance (including "additional") needs each person's sibling
          // policies as context, so classify once here and reuse everywhere.
          const provenanceMap = new Map<string, Provenance>();
          personRows.forEach(row => row.policies.forEach(p => provenanceMap.set(p.id, classifyProvenance(p, row.policies))));
          const provOf = (p: Policy) => provenanceMap.get(p.id) ?? provenanceOf(p);
          const estimated = policies.filter(p => { const c = provOf(p); return c === "estimateResearch" || c === "estimatePaystub"; }).length;
          const additionalCount = policies.filter(p => provOf(p) === "additional").length;
          const moneyOf = (p: Policy) => formatCurrency(p.type === "AD&D" ? (p.accidentalDeathBenefit ?? 0) : (p.naturalDeathBenefit ?? p.deathBenefit ?? 0));
          return (
            <>
              <div className="grid grid-cols-2 gap-3">
                <Reveal delay={60}>
                  <div className="rounded-2xl border border-border p-4 animate-card-arrive">
                    <p className="text-xs text-muted-foreground uppercase tracking-wide">Life coverage</p>
                    <AnimatedCurrency value={lifeTotal} className="font-display text-2xl font-bold text-foreground animate-count-pulse" duration={1400} />
                  </div>
                </Reveal>
                <Reveal delay={140}>
                  <div className="rounded-2xl border border-border p-4 animate-card-arrive">
                    <p className="text-xs text-muted-foreground uppercase tracking-wide">AD&amp;D coverage</p>
                    <AnimatedCurrency value={addTotal} className="font-display text-2xl font-bold text-foreground animate-count-pulse" duration={1400} />
                  </div>
                </Reveal>
                <Reveal delay={220}>
                  <div className="rounded-2xl border border-border p-4 animate-card-arrive">
                    <p className="text-xs text-muted-foreground uppercase tracking-wide">Policies</p>
                    <p className="font-display text-2xl font-bold text-foreground animate-pop-in">{policies.length}</p>
                    <p className="text-xs text-muted-foreground">{people} {people === 1 ? "person" : "people"} covered</p>
                  </div>
                </Reveal>
                <Reveal delay={300}>
                  <div className="rounded-2xl border border-border p-4 animate-card-arrive">
                    <p className="text-xs text-muted-foreground uppercase tracking-wide">Still estimated</p>
                    <p className="font-display text-2xl font-bold text-foreground animate-pop-in">{estimated}</p>
                    <p className="text-xs text-muted-foreground">{estimated > 0 ? "documents will confirm" : "all confirmed"}</p>
                  </div>
                </Reveal>
              </div>

              {/* What the reconciliation pass actually changed on THIS run —
                  persisted on the analysis (not just a toast), so the reason
                  your numbers moved stays visible whenever you come back,
                  not only for the few seconds right after it happens. */}
              {(state.recalibrations?.length ?? 0) > 0 && (
                <Reveal delay={320}>
                  <div className="rounded-2xl border border-primary/30 bg-primary/5 p-4 space-y-2 animate-card-arrive">
                    <p className="text-sm font-semibold text-foreground flex items-center gap-1.5">
                      <RefreshCw className="w-4 h-4 text-primary" />What we recalibrated
                    </p>
                    <div className="space-y-1.5">
                      {state.recalibrations!.map((n, i) => (
                        <p key={i} className="text-sm text-muted-foreground pl-1 border-l-2 border-primary/30">
                          <span className="pl-2 block">{n}</span>
                        </p>
                      ))}
                    </div>
                  </div>
                </Reveal>
              )}

              {/* Deterministic breakdown — PERSON FIRST, so it's always clear
                  whose coverage this is. Each policy shows its tier/type and
                  where the number came from (Step 1 estimate / paystub /
                  confirmed document) — merges are called out explicitly
                  instead of just quietly replacing a number. Same
                  categorization the Policies page uses; never an AI call. */}
              {personRows.length > 0 && (
                <div className="space-y-3">
                  <Reveal delay={340}>
                    <p className="text-sm font-semibold text-foreground px-1">Coverage by person</p>
                  </Reveal>
                  {personRows.map((row, pi) => (
                    <Reveal key={row.name} delay={380 + pi * 90}>
                      <div className="rounded-2xl border border-border p-4 space-y-2 animate-card-arrive">
                        <div className="flex items-center gap-2">
                          <span className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center shrink-0">
                            <User className="w-4 h-4 text-primary" />
                          </span>
                          <div className="min-w-0">
                            <p className="text-sm font-semibold text-foreground">{row.name}</p>
                            {row.owners.length > 0 && (
                              <p className="text-xs text-muted-foreground">owned by {row.owners.join(", ")}</p>
                            )}
                          </div>
                        </div>
                        <div className="pl-10 space-y-1.5">
                          {row.policies.map((p, i) => {
                            const prov = provOf(p);
                            return (
                              <div key={p.id ?? i} className="flex items-center justify-between gap-2 flex-wrap">
                                <span className="text-sm text-foreground flex items-center gap-1.5 min-w-0">
                                  {p.source === "Employer" ? <Briefcase className="w-3.5 h-3.5 text-muted-foreground shrink-0" /> : <User className="w-3.5 h-3.5 text-muted-foreground shrink-0" />}
                                  <span className="truncate">{p.carrier || "Unknown carrier"} — {policyLabel(p)}</span>
                                </span>
                                <span className="flex items-center gap-2 shrink-0">
                                  <span className="text-sm font-medium text-foreground">{moneyOf(p)}</span>
                                  <span className={cn("text-[10px] font-semibold px-1.5 py-0.5 rounded-full border", PROVENANCE_CLASS[prov])}>
                                    {PROVENANCE_LABEL[prov]}
                                  </span>
                                </span>
                              </div>
                            );
                          })}
                        </div>
                      </div>
                    </Reveal>
                  ))}
                </div>
              )}

              {/* AI flags: high-signal only (conflicts/duplicates/true gaps) —
                  capped small so this never reads as a wall of warnings. */}
              {(state.flags?.length ?? 0) > 0 && (
                <div className="space-y-2">
                  <Reveal delay={420}>
                    <div className="px-1">
                      <p className="text-sm font-semibold text-foreground">Worth checking</p>
                      <p className="text-xs text-muted-foreground">Data issues to resolve — conflicts, duplicates, or coverage from a past employer. Coverage gaps &amp; beneficiaries live in your Health Score.</p>
                    </div>
                  </Reveal>
                  {state.flags!.map((f, i) => (
                    <Reveal key={i} delay={460 + i * 110}>
                      <div className="rounded-xl border border-warning/40 bg-warning/5 p-3 animate-card-arrive">
                        <p className="text-sm text-foreground flex gap-2">
                          <AlertCircle className="w-4 h-4 text-warning shrink-0 mt-0.5" />{f}
                        </p>
                      </div>
                    </Reveal>
                  ))}
                </div>
              )}

              <Reveal delay={220}>
                <details className="rounded-2xl border border-border group">
                  <summary className="p-4 cursor-pointer list-none flex items-center justify-between text-sm font-semibold text-foreground">
                    Read the full analysis
                    <ChevronDown className="w-4 h-4 text-muted-foreground transition-transform group-open:rotate-180" />
                  </summary>
                  <div className="px-4 pb-4">
                    <Markdown>{state.analysis || ""}</Markdown>
                  </div>
                </details>
              </Reveal>

              <Reveal delay={300}>
                <div className="flex flex-col sm:flex-row gap-2">
                  <Button variant="outline" className="flex-1" onClick={() => navigate("/health-score")}>
                    <ShieldCheck className="w-4 h-4 mr-2" />See coverage gaps in Health Score
                  </Button>
                  <Button variant="outline" className="flex-1" onClick={() => navigate("/policies")}>
                    <ShieldCheck className="w-4 h-4 mr-2" />Review &amp; merge policies
                  </Button>
                  <Button
                    variant="gold"
                    className="flex-1"
                    onClick={() => {
                      if (uid) setDoc(doc(db, "users", uid, "profile", "guidedSetup"), { completed: true, updatedAt: serverTimestamp() }, { merge: true }).catch(() => {});
                      navigate("/dashboard");
                    }}
                  >
                    <Check className="w-4 h-4 mr-2" />Looks right — go to my dashboard
                  </Button>
                </div>
              </Reveal>
            </>
          );
        })()}

        {policies.length === 0 && !policiesLoading && state?.status !== "running" && (
          <div className="rounded-2xl border border-border p-6 text-center space-y-3">
            <Sparkles className="w-7 h-7 text-primary mx-auto" />
            <p className="text-sm text-muted-foreground">
              Nothing to analyze yet — run the estimate or add a document in guided setup first.
            </p>
            <Button variant="gold" onClick={() => navigate("/guided-setup")}>Back to the checklist</Button>
          </div>
        )}
      </div>
    </div>
  );
}
