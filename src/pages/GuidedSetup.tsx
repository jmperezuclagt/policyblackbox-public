import { useCallback, useEffect, useRef, useState } from "react";
import { useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { ArrowLeft, ArrowRight, Building2, Camera as CameraIcon, Check, CheckCircle2, CheckSquare, ChevronDown, ChevronRight, Circle, FileStack, HelpCircle, Info, Landmark, Loader2, Pencil, Receipt, RefreshCw, Sparkles, Trash2, Upload, Users, X, AlertCircle } from "lucide-react";
import { cn } from "@/lib/utils";
import { auth, db } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import { doc, getDoc, setDoc, updateDoc, serverTimestamp } from "firebase/firestore";
import { Capacitor } from "@capacitor/core";
import { FilePicker } from "@capawesome/capacitor-file-picker";
import { Camera, CameraResultType, CameraSource } from "@capacitor/camera";
import { fileToBase64 } from "@/lib/pdfExtract";
import { useHousehold, HouseholdPerson } from "@/hooks/useHousehold";
import { EmployerField } from "@/components/household/EmployerField";
import { resolveEmployerEstimate } from "@/lib/deterministicEstimate";
import { usePolicies } from "@/hooks/usePolicies";
import { Policy } from "@/lib/mockData";
import { samePerson } from "@/lib/names";
import { HouseholdModal } from "@/components/onboarding/HouseholdModal";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription, DialogFooter } from "@/components/ui/dialog";
import { Select, SelectTrigger, SelectValue, SelectContent, SelectItem } from "@/components/ui/select";
import { useAgeVerified } from "@/components/AgeGate";
import { invokePlaid } from "@/lib/plaidApi";
import { buildVerifiedCarrierContext } from "@/lib/carrierLookup";
import { buildPeopleContext } from "@/lib/peopleContext";
import { redactSensitive } from "@/lib/redact";
import { useToast } from "@/hooks/use-toast";
import { playSound } from "@/lib/sound";
import { Markdown } from "@/components/Markdown";
import { Reveal } from "@/components/Reveal";

// Guided setup as a CHECKLIST: household → estimates → paystub/W-2 → policy
// documents → bank. Estimates auto-run ONCE per person (never re-checked
// automatically — re-running is always an explicit prompt), documentation is
// actively encouraged, and every bit of progress persists to
// users/{uid}/profile/guidedSetup so the flow resumes across visits until
// completed. In-flight research re-attaches via its server-side job id.

interface EstimateState {
  status: "researching" | "done" | "error" | "empty" | "onfile";
  policies: any[];
  analysis?: string;
  error?: string;
  added?: boolean;
  addedIds?: string[]; // portfolio ids created by "Add" — lets Remove undo just this batch
  jobId?: string;        // server-side job — lets a re-opened app re-attach
  employer?: string;     // employer at research time — changes prompt a re-run
  questions?: string[];  // clarifying questions (title/tier/union) from the AI
  clarification?: string; // the user's answers, sent on re-run
  sources?: { url: string; title: string }[]; // web_search results actually used, if any
}

interface Checklist {
  paystub?: boolean;
  documents?: boolean;
  bank?: boolean;
}

// ANY document analyzed as a background job: fire it and keep uploading —
// the card fills in when the server finishes. Paystubs/W-2s route to the
// paystub estimator, everything else to the policy-document reader. Files are
// sent for analysis only and never stored from this lane.
interface PaystubJob {
  personId?: string; // deprecated, kept for old saved sessions — use personIds
  personIds?: string[];
  fileName: string;
  kind?: "paystub" | "policy"; // which analyzer; old saved entries = paystub
  status: "analyzing" | "done" | "error";
  policies: any[];
  analysis?: string;
  error?: string;
  added?: boolean;
  addedIds?: string[]; // portfolio ids created by "Add" (excludes refined/merged ones) — lets Remove undo
  jobId?: string;
  sources?: { url: string; title: string }[]; // web_search results actually used, if any
}

// Same filename heuristic the upload modal uses to pre-route documents.
function guessKind(fileName: string): "paystub" | "policy" {
  return /pay.?stub|payslip|paycheck|payroll|earnings|adp|workday|gusto|paychex|w[-_ ]?2\b|1095/i.test(fileName)
    ? "paystub" : "policy";
}

// The final pass: one combined reading of research + documents.
interface FinalAnalysis {
  status: "running" | "done" | "error";
  analysis?: string;
  flags?: string[];
  error?: string;
  jobId?: string;
}

// Map an estimate-benefits policy into the app's Policy shape (same field
// mapping the AddPolicyModal review step performs, minus document handling).
function estimateToPolicy(p: any, analysis?: string): Partial<Policy> {
  return {
    carrier: p.carrier || "Unknown Carrier",
    type: (p.type as Policy["type"]) || "Term",
    source: "Employer",
    employerName: p.employerName || undefined,
    employerCoverageType: "Basic",
    premiumPaidBy: "Employer",
    isEmployerPaid: true,
    insuredName: p.insuredName || "Unknown",
    payerName: p.payerName || p.insuredName || "Self",
    deathBenefit: p.naturalDeathBenefit || p.accidentalDeathBenefit || 0,
    naturalDeathBenefit: p.naturalDeathBenefit || 0,
    accidentalDeathBenefit: p.accidentalDeathBenefit || p.naturalDeathBenefit || 0,
    cashValue: 0,
    loanBalance: 0,
    monthlyPremium: 0,
    annualPremium: 0,
    isAccidentalOnly: !!p.isAccidentalOnly,
    status: "Active",
    notes: p.notes ? redactSensitive(p.notes) : undefined,
    analysis: analysis ? redactSensitive(analysis) : undefined,
    documents: [],
  };
}

// Firestore rejects undefined — strip them from arbitrary AI JSON before saving.
const clean = <T,>(o: T): T => JSON.parse(JSON.stringify(o ?? null));

const fmt = (n: number) => `$${Math.round(n).toLocaleString()}`;

export default function GuidedSetup() {
  const navigate = useNavigate();
  const { toast } = useToast();
  const { household, isLoading: householdLoading, saveHousehold } = useHousehold();
  const { policies: existingPolicies, addPolicy, updatePolicy, removePolicies } = usePolicies();
  const [uid, setUid] = useState<string | null>(null);
  const [restored, setRestored] = useState(false);
  const [householdOpen, setHouseholdOpen] = useState(false);
  // Which checklist step is on screen — the checklist is a page-by-page wizard
  // (one full-screen step at a time, like signup) rather than a scrolling list.
  const [stepIdx, setStepIdx] = useState(0);
  const [estimates, setEstimates] = useState<Record<string, EstimateState>>({});
  const [checklist, setChecklist] = useState<Checklist>({});
  const [clarifyInput, setClarifyInput] = useState<Record<string, string>>({});
  // Per-question quick answers (Yes / No / Don't know) for the AI's clarifying
  // questions — keyed personId → question index. Combined with the free-text
  // box into one clarification string on submit.
  const [chipAnswers, setChipAnswers] = useState<Record<string, Record<number, string | undefined>>>({});
  const setChipAnswer = (personId: string, qIndex: number, answer: string | undefined) => {
    setChipAnswers(prev => ({ ...prev, [personId]: { ...(prev[personId] ?? {}), [qIndex]: answer } }));
  };
  const buildClarification = (personId: string, questions: string[]): string => {
    const parts: string[] = [];
    const chips = chipAnswers[personId] ?? {};
    questions.forEach((q, i) => {
      if (chips[i]) parts.push(`"${q}" — ${chips[i]}.`);
    });
    const extra = (clarifyInput[personId] ?? "").trim();
    if (extra) parts.push(extra);
    return parts.join(" ");
  };
  const [paystubJobs, setPaystubJobs] = useState<Record<string, PaystubJob>>({});
  const [finalAnalysis, setFinalAnalysis] = useState<FinalAnalysis | null>(null);
  // Multi-select: one document can legitimately cover more than one household
  // member (a benefits enrollment confirmation naming an employee's spouse
  // and kids, a bank statement showing premiums for two people, etc.) — a
  // single-pick was forcing an artificial one-person tag on documents that
  // plainly named several.
  const [paystubPersonIds, setPaystubPersonIds] = useState<string[]>([]);
  const togglePaystubPerson = (id: string) => setPaystubPersonIds(prev =>
    prev.includes(id) ? prev.filter(p => p !== id) : [...prev, id]
  );
  // What the next upload IS: auto = guess from filename; camera photos can't
  // be guessed, so the user picks (default paystub — the common photo target).
  const [docKind, setDocKind] = useState<"auto" | "paystub" | "policy">("auto");
  // Bulk-select mode for Step 2's document cards (delete several at once
  // instead of one trash tap per card).
  const [docSelectMode, setDocSelectMode] = useState(false);
  const [selectedDocKeys, setSelectedDocKeys] = useState<Set<string>>(new Set());
  const toggleDocSelect = (key: string) => {
    setSelectedDocKeys(prev => {
      const next = new Set(prev);
      next.has(key) ? next.delete(key) : next.add(key);
      return next;
    });
  };
  const exitDocSelectMode = () => { setDocSelectMode(false); setSelectedDocKeys(new Set()); };
  const [isBulkDeletingDocs, setIsBulkDeletingDocs] = useState(false);
  // Adding 3+ policies at once (Basic Life + AD&D for the employee is the
  // normal 2; a 3rd/4th usually means dependent coverage came back too) is
  // exactly when the AI's guess at WHO a policy belongs to is most likely to
  // need a human check — offer to retag before committing instead of
  // silently trusting it.
  const [tagReview, setTagReview] = useState<{ kind: "estimate"; personId: string } | { kind: "paystub"; key: string } | null>(null);
  const [tagAssignments, setTagAssignments] = useState<Record<number, string>>({});
  // Tap-to-expand "how was this estimated" note per policy line. Not a hover
  // tooltip — this app is mostly touch (iOS app + mobile web), where hover
  // doesn't fire, so the explanation would never be reachable.
  const [expandedNotes, setExpandedNotes] = useState<Set<string>>(new Set());
  const toggleNote = (key: string) => setExpandedNotes(prev => {
    const next = new Set(prev);
    next.has(key) ? next.delete(key) : next.add(key);
    return next;
  });
  // Each checklist step's heavy body (estimate cards / upload lane) is
  // collapsible to save real estate. Auto-managed: collapses on completion,
  // expands the newly-active step — but any manual toggle wins from then on.
  const [expandedSteps, setExpandedSteps] = useState<Set<string>>(new Set(["household"]));
  const autoManaged = useRef(new Set(["household", "documents", "bank"]));
  const toggleStep = (key: string) => {
    autoManaged.current.delete(key);
    setExpandedSteps(prev => {
      const next = new Set(prev);
      next.has(key) ? next.delete(key) : next.add(key);
      return next;
    });
  };
  const paystubInputRef = useRef<HTMLInputElement>(null);
  // Multi-MB base64 uploads choke the WebView when fired in parallel (seen as
  // "Failed to send a request…" after ~2 files) — start requests go one at a
  // time; the analyses themselves still run concurrently server-side.
  const startQueue = useRef<Promise<void>>(Promise.resolve());
  const startedFor = useRef<Set<string>>(new Set());
  // People whose non-verified estimate we've already kicked an LLM search for,
  // so we don't re-launch deep research on every load.
  const deepStarted = useRef<Set<string>>(new Set());
  const autoOpened = useRef(false);
  const isNative = Capacitor.isNativePlatform();
  // Live mirrors so async pollers persist fresh state, not a stale closure.
  const estimatesRef = useRef(estimates);
  estimatesRef.current = estimates;
  const paystubJobsRef = useRef(paystubJobs);
  paystubJobsRef.current = paystubJobs;

  useEffect(() => onAuthStateChanged(auth, u => setUid(u?.uid ?? null)), []);

  // Persist progress (fire-and-forget) so leaving the page loses nothing.
  const persist = useCallback((patch: { estimates?: Record<string, EstimateState>; checklist?: Checklist; paystubJobs?: Record<string, PaystubJob>; finalAnalysis?: FinalAnalysis; completed?: boolean }) => {
    if (!uid) return;
    setDoc(doc(db, "users", uid, "profile", "guidedSetup"),
      { ...clean(patch), updatedAt: serverTimestamp() }, { merge: true },
    ).catch(() => { /* retried on next change */ });
  }, [uid]);

  const updateEstimate = useCallback((personId: string, patch: Partial<EstimateState>) => {
    setEstimates(prev => {
      const next = { ...prev, [personId]: { ...(prev[personId] ?? { status: "researching", policies: [] }), ...patch } as EstimateState };
      persist({ estimates: next });
      return next;
    });
  }, [persist]);

  const setChecklistFlag = useCallback((patch: Checklist) => {
    setChecklist(prev => {
      const next = { ...prev, ...patch };
      persist({ checklist: next });
      return next;
    });
  }, [persist]);

  const updatePaystubJob = useCallback((key: string, patch: Partial<PaystubJob>) => {
    setPaystubJobs(prev => {
      const next = { ...prev, [key]: { ...(prev[key] ?? { fileName: "paystub", status: "analyzing", policies: [] }), ...patch } as PaystubJob };
      persist({ paystubJobs: next });
      return next;
    });
  }, [persist]);

  // Best-effort fallback when a card's addedIds weren't recorded (cards saved
  // before that tracking existed, or restored from an older session) — match
  // its extracted policies against the live portfolio by insured + carrier +
  // amount so "delete" still works instead of silently doing nothing, which
  // is exactly the bug this replaces (the trash icon existed but no-op'd).
  const matchAddedPolicyIds = useCallback((sourcePolicies: any[], pool: Policy[]): string[] => {
    const used = new Set<string>();
    const ids: string[] = [];
    for (const sp of sourcePolicies || []) {
      const isAdd = sp.type === "AD&D" || !!sp.isAccidentalOnly;
      // Match on insured + carrier + kind ONLY — the dollar amount is a
      // tiebreaker, never a requirement. A policy this card created may have
      // since been corrected by the reconciliation pass (clamped/merged), so
      // requiring an exact amount match here made delete silently fail: the
      // card would vanish while the actual (now-different) policy survived.
      const candidates = pool.filter(ex =>
        !used.has(ex.id) &&
        !!ex.insuredName && !!sp.insuredName && samePerson(ex.insuredName, sp.insuredName) &&
        (ex.type === "AD&D") === isAdd &&
        (ex.carrier || "").trim().toLowerCase() === (sp.carrier || "").trim().toLowerCase()
      );
      if (candidates.length === 0) continue;
      const spAmount = sp.naturalDeathBenefit ?? sp.accidentalDeathBenefit ?? 0;
      const match = candidates.length === 1 ? candidates[0]
        : [...candidates].sort((a, b) =>
            Math.abs((a.naturalDeathBenefit ?? a.accidentalDeathBenefit ?? 0) - spAmount) -
            Math.abs((b.naturalDeathBenefit ?? b.accidentalDeathBenefit ?? 0) - spAmount)
          )[0];
      used.add(match.id);
      ids.push(match.id);
    }
    return ids;
  }, []);

  // Recorded addedIds can go STALE: if the reconciliation pass later merged
  // or removed one of them, that id no longer exists, but the card would
  // still trust it — Firestore silently no-ops deleting a doc that's already
  // gone, so the toast would say "removed" while the real (now different-id)
  // policy sat untouched. Validate against the live portfolio first; only
  // trust recorded ids that still actually exist, and fresh-match the rest.
  const resolveIdsToRemove = useCallback((sourcePolicies: any[], recordedIds: string[] | undefined, pool: Policy[]): string[] => {
    const stillValid = (recordedIds || []).filter(id => pool.some(ex => ex.id === id));
    if (stillValid.length > 0) return stillValid;
    return matchAddedPolicyIds(sourcePolicies, pool);
  }, [matchAddedPolicyIds]);

  // Remove an upload card entirely — if it was added, this ALSO removes the
  // policies it created from the portfolio (via addedIds, or the fallback
  // matcher above), not just the card. One trash icon, one clear action.
  // updateDoc (not setDoc-merge) so the whole map is REPLACED — merge would
  // deep-merge the old map back and resurrect the deleted key on restore.
  const removePaystubJob = useCallback(async (key: string) => {
    const job = paystubJobsRef.current[key];
    if (job?.added) {
      // Never let a failure here (bad match data, a rejected delete, etc.)
      // abort the whole function — that used to leave setPaystubJobs below
      // unreached, so the card silently stayed put with no error shown at
      // all. Card removal must always happen; only the policy-deletion step
      // is allowed to fail.
      try {
        const ids = resolveIdsToRemove(job.policies, job.addedIds, existingPolicies);
        if (ids.length > 0) {
          await removePolicies(ids);
          toast({ title: "Removed", description: `${ids.length} ${ids.length === 1 ? "policy" : "policies"} deleted from your portfolio.` });
        } else {
          // Never fail silently — if we truly can't find what this card added
          // (already deleted some other way, or matching genuinely can't tell),
          // say so explicitly instead of just quietly removing the card.
          toast({
            variant: "destructive",
            title: "Couldn't find the matching policy",
            description: "The card is being removed, but check the Policies page to confirm nothing needs deleting there too.",
          });
        }
      } catch (e) {
        toast({
          variant: "destructive",
          title: "Couldn't delete the linked policy",
          description: "The card is being removed, but check the Policies page to confirm nothing needs deleting there too.",
        });
      }
    }
    setPaystubJobs(prev => {
      const next = { ...prev };
      delete next[key];
      if (uid) {
        updateDoc(doc(db, "users", uid, "profile", "guidedSetup"),
          { paystubJobs: clean(next), updatedAt: serverTimestamp() },
        ).catch(() => { /* non-fatal */ });
      }
      return next;
    });
  }, [uid, existingPolicies, resolveIdsToRemove, removePolicies, toast]);

  // Bulk version of removePaystubJob — same logic, but resolves ids across
  // ALL selected cards first and does exactly one removePolicies call, one
  // toast, and one Firestore write instead of N of each.
  const removePaystubJobs = useCallback(async (keys: string[]) => {
    const jobs = keys.map(k => paystubJobsRef.current[k]).filter(Boolean) as PaystubJob[];
    const allIds: string[] = [];
    let unmatchedAdded = 0;
    for (const job of jobs) {
      if (!job.added) continue;
      const ids = resolveIdsToRemove(job.policies, job.addedIds, existingPolicies);
      if (ids.length > 0) allIds.push(...ids);
      else unmatchedAdded++;
    }
    try {
      if (allIds.length > 0) {
        await removePolicies(allIds);
        toast({ title: "Removed", description: `${allIds.length} ${allIds.length === 1 ? "policy" : "policies"} deleted from your portfolio.` });
      }
      if (unmatchedAdded > 0) {
        toast({
          variant: "destructive",
          title: `Couldn't find the matching ${unmatchedAdded === 1 ? "policy" : "policies"} for ${unmatchedAdded} card${unmatchedAdded === 1 ? "" : "s"}`,
          description: "Those cards are being removed, but check the Policies page to confirm nothing needs deleting there too.",
        });
      }
    } catch (e) {
      toast({
        variant: "destructive",
        title: "Couldn't delete some linked policies",
        description: "The cards are being removed, but check the Policies page to confirm nothing needs deleting there too.",
      });
    }
    setPaystubJobs(prev => {
      const next = { ...prev };
      for (const k of keys) delete next[k];
      if (uid) {
        updateDoc(doc(db, "users", uid, "profile", "guidedSetup"),
          { paystubJobs: clean(next), updatedAt: serverTimestamp() },
        ).catch(() => { /* non-fatal */ });
      }
      return next;
    });
  }, [uid, existingPolicies, resolveIdsToRemove, removePolicies, toast]);

  // Poll a background document analysis; the user keeps working meanwhile.
  const pollPaystubJob = useCallback(async (key: string, jobId: string, kind: "paystub" | "policy" = "paystub") => {
    try {
      for (let i = 0; i < 60; i++) {
        await new Promise(r => setTimeout(r, 5000));
        const { data: poll } = await invokePlaid(kind === "policy" ? "parse-policy" : "parse-paystub", { action: "poll", jobId });
        if (poll?.status === "done") {
          updatePaystubJob(key, {
            status: "done",
            policies: poll.data?.policies ?? [],
            analysis: poll.data?.analysis ?? undefined,
            sources: poll.data?.sources ?? undefined,
          });
          return;
        }
        if (poll?.status === "error") throw new Error(poll.error || "Analysis failed");
      }
      throw new Error("Timed out");
    } catch (e) {
      updatePaystubJob(key, { status: "error", error: e instanceof Error ? e.message : "Analysis failed" });
    }
  }, [updatePaystubJob]);

  // Fire ANY document into background analysis (routed by filename to the
  // paystub estimator or the policy-document reader). Old deployed servers
  // answer synchronously (no jobId) — handled as an immediately-finished job.
  const startPaystubAnalysis = useCallback(async (documentBase64: string, fileName: string, mimeType: string) => {
    const key = `${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
    const kind = docKind === "auto" ? guessKind(fileName) : docKind;
    const fn = kind === "policy" ? "parse-policy" : "parse-paystub";
    const persons = household.people.filter(p => paystubPersonIds.includes(p.id));
    updatePaystubJob(key, { fileName, kind, status: "analyzing", policies: [], personIds: persons.map(p => p.id) });
    try {
      let carrierContext = "";
      try {
        carrierContext = await buildVerifiedCarrierContext(
          household.people.map(h => h.employer || "").filter(Boolean),
        );
      } catch { /* analyzer web-searches instead */ }
      const describe = (p: HouseholdPerson) =>
        `${p.name}` +
        `${p.employer ? `, employed by ${p.employer}` : ""}` +
        `${p.title ? `, job title ${p.title}` : ""}` +
        `${p.salary ? `, annual BASE salary ${p.salary}` : ""}` +
        `${p.bonusPct ? `, target bonus ${p.bonusPct}% of base` : ""}` +
        `${p.age ? `, age ${p.age}` : ""}`;
      const personHint = persons.length === 0 ? ""
        : persons.length === 1
        ? `\n\nThis document belongs to ${describe(persons[0])}. Use these facts directly — do not re-derive them.`
        : `\n\nThis document covers MULTIPLE household members: ${persons.map(describe).join("; ")}. ` +
          `Extract coverage for EACH person it applies to — don't assume it's only about one of them. ` +
          `Use these facts directly — do not re-derive them.`;
      // Serialize the start POST (queue) and retry once on a network hiccup.
      const startOnce = () => invokePlaid(fn, {
        action: "start",
        documentBase64,
        documentType: mimeType,
        fileName,
        peopleContext: buildPeopleContext(household.people) + personHint + carrierContext,
      });
      const queued = startQueue.current.then(async () => {
        let r = await startOnce();
        if (r.error && /send|fetch|network|load failed/i.test(String(r.error.message || r.error))) {
          await new Promise(res2 => setTimeout(res2, 2500));
          r = await startOnce();
        }
        return r;
      });
      startQueue.current = queued.then(() => undefined, () => undefined);
      const { data: res, error } = await queued;
      if (error) throw new Error(error.message);
      if (res?.jobId) {
        updatePaystubJob(key, { jobId: res.jobId });
        pollPaystubJob(key, res.jobId, kind);
      } else if (res?.success && res?.data) {
        updatePaystubJob(key, { status: "done", policies: res.data.policies ?? [], analysis: res.data.analysis ?? undefined, sources: res.data.sources ?? undefined });
      } else {
        throw new Error(res?.error || "Couldn't start the analysis");
      }
    } catch (e) {
      updatePaystubJob(key, { status: "error", error: e instanceof Error ? e.message : "Analysis failed" });
    }
  }, [household.people, paystubPersonIds, pollPaystubJob, updatePaystubJob]);

  const updateFinal = useCallback((patch: Partial<FinalAnalysis>) => {
    setFinalAnalysis(prev => {
      const next = { ...(prev ?? { status: "running" }), ...patch } as FinalAnalysis;
      persist({ finalAnalysis: next });
      return next;
    });
  }, [persist]);

  const pollSynthesis = useCallback(async (jobId: string) => {
    try {
      for (let i = 0; i < 45; i++) {
        await new Promise(r => setTimeout(r, 4000));
        const { data: poll } = await invokePlaid("estimate-benefits", { action: "poll", jobId });
        if (poll?.status === "done") {
          updateFinal({ status: "done", analysis: poll.data?.analysis ?? "", flags: poll.data?.flags ?? [] });
          return;
        }
        if (poll?.status === "error") throw new Error(poll.error || "Analysis failed");
      }
      throw new Error("Timed out");
    } catch (e) {
      updateFinal({ status: "error", error: e instanceof Error ? e.message : "Analysis failed" });
    }
  }, [updateFinal]);

  // FINAL PASS — one combined reading of everything: research estimates,
  // paystub findings, and document-extracted policies, reconciled.
  const runSynthesis = useCallback(async () => {
    if (existingPolicies.length === 0) return;
    updateFinal({ status: "running", analysis: undefined, flags: [], error: undefined, jobId: undefined });
    try {
      const portfolio = existingPolicies.map(p => ({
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
        action: "synthesize",
        portfolio,
        peopleContext: buildPeopleContext(household.people),
      });
      if (error || !res?.success || !res?.jobId) throw new Error(error?.message || res?.error || "Couldn't start the analysis");
      updateFinal({ jobId: res.jobId });
      pollSynthesis(res.jobId);
      return res.jobId as string;
    } catch (e) {
      updateFinal({ status: "error", error: e instanceof Error ? e.message : "Analysis failed" });
      return null;
    }
  }, [existingPolicies, household.people, pollSynthesis, updateFinal]);

  // Pick a paystub file: native document picker / camera, or the web input.
  const pickPaystubNative = async () => {
    try {
      const result = await FilePicker.pickFiles({ types: ["application/pdf", "image/png", "image/jpeg", "image/webp"], readData: true });
      for (const f of result.files.filter(f => f.data)) {
        startPaystubAnalysis(f.data!, f.name ?? "paystub", f.mimeType || "application/pdf");
      }
    } catch { /* picker dismissed */ }
  };
  const capturePaystub = async () => {
    try {
      // Ask for permission up front, then use whichever source is actually
      // allowed — denying Photos must NOT block the camera (and vice versa).
      let source = CameraSource.Prompt;
      try {
        let status = await Camera.checkPermissions();
        if (status.camera !== "granted" || status.photos !== "granted") {
          status = await Camera.requestPermissions({ permissions: ["camera", "photos"] });
        }
        const cameraOk = status.camera === "granted" || status.camera === "limited";
        const photosOk = status.photos === "granted" || status.photos === "limited";
        if (!cameraOk && !photosOk) {
          toast({
            variant: "destructive",
            title: "Camera access is off",
            description: "Enable Camera or Photos for Policy Blackbox in Settings, then try again.",
          });
          return;
        }
        if (cameraOk && !photosOk) source = CameraSource.Camera;
        else if (!cameraOk && photosOk) source = CameraSource.Photos;
      } catch { /* some platforms don't implement checkPermissions — proceed */ }

      const photo = await Camera.getPhoto({
        source, resultType: CameraResultType.Base64, quality: 90, correctOrientation: true,
      });
      if (!photo.base64String) return;
      const ext = (photo.format || "jpeg").toLowerCase();
      // Camera photos have no filename to guess from — honor the selector,
      // defaulting to paystub (the most common thing people photograph here).
      const kindForPhoto = docKind === "policy" ? "policy-doc" : "paystub";
      startPaystubAnalysis(photo.base64String, `${kindForPhoto}-photo-${Date.now()}.${ext}`, ext === "png" ? "image/png" : "image/jpeg");
    } catch (err: any) {
      const msg = String(err?.message ?? err ?? "");
      if (/cancel/i.test(msg)) return; // user closed the picker — not an error
      const denied = /denied|permission|not authorized/i.test(msg);
      toast({
        variant: "destructive",
        title: denied ? "Camera access is off" : "Couldn't open the camera",
        description: denied
          ? "Enable Camera (or Photos) for Policy Blackbox in Settings, then try again."
          : msg || "Please try again, or use Choose file instead.",
      });
    }
  };
  const onPaystubInput = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || []);
    e.target.value = "";
    for (const file of files) {
      const base64 = await fileToBase64(file);
      const mime = file.type || (file.name.toLowerCase().endsWith(".pdf") ? "application/pdf" : "image/jpeg");
      startPaystubAnalysis(base64, file.name, mime);
    }
  };

  // Poll a server-side job until it settles. Failed polls (network blips,
  // worker churn) just mean "not yet" — the loop keeps going.
  const pollJob = useCallback(async (personId: string, jobId: string) => {
    // If the user fires another re-run (e.g. adding "tell us what you know"
    // details) while this poll loop is still in flight, its jobId becomes
    // stale — without this guard, a slow-finishing old poll could land AFTER
    // the new one and clobber it with outdated results.
    const isStale = () => estimatesRef.current[personId]?.jobId !== jobId;
    try {
      for (let i = 0; i < 45; i++) {
        await new Promise(r => setTimeout(r, 4000));
        if (isStale()) return;
        const { data: poll } = await invokePlaid("estimate-benefits", { action: "poll", jobId });
        if (isStale()) return;
        if (poll?.status === "done") {
          const pols = poll.data?.policies ?? [];
          updateEstimate(personId, {
            status: pols.length > 0 ? "done" : "empty",
            policies: pols,
            analysis: poll.data?.analysis ?? undefined,
            questions: poll.data?.clarifyingQuestions ?? [],
            sources: poll.data?.sources ?? undefined,
          });
          return;
        }
        if (poll?.status === "error") throw new Error(poll.error || "Research failed");
      }
      throw new Error("Timed out");
    } catch (e) {
      if (isStale()) return;
      updateEstimate(personId, { status: "error", error: e instanceof Error ? e.message : "Research failed" });
    }
  }, [updateEstimate]);

  // Start one research job. `clarification` carries the user's answers to the
  // AI's questions (union status, title level, …) — authoritative on re-runs.
  const launchJob = useCallback(async (person: HouseholdPerson, people: HouseholdPerson[], clarification?: string, deep = false) => {
    startedFor.current.add(person.id);
    updateEstimate(person.id, {
      status: "researching", policies: [], employer: person.employer?.trim(),
      added: false, jobId: undefined, error: undefined, questions: [],
      clarification: clarification ?? estimatesRef.current[person.id]?.clarification,
    });
    try {
      let carrierContext = "";
      try { carrierContext = await buildVerifiedCarrierContext([person.employer!]); } catch { /* research falls back to search */ }
      const { data: startRes, error } = await invokePlaid("estimate-benefits", {
        action: "start",
        deep,
        person: {
          name: person.name, employer: person.employer, title: person.title,
          salary: person.salary, bonusPct: person.bonusPct, age: person.age,
          jobLevel: person.jobLevel, isGovernment: person.isGovernment,
          isFullTime: person.isFullTime, isUnion: person.isUnion,
          clarifications: clarification ?? estimatesRef.current[person.id]?.clarification ?? undefined,
        },
        carrierContext,
        peopleContext: buildPeopleContext(people),
      });
      if (error || !startRes?.success || !startRes?.jobId) {
        throw new Error(error?.message || startRes?.error || "Couldn't start research");
      }
      updateEstimate(person.id, { jobId: startRes.jobId });
      await pollJob(person.id, startRes.jobId);
    } catch (e) {
      updateEstimate(person.id, { status: "error", error: e instanceof Error ? e.message : "Research failed" });
    }
  }, [pollJob, updateEstimate]);

  const eligible = (people: HouseholdPerson[]) =>
    people.filter(p => p.relation !== "child" && p.employer?.trim() && p.salary?.trim());

  // The portfolio already holding estimated Basic coverage for this person means
  // no re-check — the card shows "on file" with an explicit re-run prompt instead.
  const portfolioHasBasic = useCallback((person: HouseholdPerson) =>
    existingPolicies.some(ex =>
      ex.source === "Employer" &&
      ex.employerCoverageType === "Basic" &&
      !!ex.insuredName && samePerson(ex.insuredName, person.name)
    ), [existingPolicies]);

  // The INSTANT estimate — one fast, alias-aware DB resolve (~0.5s), the exact
  // same source of truth signup uses. This is authoritative and current, so it
  // OVERWRITES any older cached estimate (that's how a stale "Group Life Carrier
  // (unconfirmed)" / old levels link from a previous run gets replaced with the
  // live figure on load). No LLM, no web_search, so it can never re-introduce a
  // levels link. Deep research (launchJob) is reserved for the explicit
  // "Update estimate / Add details" re-run only.
  const runFastEstimate = useCallback(async (person: HouseholdPerson): Promise<"verified" | "estimate" | "empty"> => {
    try {
      const policies = await resolveEmployerEstimate(person);
      if (!policies.length) {
        updateEstimate(person.id, { status: "empty", policies: [], employer: person.employer?.trim() });
        return "empty";
      }
      const src = policies.find(p => p.sourceUrl)?.sourceUrl;
      updateEstimate(person.id, {
        status: "done",
        policies: policies as any,
        employer: person.employer?.trim(),
        sources: src ? [{ url: src, title: "Plan benefits source" }] : [],
        analysis: undefined,
        error: undefined,
        jobId: undefined,
        questions: undefined,
      });
      return policies[0]?.confidence === "high" ? "verified" : "estimate";
    } catch {
      updateEstimate(person.id, { status: "empty", policies: [], employer: person.employer?.trim() });
      return "empty";
    }
  }, [updateEstimate]);

  // Refresh every eligible person's instant estimate from the live DB. Runs on
  // load and whenever the household changes — it deliberately does NOT skip a
  // person just because a (possibly stale) cached estimate exists, so the card
  // always reflects current data. Skips only a deep re-run already in flight or
  // coverage already saved to the portfolio.
  const startEstimates = useCallback((people: HouseholdPerson[]) => {
    for (const person of eligible(people)) {
      if (estimatesRef.current[person.id]?.status === "researching") continue;
      if (portfolioHasBasic(person)) {
        startedFor.current.add(person.id);
        updateEstimate(person.id, { status: "onfile", policies: [], employer: person.employer?.trim() });
        continue;
      }
      startedFor.current.add(person.id);
      // Instant DB estimate first; if it's NOT verified, kick a background LLM
      // search to upgrade it (once per person). Verified rows never need it.
      runFastEstimate(person).then(res => {
        if (res === "estimate" && !deepStarted.current.has(person.id)) {
          deepStarted.current.add(person.id);
          launchJob(person, people);
        }
      });
    }
  }, [runFastEstimate, launchJob, portfolioHasBasic, updateEstimate]);

  // Restore saved progress once signed in; re-attach to in-flight jobs.
  useEffect(() => {
    if (!uid || restored) return;
    (async () => {
      try {
        const snap = await getDoc(doc(db, "users", uid, "profile", "guidedSetup"));
        const saved = snap.exists() ? (snap.data() as any) : null;
        // Always restore — finished estimates stay finished across visits
        // (even after completing the flow); analysis only re-runs from an
        // explicit Re-run tap, never automatically.
        if (saved) {
          const savedEstimates: Record<string, EstimateState> = saved.estimates ?? {};
          setEstimates(savedEstimates);
          setChecklist(saved.checklist ?? {});
          const answers: Record<string, string> = {};
          for (const [pid, est] of Object.entries(savedEstimates)) {
            startedFor.current.add(pid);
            if (est.clarification) answers[pid] = est.clarification;
            if (est.status === "researching") {
              if (est.jobId) pollJob(pid, est.jobId);   // job kept running server-side
              else startedFor.current.delete(pid);      // never started — allow a start
            }
          }
          setClarifyInput(answers);
          // Paystub analyses in flight when the app closed: re-attach to their
          // jobs; ones without a job can't resume (the file isn't stored).
          const savedPaystubs: Record<string, PaystubJob> = saved.paystubJobs ?? {};
          setPaystubJobs(savedPaystubs);
          for (const [key, job] of Object.entries(savedPaystubs)) {
            if (job.status === "analyzing") {
              if (job.jobId) pollPaystubJob(key, job.jobId, job.kind ?? "paystub");
              else updatePaystubJob(key, { status: "error", error: "Interrupted before it started — upload it again." });
            }
          }
          if (saved.finalAnalysis) {
            setFinalAnalysis(saved.finalAnalysis);
            if (saved.finalAnalysis.status === "running" && saved.finalAnalysis.jobId) {
              pollSynthesis(saved.finalAnalysis.jobId);
            }
          }
        }
      } catch { /* start fresh */ }
      setRestored(true);
    })();
  }, [uid, restored, pollJob]);

  // First visit with an empty household → open the form; existing households
  // auto-start estimates for anyone not yet researched.
  //
  // Deliberately NOT depending on startEstimates here: it's recreated every
  // time ANY policy anywhere changes (it closes over portfolioHasBasic,
  // which closes over existingPolicies). Depending on it meant deleting a
  // policy — from this page's own trash icon, or from My Policies, or
  // anywhere — re-fired this effect and silently re-launched research for
  // whichever person's estimate had just been cleared, instantly recreating
  // the very thing the user just deleted. A ref sidesteps that without
  // losing the "run once per household change" behavior this effect wants.
  const startEstimatesRef = useRef(startEstimates);
  startEstimatesRef.current = startEstimates;
  // ageVerified: never auto-open the household Dialog under the age gate — an
  // open Radix Dialog kills pointer events on <body> and traps focus, which
  // freezes the gate's form (the fresh-signup "date of birth frozen" bug).
  const ageVerified = useAgeVerified();
  useEffect(() => {
    if (householdLoading || !restored || !ageVerified) return;
    if (household.people.length === 0 && !autoOpened.current) {
      autoOpened.current = true;
      setHouseholdOpen(true);
    } else if (household.people.length > 0) {
      startEstimatesRef.current(household.people);
    }
  }, [householdLoading, restored, household.people, ageVerified]);

  const handleHouseholdSave = async (people: HouseholdPerson[]) => {
    await saveHousehold(people);
    setHouseholdOpen(false);
    startEstimates(people);
  };

  // Inline employer edit on step 1 — the same typeahead+dropdown signup uses, so
  // you can retype/pick an employer right on the card instead of bouncing to the
  // household modal. Saving persists the change and re-runs the instant estimate.
  const [editEmpId, setEditEmpId] = useState<string | null>(null);
  const [empDraft, setEmpDraft] = useState<HouseholdPerson | null>(null);
  const startEmployerEdit = (person: HouseholdPerson) => { setEditEmpId(person.id); setEmpDraft({ ...person }); };
  const cancelEmployerEdit = () => { setEditEmpId(null); setEmpDraft(null); };
  const saveEmployerEdit = async () => {
    if (!empDraft) return;
    const id = empDraft.id;
    const nextPeople = household.people.map(p =>
      p.id === id
        ? { ...p, employer: empDraft.employer, workState: empDraft.workState, employerTier: empDraft.employerTier, title: empDraft.title }
        : p);
    await saveHousehold(nextPeople);
    setEditEmpId(null); setEmpDraft(null);
    // Recompute the estimate from the new employer, exactly like signup does.
    const updated = nextPeople.find(p => p.id === id)!;
    deepStarted.current.delete(id);
    if (!updated.employer?.trim()) { updateEstimate(id, { status: "empty", policies: [], employer: "" }); return; }
    const res = await runFastEstimate(updated);
    if (res === "estimate" && !deepStarted.current.has(id)) { deepStarted.current.add(id); launchJob(updated, nextPeople); }
  };

  const alreadyInPortfolio = (p: any) =>
    existingPolicies.some(ex =>
      ex.source === "Employer" &&
      ex.employerCoverageType === "Basic" &&
      (ex.insuredName || "").toLowerCase() === (p.insuredName || "").toLowerCase() &&
      (ex.type === "AD&D") === (p.type === "AD&D")
    );

  const addEstimate = async (personId: string, overridePolicies?: any[]) => {
    const est = estimates[personId];
    if (!est || est.added) return;
    let added = 0, skipped = 0, unmatched = 0;
    const unmatchedNames = new Set<string>();
    const addedIds: string[] = [];
    for (const raw of overridePolicies ?? est.policies) {
      // Same household-only rule as documents: the AI is told to use the
      // dependent's canonical name, but occasionally echoes relationship
      // phrasing ("spouse of James Perez") instead of the actual name — never
      // trust it blindly. Canonicalize or skip.
      const insuredMatch = matchHousehold(raw.insuredName, people);
      if (!insuredMatch) {
        if (raw.insuredName?.trim()) unmatchedNames.add(raw.insuredName.trim());
        unmatched++;
        continue;
      }
      const ownerMatch = matchHousehold(raw.payerName, people);
      const p = { ...raw, insuredName: insuredMatch.name, payerName: ownerMatch ? ownerMatch.name : raw.payerName };
      if (alreadyInPortfolio(p)) { skipped++; continue; }
      // Estimates deliberately DON'T carry the full research writeup onto the
      // policy — the per-policy "notes" line already has the math; a whole
      // essay per policy is what made this feel like a novel.
      const saved = await addPolicy(estimateToPolicy(p));
      if (saved?.id) addedIds.push(saved.id);
      added++;
    }
    updateEstimate(personId, { added: true, addedIds });
    if (added > 0) playSound(existingPolicies.length === 0 ? "success" : "saved");
    toast({
      title: added > 0 ? `Added ${added} estimated ${added === 1 ? "policy" : "policies"}` : "Already in your portfolio",
      description: [
        skipped > 0 ? `${skipped} already on file` : "",
        unmatchedNames.size > 0 ? `Add ${[...unmatchedNames].join(", ")} to your household to include their coverage` : "",
        added > 0 && unmatchedNames.size === 0 ? "Documents will replace these with exact figures." : "",
      ].filter(Boolean).join(" · ") || undefined,
    });
  };

  // Analyzed-document result → Policy shape. Superset of the estimate mapping:
  // documents can carry policy numbers, cash value, loans, beneficiaries,
  // dates, and Personal (non-employer) coverage.
  const paystubToPolicy = (p: any): Partial<Policy> => ({
    ...estimateToPolicy(p),
    source: p.source === "Personal" ? "Personal" : "Employer",
    policyNumber: p.policyNumber || undefined,
    employerCoverageType: p.employerCoverageType || (p.source === "Personal" ? undefined : "Basic"),
    premiumPaidBy: p.premiumPaidBy ?? undefined,
    isEmployerPaid: p.isEmployerPaid ?? (p.premiumPaidBy === "Employer"),
    monthlyPremium: p.monthlyPremium || 0,
    weeklyPremium: p.weeklyPremium || undefined,
    annualPremium: p.annualPremium || (p.monthlyPremium || 0) * 12,
    cashValue: p.cashValue || 0,
    loanBalance: p.loanBalance || 0,
    primaryBeneficiary: p.primaryBeneficiary || undefined,
    secondaryBeneficiary: p.secondaryBeneficiary || undefined,
    issueDate: p.issueDate || undefined,
    expirationDate: p.expirationDate || undefined,
  });

  // Both kinds of estimate are placeholders a real document should upgrade —
  // paystub math is itself an estimate (GTL/rate-table math), so a later
  // coverage document must be able to replace it too, not just a Step 1
  // research guess. Without matching paystub-estimates here, a genuine
  // document uploaded after a paystub would sit ALONGSIDE the paystub's
  // number instead of replacing it, silently inflating the total.
  const isEstimatedPolicy = (pol: Policy) => /ESTIMATED from (employer plan research|paystub)/i.test(pol.notes || "");

  // Household-only rule (same as the main upload flow's reconcile step):
  // a policy can only be filed against someone already on file — never a
  // new name invented from a document's spelling. Matches nicknames too.
  const matchHousehold = (name: string | undefined, people: HouseholdPerson[]): HouseholdPerson | undefined => {
    if (!name?.trim()) return undefined;
    return people.find(h => {
      if (h.name && samePerson(h.name, name)) return true;
      return (h.nicknames || "").split(",").map(s => s.trim()).filter(Boolean).some(n => samePerson(n, name));
    });
  };

  // Save a finished paystub analysis: a matching ESTIMATED policy gets
  // REPLACED with the paystub's exact figures (that's the promise of the
  // checklist); exact policies already on file are skipped; the rest are added.
  const addPaystubResults = async (key: string, overridePolicies?: any[]) => {
    const job = paystubJobs[key];
    if (!job || job.added) return;
    const normNum = (s?: string | null) => (s || "").toLowerCase().replace(/[^a-z0-9]/g, "").replace(/^0+/, "");
    let added = 0, refined = 0, skipped = 0;
    const unmatchedNames = new Set<string>();
    const addedIds: string[] = [];
    for (const raw of overridePolicies ?? job.policies) {
      // The insured MUST already be on file — canonicalize to the household
      // spelling, or skip rather than silently inventing a new person.
      const insuredMatch = matchHousehold(raw.insuredName, people);
      if (!insuredMatch) {
        if (raw.insuredName?.trim()) unmatchedNames.add(raw.insuredName.trim());
        skipped++;
        continue;
      }
      const ownerMatch = matchHousehold(raw.payerName, people);
      const p = { ...raw, insuredName: insuredMatch.name, payerName: ownerMatch ? ownerMatch.name : raw.payerName };

      // Personal policies dedupe on policy number; a repeat upload is a skip.
      if (p.source === "Personal" && p.policyNumber &&
          existingPolicies.some(ex => normNum(ex.policyNumber) === normNum(p.policyNumber))) {
        skipped++;
        continue;
      }
      const isAdd = p.type === "AD&D" || !!p.isAccidentalOnly;
      const match = p.source === "Personal" ? undefined : existingPolicies.find(ex =>
        ex.source === "Employer" &&
        !!ex.insuredName && !!p.insuredName && samePerson(ex.insuredName, p.insuredName) &&
        (ex.type === "AD&D") === isAdd &&
        (ex.employerCoverageType === p.employerCoverageType || isEstimatedPolicy(ex))
      );
      if (match && isEstimatedPolicy(match)) {
        // Mark the merge explicitly so the breakdown can show "confirmed —
        // replaced a research estimate" instead of looking like a fresh policy.
        const merged = paystubToPolicy(p);
        merged.notes = `CONFIRMED — replaced an earlier estimate with this document's exact figures.${p.notes ? ` ${p.notes}` : ""}`;
        await updatePolicy(match.id, merged);
        refined++;
      } else if (match) {
        skipped++;
      } else {
        const saved = await addPolicy(paystubToPolicy(p));
        if (saved?.id) addedIds.push(saved.id);
        added++;
      }
    }
    updatePaystubJob(key, { added: true, addedIds });
    setChecklistFlag(job.kind === "policy" ? { documents: true } : { paystub: true });
    if (added + refined > 0) playSound("saved");
    toast({
      title: added + refined > 0 ? "Paystub coverage saved" : unmatchedNames.size > 0 ? "Couldn't match some coverage" : "Already in your portfolio",
      description: [
        added > 0 ? `${added} added` : "",
        refined > 0 ? `${refined} estimate${refined === 1 ? "" : "s"} replaced with exact figures` : "",
        skipped - unmatchedNames.size > 0 ? `${skipped - unmatchedNames.size} already on file` : "",
        unmatchedNames.size > 0 ? `Add ${[...unmatchedNames].join(", ")} to your household to include their coverage` : "",
      ].filter(Boolean).join(" · ") || undefined,
      variant: unmatchedNames.size > 0 && added + refined === 0 ? "destructive" : undefined,
    });
  };

  // Uploads are analyzed one document at a time, but the SAME policy often
  // shows up on more than one of them — a paystub estimating a plan and a
  // benefits confirmation stating its exact figures, or two paystubs a
  // person uploaded a pay period apart. Adding each job separately (the
  // normal path, still available per-card) only catches that overlap when
  // one job happens to still look like an estimate the other can replace;
  // it doesn't catch two DOCUMENT-sourced entries for the same policy.
  // This combines every not-yet-added document at once, maps each policy to
  // its household owner the same way Step 1 does, and collapses same-person
  // + same-kind + same-carrier duplicates across documents into one entry
  // (keeping whichever is more complete) before saving.
  const addAllDocuments = async () => {
    const eligible = Object.entries(paystubJobs).filter(
      ([, j]) => j.status === "done" && j.policies.length > 0 && !j.added
    );
    if (eligible.length < 2) return;

    type Tagged = { raw: any; sourceKeys: string[] };
    const flat: Tagged[] = eligible.flatMap(([key, job]) => job.policies.map((raw: any) => ({ raw, sourceKeys: [key] })));

    const unmatchedNames = new Set<string>();
    const resolved: Tagged[] = [];
    for (const t of flat) {
      const insuredMatch = matchHousehold(t.raw.insuredName, people);
      if (!insuredMatch) {
        if (t.raw.insuredName?.trim()) unmatchedNames.add(t.raw.insuredName.trim());
        continue;
      }
      const ownerMatch = matchHousehold(t.raw.payerName, people);
      resolved.push({
        raw: { ...t.raw, insuredName: insuredMatch.name, payerName: ownerMatch ? ownerMatch.name : t.raw.payerName },
        sourceKeys: t.sourceKeys,
      });
    }

    // Same-policy grouping across documents: same person, same kind (life vs
    // AD&D), same tier, same-ish carrier. Amount is deliberately NOT part of
    // the key — two documents naming the same policy sometimes show
    // slightly different figures (an estimate vs the exact number), which is
    // exactly the case that should collapse into one, not stay duplicated.
    const groupKey = (p: any) => {
      const isAdd = p.type === "AD&D" || !!p.isAccidentalOnly;
      const carrierNorm = (p.carrier || "").toLowerCase().replace(/[^a-z0-9]/g, "");
      return `${p.insuredName}|${isAdd}|${p.employerCoverageType || p.source}|${carrierNorm}`;
    };
    const groups = new Map<string, Tagged[]>();
    for (const r of resolved) {
      const k = groupKey(r.raw);
      const arr = groups.get(k) ?? [];
      arr.push(r);
      groups.set(k, arr);
    }
    const completeness = (p: any) =>
      (p.policyNumber ? 2 : 0) + (!(p.rangeLow > 0 && p.rangeHigh > p.rangeLow) ? 1 : 0) + (p.notes?.length > 40 ? 1 : 0);

    const merged: Tagged[] = [];
    let mergedDuplicates = 0;
    for (const arr of groups.values()) {
      if (arr.length === 1) { merged.push(arr[0]); continue; }
      mergedDuplicates += arr.length - 1;
      const best = [...arr].sort((a, b) => completeness(b.raw) - completeness(a.raw))[0];
      const note = `${best.raw.notes || ""} (Confirmed across ${arr.length} uploaded documents.)`.trim();
      merged.push({ raw: { ...best.raw, notes: note }, sourceKeys: arr.flatMap(a => a.sourceKeys) });
    }

    // Commit: same rules as addPaystubResults (replace matching estimates,
    // skip exact duplicates already on file, dedupe personal policies by
    // policy number) — but a saved/updated id is credited to EVERY source
    // job it came from, so each card's own trash icon still finds it.
    const normNum = (s?: string | null) => (s || "").toLowerCase().replace(/[^a-z0-9]/g, "").replace(/^0+/, "");
    let added = 0, refined = 0, skipped = 0;
    const addedIdsByKey: Record<string, string[]> = {};
    const creditKeys = (keys: string[], id: string) => keys.forEach(k => { (addedIdsByKey[k] ??= []).push(id); });

    for (const { raw: p, sourceKeys } of merged) {
      if (p.source === "Personal" && p.policyNumber &&
          existingPolicies.some(ex => normNum(ex.policyNumber) === normNum(p.policyNumber))) {
        skipped++;
        continue;
      }
      const isAdd = p.type === "AD&D" || !!p.isAccidentalOnly;
      const match = p.source === "Personal" ? undefined : existingPolicies.find(ex =>
        ex.source === "Employer" &&
        !!ex.insuredName && !!p.insuredName && samePerson(ex.insuredName, p.insuredName) &&
        (ex.type === "AD&D") === isAdd &&
        (ex.employerCoverageType === p.employerCoverageType || isEstimatedPolicy(ex))
      );
      if (match && isEstimatedPolicy(match)) {
        const mergedPol = paystubToPolicy(p);
        mergedPol.notes = `CONFIRMED — replaced an earlier estimate with this document's exact figures.${p.notes ? ` ${p.notes}` : ""}`;
        await updatePolicy(match.id, mergedPol);
        creditKeys(sourceKeys, match.id);
        refined++;
      } else if (match) {
        skipped++;
      } else {
        const saved = await addPolicy(paystubToPolicy(p));
        if (saved?.id) creditKeys(sourceKeys, saved.id);
        added++;
      }
    }

    for (const [key] of eligible) {
      updatePaystubJob(key, { added: true, addedIds: addedIdsByKey[key] ?? [] });
    }
    setChecklistFlag({ documents: true });
    if (added + refined > 0) playSound("saved");
    toast({
      title: added + refined > 0 ? "Documents combined & saved" : "Already in your portfolio",
      description: [
        added > 0 ? `${added} added` : "",
        refined > 0 ? `${refined} estimate${refined === 1 ? "" : "s"} replaced with exact figures` : "",
        mergedDuplicates > 0 ? `${mergedDuplicates} duplicate${mergedDuplicates === 1 ? "" : "s"} across documents merged into one` : "",
        skipped > 0 ? `${skipped} already on file` : "",
        unmatchedNames.size > 0 ? `Add ${[...unmatchedNames].join(", ")} to your household to include their coverage` : "",
      ].filter(Boolean).join(" · ") || undefined,
    });
  };

  // Entry points for the Add buttons: 2 or fewer policies (the normal
  // Basic Life + AD&D case) adds straight through as before; 3+ opens the
  // tag-review panel first, prefilled with the AI's best guess per policy.
  const initialAssignments = (policies: any[]): Record<number, string> => {
    const out: Record<number, string> = {};
    policies.forEach((p, i) => {
      const match = matchHousehold(p.insuredName, people);
      if (match) out[i] = match.id;
    });
    return out;
  };
  const startAddEstimate = (personId: string) => {
    const policies = estimates[personId]?.policies ?? [];
    if (policies.length <= 2) { addEstimate(personId); return; }
    setTagAssignments(initialAssignments(policies));
    setTagReview({ kind: "estimate", personId });
  };
  const startAddPaystubResults = (key: string) => {
    const policies = paystubJobs[key]?.policies ?? [];
    if (policies.length <= 2) { addPaystubResults(key); return; }
    setTagAssignments(initialAssignments(policies));
    setTagReview({ kind: "paystub", key });
  };
  const confirmTagReview = () => {
    if (!tagReview) return;
    const applyOverrides = (policies: any[]) =>
      policies.map((p, i) => {
        const personId = tagAssignments[i];
        const person = personId ? people.find(h => h.id === personId) : undefined;
        return person ? { ...p, insuredName: person.name } : p;
      });
    if (tagReview.kind === "estimate") {
      const est = estimates[tagReview.personId];
      if (est) {
        const corrected = applyOverrides(est.policies);
        updateEstimate(tagReview.personId, { policies: corrected }); // keep the display in sync
        addEstimate(tagReview.personId, corrected); // pass directly — state above hasn't landed yet
      }
    } else {
      const job = paystubJobs[tagReview.key];
      if (job) {
        const corrected = applyOverrides(job.policies);
        updatePaystubJob(tagReview.key, { policies: corrected });
        addPaystubResults(tagReview.key, corrected);
      }
    }
    setTagReview(null);
    setTagAssignments({});
  };

  // Remove an estimate card entirely — if it was added, this ALSO deletes the
  // policies it created (via addedIds, or the fallback matcher for cards
  // added before that tracking existed) so the trash icon can never silently
  // no-op. Clears the card so research can be re-triggered from scratch.
  const removeEstimateCard = async (personId: string) => {
    const est = estimates[personId];
    if (est?.added) {
      // Same fix as removePaystubJob: a throw in here must never skip the
      // card removal below — that was the actual bug (an uncaught error
      // aborted the function, so the trash icon silently did nothing).
      try {
        const ids = resolveIdsToRemove(est.policies, est.addedIds, existingPolicies);
        if (ids.length > 0) {
          await removePolicies(ids);
          toast({ title: "Removed", description: `${ids.length} ${ids.length === 1 ? "policy" : "policies"} deleted from your portfolio.` });
        } else {
          toast({
            variant: "destructive",
            title: "Couldn't find the matching policy",
            description: "The card is being removed, but check the Policies page to confirm nothing needs deleting there too.",
          });
        }
      } catch (e) {
        toast({
          variant: "destructive",
          title: "Couldn't delete the linked policy",
          description: "The card is being removed, but check the Policies page to confirm nothing needs deleting there too.",
        });
      }
    }
    setEstimates(prev => {
      const next = { ...prev };
      delete next[personId];
      // NOT persist()/setDoc-merge: merge:true deep-merges nested map fields
      // in Firestore, so it would merge the STALE server-side estimates map
      // back in on the very next unrelated write to this doc (any other
      // estimate update, a checklist flag, anything) and resurrect the
      // person we just deleted — the same class of bug already fixed for
      // removePaystubJob below. updateDoc replaces the whole field instead.
      if (uid) {
        updateDoc(doc(db, "users", uid, "profile", "guidedSetup"),
          { estimates: clean(next), updatedAt: serverTimestamp() },
        ).catch(() => { /* retried on next change */ });
      }
      return next;
    });
    startedFor.current.delete(personId);
  };

  // Shared by the header shortcut and the bottom button — reachable with ANY
  // policies on file, never gated on finishing all three steps.
  const goToFullPicture = async () => {
    if (existingPolicies.length === 0) return;
    if (finalAnalysis?.status === "done" || finalAnalysis?.status === "running") {
      navigate("/full-picture");
      return;
    }
    const id = await runSynthesis();
    navigate("/full-picture", id ? { state: { jobId: id } } : undefined);
  };

  const people = household.people;
  const eligiblePeople = eligible(people);
  const estimatesSettled = eligiblePeople.length > 0 &&
    eligiblePeople.every(p => estimates[p.id] && estimates[p.id].status !== "researching");

  // The three steps: profile → documents → bank, then one Analyze button.
  const items = [
    { key: "household", step: 1,
      done: people.length > 0 && (eligiblePeople.length === 0 || estimatesSettled),
      icon: Users, title: "Your people & instant estimate",
      desc: "Employer + pay is enough — find out what you're actually covered for, in seconds." },
    { key: "documents", step: 2,
      done: !!checklist.documents || !!checklist.paystub,
      icon: FileStack, title: "Add documents or photos",
      desc: "Paystubs, W-2s, policy docs, even a screenshot of your carrier's website — they turn estimates into exact figures." },
    { key: "bank", step: 3,
      done: !!checklist.bank,
      icon: Landmark, title: "Connect your bank",
      desc: "Read-only via Plaid — finds premiums you already pay." },
  ] as const;
  const doneCount = items.filter(i => i.done).length;
  const activeKey = items.find(i => !i.done)?.key;

  // Page-by-page wizard order. `stepIdx` selects the single step shown; the
  // final "review" page carries the Analyze CTA. Clamp so state can't point
  // past the list.
  const stepKeys = items.map(i => i.key) as string[];
  const lastStep = stepKeys.length; // one past the items = the review/analyze page
  const clampedStep = Math.min(Math.max(stepIdx, 0), lastStep);
  const isReviewStep = clampedStep === lastStep;
  const activeStepKey = isReviewStep ? null : stepKeys[clampedStep];

  // The visible step must have its body expanded (the bodies gate on
  // expandedSteps); force-open it whenever the page changes.
  useEffect(() => {
    if (activeStepKey) setExpandedSteps(prev => (prev.has(activeStepKey) ? prev : new Set(prev).add(activeStepKey)));
  }, [activeStepKey]);

  // Auto-collapse finished steps and auto-expand the newly active one — but
  // only for steps the user hasn't manually toggled (real estate: don't fight
  // someone who intentionally re-opened a finished step).
  useEffect(() => {
    setExpandedSteps(prev => {
      const next = new Set(prev);
      let changed = false;
      for (const item of items) {
        if (!autoManaged.current.has(item.key)) continue;
        const shouldOpen = item.key === activeKey;
        if (shouldOpen !== next.has(item.key)) {
          shouldOpen ? next.add(item.key) : next.delete(item.key);
          changed = true;
        }
      }
      return changed ? next : prev;
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeKey]);

  const itemAction = (key: string) => {
    if (key === "household") setHouseholdOpen(true);
    if (key === "bank") { setChecklistFlag({ bank: true }); navigate("/bank-connect"); }
  };

  return (
    <div className="min-h-screen bg-background">
      <div className="max-w-2xl mx-auto px-4 pb-10 space-y-5" style={{ paddingTop: "max(2rem, calc(env(safe-area-inset-top) + 0.75rem))" }}>
        {/* Header — the full-picture shortcut is available the moment ANY
            policy exists, not just once every step is checked off, so it's
            reachable without scrolling past all three (mirrors the button
            at the bottom, which has always worked this way). */}
        <div className="flex items-start justify-between gap-3">
          <div>
            <h1 className="font-display text-2xl font-bold">Coverage checklist</h1>
            <p className="text-sm text-muted-foreground mt-1">
              {doneCount} of {items.length} complete — every item makes your picture more exact.
            </p>
          </div>
          <div className="flex flex-col items-end gap-1 shrink-0">
            {existingPolicies.length > 0 && (
              <button
                onClick={goToFullPicture}
                className="text-sm text-primary hover:text-primary/80 transition-colors font-medium inline-flex items-center gap-1"
              >
                <Sparkles className="w-3.5 h-3.5" />
                Full picture
              </button>
            )}
            <button
              onClick={() => navigate("/dashboard")}
              className="text-sm text-muted-foreground hover:text-foreground transition-colors underline"
            >
              Save &amp; exit
            </button>
          </div>
        </div>

        {/* Wizard progress — one segment per step + the review page, filled up
            to the page you're on (matches the signup wizard's dot bar). */}
        <div className="flex gap-1">
          {Array.from({ length: lastStep + 1 }).map((_, i) => (
            <div key={i} className={cn("h-1 flex-1 rounded-full transition-colors", i <= clampedStep ? "bg-primary" : "bg-border")} />
          ))}
        </div>

        {/* Checklist as a page-by-page wizard — only the active step renders. */}
        <div className="space-y-3">
          {items.map((item, idx) => item.key !== activeStepKey ? null : (
            <Reveal key={item.key} delay={idx * 130}>
            <div className={cn(
              "relative overflow-hidden rounded-xl border p-4 transition-all duration-700",
              item.done
                ? "border-accent/40 bg-accent/5 shadow-[0_0_24px_-10px] shadow-accent/40"
                : idx === items.findIndex(i => !i.done)
                ? "border-primary/50 shadow-[0_0_32px_-10px] shadow-primary/50"
                : "border-border opacity-80"
            )}>
              {!item.done && idx === items.findIndex(i => !i.done) && (
                <div
                  aria-hidden
                  className="animate-sweep-bar pointer-events-none absolute inset-y-0 left-0 w-1/3 -skew-x-12"
                  style={{ background: "linear-gradient(90deg, transparent, hsl(var(--primary)/0.16), transparent)" }}
                />
              )}
              <div className="flex items-center gap-3">
                {item.done
                  ? <span className="relative w-6 h-6 shrink-0 inline-flex items-center justify-center">
                      <span aria-hidden className="animate-ring-burst absolute inset-[-6px] rounded-full bg-accent/50 pointer-events-none" />
                      <CheckCircle2 className="relative w-6 h-6 text-accent animate-pop-in" />
                    </span>
                  : <span className="w-6 h-6 rounded-full border border-border flex items-center justify-center text-xs font-bold text-muted-foreground shrink-0">{item.step}</span>}
                <div className="flex-1 min-w-0">
                  <p className="text-base font-semibold text-foreground">{item.title}</p>
                  {/* Only the ACTIVE step spends vertical space on its
                      description — pending steps below it stay as slim rows so
                      the page reads one-step-at-a-time without scrolling. */}
                  {!item.done && item.key === activeKey && <p className="text-sm text-muted-foreground mt-0.5">{item.desc}</p>}
                </div>
                {item.key !== "documents" && (
                  <Button
                    size="sm"
                    variant={item.done ? "outline" : "gold"}
                    className="shrink-0"
                    onClick={() => itemAction(item.key)}
                  >
                    {item.key === "household" ? (people.length === 0 ? "Start" : "Edit") : item.done ? "Again" : "Go"}
                    <ChevronRight className="w-4 h-4 ml-1" />
                  </Button>
                )}
                {/* Collapse toggle for this step's body — saves real estate
                    once a step is done, or when several are in progress. */}
                {((item.key === "household" && people.length > 0) || item.key === "documents") && (
                  <button
                    type="button"
                    onClick={() => toggleStep(item.key)}
                    aria-label={expandedSteps.has(item.key) ? "Collapse" : "Expand"}
                    className="shrink-0 p-1.5 -mr-1.5 rounded-lg text-muted-foreground hover:text-foreground hover:bg-muted/50 transition-colors"
                  >
                    <ChevronDown className={cn("w-4 h-4 transition-transform duration-300", expandedSteps.has(item.key) && "rotate-180")} />
                  </button>
                )}
              </div>

              {/* Documents: ONE background lane for everything — no blocking
                  modal. Files route to the right analyzer by name and the
                  cards fill in while the user keeps going. */}
              {item.key === "documents" && (
                <div className="mt-3 space-y-2 pl-9">
                  {people.length > 0 && (
                    <div className="space-y-1">
                      <Label className="text-xs">Whose document is this? (select all that apply)</Label>
                      <div className="flex flex-wrap gap-1.5">
                        {/* Every household member is taggable, and more than one
                            at once — a policy document can belong to a child or
                            a non-working spouse just as easily as a working
                            adult, and one document (an enrollment confirmation,
                            a bank statement) can legitimately cover several
                            people at once. */}
                        {people.map(h => (
                          <button
                            key={h.id}
                            type="button"
                            onClick={() => togglePaystubPerson(h.id)}
                            aria-pressed={paystubPersonIds.includes(h.id)}
                            className={cn(
                              "px-3 py-1.5 rounded-full text-xs font-medium border transition-colors",
                              paystubPersonIds.includes(h.id)
                                ? "bg-primary text-primary-foreground border-primary"
                                : "bg-transparent text-foreground border-border hover:border-primary/40"
                            )}
                          >
                            {h.name}
                          </button>
                        ))}
                        {paystubPersonIds.length > 0 && (
                          <button
                            type="button"
                            onClick={() => setPaystubPersonIds([])}
                            className="px-3 py-1.5 rounded-full text-xs font-medium border border-border text-muted-foreground hover:border-primary/40 transition-colors"
                          >
                            Auto-detect instead
                          </button>
                        )}
                      </div>
                    </div>
                  )}
                  {/* What is it? Auto guesses from the filename; camera photos
                      can't be guessed, so pick before snapping. */}
                  <div className="flex rounded-lg border border-border overflow-hidden text-xs">
                    {([["auto", "Auto-detect"], ["paystub", "Paystub / W-2"], ["policy", "Policy doc"]] as const).map(([v, label]) => (
                      <button
                        key={v}
                        type="button"
                        onClick={() => setDocKind(v)}
                        className={cn(
                          "flex-1 px-2 py-1.5 transition-colors",
                          v !== "auto" && "border-l border-border",
                          docKind === v ? "bg-primary text-primary-foreground font-semibold" : "text-muted-foreground hover:text-foreground"
                        )}
                      >
                        {label}
                      </button>
                    ))}
                  </div>
                  <div className="flex gap-2">
                    {isNative ? (
                      <>
                        <Button size="sm" variant="gold" className="flex-1" onClick={pickPaystubNative}>
                          <Upload className="w-3.5 h-3.5 mr-1.5" />Choose file
                        </Button>
                        <Button size="sm" variant="outline" className="flex-1" onClick={capturePaystub}>
                          <CameraIcon className="w-3.5 h-3.5 mr-1.5" />Photo
                        </Button>
                      </>
                    ) : (
                      <>
                        <input ref={paystubInputRef} type="file" accept=".pdf,.png,.jpg,.jpeg,.webp" multiple className="hidden" onChange={onPaystubInput} />
                        <Button size="sm" variant="gold" className="flex-1" onClick={() => paystubInputRef.current?.click()}>
                          <Upload className="w-3.5 h-3.5 mr-1.5" />Upload documents
                        </Button>
                      </>
                    )}
                  </div>
                  <p className="text-xs text-muted-foreground">
                    Paystubs, W-2s, policy PDFs, or a photo/screenshot of your carrier's benefits portal all work.
                    Everything analyzes in the background — keep going, results appear right here and confirm your estimates.
                    Files are read, then discarded; originals are never stored from this lane.
                  </p>

                  {(() => {
                    const eligibleCount = Object.values(paystubJobs)
                      .filter(j => j.status === "done" && j.policies.length > 0 && !j.added).length;
                    return eligibleCount >= 2 && !docSelectMode ? (
                      <Button size="sm" variant="outline" className="w-full" onClick={addAllDocuments}>
                        <Sparkles className="w-3.5 h-3.5 mr-1.5" />
                        Combine & add all {eligibleCount} documents
                      </Button>
                    ) : null;
                  })()}

                  {Object.keys(paystubJobs).length > 0 && (
                    <div className="flex items-center justify-between">
                      {docSelectMode ? (
                        <div className="flex items-center gap-2 flex-wrap">
                          <span className="text-xs font-semibold whitespace-nowrap">{selectedDocKeys.size} selected</span>
                          <Button
                            variant="ghost"
                            size="sm"
                            className="text-xs h-7 px-2"
                            onClick={() =>
                              setSelectedDocKeys(
                                selectedDocKeys.size === Object.keys(paystubJobs).length
                                  ? new Set()
                                  : new Set(Object.keys(paystubJobs))
                              )
                            }
                          >
                            {selectedDocKeys.size === Object.keys(paystubJobs).length ? "Clear" : "Select all"}
                          </Button>
                          <Button
                            variant="destructive"
                            size="sm"
                            className="text-xs h-7 px-2"
                            disabled={selectedDocKeys.size === 0 || isBulkDeletingDocs}
                            onClick={async () => {
                              setIsBulkDeletingDocs(true);
                              try {
                                await removePaystubJobs([...selectedDocKeys]);
                                exitDocSelectMode();
                              } finally {
                                setIsBulkDeletingDocs(false);
                              }
                            }}
                          >
                            <Trash2 className="w-3.5 h-3.5 mr-1" />
                            Delete{selectedDocKeys.size > 0 ? ` (${selectedDocKeys.size})` : ""}
                          </Button>
                          <Button variant="ghost" size="sm" className="text-xs h-7 px-2" onClick={exitDocSelectMode} disabled={isBulkDeletingDocs}>
                            Cancel
                          </Button>
                        </div>
                      ) : (
                        <Button variant="ghost" size="sm" className="text-xs h-7 px-2 ml-auto" onClick={() => setDocSelectMode(true)}>
                          <CheckSquare className="w-3.5 h-3.5 mr-1" />
                          Select
                        </Button>
                      )}
                    </div>
                  )}

                  {Object.entries(paystubJobs).map(([key, job]) => {
                    const selected = selectedDocKeys.has(key);
                    return (
                    <div
                      key={key}
                      className={cn(
                        "rounded-lg border p-3 space-y-2 animate-card-arrive transition-colors",
                        docSelectMode && selected ? "border-primary bg-primary/5" : "border-border"
                      )}
                      onClick={docSelectMode ? () => toggleDocSelect(key) : undefined}
                      role={docSelectMode ? "button" : undefined}
                    >
                      <div className="flex items-center gap-2.5">
                        {docSelectMode ? (
                          <div className={cn(
                            "w-4 h-4 rounded border shrink-0 flex items-center justify-center",
                            selected ? "bg-primary border-primary" : "border-muted-foreground/40"
                          )}>
                            {selected && <Check className="w-3 h-3 text-primary-foreground" />}
                          </div>
                        ) : (
                          <div className="shrink-0">
                            {job.status === "analyzing" ? <Loader2 className="w-4 h-4 text-primary animate-spin" />
                              : job.status === "done" ? <CheckCircle2 className="w-4 h-4 text-accent" />
                              : <AlertCircle className="w-4 h-4 text-destructive" />}
                          </div>
                        )}
                        <div className="flex-1 min-w-0">
                          <p className="text-sm font-semibold break-all line-clamp-1">{job.fileName}</p>
                          <p className="text-xs text-muted-foreground">
                            {job.status === "analyzing" ? "Analyzing in the background — keep uploading…"
                              : job.status === "done" ? `Found ${job.policies.length} ${job.policies.length === 1 ? "policy" : "policies"}`
                              : `Failed: ${job.error}`}
                          </p>
                        </div>
                        {!docSelectMode && job.status === "done" && job.policies.length > 0 && !job.added && (
                          <Button size="sm" variant="gold" className="shrink-0" onClick={() => startAddPaystubResults(key)}>
                            <Sparkles className="w-3.5 h-3.5 mr-1.5" />Add to portfolio
                          </Button>
                        )}
                        {!docSelectMode && job.added && (
                          <span className="relative inline-flex items-center gap-1 text-xs text-accent font-semibold shrink-0 animate-pop-in">
                            <span aria-hidden className="animate-ring-burst absolute inset-[-4px] rounded-full bg-accent/40 pointer-events-none" />
                            <span className="relative">Added ✓</span>
                          </span>
                        )}
                        {/* One trash icon per card: if it was added, this deletes
                            the policies it created from the portfolio too, not
                            just the card — see removePaystubJob. Hidden in
                            select mode — bulk delete handles it instead. */}
                        {!docSelectMode && (
                          <button
                            type="button"
                            onClick={() => removePaystubJob(key)}
                            className="shrink-0 p-1.5 rounded-lg text-muted-foreground hover:text-destructive hover:bg-destructive/10 transition-colors"
                            aria-label={job.added ? `Delete the policies from ${job.fileName}` : `Remove ${job.fileName}`}
                          >
                            <Trash2 className="w-4 h-4" />
                          </button>
                        )}
                      </div>
                      {job.status === "done" && job.policies.length > 0 && (
                        <div className="pl-6 space-y-1">
                          {job.policies.map((p: any, i: number) => {
                            const noteKey = `doc-${key}-${i}`;
                            const noteOpen = expandedNotes.has(noteKey);
                            return (
                            <div key={i}>
                              <p className="text-sm text-muted-foreground">
                                <span className="text-foreground font-medium">{p.carrier}</span>
                                {" — "}{p.employerCoverageType || (p.type === "AD&D" ? "AD&D" : "Life")}{" "}
                                <span className="text-foreground font-medium">{fmt(p.naturalDeathBenefit || p.accidentalDeathBenefit || 0)}</span>
                                {p.premiumPaidBy ? ` · paid by ${p.premiumPaidBy.toLowerCase()}` : ""}
                                {p.confidence && (
                                  <span className={cn(
                                    "ml-1.5 text-[10px] font-semibold uppercase tracking-wide px-1.5 py-0.5 rounded",
                                    p.confidence === "high" ? "bg-accent/15 text-accent"
                                      : p.confidence === "medium" ? "bg-warning/15 text-warning"
                                      : "bg-destructive/15 text-destructive"
                                  )}>
                                    {p.confidence} confidence
                                  </span>
                                )}
                                {p.notes && (
                                  <button
                                    type="button"
                                    onClick={() => toggleNote(noteKey)}
                                    className="ml-1 align-middle inline-flex text-muted-foreground/60 hover:text-primary"
                                    aria-label="How was this estimated?"
                                    aria-expanded={noteOpen}
                                  >
                                    <Info className="w-3.5 h-3.5" />
                                  </button>
                                )}
                              </p>
                              {noteOpen && p.notes && (
                                <p className="text-xs text-muted-foreground/80 bg-muted/40 rounded-md px-2.5 py-1.5 mt-1">
                                  {p.notes}
                                </p>
                              )}
                            </div>
                            );
                          })}
                          {(job.sources?.length ?? 0) > 0 && (
                            <div className="pt-1 flex flex-wrap items-center gap-x-2 gap-y-1">
                              <span className="text-[11px] text-muted-foreground/70">Source:</span>
                              {job.sources!.slice(0, 1).map((s, i) => (
                                <a
                                  key={i}
                                  href={s.url}
                                  target="_blank"
                                  rel="noopener noreferrer"
                                  className="text-[11px] text-primary hover:underline truncate max-w-[14rem]"
                                  title={s.url}
                                >
                                  {s.title || s.url}
                                </a>
                              ))}
                              {job.sources!.length > 1 && (
                                <span className="text-[11px] text-muted-foreground/50">
                                  +{job.sources!.length - 1} more checked
                                </span>
                              )}
                            </div>
                          )}
                        </div>
                      )}
                    </div>
                    );
                  })}
                </div>
              )}

              {/* Estimates: per-person research cards nested under step 1 */}
              {item.key === "household" && people.length > 0 && (
                <div className="mt-3 space-y-2 pl-9">
                  {eligiblePeople.length === 0 && (
                    <p className="text-sm text-muted-foreground">Add employer + pay for at least one adult to unlock estimates.</p>
                  )}
                  {eligiblePeople.map(person => {
                    const est = estimates[person.id];
                    const employerChanged = !!est?.employer && est.employer !== person.employer?.trim();
                    return (
                      <div key={person.id} className="rounded-lg border border-border p-3 space-y-2 animate-card-arrive">
                        <div className="flex items-center gap-2.5">
                          <div className="shrink-0">
                            {!est || est.status === "researching"
                              ? <Loader2 className="w-4 h-4 text-primary animate-spin" />
                              : est.status === "done" ? <CheckCircle2 className="w-4 h-4 text-accent" />
                              : est.status === "onfile" ? <Check className="w-4 h-4 text-accent" />
                              : est.status === "error" ? <AlertCircle className="w-4 h-4 text-destructive" />
                              : <Building2 className="w-4 h-4 text-muted-foreground" />}
                          </div>
                          <div className="flex-1 min-w-0">
                            <p className="text-sm font-semibold break-words">
                              {person.name}{" · "}
                              {person.employer || <span className="font-normal text-muted-foreground">no employer</span>}
                              <button
                                type="button"
                                onClick={() => (editEmpId === person.id ? cancelEmployerEdit() : startEmployerEdit(person))}
                                className="ml-1.5 align-middle inline-flex text-muted-foreground/70 hover:text-primary transition-colors"
                                aria-label="Edit employer"
                              >
                                <Pencil className="w-3.5 h-3.5" />
                              </button>
                            </p>
                            <p className="text-xs text-muted-foreground break-words">
                              {!est || est.status === "researching" ? "Researching the group plan — keeps running even if you leave…"
                                : est.status === "done" ? `Estimated ${est.policies.length} ${est.policies.length === 1 ? "policy" : "policies"}`
                                : est.status === "onfile" ? "Estimated coverage already in your portfolio"
                                : est.status === "empty" ? "No group plan confirmable — a paystub will nail it down"
                                : `Couldn't research: ${est.error}`}
                            </p>
                          </div>
                          {est?.added && (
                            <span className="relative inline-flex items-center gap-1 text-xs text-accent font-semibold shrink-0 ml-1 animate-pop-in">
                              <span aria-hidden className="animate-ring-burst absolute inset-[-4px] rounded-full bg-accent/40 pointer-events-none" />
                              <span className="relative">Added ✓</span>
                            </span>
                          )}
                          {/* Always available once settled — if this estimate was
                              added, deletes those policies from the portfolio too,
                              not just the card (see removeEstimateCard). */}
                          {est && est.status !== "researching" && (
                            <button
                              type="button"
                              onClick={() => removeEstimateCard(person.id)}
                              className="shrink-0 p-1.5 rounded-lg text-muted-foreground hover:text-destructive hover:bg-destructive/10 transition-colors"
                              aria-label={est.added ? `Delete ${person.name}'s added policies` : `Clear ${person.name}'s estimate`}
                            >
                              <Trash2 className="w-4 h-4" />
                            </button>
                          )}
                        </div>

                        {/* Inline employer typeahead — same dropdown as signup, so
                            you can retype/pick an employer here and re-run without
                            leaving for the household modal. */}
                        {editEmpId === person.id && empDraft && (
                          <div className="pl-6 space-y-2 animate-in fade-in slide-in-from-top-1 duration-300">
                            <Label className="text-xs">Employer</Label>
                            <EmployerField
                              person={empDraft}
                              updatePerson={(_id, patch) => setEmpDraft(d => (d ? { ...d, ...patch } : d))}
                              showTiers={false}
                              showLabel={false}
                              autoFocus
                            />
                            <div className="flex gap-2">
                              <Button size="sm" variant="gold" className="flex-1" onClick={saveEmployerEdit}>
                                <RefreshCw className="w-3.5 h-3.5 mr-1.5" />Save &amp; re-run
                              </Button>
                              <Button size="sm" variant="outline" onClick={cancelEmployerEdit}>
                                <X className="w-3.5 h-3.5 mr-1.5" />Cancel
                              </Button>
                            </div>
                          </div>
                        )}

                        {employerChanged && editEmpId !== person.id && (
                          <p className="text-xs text-warning pl-6 break-words">
                            Employer changed to {person.employer} — tap Re-run below to refresh this estimate.
                          </p>
                        )}

                        {/* Not-yet-added estimates must say two things loudly:
                            (1) this is only an ESTIMATE from employer + pay, and
                            (2) it doesn't count toward the family's coverage
                            until the button is pressed. A bare "Add" chip read
                            as decoration and people never tapped it. */}
                        {est?.status === "done" && !est.added && (
                          <p className="text-xs text-muted-foreground pl-6 break-words">
                            Estimated from employer + pay only — it won't count toward your family's
                            coverage until you add it. Documents confirm the exact numbers later.
                          </p>
                        )}

                        {/* Actions on their own row so nothing gets squeezed off-screen —
                            Re-run (deep research) is ALWAYS available once settled. */}
                        {est && est.status !== "researching" && (
                          <div className="flex flex-wrap gap-2 pl-6">
                            {est.status === "done" && !est.added && (
                              <Button size="sm" variant="gold" className="flex-1 min-w-[12rem]" onClick={() => startAddEstimate(person.id)}>
                                <Sparkles className="w-3.5 h-3.5 mr-1.5" />Add estimate to portfolio
                              </Button>
                            )}
                            <Button size="sm" variant="outline" className="text-muted-foreground"
                              onClick={() => launchJob(person, people, clarifyInput[person.id], true)}>
                              <RefreshCw className="w-3.5 h-3.5 mr-1.5" />Re-run
                            </Button>
                          </div>
                        )}

                        {est?.status === "done" && (
                          <div className="pl-6 space-y-1">
                            {est.policies.map((p: any, i: number) => {
                              const hasRange = p.rangeLow > 0 && p.rangeHigh > p.rangeLow;
                              const noteKey = `est-${person.id}-${i}`;
                              const noteOpen = expandedNotes.has(noteKey);
                              return (
                                <div key={i} className="animate-in fade-in slide-in-from-left-2 duration-500" style={{ animationDelay: `${i * 120}ms`, animationFillMode: "backwards" }}>
                                  <p className="text-sm text-muted-foreground">
                                    <span className="text-foreground font-medium">{p.carrier}</span>
                                    {" — "}{`${p.employerCoverageType || "Basic"} ${p.type === "AD&D" ? "AD&D" : "Life"}`}{" "}
                                    <span className="text-foreground font-medium">
                                      {hasRange ? `${fmt(p.rangeLow)}–${fmt(p.rangeHigh)}` : fmt(p.naturalDeathBenefit || p.accidentalDeathBenefit || 0)}
                                    </span>
                                    {hasRange ? " · range — documents confirm" : " · estimated"}
                                    {p.confidence && (
                                      <span className={cn(
                                        "ml-1.5 text-[10px] font-semibold uppercase tracking-wide px-1.5 py-0.5 rounded",
                                        p.confidence === "high" ? "bg-accent/15 text-accent" : "bg-muted text-muted-foreground"
                                      )}>
                                        {p.confidence === "high" ? "Sourced" : "Estimate"}
                                      </span>
                                    )}
                                    {p.notes && (
                                      <button
                                        type="button"
                                        onClick={() => toggleNote(noteKey)}
                                        className="ml-1 align-middle inline-flex text-muted-foreground/60 hover:text-primary"
                                        aria-label="How was this estimated?"
                                        aria-expanded={noteOpen}
                                      >
                                        <Info className="w-3.5 h-3.5" />
                                      </button>
                                    )}
                                  </p>
                                  {noteOpen && p.notes && (
                                    <p className="text-xs text-muted-foreground/80 bg-muted/40 rounded-md px-2.5 py-1.5 mt-1">
                                      {p.notes}
                                    </p>
                                  )}
                                </div>
                              );
                            })}
                            {/* Also offered through the employer per DOL filings —
                                disability is offered-only (no amount in the DOL);
                                confirm details on the benefits portal. */}
                            {(() => {
                              const p0: any = est.policies?.[0];
                              const extras = [p0?.offersStd && "Short-term disability", p0?.offersLtd && "Long-term disability"].filter(Boolean);
                              return extras.length > 0 ? (
                                <p className="text-xs text-muted-foreground pt-0.5">
                                  Also offered: {extras.join(" · ")} <span className="text-muted-foreground/60">(offered — confirm amount on your benefits portal)</span>
                                </p>
                              ) : null;
                            })()}
                            {/* Sources actually returned by web_search, if any were used —
                                so a claim like "verified with HR" or a specific dollar figure
                                has something checkable behind it instead of being invisible.
                                Show just the top one — a wall of 10-20 links was noise, not
                                a citation. */}
                            {(est.sources?.length ?? 0) > 0 && (
                              <div className="pt-1 flex flex-wrap items-center gap-x-2 gap-y-1">
                                <span className="text-[11px] text-muted-foreground/70">Source:</span>
                                {est.sources!.slice(0, 1).map((s, i) => (
                                  <a
                                    key={i}
                                    href={s.url}
                                    target="_blank"
                                    rel="noopener noreferrer"
                                    className="text-[11px] text-primary hover:underline truncate max-w-[14rem]"
                                    title={s.url}
                                  >
                                    {s.title || s.url}
                                  </a>
                                ))}
                                {est.sources!.length > 1 && (
                                  <span className="text-[11px] text-muted-foreground/50">
                                    +{est.sources!.length - 1} more checked
                                  </span>
                                )}
                              </div>
                            )}
                          </div>
                        )}

                        {/* "Tell us what you know" — only when the employer's plan
                            is NOT already verified. If we know the employer (a
                            verified figure), there's nothing to ask; showing an
                            "add details" box there just implies we're unsure. It
                            stays visible for estimates / unknown employers (or
                            when the AI returned its own clarifying questions). */}
                        {est && (est.policies?.[0]?.confidence !== "high" || (est.questions?.length ?? 0) > 0) && (
                          <div className="pl-6 space-y-2">
                            {(est.questions?.length ?? 0) > 0 ? (
                              <div className="space-y-2">
                                {est.questions!.map((q, i) => {
                                  const picked = chipAnswers[person.id]?.[i];
                                  return (
                                    <div key={i} className="space-y-1">
                                      <div className="flex items-start gap-1.5">
                                        <HelpCircle className="w-3.5 h-3.5 text-primary shrink-0 mt-0.5" />
                                        <p className="text-sm text-foreground">{q}</p>
                                      </div>
                                      <div className="flex gap-1.5 pl-5">
                                        {(["Yes", "No", "Don't know"] as const).map(a => (
                                          <button
                                            key={a}
                                            type="button"
                                            onClick={() => setChipAnswer(person.id, i, picked === a ? undefined : a)}
                                            className={cn(
                                              "px-3 py-1 rounded-full border text-xs transition-colors",
                                              picked === a
                                                ? "bg-primary text-primary-foreground border-primary font-semibold"
                                                : "border-border text-muted-foreground hover:text-foreground hover:border-foreground/40"
                                            )}
                                          >
                                            {a}
                                          </button>
                                        ))}
                                      </div>
                                    </div>
                                  );
                                })}
                              </div>
                            ) : (
                              <p className="text-xs text-muted-foreground">
                                Know more about {person.name.split(" ")[0]}'s coverage? Add it and we'll recapture the estimate.
                              </p>
                            )}
                            <div className="flex gap-2">
                              <Input
                                placeholder='e.g. "$50k group term via MetLife" · "personal $250k Prudential term, bought 2022"'
                                value={clarifyInput[person.id] ?? ""}
                                onChange={e => setClarifyInput(prev => ({ ...prev, [person.id]: e.target.value }))}
                                className="h-9 text-sm flex-1"
                              />
                              <Button
                                size="sm"
                                variant="outline"
                                className="shrink-0"
                                disabled={!(clarifyInput[person.id] ?? "").trim() && !Object.values(chipAnswers[person.id] ?? {}).some(Boolean)}
                                onClick={() => launchJob(person, people, buildClarification(person.id, est.questions ?? []), true)}
                              >
                                {(est.questions?.length ?? 0) > 0 ? "Update estimate" : "Add details"}
                              </Button>
                            </div>
                          </div>
                        )}
                      </div>
                    );
                  })}
                </div>
              )}
            </div>
            </Reveal>
          ))}
        </div>

        {/* Wizard footer: Back/Next on step pages; the Analyze payoff on the
            final review page. */}
        {isReviewStep ? (
          <div className="space-y-3 pt-2">
            <div className="text-center">
              <Sparkles className="w-7 h-7 mx-auto text-primary mb-2" />
              <h2 className="font-display text-xl font-bold">Ready for your full picture</h2>
              <p className="text-sm text-muted-foreground mt-1">
                {existingPolicies.length === 0
                  ? "Complete step 1 (or add any policy) to unlock the analysis."
                  : "Combines the employer research with everything your documents and bank revealed — conflicts, duplicates, and gaps, reconciled."}
              </p>
            </div>
            <Button
              variant="gold"
              size="lg"
              className="w-full"
              disabled={existingPolicies.length === 0}
              onClick={goToFullPicture}
            >
              {finalAnalysis?.status === "done"
                ? <><Sparkles className="w-4 h-4 mr-2" />See my full picture</>
                : finalAnalysis?.status === "running"
                ? <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Analyzing — view progress</>
                : <><Sparkles className="w-4 h-4 mr-2" />Analyze everything — my full picture</>}
            </Button>
            <Button variant="outline" className="w-full" onClick={() => setStepIdx(s => Math.max(0, s - 1))}>
              <ArrowLeft className="w-4 h-4 mr-1.5" />Back
            </Button>
          </div>
        ) : (
          <div className="flex gap-3 pt-2">
            <Button
              variant="outline"
              className="flex-1"
              onClick={() => (clampedStep === 0 ? navigate("/dashboard") : setStepIdx(s => Math.max(0, s - 1)))}
            >
              <ArrowLeft className="w-4 h-4 mr-1.5" />{clampedStep === 0 ? "Exit" : "Back"}
            </Button>
            <Button variant="gold" className="flex-1" onClick={() => setStepIdx(s => Math.min(lastStep, s + 1))}>
              {activeStepKey === "bank" ? "Review" : "Next"}<ArrowRight className="w-4 h-4 ml-1.5" />
            </Button>
          </div>
        )}
      </div>

      <HouseholdModal
        open={householdOpen}
        initialPeople={people}
        onOpenChange={setHouseholdOpen}
        onSave={handleHouseholdSave}
        mode={people.length === 0 ? "setup" : "edit"}
        onSkip={() => navigate("/dashboard")}
      />

      {/* Tag-review step for 3+ policy adds — Basic Life + AD&D for the
          employee is the normal 2; a 3rd/4th usually means dependent
          coverage came back too, exactly when the AI's guess at WHO it
          belongs to most needs a human check before it's saved. */}
      <Dialog open={!!tagReview} onOpenChange={(open) => { if (!open) { setTagReview(null); setTagAssignments({}); } }}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>Who is each policy for?</DialogTitle>
            <DialogDescription>
              This found more than the usual two policies — confirm who each one belongs to before adding.
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-3 max-h-[60vh] overflow-y-auto">
            {(tagReview?.kind === "estimate" ? estimates[tagReview.personId]?.policies
              : tagReview?.kind === "paystub" ? paystubJobs[tagReview.key]?.policies
              : [])?.map((p: any, i: number) => (
              <div key={i} className="flex items-center justify-between gap-3 rounded-lg border border-border p-2.5">
                <div className="min-w-0">
                  <p className="text-sm font-medium truncate">{p.carrier}</p>
                  <p className="text-xs text-muted-foreground">
                    {p.type === "AD&D" ? "AD&D" : "Life"} · {fmt(p.naturalDeathBenefit || p.accidentalDeathBenefit || 0)}
                  </p>
                </div>
                <Select
                  value={tagAssignments[i] ?? ""}
                  onValueChange={(v) => setTagAssignments(prev => ({ ...prev, [i]: v }))}
                >
                  <SelectTrigger className="w-36 h-9 shrink-0">
                    <SelectValue placeholder="Who?" />
                  </SelectTrigger>
                  <SelectContent>
                    {people.map(h => (
                      <SelectItem key={h.id} value={h.id}>{h.name}</SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
            ))}
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => { setTagReview(null); setTagAssignments({}); }}>Cancel</Button>
            <Button variant="gold" onClick={confirmTagReview}>Confirm & add</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

    </div>
  );
}
