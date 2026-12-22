import { useState, useCallback, useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { auth, storage } from "@/lib/firebase";
import { ref as storageRef, uploadBytes } from "firebase/storage";
import type { PolicyDocument } from "@/lib/mockData";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Upload, Sparkles, AlertTriangle, Loader2, Check, Search, Save, FileStack, X, CheckCircle2, AlertCircle, Clock, UserPlus, Trash2, ChevronRight, Users, Landmark, Camera as CameraIcon, Receipt, ShieldCheck, GitMerge, Building2, MessageSquareText, Globe, Mail, Copy, ExternalLink } from "lucide-react";
import { Textarea } from "@/components/ui/textarea";
import { AppLauncher } from "@capacitor/app-launcher";
import { CARRIER_PORTALS, searchPortals } from "@/lib/carrierPortals";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { cn } from "@/lib/utils";
import { Policy } from "@/lib/mockData";
import { useToast } from "@/hooks/use-toast";
import { ExtractedPolicyCard, ExtractedPolicy } from "./ExtractedPolicyCard";
import { fileToBase64 } from "@/lib/pdfExtract";
import { Capacitor } from "@capacitor/core";
import { FilePicker } from "@capawesome/capacitor-file-picker";
import { Camera, CameraResultType, CameraSource } from "@capacitor/camera";
import { HouseholdPerson, Relation, newPerson, annualFromHourly } from "@/hooks/useHousehold";
import { buildPeopleContext } from "@/lib/peopleContext";
import { samePerson, singleOwner } from "@/lib/names";
import { buildVerifiedCarrierContext } from "@/lib/carrierLookup";
import { inferEmployerCoverageType } from "@/lib/carrierIntel";
import { usePremium } from "@/hooks/usePremium";
import { UpgradeDialog } from "@/components/UpgradeDialog";
import { maybeRequestReview } from "@/lib/appReview";
import { Markdown } from "@/components/Markdown";
import { redactSensitive } from "@/lib/redact";
import { fileHasSensitivePII } from "@/lib/sensitiveScan";
import { playSound } from "@/lib/sound";
import { invokePlaid } from "@/lib/plaidApi";

const MAX_FILES = 20;
// Free plan: 5 documents total across the whole portfolio.
const FREE_DOC_LIMIT = 5;

// Decode a base64 string (from the native file picker) into a File the rest of the
// pipeline can read with arrayBuffer()/readAsDataURL().
function base64ToFile(base64: string, name: string, mimeType: string): File {
  const binary = atob(base64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return new File([bytes], name, { type: mimeType });
}

interface AddPolicyModalProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** Skip the chooser and jump straight into a flow when opened. */
  initialAction?: "photo" | "paystub" | "docs" | null;
  onPolicyAdded?: (policy: Partial<Policy>) => void;
  existingPolicies?: Policy[];
  onManualAdd?: () => void;
  household?: HouseholdPerson[];
  onHouseholdChange?: (people: HouseholdPerson[]) => Promise<void> | void;
}

type UploadStep = "consent" | "people" | "upload" | "tag" | "analyzing" | "reconcile" | "review"
  | "quickstart"   // employer + pay alone → estimated coverage, no documents
  | "describe"     // plain-words description → extracted draft policy
  | "portal"       // guided: log into your carrier's site, screenshot, upload
  | "request";     // prewritten email to HR / your agent asking for coverage docs

// Per-document tags chosen before analysis. Documents often don't say whose they
// are (e.g. a generic benefits letter) — tagging maps each one to the right
// person AND steers carrier detection to THAT person's employer.
const AUTO_DETECT = "__auto__";
type DocType = "policy" | "paystub";
interface DocTags {
  insured: string;      // household name or AUTO_DETECT
  owner: string;
  beneficiary: string;
  docType: DocType;     // routes to the right analyzer (coverage doc vs paystub)
}

// Best-effort guess of a file's type from its name, so the unified upload can
// pre-route paystubs (and W-2s — Box 12 "C" reveals employer-paid life) to the
// estimator and everything else to the reader.
function guessDocType(file: File): DocType {
  return /pay.?stub|payslip|paycheck|payroll|earnings|adp|workday|gusto|paychex|w[-_ ]?2\b|1095/i.test(file.name)
    ? "paystub"
    : "policy";
}

function buildDocTagContext(tags: DocTags | undefined, household: HouseholdPerson[]): string {
  if (!tags) return "";
  const describe = (name: string) => {
    const h = household.find(p => p.name === name);
    return h?.employer?.trim() ? `${name} (employer: ${h.employer.trim()})` : name;
  };
  const lines: string[] = [];
  if (tags.insured !== AUTO_DETECT) {
    const insureds = tags.insured.split(/\s*&\s*/).map(describe).join(" and ");
    lines.push(`- This document belongs to / insures: ${insureds}`);
  }
  if (tags.owner !== AUTO_DETECT) lines.push(`- Policy owner: ${describe(tags.owner)}`);
  if (tags.beneficiary !== AUTO_DETECT) lines.push(`- Primary beneficiary: ${tags.beneficiary}`);
  if (lines.length === 0) return "";
  return `\n\nDOCUMENT TAGS (user-provided — AUTHORITATIVE for THIS document):
${lines.join("\n")}
- If the document doesn't name the insured/owner, use the tagged person.
- CARRIER: use the TAGGED person's employer — never another family member's — when identifying the group carrier. If the carrier isn't printed, web-search THAT employer's current group life/AD&D underwriter.`;
}

// Constant used as a Select value for "this is a new person not in the household".
// Creating a new person is a LAST RESORT — mapping to someone on file is the default.
const NEW_PERSON = "__new__";
// For non-person entries (trusts, estates, companies) that shouldn't map to anyone.
const KEEP_AS_IS = "__keep__";

type ReconcileRole = "insured" | "owner" | "beneficiary";

// Split "Jane Doe 100%" -> { name: "Jane Doe", suffix: " 100%" }.
// Multi-beneficiary strings ("Jane 50%, John 50%") return null — left untouched.
function splitBeneficiary(raw: string): { name: string; suffix: string } | null {
  if (!raw?.trim()) return null;
  if (/[,&]| and /i.test(raw)) return null;
  const m = raw.match(/^(.*?)(\s*\d+(?:\.\d+)?%\s*)?$/);
  const name = (m?.[1] || "").trim();
  if (!name) return null;
  const pct = (m?.[2] || "").trim();
  return { name, suffix: pct ? ` ${pct}` : "" };
}

// Every distinct person-name across ALL roles (insured, owner, beneficiary),
// with which roles it appears in and on how many policies.
function collectNames(policies: ExtractedPolicy[]): { name: string; roles: ReconcileRole[]; count: number }[] {
  const map = new Map<string, { name: string; roles: Set<ReconcileRole>; count: number }>();
  const add = (raw: string | undefined, role: ReconcileRole) => {
    const name = raw?.trim();
    if (!name) return;
    const key = name.toLowerCase();
    const cur = map.get(key) ?? { name, roles: new Set<ReconcileRole>(), count: 0 };
    cur.roles.add(role);
    cur.count += 1;
    map.set(key, cur);
  };
  // Joint coverage may list several insureds joined with "&" — reconcile each person.
  const addAll = (raw: string | undefined, role: ReconcileRole) =>
    raw?.split(/\s*&\s*/).forEach(part => add(part, role));
  for (const p of policies) {
    addAll(p.insuredName, "insured");
    addAll(p.payerName, "owner");
    const b = splitBeneficiary(p.primaryBeneficiary || "");
    if (b) add(b.name, "beneficiary");
  }
  return [...map.values()].map(v => ({ name: v.name, roles: [...v.roles], count: v.count }));
}

// Find the household member an extracted insured name refers to (by canonical name or nickname).
function matchHousehold(name: string, household: HouseholdPerson[]): HouseholdPerson | undefined {
  if (!name?.trim()) return undefined;
  return household.find(h => {
    if (h.name && samePerson(h.name, name)) return true;
    return (h.nicknames || "")
      .split(",")
      .map(s => s.trim())
      .filter(Boolean)
      .some(nick => samePerson(nick, name));
  });
}

interface FileStatus {
  file: File;
  status: "pending" | "analyzing" | "done" | "error";
  policiesFound: number;
  error?: string;
  previewUrl?: string; // object URL for the tag-step document preview
}

interface ExtractionResult {
  policies: ExtractedPolicy[];
  summary: { totalPolicies: number; insuredPersons: string[]; documentType?: string };
}

// Normalize a string for fuzzy comparison
function normalize(s: string) {
  return s.toLowerCase().replace(/[^a-z0-9]/g, "");
}

// Normalize a policy number — strips leading zeros so "007306177" === "7306177"
function normalizePolicyNumber(s: string): string {
  const base = normalize(s);
  return /^\d+$/.test(base) ? base.replace(/^0+/, "") || "0" : base;
}

// Check if two strings are similar enough to be the same entity
function similar(a: string, b: string): boolean {
  if (!a || !b) return false;
  const na = normalize(a);
  const nb = normalize(b);
  return na === nb || na.includes(nb.slice(0, 6)) || nb.includes(na.slice(0, 6));
}

// samePerson (shared, middle-initial-proof) is imported from @/lib/names.

// Life vs AD&D-only coverage — two policies of different kind are NEVER the same,
// even if they share a policy/group number, insured, and dollar amount.
function coverageKind(p: ExtractedPolicy): "add" | "life" {
  if (p.isAccidentalOnly) return "add";
  if (normalize(p.type || "") === "add") return "add"; // "AD&D" -> "add"
  const hasNatural = (p.naturalDeathBenefit || 0) > 0;
  if (!hasNatural && (p.accidentalDeathBenefit || 0) > 0) return "add";
  return "life";
}

// The headline coverage amount, whichever field carries it.
function benefitOf(p: ExtractedPolicy): number {
  return p.naturalDeathBenefit || p.accidentalDeathBenefit || 0;
}

// Same coverage amount within 2% (kept tight so $322k vs $644k stay distinct).
function sameBenefit(a: ExtractedPolicy, b: ExtractedPolicy): boolean {
  const x = benefitOf(a), y = benefitOf(b);
  if (x <= 0 || y <= 0) return false;
  return Math.abs(x - y) / Math.max(x, y) < 0.02;
}

// Determine if two extracted policies refer to the same real-world policy
function isSamePolicy(a: ExtractedPolicy, b: ExtractedPolicy): boolean {
  // 1) Never merge across coverage kind — Life and AD&D are always separate policies.
  if (coverageKind(a) !== coverageKind(b)) return false;

  // 2) Same employer coverage LINE for the same person: identical tier
  //    (Basic/Supplemental) + insured + coverage kind = ONE policy — even if the
  //    estimated amount or premium differs. This collapses the same deduction
  //    across multiple paystubs (so premiums/policies aren't double-counted) AND
  //    merges a paystub's estimate with the matching line on a coverage document
  //    (the exact amount then wins via the money-max merge). Employers rarely
  //    issue two same-tier lines of the same kind to one person, so this is safe.
  if (
    a.source === "Employer" && b.source === "Employer" &&
    a.employerCoverageType && b.employerCoverageType &&
    a.employerCoverageType === b.employerCoverageType &&
    // Same tier under DIFFERENT employers is different coverage — a spouse's
    // own plan must not collapse into dependent coverage on the partner's
    // plan (found via evals/ big_family scenario).
    (!a.employerName || !b.employerName || similar(a.employerName, b.employerName)) &&
    a.insuredName && b.insuredName && samePerson(a.insuredName, b.insuredName)
  ) {
    return true;
  }

  const numA = a.policyNumber ? normalizePolicyNumber(a.policyNumber) : "";
  const numB = b.policyNumber ? normalizePolicyNumber(b.policyNumber) : "";
  const sameNum = !!numA && !!numB && numA === numB;
  const groupish = a.source === "Employer" || b.source === "Employer";

  // 2) Same policy number:
  if (sameNum) {
    // Individual (personal) policies have a unique number → same number = same policy,
    // even if the insured's name is spelled differently across documents.
    if (!groupish) return true;
    // Employer group certs can share ONE group number across many lines
    // (Basic / Supplemental / Spouse / Child). Only merge if it's truly the same line:
    // same insured AND same coverage amount.
    const sameInsured = !a.insuredName || !b.insuredName || samePerson(a.insuredName, b.insuredName);
    return sameInsured && sameBenefit(a, b);
  }

  // 3) No shared policy number → same carrier + same insured + same amount (and, from rule 1,
  //    same coverage kind). This distinguishes each employer benefits line by amount + insured.
  if (
    a.carrier && b.carrier && similar(a.carrier, b.carrier) &&
    a.insuredName && b.insuredName && samePerson(a.insuredName, b.insuredName) &&
    sameBenefit(a, b)
  ) {
    return true;
  }

  return false;
}

// Count non-null meaningful fields in a policy
function completeness(p: ExtractedPolicy): number {
  return Object.values(p).filter(v => v !== null && v !== undefined && v !== "" && v !== 0).length;
}

// Keep the larger non-zero amount across two documents (a statement's death benefit
// must never be overwritten by a bill's 0 / a loan letter's partial figure).
function maxMoney(a?: number, b?: number): number | undefined {
  const m = Math.max(a || 0, b || 0);
  return m > 0 ? m : (a ?? b);
}

// A policy whose amount was estimated (from a paystub) rather than printed.
function isEstimated(p: ExtractedPolicy): boolean {
  return /estimat/i.test(p.notes || "");
}

// Merge two duplicate policies, keeping the richer data
function mergePolicies(base: ExtractedPolicy, incoming: ExtractedPolicy): ExtractedPolicy {
  // Start from whichever document had more populated fields, then backfill blanks from the other.
  const richer = completeness(incoming) > completeness(base) ? incoming : base;
  const other = richer === incoming ? base : incoming;
  const merged: ExtractedPolicy = { ...other, ...richer, id: base.id };
  for (const key of Object.keys(other) as (keyof ExtractedPolicy)[]) {
    const cur = merged[key];
    const alt = other[key];
    if ((cur === null || cur === undefined || cur === "" || cur === 0) &&
        alt !== null && alt !== undefined && alt !== "" && alt !== 0) {
      (merged as any)[key] = alt;
    }
  }
  // Money fields: if exactly one side is a paystub ESTIMATE and the other is an
  // exact (printed) figure, trust the exact one — a coverage document's stated
  // amount beats a paystub back-of-envelope estimate. Otherwise keep the biggest.
  const bEst = isEstimated(base), iEst = isEstimated(incoming);
  const pickMoney = (bv?: number, iv?: number) => {
    if (bEst !== iEst) {
      const exact = bEst ? iv : bv;
      if (exact && exact > 0) return exact;
    }
    return maxMoney(bv, iv);
  };
  merged.naturalDeathBenefit = pickMoney(base.naturalDeathBenefit, incoming.naturalDeathBenefit);
  merged.accidentalDeathBenefit = pickMoney(base.accidentalDeathBenefit, incoming.accidentalDeathBenefit);
  merged.cashValue = maxMoney(base.cashValue, incoming.cashValue);
  merged.loanBalance = maxMoney(base.loanBalance, incoming.loanBalance);
  // A merged policy keeps the paper trail from BOTH documents.
  merged.sourceFileIdx = [...new Set([...(base.sourceFileIdx || []), ...(incoming.sourceFileIdx || [])])];
  return merged;
}

// Deduplicate and merge a flat list of policies from multiple documents
function deduplicateAndMerge(policies: ExtractedPolicy[]): ExtractedPolicy[] {
  const result: ExtractedPolicy[] = [];
  for (const policy of policies) {
    const existingIdx = result.findIndex(p => isSamePolicy(p, policy));
    if (existingIdx >= 0) {
      result[existingIdx] = mergePolicies(result[existingIdx], policy);
    } else {
      result.push({ ...policy, id: String(Date.now()) + Math.random() });
    }
  }
  return result;
}

const sleep = (ms: number) => new Promise(r => setTimeout(r, ms));

async function analyzeFile(file: File, knownPeople: string[], richContext = "", attempt = 1): Promise<{ policies: ExtractedPolicy[]; analysis?: string; containsSensitive?: boolean }> {
  let bodyPayload: Record<string, string>;
  // Prefer the full household profile (names + employers + relationships) when available;
  // otherwise fall back to the flat list of names gathered in the modal's "people" step.
  const peopleContext = richContext
    ? richContext
    : knownPeople.length > 0
    ? `\n\nKNOWN PEOPLE WITH POLICIES: ${knownPeople.join(", ")}. Map all insured names to exactly one of these people if they clearly refer to the same person (ignore case differences, middle initials, abbreviations).`
    : "";

  // Send the raw file to Claude — PDFs use Claude's native PDF reader (handles scanned
  // docs); images go as image input. Avoids the flaky pdf.js extraction in the WebView.
  const base64 = await fileToBase64(file);
  const documentType = file.type || (file.name.toLowerCase().endsWith(".pdf") ? "application/pdf" : "application/octet-stream");
  bodyPayload = { documentBase64: base64, documentType, fileName: file.name, peopleContext };

  const idToken = await auth.currentUser?.getIdToken() ?? "";
  const response = await fetch(
    `${import.meta.env.VITE_SUPABASE_URL}/functions/v1/parse-policy`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${idToken}`,
      },
      body: JSON.stringify(bodyPayload),
    }
  );

  // Rate limited — wait and retry up to 3 times
  if (response.status === 429 && attempt <= 3) {
    const retryAfter = parseInt(response.headers.get("retry-after") || "15", 10);
    await sleep((retryAfter || 15) * 1000);
    return analyzeFile(file, knownPeople, richContext, attempt + 1);
  }

  if (!response.ok) {
    const err = await response.json().catch(() => ({}));
    throw new Error(err.error || `Failed to analyze document (${response.status})`);
  }

  const result = await response.json();
  if (result.success && result.data?.policies) {
    return {
      policies: result.data.policies,
      analysis: result.data.analysis ?? undefined,
      containsSensitive: !!result.data.containsSensitive,
    };
  }
  return { policies: [] };
}

// Conversational quick-add: a plain-words description goes through the same
// parse-policy extractor as a document — it already accepts documentText.
async function analyzeDescription(text: string, richContext: string): Promise<{ policies: ExtractedPolicy[]; analysis?: string }> {
  const guidance = `\n\nDESCRIPTION-MODE GUIDANCE: the "document" above is the user's OWN-WORDS description typed from memory — not an official document. Extract exactly the policies they describe; never invent extras. Amounts they state are authoritative even if approximate ("about $500k" → 500000). Unknown fields stay null. If they state a salary multiple ("2x my pay"), compute from the household profile salary. Every policy's notes must include "From your description — unverified; upload a document to confirm." Carrier rules still apply (research the group carrier when they name only an employer).`;
  const idToken = await auth.currentUser?.getIdToken() ?? "";
  const response = await fetch(
    `${import.meta.env.VITE_SUPABASE_URL}/functions/v1/parse-policy`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${idToken}` },
      body: JSON.stringify({
        documentText: `USER'S OWN-WORDS DESCRIPTION OF THEIR COVERAGE:\n${text}`,
        fileName: "your description",
        peopleContext: richContext + guidance,
      }),
    }
  );
  if (!response.ok) {
    const err = await response.json().catch(() => ({}));
    throw new Error(err.error || `Couldn't read that description (${response.status})`);
  }
  const result = await response.json();
  if (result.success && result.data?.policies) {
    return { policies: result.data.policies, analysis: result.data.analysis ?? undefined };
  }
  return { policies: [] };
}

function toTitleCase(s: string) {
  return s.toLowerCase().replace(/\b\w/g, c => c.toUpperCase());
}

export function AddPolicyModal({ open, onOpenChange, initialAction = null, onPolicyAdded, existingPolicies = [], onManualAdd, household = [], onHouseholdChange }: AddPolicyModalProps) {
  const [step, setStep] = useState<UploadStep>("consent");
  // "docs" = policy documents via parse-policy; "paystub" = single paystub via
  // parse-paystub with coverage estimation + written analysis.
  const [mode, setMode] = useState<"docs" | "paystub">("docs");
  const [aiAnalysis, setAiAnalysis] = useState<string | null>(null);
  // The analyst couldn't size coverage with high confidence — prompt the user to
  // also upload their official coverage document for an exact figure.
  const [recommendCoverageDoc, setRecommendCoverageDoc] = useState(false);
  // Manual merge (review step): pick two policies that are actually the same.
  const [mergeMode, setMergeMode] = useState(false);
  const [mergeSelect, setMergeSelect] = useState<Set<string>>(new Set());
  // File indexes whose document displayed an SSN/EIN — we analyze them but never
  // store the original file, so sensitive PII can't leak from Storage later.
  const [sensitiveFileIdx, setSensitiveFileIdx] = useState<Set<number>>(new Set());
  const [fileStatuses, setFileStatuses] = useState<FileStatus[]>([]);
  const [isDragging, setIsDragging] = useState(false);
  const [extractedPolicies, setExtractedPolicies] = useState<ExtractedPolicy[]>([]);
  const [isSaving, setIsSaving] = useState(false);
  const [newPersonName, setNewPersonName] = useState("");
  // Reconcile step: map each extracted insured name → a household member (or NEW_PERSON).
  const [assignments, setAssignments] = useState<Record<string, string>>({});
  const [newRelations, setNewRelations] = useState<Record<string, Relation>>({});
  // Tag step: per-document insured/owner/beneficiary chosen before analysis.
  const [fileTags, setFileTags] = useState<Record<number, DocTags>>({});
  const [expandedPreview, setExpandedPreview] = useState<number | null>(null);
  // Quickstart: estimate coverage from employer + pay alone (no documents).
  const [quickPersonId, setQuickPersonId] = useState<string | null>(null);
  const [isEstimating, setIsEstimating] = useState(false);
  // Describe: plain-words policy description.
  const [describeText, setDescribeText] = useState("");
  const [isDescribing, setIsDescribing] = useState(false);
  // Portal: guided carrier-website screenshot flow.
  const [portalQuery, setPortalQuery] = useState("");

  // Rich extractor context from the saved household profile (names + employers + relationships).
  const householdContext = buildPeopleContext(household);

  // Pre-populate known people from the household profile + existing portfolio (deduplicated, title-cased)
  const existingPeople = [...new Map(
    [
      ...household.map(p => p.name),
      ...existingPolicies.filter(p => p.insuredName).map(p => p.insuredName!),
    ]
      .filter(Boolean)
      .map(n => [n.toLowerCase().trim(), toTitleCase(n.trim())])
  ).values()];
  const [knownPeople, setKnownPeople] = useState<string[]>([]);
  const isNative = Capacitor.isNativePlatform();

  const { toast } = useToast();
  const navigate = useNavigate();
  const { unlocked } = usePremium();
  const [showUpgrade, setShowUpgrade] = useState(false);
  // Documents already stored across the whole portfolio count against the free limit.
  const existingDocCount = existingPolicies.reduce((n, p) => n + (p.documents?.length ?? 0), 0);

  // Inline add-member form on the tag step — documents can't be tagged with
  // an insured/owner if the household is empty.
  const [newMemberName, setNewMemberName] = useState("");
  const [newMemberRelation, setNewMemberRelation] = useState<Relation>("self");
  const [newMemberEmployer, setNewMemberEmployer] = useState("");
  const [newMemberTitle, setNewMemberTitle] = useState("");
  const [newMemberSalary, setNewMemberSalary] = useState("");
  const [newMemberPayType, setNewMemberPayType] = useState<"salary" | "hourly">("salary");
  const [newMemberRate, setNewMemberRate] = useState("");
  const [newMemberHours, setNewMemberHours] = useState("");
  const [newMemberBonus, setNewMemberBonus] = useState("");
  const [newMemberAge, setNewMemberAge] = useState("");
  const [addingMember, setAddingMember] = useState(false);

  // The annual figure the new member will be saved with — typed directly, or
  // annualized from the hourly rate (rate × hrs/wk × 52).
  const newMemberAnnual = newMemberPayType === "hourly"
    ? (() => { const a = annualFromHourly(newMemberRate, newMemberHours); return a ? `$${a.toLocaleString()}` : ""; })()
    : newMemberSalary;


  const addHouseholdMember = async () => {
    const name = toTitleCase(newMemberName.trim());
    if (!name) return;
    if (household.some(h => h.name.toLowerCase() === name.toLowerCase())) {
      setNewMemberName("");
      return;
    }
    // Employer + pay + age are what let the AI identify the group carrier,
    // size "2× pay" coverage, and run the GTL/imputed-income math — required for
    // working adults, optional for kids. Hourly wage counts: it annualizes.
    if (newMemberRelation !== "child" && (!newMemberEmployer.trim() || !newMemberAnnual.trim() || !newMemberAge.trim())) {
      toast({
        title: "Add employer, pay, and age",
        description: "We need this person's employer, pay (salary or hourly), and age to analyze their coverage accurately.",
        variant: "destructive",
      });
      return;
    }
    // Free plan covers one household member; more is premium.
    if (!unlocked && household.length >= 1) {
      setShowUpgrade(true);
      return;
    }
    // Build cleanly — only include employer/salary when actually provided, so
    // we never write `undefined` fields.
    const person: HouseholdPerson = { ...newPerson(newMemberRelation), name };
    if (newMemberEmployer.trim()) person.employer = newMemberEmployer.trim();
    if (newMemberAnnual.trim()) person.salary = newMemberAnnual.trim();
    if (newMemberPayType === "hourly" && newMemberRate.trim()) {
      person.payType = "hourly";
      person.hourlyRate = newMemberRate.trim();
      if (newMemberHours.trim()) person.hoursPerWeek = newMemberHours.trim();
    }
    if (newMemberBonus.trim()) person.bonusPct = newMemberBonus.trim();
    if (newMemberAge.trim()) person.age = newMemberAge.trim();

    setAddingMember(true);
    // Optimistic: the local household updates synchronously inside
    // onHouseholdChange, so clear the form and confirm right away instead of
    // blocking on the server round-trip (which can hang while offline).
    Promise.resolve(onHouseholdChange?.([...household, person]))
      .then(() => {
        toast({ title: "Added to household", description: `${name} was added.` });
      })
      .catch(() => {
        toast({ title: "Couldn't save household member", description: "Please try again.", variant: "destructive" });
      })
      .finally(() => setAddingMember(false));

    setNewMemberName("");
    setNewMemberEmployer("");
    setNewMemberSalary("");
    setNewMemberRate("");
    setNewMemberHours("");
    setNewMemberBonus("");
    setNewMemberAge("");
    setNewMemberRelation(household.length === 0 ? "spouse" : "child");
  };

  // QUICKSTART — no documents: research the employer's group plan (DOL filings
  // + published benefits) and estimate the coverage this person likely has.
  // Results flow into the SAME reconcile/review/save pipeline as documents.
  const runQuickstart = async () => {
    const eligible = household.filter(h => h.relation !== "child" && h.employer?.trim() && h.salary?.trim());
    const person = household.find(h => h.id === quickPersonId) ?? (eligible.length === 1 ? eligible[0] : undefined);
    if (!person?.employer?.trim() || !person?.salary?.trim()) {
      toast({ title: "Employer and pay needed", description: "Pick a person with an employer and salary (or hourly wage) on file.", variant: "destructive" });
      return;
    }
    setIsEstimating(true);
    setAiAnalysis(null);
    try {
      let carrierContext = "";
      try { carrierContext = await buildVerifiedCarrierContext([person.employer]); } catch { /* extractor web-searches instead */ }
      // Job flow: start returns instantly with an id, then we poll — research
      // can outlive the WebView's ~60s fetch timeout, so we never block on it.
      const { data: startRes, error: startErr } = await invokePlaid("estimate-benefits", {
        action: "start",
        person: {
          name: person.name, employer: person.employer, title: person.title,
          salary: person.salary, bonusPct: person.bonusPct, age: person.age,
        },
        carrierContext,
        peopleContext: buildPeopleContext(household),
      });
      if (startErr || !startRes?.success || !startRes?.jobId) {
        throw new Error(startErr?.message || startRes?.error || "Couldn't start the estimate");
      }
      let res: any = null;
      for (let i = 0; i < 45; i++) { // up to ~3 minutes
        await sleep(4000);
        const { data: poll } = await invokePlaid("estimate-benefits", { action: "poll", jobId: startRes.jobId });
        if (poll?.status === "done") { res = poll; break; }
        if (poll?.status === "error") throw new Error(poll.error || "Estimation failed");
      }
      if (!res) throw new Error("The research is taking unusually long — please try again.");
      const policies: ExtractedPolicy[] = (res.data.policies ?? []).map((p: ExtractedPolicy) => ({ ...p, sourceFileIdx: [] }));
      setAiAnalysis(res.data.analysis ?? null);
      setRecommendCoverageDoc(true);
      if (policies.length === 0) {
        toast({
          title: "Couldn't confirm a group plan",
          description: `We couldn't verify ${person.employer}'s group life plan. A paystub or benefits doc will nail it down.`,
        });
        if (res.data.analysis) setStep("review"); // show the research even with no policies
        return;
      }
      processExtracted(policies);
    } catch (err) {
      toast({
        variant: "destructive",
        title: "Estimation failed",
        description: err instanceof Error ? err.message : "Please try again.",
      });
    } finally {
      setIsEstimating(false);
    }
  };

  // DESCRIBE — plain words in, draft policies out, via the existing extractor.
  const runDescribe = async () => {
    const text = describeText.trim();
    if (!text) return;
    setIsDescribing(true);
    setAiAnalysis(null);
    try {
      const r = await analyzeDescription(text, householdContext);
      const policies = r.policies.map(p => ({ ...p, sourceFileIdx: [] as number[] }));
      setAiAnalysis(r.analysis ?? null);
      if (policies.length === 0) {
        toast({
          title: "Couldn't find a policy in that",
          description: "Add a bit more — carrier or employer, rough coverage amount, who's insured.",
          variant: "destructive",
        });
        return;
      }
      processExtracted(policies);
    } catch (err) {
      toast({
        variant: "destructive",
        title: "Couldn't read that",
        description: err instanceof Error ? err.message : "Please try again.",
      });
    } finally {
      setIsDescribing(false);
    }
  };

  // Open a carrier link the way iOS treats a tapped link: UIApplication.openURL
  // honors universal links, so the carrier's OFFICIAL APP opens when installed
  // and Safari opens the website when it isn't. (An in-app browser would never
  // trigger the app.) Web falls back to a new tab.
  const openCarrierSite = (url: string) => {
    if (isNative) { AppLauncher.openUrl({ url }); } else { window.open(url, "_blank", "noopener"); }
  };

  const resetState = useCallback(() => {
    setStep("consent");
    setMode("docs");
    setAiAnalysis(null);
    setFileStatuses(prev => {
      prev.forEach(f => f.previewUrl && URL.revokeObjectURL(f.previewUrl));
      return [];
    });
    setExtractedPolicies([]);
    setIsSaving(false);
    setKnownPeople([]);
    setNewPersonName("");
    setAssignments({});
    setNewRelations({});
    setFileTags({});
    setExpandedPreview(null);
    setRecommendCoverageDoc(false);
    setMergeMode(false);
    setMergeSelect(new Set());
    setNewMemberName("");
    setNewMemberEmployer("");
    setNewMemberTitle("");
    setNewMemberSalary("");
    setNewMemberRate("");
    setNewMemberHours("");
    setNewMemberBonus("");
    setNewMemberAge("");
    setSensitiveFileIdx(new Set());
    setQuickPersonId(null);
    setIsEstimating(false);
    setDescribeText("");
    setIsDescribing(false);
    setPortalQuery("");
  }, []);

  // Deep-link: header menu opens the modal already inside a flow.
  useEffect(() => {
    if (!open || !initialAction) return;
    if (initialAction === "paystub") {
      setMode("paystub");
      setStep("upload");
    } else if (initialAction === "docs") {
      setMode("docs");
      setKnownPeople(existingPeople);
      setStep("upload");
    } else if (initialAction === "photo") {
      setMode("docs");
      if (isNative) { handleCameraPick(); } else { setStep("upload"); }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [open, initialAction]);

  const handleClose = useCallback(() => {
    resetState();
    onOpenChange(false);
  }, [onOpenChange, resetState]);

  const updateFileStatus = (index: number, update: Partial<FileStatus>) => {
    setFileStatuses(prev => prev.map((f, i) => i === index ? { ...f, ...update } : f));
  };

  // Step 1 of upload: stash the files and go to the TAG step, where the user maps
  // each document to a person before any analysis runs. Documents frequently don't
  // say whose they are — tagging prevents e.g. a spouse's benefits letter being read
  // through the account holder's employer/carrier.
  const handleFilesSelected = (selectedFiles: File[]) => {
    let valid = selectedFiles.filter(isValidFileType).slice(0, MAX_FILES);
    if (valid.length === 0) return;

    // Free plan allows FREE_DOC_LIMIT documents across the portfolio.
    if (!unlocked) {
      const remaining = FREE_DOC_LIMIT - existingDocCount;
      if (remaining <= 0) {
        setShowUpgrade(true);
        return;
      }
      if (valid.length > remaining) {
        valid = valid.slice(0, remaining);
        toast({
          title: `Free plan includes ${FREE_DOC_LIMIT} documents`,
          description: `Keeping the first ${remaining} — unlock premium for unlimited uploads.`,
        });
      }
    }

    // Unified flow: every file (paystubs, benefits letters, coverage docs,
    // policy statements) goes to the TAG step, where each is mapped to a person
    // and classified as a paystub or a coverage/policy doc. Analysis then routes
    // each file to the right analyzer and merges the results — so a paystub and
    // an official coverage doc uploaded together produce ONE reconciled result.
    const statuses: FileStatus[] = valid.map(file => ({
      file, status: "pending", policiesFound: 0,
      previewUrl: URL.createObjectURL(file),
    }));
    setFileStatuses(statuses);
    const tags: Record<number, DocTags> = {};
    valid.forEach((file, i) => {
      // If launched as "Upload Paystub", default all to paystub; otherwise guess
      // from the filename (the user can override per file in the tag step).
      const docType: DocType = mode === "paystub" ? "paystub" : guessDocType(file);
      tags[i] = { insured: AUTO_DETECT, owner: AUTO_DETECT, beneficiary: AUTO_DETECT, docType };
    });
    setFileTags(tags);
    setExpandedPreview(null);
    setStep("tag");
  };

  // Remove a document from the tag step so it isn't analyzed (reindexes the tags).
  const removeTaggedFile = (idx: number) => {
    setFileStatuses(prev => {
      const removed = prev[idx];
      if (removed?.previewUrl) URL.revokeObjectURL(removed.previewUrl);
      const next = prev.filter((_, i) => i !== idx);
      if (next.length === 0) setStep("upload");
      return next;
    });
    setFileTags(prev => {
      const next: Record<number, DocTags> = {};
      Object.entries(prev).forEach(([k, v]) => {
        const i = Number(k);
        if (i < idx) next[i] = v;
        else if (i > idx) next[i - 1] = v;
      });
      return next;
    });
    setExpandedPreview(cur =>
      cur === null || cur === idx ? null : cur > idx ? cur - 1 : cur
    );
  };

  // Analyze ONE paystub via the specialist estimator. Returns its results so the
  // unified pipeline can merge them with coverage-document results.
  const analyzeOnePaystub = async (
    file: File,
    people: HouseholdPerson[],
    verifiedCarrierContext: string,
    personName?: string,
  ): Promise<{ policies: ExtractedPolicy[]; analysis?: string; containsSensitive?: boolean; recommendCoverageDoc?: boolean }> => {
    const base64 = await fileToBase64(file);
    const documentType = file.type || (file.name.toLowerCase().endsWith(".pdf") ? "application/pdf" : "image/jpeg");
    const person = personName && personName !== AUTO_DETECT ? people.find(p => p.name === personName) : undefined;
    const personHint = person
      ? `\n\nThis paystub belongs to ${person.name}` +
        `${person.employer ? `, employed by ${person.employer}` : ""}` +
        `${person.title ? `, job title ${person.title}` : ""}` +
        `${person.salary ? `, annual BASE salary ${person.salary}` : ""}` +
        `${person.bonusPct ? `, target bonus ${person.bonusPct}% of base` : ""}` +
        `${person.age ? `, age ${person.age}` : ""}. Use these facts directly — do not re-derive them. Anchor any salary-multiple coverage to the base salary (use base+bonus only if the plan defines earnings that way). The job title hints at the plan tier (executives/senior roles often have higher supplemental caps or base+bonus earnings definitions).`
      : "";
    const { data: res, error } = await invokePlaid("parse-paystub", {
      documentBase64: base64,
      documentType,
      fileName: file.name,
      peopleContext: buildPeopleContext(people) + personHint + verifiedCarrierContext,
    });
    if (error || !res?.success) throw new Error(error?.message || res?.error || "Paystub analysis failed");
    return {
      policies: res.data.policies ?? [],
      analysis: res.data.analysis ?? undefined,
      containsSensitive: !!res.data.containsSensitive,
      recommendCoverageDoc: !!res.data.recommendCoverageDoc || res.data.overallConfidence === "low",
    };
  };

  // Step 2: run the analysis with each document's tags steering extraction.
  const startAnalysis = async () => {
    const files = fileStatuses.map(f => f.file);
    if (files.length === 0) return;
    setStep("analyzing");

    // Look up each household employer's group life carrier in the DOL filings
    // database first — authoritative and instant; web search stays as fallback
    // for employers that file under unrecognizable legal entity names.
    let verifiedCarrierContext = "";
    try {
      verifiedCarrierContext = await buildVerifiedCarrierContext(
        household.map(h => h.employer || "").filter(Boolean)
      );
    } catch { /* lookup unavailable — extractor falls back to web search */ }

    const allPolicies: ExtractedPolicy[] = [];
    const analyses: string[] = [];
    const sensitive = new Set<number>();
    let recommendDoc = false;
    setAiAnalysis(null);
    setRecommendCoverageDoc(false);

    // Process files sequentially with a pause to avoid Claude rate limits.
    // Each file is routed to the right analyzer by its tagged type: paystubs to
    // the coverage estimator, everything else to the document reader. Results
    // merge downstream, so a paystub + its coverage doc reconcile into one.
    for (let i = 0; i < files.length; i++) {
      if (i > 0) await sleep(3000); // 3s gap between files
      updateFileStatus(i, { status: "analyzing" });
      try {
        const tag = fileTags[i];
        let policies: ExtractedPolicy[] = [];
        let analysis: string | undefined;
        let containsSensitive = false;

        if (tag?.docType === "paystub") {
          const r = await analyzeOnePaystub(files[i], household, verifiedCarrierContext, tag.insured);
          policies = r.policies;
          analysis = r.analysis;
          containsSensitive = !!r.containsSensitive;
          if (r.recommendCoverageDoc) recommendDoc = true;
        } else {
          const docContext = buildDocTagContext(tag, household);
          const r = await analyzeFile(files[i], knownPeople, householdContext + verifiedCarrierContext + docContext);
          policies = r.policies;
          analysis = r.analysis;
          containsSensitive = !!r.containsSensitive;
        }

        // Remember which uploaded file each policy came from (its paper trail).
        allPolicies.push(...policies.map(p => ({ ...p, sourceFileIdx: [i] })));
        // A document showing an SSN/EIN is analyzed but never stored.
        if (containsSensitive) sensitive.add(i);
        // Collect the per-document analysis (carrier verification + coverage math).
        if (analysis?.trim()) {
          analyses.push(files.length > 1 ? `### ${files[i].name}\n\n${analysis.trim()}` : analysis.trim());
        }
        updateFileStatus(i, { status: "done", policiesFound: policies.length });
      } catch (err) {
        updateFileStatus(i, {
          status: "error",
          error: err instanceof Error ? err.message : "Analysis failed",
        });
      }
    }

    setAiAnalysis(analyses.length > 0 ? analyses.join("\n\n---\n\n") : null);
    setSensitiveFileIdx(sensitive);
    setRecommendCoverageDoc(recommendDoc);
    processExtracted(allPolicies);
  };

  // Shared post-analysis pipeline: dedupe, drop already-saved policies, seed
  // the reconcile step. Used by both the documents flow and the paystub flow.
  const processExtracted = (allPolicies: ExtractedPolicy[]) => {
    // Deduplicate within the new batch
    const unified = deduplicateAndMerge(allPolicies);
    const batchDupes = allPolicies.length - unified.length;

    // Convert existing portfolio policies to ExtractedPolicy shape for comparison
    const existingAsExtracted: ExtractedPolicy[] = existingPolicies.map(p => ({
      id: p.id,
      carrier: p.carrier,
      policyNumber: p.policyNumber,
      type: p.type,
      source: p.source,
      employerName: p.employerName,
      insuredName: p.insuredName || "",
      naturalDeathBenefit: p.naturalDeathBenefit || p.deathBenefit,
      accidentalDeathBenefit: p.accidentalDeathBenefit,
      cashValue: p.cashValue,
      loanBalance: p.loanBalance,
      monthlyPremium: p.monthlyPremium,
      primaryBeneficiary: p.primaryBeneficiary,
    } as ExtractedPolicy));

    // Filter out policies already in portfolio
    const genuinelyNew = unified.filter(
      newP => !existingAsExtracted.some(ex => isSamePolicy(ex, newP))
    );
    const alreadyExist = unified.length - genuinelyNew.length;

    // Only offer genuinely-new policies to save — skip ones already in the portfolio
    // (deduped both within this batch and against everything already saved).
    setExtractedPolicies(genuinelyNew);

    // Reconcile EVERY person name (insured, owner, beneficiary) against the household
    // BEFORE ingesting anything. Matches are pre-selected; unmatched names force an
    // explicit choice — creating a new person is a last resort, never the default.
    const found = collectNames(genuinelyNew);
    const defaults: Record<string, string> = {};
    for (const f of found) {
      const m = matchHousehold(f.name, household);
      defaults[f.name] = m ? m.name : ""; // "" = user must pick someone
    }
    setAssignments(defaults);
    setNewRelations({});

    setStep(genuinelyNew.length > 0 ? "reconcile" : "review");

    if (unified.length === 0) {
      toast({
        title: "No policies found",
        description: "We couldn't read any policies from that document. Try a clearer scan or a different file.",
        variant: "destructive",
      });
    } else if (genuinelyNew.length === 0) {
      toast({
        title: "Already in your portfolio",
        description: `All ${unified.length} ${unified.length === 1 ? "policy" : "policies"} found ${unified.length === 1 ? "is" : "are"} already saved — nothing new to add.`,
      });
    } else {
      const skipped = alreadyExist > 0
        ? ` (${alreadyExist} already in your portfolio ${alreadyExist === 1 ? "was" : "were"} skipped)`
        : "";
      toast({
        title: "Analysis Complete",
        description: `Found ${genuinelyNew.length} new ${genuinelyNew.length === 1 ? "policy" : "policies"}${skipped}.`,
      });
    }
  };

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault();
    setIsDragging(false);
    const files = Array.from(e.dataTransfer.files);
    handleFilesSelected(files);
  };

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || []);
    handleFilesSelected(files);
  };

  // Native: take a photo of a document (or grab one from the photo library).
  const handleCameraPick = async () => {
    try {
      // Ask for permission up front so a denied state gives a clear message
      // instead of silently doing nothing.
      try {
        const status = await Camera.checkPermissions();
        if (status.camera !== "granted" || status.photos !== "granted") {
          const req = await Camera.requestPermissions({ permissions: ["camera", "photos"] });
          if (req.camera === "denied" && req.photos === "denied") {
            toast({
              variant: "destructive",
              title: "Camera access is off",
              description: "Enable Camera & Photos for Policy Blackbox in Settings, then try again.",
            });
            return;
          }
        }
      } catch { /* some platforms don't implement checkPermissions — proceed */ }

      const photo = await Camera.getPhoto({
        source: CameraSource.Prompt, // user chooses Camera vs Photo Library
        resultType: CameraResultType.Base64,
        quality: 90,
        correctOrientation: true,
      });
      if (!photo.base64String) return;
      const ext = (photo.format || "jpeg").toLowerCase();
      const file = base64ToFile(
        photo.base64String,
        `photo-${Date.now()}.${ext}`,
        ext === "png" ? "image/png" : "image/jpeg",
      );
      handleFilesSelected([file]);
    } catch (err: any) {
      // "User cancelled photos app" / "cancelled" — that's not an error.
      const msg = String(err?.message ?? err ?? "");
      if (/cancel/i.test(msg)) return;
      toast({
        variant: "destructive",
        title: "Couldn't open the camera",
        description: msg || "Please try again, or use Upload instead.",
      });
    }
  };

  // Native (iOS/Android): open the system document picker so users can select one or
  // more PDFs/images from Files & iCloud — the HTML file input is unreliable in the WebView.
  const handleNativePick = async () => {
    try {
      // Do NOT set `limit` — the plugin only accepts 0 or 1, and setting it makes
      // `types` be ignored AND forces single selection. Omitting it = unlimited multi-select.
      const result = await FilePicker.pickFiles({
        types: ["application/pdf", "image/png", "image/jpeg", "image/webp"],
        readData: true,
      });
      const files = result.files
        .filter(f => f.data)
        .map(f => base64ToFile(f.data!, f.name ?? "document", f.mimeType || "application/octet-stream"))
        .slice(0, MAX_FILES);
      if (files.length > 0) handleFilesSelected(files);
    } catch {
      // Picker dismissed/cancelled — nothing to do.
    }
  };

  const handleUpdatePolicy = (id: string, updates: Partial<ExtractedPolicy>) => {
    setExtractedPolicies(prev => prev.map(p => p.id === id ? { ...p, ...updates } : p));
  };

  const handleDeletePolicy = (id: string) => {
    setExtractedPolicies(prev => prev.filter(p => p.id !== id));
    toast({ title: "Policy Removed" });
  };

  // Manual "these are the same policy" merge on the review step, for when the
  // automatic dedup misses (e.g. two very different-looking documents).
  const toggleMergeSelect = (id: string) => {
    setMergeSelect(prev => {
      const next = new Set(prev);
      if (next.has(id)) next.delete(id);
      else if (next.size < 2) next.add(id);
      return next;
    });
  };
  const handleMergeSelected = () => {
    const [aId, bId] = [...mergeSelect];
    const a = extractedPolicies.find(p => p.id === aId);
    const b = extractedPolicies.find(p => p.id === bId);
    if (!a || !b) return;
    const merged = mergePolicies(a, b); // keeps a's id
    setExtractedPolicies(prev => prev.filter(p => p.id !== bId).map(p => (p.id === aId ? merged : p)));
    setMergeSelect(new Set());
    setMergeMode(false);
    toast({ title: "Merged into one policy", description: "Combined the details from both and kept the exact amounts." });
  };

  // Apply the person mappings chosen on the reconcile screen, then continue to review.
  const applyReconcile = async () => {
    // Rewrite insured, owner, AND beneficiary names to the chosen canonical household
    // names, so every document spelling collapses onto one person on file.
    const assignLower = new Map(Object.entries(assignments).map(([k, v]) => [k.trim().toLowerCase(), v]));
    // Map each person in the string (joint insureds are joined with "&") to the
    // chosen canonical name; returns undefined when nothing changed.
    const resolve = (raw?: string): string | undefined => {
      if (!raw) return undefined;
      let changed = false;
      const mapped = raw.split(/\s*&\s*/).map(part => {
        const v = assignLower.get(part.trim().toLowerCase());
        if (v && v !== NEW_PERSON && v !== KEEP_AS_IS) { changed = true; return v; }
        return part.trim();
      });
      return changed ? mapped.join(" & ") : undefined;
    };
    setExtractedPolicies(prev => prev.map(p => {
      const b = splitBeneficiary(p.primaryBeneficiary || "");
      const bene = b ? resolve(b.name) : undefined;
      return {
        ...p,
        insuredName: resolve(p.insuredName) ?? p.insuredName,
        payerName: resolve(p.payerName) ?? p.payerName,
        primaryBeneficiary: bene && b ? `${bene}${b.suffix}` : p.primaryBeneficiary,
      };
    }));

    // Persist any names the user chose to keep as brand-new household members.
    const toCreate = Object.entries(assignments)
      .filter(([, t]) => t === NEW_PERSON)
      .map(([name]) => name.trim())
      .filter(Boolean);
    if (toCreate.length && onHouseholdChange) {
      const existingLower = new Set(household.map(h => h.name.toLowerCase()));
      const additions = toCreate
        .filter(n => !existingLower.has(n.toLowerCase()))
        .map(n => ({ ...newPerson(newRelations[n] || "other"), name: n }));
      if (additions.length) {
        try { await onHouseholdChange([...household, ...additions]); } catch { /* non-fatal */ }
      }
    }
    setStep("review");
  };

  const handleSaveAll = async () => {
    if (extractedPolicies.length === 0) return;
    setIsSaving(true);
    try {
      // Upload each source document once to Storage, so every policy keeps its
      // paper trail (statements, bills, letters) viewable later.
      const usedIdx = [...new Set(extractedPolicies.flatMap(p => p.sourceFileIdx || []))];
      const uploadedDocs = new Map<number, PolicyDocument>();
      const uid = auth.currentUser?.uid;
      let skippedSensitive = 0;
      if (uid) {
        for (const idx of usedIdx) {
          const file = fileStatuses[idx]?.file;
          if (!file) continue;
          // Privacy: a document that displayed an SSN/EIN is analyzed but NEVER
          // stored — the extracted data (already scrubbed) is kept, the original
          // file is discarded so the PII can't leak from Storage. Two gates:
          //   1) the AI's containsSensitive flag (covers PDFs + images), and
          //   2) a client-side regex backstop over the PDF text (catches SSNs
          //      the model may have missed). Either one blocks storage.
          const flaggedByAI = sensitiveFileIdx.has(idx);
          const flaggedByScan = !flaggedByAI && (await fileHasSensitivePII(file));
          if (flaggedByAI || flaggedByScan) { skippedSensitive++; continue; }
          try {
            const path = `users/${uid}/policy-docs/${Date.now()}-${idx}-${file.name.replace(/[^\w.\-]/g, "_")}`;
            const r = storageRef(storage, path);
            await uploadBytes(r, file, { contentType: file.type || "application/pdf" });
            // Store only the storage PATH — never a public download URL. Viewing
            // fetches the file through the authenticated SDK, gated by Storage
            // rules, so a leaked Firestore record can't expose the document.
            uploadedDocs.set(idx, { name: file.name, path, uploadedAt: new Date().toISOString() });
          } catch (err) {
            console.error("Document upload failed (policy still saved):", err);
          }
        }
      }

      let savedCount = 0;
      for (const policy of extractedPolicies) {
        const policyData: Partial<Policy> = {
          carrier: policy.carrier || "Unknown Carrier",
          policyNumber: policy.policyNumber || undefined,
          type: (policy.type as Policy["type"]) || "Term",
          source: policy.source || "Personal",
          employerName: policy.employerName || undefined,
          employerCoverageType: inferEmployerCoverageType(policy) ?? undefined,
          // Prefer the explicit paid-by from analysis; otherwise derive it from
          // isEmployerPaid so the tag is reliable for document-extracted policies.
          premiumPaidBy:
            (policy as any).premiumPaidBy
            ?? ((policy as any).isEmployerPaid === true ? "Employer"
               : (policy as any).isEmployerPaid === false ? "Employee"
               : undefined),
          isEmployerPaid: (policy as any).isEmployerPaid ?? undefined,
          insuredName: policy.insuredName || "Unknown",
          payerName: singleOwner(policy.payerName) || policy.insuredName || "Self",
          deathBenefit: policy.naturalDeathBenefit || policy.accidentalDeathBenefit || 0,
          naturalDeathBenefit: policy.naturalDeathBenefit || 0,
          accidentalDeathBenefit: policy.accidentalDeathBenefit || policy.naturalDeathBenefit || 0,
          cashValue: policy.cashValue || 0,
          loanBalance: policy.loanBalance || 0,
          monthlyPremium: policy.monthlyPremium || 0,
          weeklyPremium: policy.weeklyPremium || undefined,
          annualPremium: policy.annualPremium || (policy.monthlyPremium || 0) * 12,
          primaryBeneficiary: policy.primaryBeneficiary || undefined,
          secondaryBeneficiary: policy.secondaryBeneficiary || undefined,
          issueDate: policy.issueDate || undefined,
          expirationDate: policy.expirationDate || undefined,
          isAccidentalOnly: policy.isAccidentalOnly || false,
          status: "Active",
          notes: policy.notes ? redactSensitive(policy.notes) : undefined,
          // Save the AI analysis with the policy (redacted) so it stays viewable
          // on the policy later, like its documents.
          analysis: aiAnalysis ? redactSensitive(aiAnalysis) : undefined,
          documents: (policy.sourceFileIdx || [])
            .map(i => uploadedDocs.get(i))
            .filter((d): d is PolicyDocument => !!d),
        };
        if (onPolicyAdded) {
          await onPolicyAdded(policyData);
          savedCount++;
        }
      }
      // Celebrate the very first policy on file; a quieter confirm after that.
      if (savedCount > 0) playSound(existingPolicies.length === 0 ? "success" : "saved");
      toast({
        title: "Policies Saved",
        description:
          `Added ${savedCount} ${savedCount === 1 ? "policy" : "policies"} to your portfolio.` +
          (skippedSensitive > 0
            ? ` For your security, ${skippedSensitive} document${skippedSensitive === 1 ? "" : "s"} containing an SSN/EIN ${skippedSensitive === 1 ? "was" : "were"} analyzed but not stored.`
            : ""),
      });
      handleClose();
      if (savedCount > 0) maybeRequestReview();
    } catch (err) {
      toast({ variant: "destructive", title: "Save Failed", description: "Failed to save policies. Please try again." });
    } finally {
      setIsSaving(false);
    }
  };

  const doneCount = fileStatuses.filter(f => f.status === "done").length;
  const errorCount = fileStatuses.filter(f => f.status === "error").length;
  const totalCount = fileStatuses.length;

  return (
    <Dialog open={open} onOpenChange={handleClose}>
      <DialogContent className={cn(
        "glass-card border-border/50 flex flex-col max-h-[90vh] overflow-hidden",
        step === "review" ? "sm:max-w-2xl" : "sm:max-w-lg"
      )}>

        {/* CHOOSER — upload and bank-connect are equal first-class paths */}
        {step === "consent" && (
          <>
            <DialogHeader>
              <DialogTitle className="font-display text-xl">Add a Policy</DialogTitle>
              <DialogDescription>Start with just your employer — or bring in documents, accounts, and more.</DialogDescription>
            </DialogHeader>
            <div className="space-y-3 py-3 overflow-y-auto">
              {/* Hero: the linear guided path — household → estimates → documents → bank */}
              <button
                onClick={() => { handleClose(); navigate("/guided-setup"); }}
                className="w-full rounded-xl border-2 border-primary/60 bg-primary/5 p-4 text-left hover:border-primary transition-colors"
              >
                <div className="flex items-center gap-3">
                  <div className="w-11 h-11 rounded-lg bg-primary flex items-center justify-center shrink-0">
                    <Sparkles className="w-5 h-5 text-primary-foreground" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="font-semibold text-foreground">Guided setup <span className="text-[10px] font-bold uppercase tracking-wide text-primary ml-1">Recommended</span></p>
                    <p className="text-xs text-muted-foreground mt-0.5">The complete picture in minutes: household → instant estimates → documents → bank.</p>
                  </div>
                  <ChevronRight className="w-4 h-4 text-muted-foreground shrink-0" />
                </div>
              </button>

              {[
                {
                  icon: <Building2 className="w-5 h-5 text-primary" />,
                  title: "Start with just your employer",
                  sub: "No documents needed — employer + pay is enough for a first estimate of your work coverage.",
                  onClick: () => setStep("quickstart"),
                },
                {
                  icon: <Upload className="w-5 h-5 text-primary" />,
                  title: "Upload anything",
                  sub: "Policy documents, paystubs, W-2s, photos — or take one now. Our AI reads them all.",
                  onClick: () => {
                    setMode("docs");
                    setKnownPeople(existingPeople);
                    setStep("upload");
                  },
                },
                {
                  icon: <Landmark className="w-5 h-5 text-primary" />,
                  title: "Connect your bank or insurer",
                  sub: "Find premiums you're already paying · Powered by Plaid",
                  onClick: () => { handleClose(); navigate("/bank-connect"); },
                },
              ].map(opt => (
                <button
                  key={opt.title}
                  onClick={opt.onClick}
                  className="w-full rounded-xl border border-border p-4 text-left hover:border-primary/50 transition-colors"
                >
                  <div className="flex items-center gap-3">
                    <div className="w-11 h-11 rounded-lg bg-primary/15 flex items-center justify-center shrink-0">
                      {opt.icon}
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className="font-semibold text-foreground">{opt.title}</p>
                      <p className="text-xs text-muted-foreground mt-0.5">{opt.sub}</p>
                    </div>
                    <ChevronRight className="w-4 h-4 text-muted-foreground shrink-0" />
                  </div>
                </button>
              ))}

              {/* Lighter-weight ways in — one-line rows */}
              <div className="rounded-xl border border-border divide-y divide-border overflow-hidden">
                {[
                  { icon: <MessageSquareText className="w-4 h-4 text-primary" />, label: "Describe a policy in your own words", onClick: () => setStep("describe") },
                  { icon: <Globe className="w-4 h-4 text-primary" />, label: "Grab it from your carrier's website", onClick: () => setStep("portal") },
                  { icon: <Mail className="w-4 h-4 text-primary" />, label: "Ask HR or your agent to send it", onClick: () => setStep("request") },
                ].map(row => (
                  <button
                    key={row.label}
                    onClick={row.onClick}
                    className="w-full flex items-center gap-3 px-4 py-3 text-left hover:bg-primary/5 transition-colors"
                  >
                    <span className="shrink-0">{row.icon}</span>
                    <span className="flex-1 text-sm text-foreground">{row.label}</span>
                    <ChevronRight className="w-4 h-4 text-muted-foreground shrink-0" />
                  </button>
                ))}
              </div>

              <p className="text-[11px] text-muted-foreground/70 px-1">
                Documents are processed by Claude AI (Anthropic) to extract policy details — used
                only for analysis, never stored by Anthropic. Bank access via Plaid is read-only.
              </p>
            </div>

            <div className="flex items-center justify-between pt-2 border-t border-border/50">
              <Link
                to="/carrier-finder"
                onClick={() => onOpenChange(false)}
                className="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-foreground transition-colors"
              >
                <Search className="w-4 h-4" />
                Find carrier info
              </Link>
              {onManualAdd && (
                <button
                  onClick={() => { onOpenChange(false); onManualAdd(); }}
                  className="text-sm text-muted-foreground hover:text-foreground transition-colors"
                >
                  <span className="underline">Add manually</span>
                </button>
              )}
            </div>
          </>
        )}

        {/* QUICKSTART — employer + pay alone, no documents */}
        {step === "quickstart" && (() => {
          const eligible = household.filter(h => h.relation !== "child" && h.employer?.trim() && h.salary?.trim());
          const selected = household.find(h => h.id === quickPersonId) ?? (eligible.length === 1 ? eligible[0] : undefined);
          return (
            <>
              <DialogHeader>
                <div className="flex items-center gap-3 mb-2">
                  <div className="w-10 h-10 rounded-lg bg-primary/15 flex items-center justify-center">
                    <Building2 className="w-5 h-5 text-primary" />
                  </div>
                  <div>
                    <DialogTitle className="font-display text-xl">Start with your employer</DialogTitle>
                    <DialogDescription>
                      We research the employer's group life plan — DOL filings plus published benefits — and estimate the coverage likely already in place. No documents needed.
                    </DialogDescription>
                  </div>
                </div>
              </DialogHeader>

              <div className="flex-1 min-h-0 overflow-y-auto space-y-3 py-2">
                {eligible.length > 0 && (
                  <div className="space-y-1.5">
                    <Label className="text-xs">Estimate for</Label>
                    <div className="flex flex-wrap gap-1.5">
                      {eligible.map(h => (
                        <button
                          key={h.id}
                          type="button"
                          onClick={() => setQuickPersonId(h.id)}
                          className={cn(
                            "px-3 py-1.5 rounded-full text-xs font-medium border transition-colors",
                            selected?.id === h.id
                              ? "bg-primary text-primary-foreground border-primary"
                              : "bg-transparent text-foreground border-border hover:border-primary/40"
                          )}
                        >
                          {h.name} · {h.employer?.trim()}
                        </button>
                      ))}
                    </div>
                  </div>
                )}

                {/* Inline add — employer + pay (salary or hourly) + age is all it takes. */}
                <div className="rounded-xl border border-border p-3 space-y-2">
                  <Label className="text-xs">{eligible.length > 0 ? "Or add someone else" : "Who are we estimating for?"}</Label>
                  <div className="flex gap-2">
                    <Input
                      placeholder="Full name"
                      value={newMemberName}
                      onChange={(e) => setNewMemberName(e.target.value)}
                      className="h-9 text-sm flex-1"
                    />
                    <Select value={newMemberRelation} onValueChange={(v) => setNewMemberRelation(v as Relation)}>
                      <SelectTrigger className="h-9 text-sm w-[110px] shrink-0"><SelectValue /></SelectTrigger>
                      <SelectContent>
                        <SelectItem value="self">Me</SelectItem>
                        <SelectItem value="spouse">Spouse</SelectItem>
                        <SelectItem value="other">Other</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>
                  <div className="flex items-center justify-between">
                    <Input
                      placeholder="Employer"
                      value={newMemberEmployer}
                      onChange={(e) => setNewMemberEmployer(e.target.value)}
                      className="h-9 text-sm flex-1 mr-2"
                    />
                    <div className="flex rounded-md border border-border overflow-hidden text-[11px] shrink-0">
                      {([["salary", "Salary"], ["hourly", "Hourly"]] as const).map(([v, label]) => (
                        <button
                          key={v}
                          type="button"
                          onClick={() => setNewMemberPayType(v)}
                          className={newMemberPayType === v
                            ? "px-2.5 py-1.5 bg-primary text-primary-foreground font-semibold"
                            : "px-2.5 py-1.5 text-muted-foreground hover:text-foreground"}
                        >
                          {label}
                        </button>
                      ))}
                    </div>
                  </div>
                  <div className="grid grid-cols-3 gap-2">
                    {newMemberPayType === "hourly" ? (
                      <>
                        <Input inputMode="decimal" placeholder="$/hour" value={newMemberRate} onChange={(e) => setNewMemberRate(e.target.value)} className="h-9 text-sm" />
                        <Input inputMode="numeric" placeholder="Hrs/wk (40)" value={newMemberHours} onChange={(e) => setNewMemberHours(e.target.value)} className="h-9 text-sm" />
                      </>
                    ) : (
                      <>
                        <Input inputMode="numeric" placeholder="Base salary" value={newMemberSalary} onChange={(e) => setNewMemberSalary(e.target.value)} className="h-9 text-sm" />
                        <Input inputMode="numeric" placeholder="Bonus %" value={newMemberBonus} onChange={(e) => setNewMemberBonus(e.target.value)} className="h-9 text-sm" />
                      </>
                    )}
                    <Input inputMode="numeric" placeholder="Age" maxLength={3} value={newMemberAge} onChange={(e) => setNewMemberAge(e.target.value)} className="h-9 text-sm" />
                  </div>
                  {newMemberPayType === "hourly" && newMemberAnnual && (
                    <p className="text-[10px] text-accent">≈ {newMemberAnnual}/yr — coverage is estimated from this.</p>
                  )}
                  <Button
                    variant="outline"
                    size="sm"
                    className="h-9 w-full gap-2"
                    disabled={!newMemberName.trim() || addingMember}
                    onClick={addHouseholdMember}
                  >
                    {addingMember ? <Loader2 className="w-4 h-4 animate-spin" /> : <UserPlus className="w-4 h-4" />}
                    Add person
                  </Button>
                </div>

                {isEstimating && selected && (
                  <div className="rounded-xl border border-primary/30 bg-primary/5 p-4 flex items-center gap-3">
                    <Loader2 className="w-5 h-5 text-primary animate-spin shrink-0" />
                    <div>
                      <p className="text-sm font-medium text-foreground">Researching {selected.employer?.trim()}'s group life plan…</p>
                      <p className="text-xs text-muted-foreground mt-0.5">Checking DOL filings and published benefits — usually 30–60 seconds.</p>
                    </div>
                  </div>
                )}

                <p className="text-[11px] text-muted-foreground">
                  Estimates are clearly marked, and get replaced by exact figures the moment you upload a paystub or coverage document.
                </p>
              </div>

              <div className="flex gap-3 justify-between items-center pt-2 border-t border-border/50">
                <Button variant="ghost" onClick={() => setStep("consent")} disabled={isEstimating}>Back</Button>
                <Button variant="gold" onClick={runQuickstart} disabled={!selected || isEstimating}>
                  {isEstimating ? <Loader2 className="w-4 h-4 mr-2 animate-spin" /> : <Sparkles className="w-4 h-4 mr-2" />}
                  {isEstimating ? "Researching…" : "Estimate my coverage"}
                </Button>
              </div>
            </>
          );
        })()}

        {/* DESCRIBE — plain words in, draft policy out */}
        {step === "describe" && (
          <>
            <DialogHeader>
              <div className="flex items-center gap-3 mb-2">
                <div className="w-10 h-10 rounded-lg bg-primary/15 flex items-center justify-center">
                  <MessageSquareText className="w-5 h-5 text-primary" />
                </div>
                <div>
                  <DialogTitle className="font-display text-xl">Describe a policy</DialogTitle>
                  <DialogDescription>
                    Type (or dictate) what you remember — we'll turn it into a draft policy you can refine later with documents.
                  </DialogDescription>
                </div>
              </div>
            </DialogHeader>
            <div className="space-y-3 py-2">
              <Textarea
                rows={6}
                placeholder={'e.g. "I have a $500,000 20-year term policy with Banner Life from around 2019, about $40 a month, my wife Maria is the beneficiary. I also get basic life through my job at Acme — I think it\'s 2× salary."'}
                value={describeText}
                onChange={(e) => setDescribeText(e.target.value)}
                className="text-sm"
              />
              <p className="text-[11px] text-muted-foreground">
                Mention who's insured, the carrier or employer, the rough amount, and the premium if you know it.
                On iPhone, tap the mic on your keyboard to dictate.
              </p>
            </div>
            <div className="flex gap-3 justify-between items-center pt-2 border-t border-border/50">
              <Button variant="ghost" onClick={() => setStep("consent")} disabled={isDescribing}>Back</Button>
              <Button variant="gold" onClick={runDescribe} disabled={!describeText.trim() || isDescribing}>
                {isDescribing ? <Loader2 className="w-4 h-4 mr-2 animate-spin" /> : <Sparkles className="w-4 h-4 mr-2" />}
                {isDescribing ? "Reading…" : "Create draft policy"}
              </Button>
            </div>
          </>
        )}

        {/* PORTAL — guided carrier-website screenshots */}
        {step === "portal" && (
          <>
            <DialogHeader>
              <div className="flex items-center gap-3 mb-2">
                <div className="w-10 h-10 rounded-lg bg-primary/15 flex items-center justify-center">
                  <Globe className="w-5 h-5 text-primary" />
                </div>
                <div>
                  <DialogTitle className="font-display text-xl">From your carrier's website</DialogTitle>
                  <DialogDescription>
                    Log in to your insurer's site, screenshot your policy page, and we'll read it. Your login never touches this app.
                  </DialogDescription>
                </div>
              </div>
            </DialogHeader>
            <div className="flex-1 min-h-0 overflow-y-auto space-y-3 py-2">
              <ol className="text-xs text-muted-foreground space-y-1 list-decimal list-inside rounded-xl border border-border p-3">
                <li>Open your carrier's site below and sign in ("My Account" / "Log in").</li>
                <li>Open the policy summary or coverage details page.</li>
                <li>Screenshot each policy — amounts, policy number, and beneficiaries visible.</li>
                <li>Come back here and upload the screenshots.</li>
              </ol>
              <Input
                placeholder="Search carriers…"
                value={portalQuery}
                onChange={(e) => setPortalQuery(e.target.value)}
                className="h-9 text-sm"
              />
              <div className="rounded-xl border border-border divide-y divide-border overflow-hidden">
                {searchPortals(portalQuery).slice(0, 12).map(c => (
                  <button
                    key={c.name}
                    type="button"
                    onClick={() => openCarrierSite(c.url)}
                    className="w-full flex items-center gap-2 px-3 py-2.5 text-left hover:bg-primary/5 transition-colors"
                  >
                    <span className="flex-1 text-sm text-foreground">{c.name}</span>
                    {c.tip && <span className="text-[10px] text-muted-foreground hidden sm:block">{c.tip}</span>}
                    <ExternalLink className="w-3.5 h-3.5 text-muted-foreground shrink-0" />
                  </button>
                ))}
                {searchPortals(portalQuery).length === 0 && (
                  <p className="px-3 py-3 text-xs text-muted-foreground">
                    Not listed? Search the web for your carrier's login page, screenshot your policy summary, then upload it here.
                  </p>
                )}
              </div>
            </div>
            <div className="flex gap-3 justify-between items-center pt-2 border-t border-border/50">
              <Button variant="ghost" onClick={() => setStep("consent")}>Back</Button>
              <Button
                variant="gold"
                onClick={() => {
                  setMode("docs");
                  setKnownPeople(existingPeople);
                  if (isNative) { handleCameraPick(); } else { setStep("upload"); }
                }}
              >
                <Upload className="w-4 h-4 mr-2" />
                I have my screenshots
              </Button>
            </div>
          </>
        )}

        {/* REQUEST — prewritten email to HR or your agent */}
        {step === "request" && (() => {
          const me = household.find(h => h.relation === "self");
          const first = (me?.name || "").trim().split(/\s+/)[0] || "";
          const sig = `\n\nThank you!${first ? `\n${first}` : ""}`;
          const templates = [
            {
              title: "HR / benefits team",
              hint: "For coverage through work",
              subject: "Request: summary of my life insurance benefits",
              body: `Hi,\n\nCould you send me a summary of my current life insurance and AD&D coverage? Specifically:\n\n- Coverage amounts (basic, and any supplemental I've elected)\n- The insurance carrier that underwrites our group plan\n- My certificate or group policy number\n- The beneficiaries currently on file\n- My per-paycheck premium deductions, if any\n\nA PDF of my enrollment confirmation or benefits statement would be perfect.${sig}`,
            },
            {
              title: "Insurance agent / advisor",
              hint: "For personal policies",
              subject: "Request: current statement for my life insurance policy",
              body: `Hi,\n\nCould you send me the latest details on my life insurance policy? Specifically:\n\n- Current death benefit and policy number\n- Cash value and any loan balance (if permanent coverage)\n- Premium amount and billing frequency\n- The beneficiaries currently on file\n\nA PDF of the most recent annual statement or an in-force illustration would be perfect.${sig}`,
            },
          ];
          const copyTemplate = async (t: typeof templates[number]) => {
            try {
              await navigator.clipboard.writeText(`Subject: ${t.subject}\n\n${t.body}`);
              toast({ title: "Copied", description: "Paste it into any email or text message." });
            } catch {
              toast({ variant: "destructive", title: "Couldn't copy", description: "Long-press the text to copy it manually." });
            }
          };
          return (
            <>
              <DialogHeader>
                <div className="flex items-center gap-3 mb-2">
                  <div className="w-10 h-10 rounded-lg bg-primary/15 flex items-center justify-center">
                    <Mail className="w-5 h-5 text-primary" />
                  </div>
                  <div>
                    <DialogTitle className="font-display text-xl">Ask for your coverage details</DialogTitle>
                    <DialogDescription>
                      A ready-to-send request. When the reply lands, upload the attachment — or a screenshot of it — and we'll read it.
                    </DialogDescription>
                  </div>
                </div>
              </DialogHeader>
              <div className="flex-1 min-h-0 overflow-y-auto space-y-3 py-2">
                {templates.map(t => (
                  <div key={t.title} className="rounded-xl border border-border p-3 space-y-2">
                    <div className="flex items-baseline justify-between gap-2">
                      <p className="text-sm font-semibold text-foreground">{t.title}</p>
                      <p className="text-[10px] text-muted-foreground">{t.hint}</p>
                    </div>
                    <p className="text-xs text-muted-foreground whitespace-pre-line line-clamp-4">{t.body}</p>
                    <div className="flex gap-2">
                      <Button asChild variant="outline" size="sm" className="flex-1 gap-1.5">
                        <a href={`mailto:?subject=${encodeURIComponent(t.subject)}&body=${encodeURIComponent(t.body)}`}>
                          <Mail className="w-3.5 h-3.5" />
                          Open in Mail
                        </a>
                      </Button>
                      <Button variant="outline" size="sm" className="flex-1 gap-1.5" onClick={() => copyTemplate(t)}>
                        <Copy className="w-3.5 h-3.5" />
                        Copy
                      </Button>
                    </div>
                  </div>
                ))}
              </div>
              <div className="flex gap-3 justify-between items-center pt-2 border-t border-border/50">
                <Button variant="ghost" onClick={() => setStep("consent")}>Back</Button>
                <Button variant="gold" onClick={() => { setMode("docs"); setKnownPeople(existingPeople); setStep("upload"); }}>
                  <Upload className="w-4 h-4 mr-2" />
                  I got a reply — upload it
                </Button>
              </div>
            </>
          );
        })()}

        {/* PEOPLE */}
        {step === "people" && (
          <>
            <DialogHeader>
              <div className="flex items-center gap-3 mb-2">
                <div className="w-10 h-10 rounded-lg bg-primary/20 flex items-center justify-center">
                  <Users className="w-5 h-5 text-primary" />
                </div>
                <DialogTitle className="font-display text-xl">Who's Covered?</DialogTitle>
              </div>
              <DialogDescription>We'll map all names in your documents to these people — so "JANE SMITH" and "Jane Smith" become one person.</DialogDescription>
            </DialogHeader>
            <div className="space-y-4 py-4">
              {knownPeople.length > 0 ? (
                <div className="flex flex-wrap gap-2">
                  {knownPeople.map((person, i) => (
                    <div key={i} className="flex items-center gap-1.5 bg-primary/10 border border-primary/20 rounded-full px-3 py-1 text-sm text-foreground">
                      <span>{person}</span>
                      <button
                        onClick={() => setKnownPeople(prev => prev.filter((_, j) => j !== i))}
                        className="text-muted-foreground hover:text-foreground transition-colors"
                      >
                        <X className="w-3 h-3" />
                      </button>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-sm text-muted-foreground">No people added yet. Add names below or skip to let our AI infer them.</p>
              )}
              <div className="flex gap-2">
                <Input
                  placeholder="Add person (e.g. Jane Smith)"
                  value={newPersonName}
                  onChange={e => setNewPersonName(e.target.value)}
                  onKeyDown={e => {
                    if (e.key === "Enter" && newPersonName.trim()) {
                      const name = toTitleCase(newPersonName.trim());
                      if (!knownPeople.some(p => p.toLowerCase() === name.toLowerCase())) {
                        setKnownPeople(prev => [...prev, name]);
                      }
                      setNewPersonName("");
                    }
                  }}
                />
                <Button
                  variant="outline"
                  size="icon"
                  onClick={() => {
                    if (newPersonName.trim()) {
                      const name = toTitleCase(newPersonName.trim());
                      if (!knownPeople.some(p => p.toLowerCase() === name.toLowerCase())) {
                        setKnownPeople(prev => [...prev, name]);
                      }
                      setNewPersonName("");
                    }
                  }}
                >
                  <UserPlus className="w-4 h-4" />
                </Button>
              </div>
            </div>
            <div className="flex gap-3 justify-between">
              <Button variant="ghost" onClick={() => setStep("consent")}>Back</Button>
              <Button variant="gold" onClick={() => setStep("upload")}>
                Upload Documents
                <ChevronRight className="w-4 h-4 ml-2" />
              </Button>
            </div>
          </>
        )}

        {/* UPLOAD */}
        {step === "upload" && (
          <>
            <DialogHeader>
              <DialogTitle className="font-display text-xl">
                {mode === "paystub" ? "Upload Your Paystub or W-2" : "Upload Policy Documents"}
              </DialogTitle>
              <DialogDescription>
                {mode === "paystub"
                  ? "One recent paystub — or your W-2 (Box 12 code C reveals employer-paid life). We'll find the coverage behind the numbers."
                  : `Select up to ${MAX_FILES} PDFs or images at once.`}
              </DialogDescription>
              <div className="flex rounded-lg border border-border p-1 mt-2">
                {([["docs", "Policy documents"], ["paystub", "Paystub / W-2"]] as const).map(([m, label]) => (
                  <button
                    key={m}
                    type="button"
                    onClick={() => setMode(m)}
                    className={`flex-1 rounded-md px-3 py-1.5 text-xs font-semibold transition-colors ${
                      mode === m ? "bg-primary text-primary-foreground" : "text-muted-foreground hover:text-foreground"
                    }`}
                  >
                    {label}
                  </button>
                ))}
              </div>
            </DialogHeader>
            <div
              onDragOver={(e) => { e.preventDefault(); setIsDragging(true); }}
              onDragLeave={(e) => { e.preventDefault(); setIsDragging(false); }}
              onDrop={handleDrop}
              onClick={isNative ? handleNativePick : undefined}
              className={cn(
                "border-2 border-dashed rounded-xl p-8 text-center transition-colors cursor-pointer",
                isDragging ? "border-primary bg-primary/5" : "border-border hover:border-primary/50"
              )}
            >
              {isNative ? (
                <div className="cursor-pointer">
                  <Upload className="w-12 h-12 mx-auto mb-4 text-muted-foreground" />
                  <p className="text-foreground font-medium mb-1">Tap to choose documents</p>
                  <p className="text-sm text-muted-foreground">Select up to {MAX_FILES} files from Files or iCloud (PDF, PNG, JPG)</p>
                </div>
              ) : (
                <>
                  <input
                    type="file"
                    accept=".pdf,.png,.jpg,.jpeg,.webp"
                    multiple
                    onChange={handleInputChange}
                    className="hidden"
                    id="policy-upload"
                  />
                  <label htmlFor="policy-upload" className="cursor-pointer">
                    <Upload className={cn("w-12 h-12 mx-auto mb-4", isDragging ? "text-primary" : "text-muted-foreground")} />
                    <p className="text-foreground font-medium mb-1">Drag and drop your documents here</p>
                    <p className="text-sm text-muted-foreground">or click to browse — up to {MAX_FILES} files (PDF, PNG, JPG)</p>
                  </label>
                </>
              )}
            </div>
            {isNative && (
              <Button variant="outline" className="w-full" onClick={handleCameraPick}>
                <CameraIcon className="w-4 h-4 mr-2" />
                Take a photo instead
              </Button>
            )}
            <div className="flex items-center justify-between pt-2">
              <Link to="/carrier-finder" onClick={() => onOpenChange(false)} className="inline-flex items-center gap-2 text-sm text-primary hover:underline">
                <Search className="w-4 h-4" />
                Find carrier info
              </Link>
              <Button variant="ghost" onClick={handleClose}>Cancel</Button>
            </div>
          </>
        )}

        {/* ANALYZING */}
        {/* TAG — map each document to a person before analysis */}
        {step === "tag" && (
          <>
            <DialogHeader>
              <div className="flex items-center gap-3 mb-2">
                <div className="w-10 h-10 rounded-lg bg-primary/15 flex items-center justify-center">
                  <FileStack className="w-5 h-5 text-primary" />
                </div>
                <div>
                  <DialogTitle className="font-display text-xl">Tag your documents</DialogTitle>
                  <DialogDescription>
                    Documents often don't say who they belong to. Tag each one so it maps to the right person — and the right employer's carrier.
                  </DialogDescription>
                </div>
              </div>
            </DialogHeader>

            <div className="flex-1 min-h-0 overflow-y-auto overscroll-contain pr-2">
              <div className="space-y-3 py-2">
                {/* Household members — documents need an insured and an owner to tag. */}
                <div className={cn(
                  "rounded-xl border p-3 space-y-2",
                  household.length === 0 ? "border-warning/40 bg-warning/5" : "border-border"
                )}>
                  {household.length === 0 && (
                    <div className="flex items-start gap-2">
                      <AlertTriangle className="w-4 h-4 text-warning shrink-0 mt-0.5" />
                      <p className="text-xs text-warning">
                        Add at least one household member first — every policy needs an
                        insured person and an owner.
                      </p>
                    </div>
                  )}
                  <Label className="text-xs">Add a household member</Label>
                  <div className="space-y-2">
                    <div className="flex gap-2">
                      <Input
                        placeholder="Full name"
                        value={newMemberName}
                        onChange={(e) => setNewMemberName(e.target.value)}
                        className="h-9 text-sm flex-1"
                      />
                      <Select value={newMemberRelation} onValueChange={(v) => setNewMemberRelation(v as Relation)}>
                        <SelectTrigger className="h-9 text-sm w-[110px] shrink-0"><SelectValue /></SelectTrigger>
                        <SelectContent>
                          <SelectItem value="self">Me</SelectItem>
                          <SelectItem value="spouse">Spouse</SelectItem>
                          <SelectItem value="child">Child</SelectItem>
                          <SelectItem value="other">Other</SelectItem>
                        </SelectContent>
                      </Select>
                    </div>
                    {newMemberRelation !== "child" && (
                      <div className="space-y-2">
                        <div className="flex items-center justify-between gap-2">
                          <Input
                            placeholder="Employer"
                            value={newMemberEmployer}
                            onChange={(e) => setNewMemberEmployer(e.target.value)}
                            className="h-9 text-sm flex-1"
                          />
                          <div className="flex rounded-md border border-border overflow-hidden text-[11px] shrink-0">
                            {([["salary", "Salary"], ["hourly", "Hourly"]] as const).map(([v, label]) => (
                              <button
                                key={v}
                                type="button"
                                onClick={() => setNewMemberPayType(v)}
                                className={newMemberPayType === v
                                  ? "px-2.5 py-1.5 bg-primary text-primary-foreground font-semibold"
                                  : "px-2.5 py-1.5 text-muted-foreground hover:text-foreground"}
                              >
                                {label}
                              </button>
                            ))}
                          </div>
                        </div>
                        <div className="grid grid-cols-3 gap-2">
                          {newMemberPayType === "hourly" ? (
                            <>
                              <Input
                                inputMode="decimal"
                                placeholder="$/hour"
                                value={newMemberRate}
                                onChange={(e) => setNewMemberRate(e.target.value)}
                                className="h-9 text-sm"
                              />
                              <Input
                                inputMode="numeric"
                                placeholder="Hrs/wk (40)"
                                value={newMemberHours}
                                onChange={(e) => setNewMemberHours(e.target.value)}
                                className="h-9 text-sm"
                              />
                            </>
                          ) : (
                            <>
                              <Input
                                inputMode="numeric"
                                placeholder="Base salary"
                                value={newMemberSalary}
                                onChange={(e) => setNewMemberSalary(e.target.value)}
                                className="h-9 text-sm"
                              />
                              <Input
                                inputMode="numeric"
                                placeholder="Bonus %"
                                value={newMemberBonus}
                                onChange={(e) => setNewMemberBonus(e.target.value)}
                                className="h-9 text-sm"
                              />
                            </>
                          )}
                          <Input
                            inputMode="numeric"
                            placeholder="Age"
                            value={newMemberAge}
                            onChange={(e) => setNewMemberAge(e.target.value)}
                            className="h-9 text-sm"
                          />
                        </div>
                        {newMemberPayType === "hourly" && newMemberAnnual && (
                          <p className="text-[10px] text-accent">≈ {newMemberAnnual}/yr — coverage math uses this.</p>
                        )}
                      </div>
                    )}
                    <Button
                      variant="outline"
                      size="sm"
                      className="h-9 w-full gap-2"
                      disabled={!newMemberName.trim() || addingMember}
                      onClick={addHouseholdMember}
                    >
                      {addingMember ? <Loader2 className="w-4 h-4 animate-spin" /> : <UserPlus className="w-4 h-4" />}
                      Add person
                    </Button>
                    {newMemberRelation !== "child" && (
                      <p className="text-[10px] text-muted-foreground">
                        Life insurance is anchored to pay — base salary sizes 1×–5× coverage, employer identifies the carrier, age drives the GTL math. Bonus % optional.
                      </p>
                    )}
                  </div>
                </div>

                {fileStatuses.map((fs, i) => {
                  const isImage = fs.file.type.startsWith("image/");
                  const tags: DocTags = fileTags[i] ?? { insured: AUTO_DETECT, owner: AUTO_DETECT, beneficiary: AUTO_DETECT, docType: guessDocType(fs.file) };
                  const setTag = (field: "insured" | "owner" | "beneficiary", v: string) =>
                    setFileTags(prev => ({ ...prev, [i]: { ...tags, [field]: v } }));
                  const setDocType = (dt: DocType) =>
                    setFileTags(prev => ({ ...prev, [i]: { ...tags, docType: dt } }));
                  return (
                    <div key={i} className="rounded-xl border border-border p-3 space-y-3">
                      <div className="flex items-center gap-3">
                        {isImage ? (
                          <img src={fs.previewUrl} alt="" className="w-12 h-12 rounded-lg object-cover shrink-0 border border-border" />
                        ) : (
                          <div className="w-12 h-12 rounded-lg bg-muted flex items-center justify-center shrink-0">
                            <FileStack className="w-5 h-5 text-muted-foreground" />
                          </div>
                        )}
                        <div className="min-w-0 flex-1">
                          <p className="text-sm font-medium truncate">{fs.file.name}</p>
                          <button
                            type="button"
                            className="text-xs text-primary underline"
                            onClick={() => setExpandedPreview(expandedPreview === i ? null : i)}
                          >
                            {expandedPreview === i ? "Hide preview" : "Preview document"}
                          </button>
                        </div>
                        <button
                          type="button"
                          onClick={() => removeTaggedFile(i)}
                          className="shrink-0 p-2 rounded-lg text-muted-foreground hover:text-destructive hover:bg-destructive/10 transition-colors"
                          aria-label={`Remove ${fs.file.name} from this upload`}
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </div>

                      {expandedPreview === i && (
                        isImage ? (
                          <img src={fs.previewUrl} alt={fs.file.name} className="w-full max-h-80 object-contain rounded-lg border border-border bg-muted/30" />
                        ) : (
                          <iframe src={fs.previewUrl} title={fs.file.name} className="w-full h-80 rounded-lg border border-border bg-white" />
                        )
                      )}

                      {/* Document type — routes each file to the right analyzer */}
                      <div className="flex items-center gap-2">
                        <Label className="text-xs shrink-0">This is a</Label>
                        <div className="flex rounded-lg border border-border overflow-hidden text-xs">
                          <button
                            type="button"
                            onClick={() => setDocType("policy")}
                            className={cn("px-3 py-1.5 transition-colors", tags.docType !== "paystub" ? "bg-primary text-primary-foreground" : "text-muted-foreground hover:text-foreground")}
                          >
                            Coverage / policy doc
                          </button>
                          <button
                            type="button"
                            onClick={() => setDocType("paystub")}
                            className={cn("px-3 py-1.5 transition-colors border-l border-border", tags.docType === "paystub" ? "bg-primary text-primary-foreground" : "text-muted-foreground hover:text-foreground")}
                          >
                            Paystub / W-2
                          </button>
                        </div>
                      </div>
                      {tags.docType === "paystub" && (() => {
                        // For an accurate estimate a paystub's person needs employer/salary/age.
                        const tagged = tags.insured !== AUTO_DETECT
                          ? household.find(h => tags.insured.split(/\s*&\s*/).some(n => n.trim().toLowerCase() === h.name.toLowerCase()))
                          : undefined;
                        const needsInfo = tagged
                          ? !(tagged.employer?.trim() && tagged.salary?.trim() && tagged.age?.trim())
                          : household.length === 0 || !household.some(h => h.employer?.trim() && h.salary?.trim() && h.age?.trim());
                        return needsInfo ? (
                          <p className="text-[11px] text-warning">
                            Tag who this paystub is for and add their employer, base salary &amp; age below — coverage is estimated from pay, so we need them for an accurate figure.
                          </p>
                        ) : null;
                      })()}

                      {/* Insured: tap one or MORE household members (joint coverage). None = auto-detect. */}
                      <div className="space-y-1">
                        <Label className="text-xs">Who is insured? <span className="text-muted-foreground">(tap all that apply)</span></Label>
                        <div className="flex flex-wrap gap-1.5">
                          {household.map(h => {
                            const selected = tags.insured === AUTO_DETECT
                              ? []
                              : tags.insured.split(/\s*&\s*/).map(s => s.trim()).filter(Boolean);
                            const isOn = selected.some(s => s.toLowerCase() === h.name.toLowerCase());
                            return (
                              <button
                                key={h.id}
                                type="button"
                                onClick={() => {
                                  const next = isOn
                                    ? selected.filter(s => s.toLowerCase() !== h.name.toLowerCase())
                                    : [...selected, h.name];
                                  setTag("insured", next.length ? next.join(" & ") : AUTO_DETECT);
                                }}
                                className={cn(
                                  "px-3 py-1.5 rounded-full text-xs font-medium border transition-colors",
                                  isOn
                                    ? "bg-primary text-primary-foreground border-primary"
                                    : "bg-transparent text-foreground border-border hover:border-primary/40"
                                )}
                              >
                                {h.name}{h.employer?.trim() ? ` · ${h.employer.trim()}` : ""}
                              </button>
                            );
                          })}
                          {tags.insured === AUTO_DETECT && (
                            <span className="text-[11px] text-muted-foreground self-center">Auto-detect</span>
                          )}
                        </div>
                      </div>

                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                        {([
                          { field: "owner" as const, label: "Who is the owner?" },
                          { field: "beneficiary" as const, label: "Beneficiary" },
                        ]).map(({ field, label }) => (
                          <div key={field} className="space-y-1">
                            <Label className="text-xs">{label}</Label>
                            <Select value={tags[field]} onValueChange={(v) => setTag(field, v)}>
                              <SelectTrigger className="h-9 text-sm"><SelectValue /></SelectTrigger>
                              <SelectContent>
                                <SelectItem value={AUTO_DETECT}>Auto-detect</SelectItem>
                                {household.map(h => (
                                  <SelectItem key={h.id} value={h.name}>
                                    {h.name}{h.employer?.trim() ? ` — ${h.employer.trim()}` : ""}
                                  </SelectItem>
                                ))}
                              </SelectContent>
                            </Select>
                          </div>
                        ))}
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>

            <div className="flex gap-3 justify-between items-center pt-2 border-t border-border/50">
              <Button variant="ghost" onClick={() => {
                setFileStatuses(prev => { prev.forEach(f => f.previewUrl && URL.revokeObjectURL(f.previewUrl)); return []; });
                setFileTags({});
                setStep("upload");
              }}>
                Back
              </Button>
              <Button variant="gold" onClick={startAnalysis} disabled={household.length === 0}>
                <Sparkles className="w-4 h-4 mr-2" />
                Analyze {fileStatuses.length} {fileStatuses.length === 1 ? "document" : "documents"}
              </Button>
            </div>
          </>
        )}

        {step === "analyzing" && (
          <>
            <DialogHeader>
              <DialogTitle className="font-display text-xl">Analyzing Documents</DialogTitle>
              <DialogDescription>
                {doneCount + errorCount < totalCount
                  ? `Processing ${doneCount + errorCount + 1} of ${totalCount}...`
                  : "Finalizing..."}
              </DialogDescription>
            </DialogHeader>
            <div className="space-y-2 overflow-y-auto flex-1 min-h-0 py-2 pr-1">
              {fileStatuses.map((fs, i) => (
                <div key={i} className="flex items-center gap-3 p-3 rounded-lg bg-muted/30">
                  <div className="shrink-0">
                    {fs.status === "pending" && <Clock className="w-4 h-4 text-muted-foreground" />}
                    {fs.status === "analyzing" && <Loader2 className="w-4 h-4 text-primary animate-spin" />}
                    {fs.status === "done" && <CheckCircle2 className="w-4 h-4 text-accent" />}
                    {fs.status === "error" && <AlertCircle className="w-4 h-4 text-destructive" />}
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-medium truncate">{fs.file.name}</p>
                    {fs.status === "done" && <p className="text-xs text-muted-foreground">{fs.policiesFound} {fs.policiesFound === 1 ? "policy" : "policies"} found</p>}
                    {fs.status === "error" && <p className="text-xs text-destructive">{fs.error}</p>}
                    {fs.status === "analyzing" && <p className="text-xs text-muted-foreground">Analyzing...</p>}
                    {fs.status === "pending" && <p className="text-xs text-muted-foreground">Waiting...</p>}
                  </div>
                </div>
              ))}
            </div>
          </>
        )}

        {/* REVIEW */}
        {step === "reconcile" && (() => {
          const people = collectNames(extractedPolicies);
          const allChosen = people.every(p => (assignments[p.name] ?? "") !== "");
          const fmt = (n?: number) => n && n > 0 ? `$${Math.round(n).toLocaleString()}` : null;
          return (
            <>
              <DialogHeader>
                <div className="flex items-center gap-3 mb-2">
                  <div className="w-10 h-10 rounded-lg bg-primary/15 flex items-center justify-center">
                    <Users className="w-5 h-5 text-primary" />
                  </div>
                  <div>
                    <DialogTitle className="font-display text-xl">Match names to your people</DialogTitle>
                    <DialogDescription>
                      For each policy we found, confirm who the insured, owner, and beneficiary are
                      in your household. Nothing is saved until you confirm.
                    </DialogDescription>
                  </div>
                </div>
              </DialogHeader>

              {recommendCoverageDoc && (
                <div className="flex items-start gap-2 rounded-lg bg-warning/10 border border-warning/30 px-3 py-2 mb-2">
                  <AlertTriangle className="w-4 h-4 text-warning shrink-0 mt-0.5" />
                  <p className="text-xs text-foreground/90">
                    We estimated this coverage from your paystub, but couldn't pin the exact amount with high confidence. For the precise figure, upload your <span className="font-semibold">official coverage document</span> (benefits summary, SPD, or enrollment confirmation) too — you can add it now via Upload and we'll combine both.
                  </p>
                </div>
              )}

              {aiAnalysis && (
                <div className="glass-card p-4 mb-2 max-h-60 overflow-y-auto overscroll-contain">
                  <div className="text-xs font-semibold tracking-[0.1em] text-accent mb-2">AI ANALYSIS</div>
                  <Markdown>{aiAnalysis}</Markdown>
                </div>
              )}

              <div className="flex-1 min-h-0 overflow-y-auto overscroll-contain pr-2">
                <div className="space-y-3 py-2">
                  {extractedPolicies.map(pol => {
                    // One cell per policy: unique names inside it, with combined
                    // role labels (Insured & Owner collapse into one row).
                    const roleMap = new Map<string, { name: string; roles: string[] }>();
                    const addRole = (raw: string | undefined, role: string) => {
                      raw?.split(/\s*&\s*/).forEach(part => {
                        const name = part.trim();
                        if (!name) return;
                        const key = name.toLowerCase();
                        const cur = roleMap.get(key) ?? { name, roles: [] };
                        if (!cur.roles.includes(role)) cur.roles.push(role);
                        roleMap.set(key, cur);
                      });
                    };
                    addRole(pol.insuredName, "Insured");
                    addRole(pol.payerName, "Owner");
                    const bene = splitBeneficiary(pol.primaryBeneficiary || "");
                    if (bene) addRole(bene.name, "Beneficiary");
                    const rows = [...roleMap.values()];
                    if (rows.length === 0) return null;

                    const srcIdx = pol.sourceFileIdx?.[0];
                    const fs = srcIdx !== undefined ? fileStatuses[srcIdx] : undefined;
                    const isImage = fs?.file.type.startsWith("image/");
                    const benefit = fmt(pol.naturalDeathBenefit || pol.accidentalDeathBenefit);

                    return (
                      <div key={pol.id} className="rounded-xl border border-border overflow-hidden">
                        {/* The policy these names belong to */}
                        <div className="bg-muted/30 px-3.5 py-2.5 flex items-center justify-between gap-3">
                          <div className="min-w-0">
                            <p className="text-sm font-semibold truncate">
                              {pol.carrier || "Unknown carrier"}{pol.type ? ` — ${pol.type}` : ""}
                            </p>
                            <div className="flex flex-wrap items-center gap-1.5 mt-1">
                              {benefit && <span className="text-xs font-semibold text-foreground">{benefit}</span>}
                              {pol.employerCoverageType && (
                                <span className="text-[10px] font-semibold px-1.5 py-0.5 rounded-full border border-accent/30 text-accent bg-accent/10">
                                  {pol.employerCoverageType}
                                </span>
                              )}
                              {(() => {
                                const paidBy = (pol as any).premiumPaidBy
                                  ?? ((pol as any).isEmployerPaid === true ? "Employer" : (pol as any).isEmployerPaid === false ? "Employee" : undefined);
                                return paidBy ? (
                                  <span className={`text-[10px] font-semibold px-1.5 py-0.5 rounded-full border ${paidBy === "Employer" ? "border-success/30 text-success bg-success/10" : "border-primary/30 text-primary bg-primary/10"}`}>
                                    {paidBy === "Employer" ? "Employer-paid" : "You pay"}
                                  </span>
                                ) : null;
                              })()}
                              <span className="text-[11px] text-muted-foreground">
                                {pol.source === "Employer" ? (pol.employerName || "Employer") : pol.source}{mode === "paystub" ? " · from your paystub" : ""}
                              </span>
                            </div>
                            {pol.notes?.trim() && (
                              <p className="text-[11px] text-muted-foreground/80 mt-1 line-clamp-3">
                                <span className="text-accent/80 font-medium">How we got this: </span>
                                {redactSensitive(pol.notes)}
                              </p>
                            )}
                          </div>
                          {fs?.previewUrl && (
                            <button
                              type="button"
                              className="text-xs text-primary underline shrink-0"
                              onClick={() => setExpandedPreview(expandedPreview === srcIdx ? null : (srcIdx as number))}
                            >
                              {expandedPreview === srcIdx ? "Hide" : mode === "paystub" ? "View paystub" : "View source"}
                            </button>
                          )}
                        </div>

                        {expandedPreview === srcIdx && fs?.previewUrl && (
                          isImage ? (
                            <img src={fs.previewUrl} alt="source document" className="w-full max-h-72 object-contain bg-muted/30" />
                          ) : (
                            <iframe src={fs.previewUrl} title="source document" className="w-full h-72 bg-white" />
                          )
                        )}

                        {/* Role rows */}
                        <div className="p-3.5 space-y-3">
                          {rows.map(r => {
                            const value = assignments[r.name] ?? "";
                            const matched = !!matchHousehold(r.name, household);
                            return (
                              <div key={r.name}>
                                <div className="flex items-center gap-3">
                                  <div className="w-32 shrink-0">
                                    <p className="text-[10px] font-bold uppercase tracking-wide text-accent">
                                      {r.roles.join(" & ")}
                                    </p>
                                    <p className="text-xs text-muted-foreground truncate" title={r.name}>{r.name}</p>
                                  </div>
                                  <div className="flex-1 min-w-0">
                                    <Select
                                      value={value}
                                      onValueChange={(v) => setAssignments(prev => ({ ...prev, [r.name]: v }))}
                                    >
                                      <SelectTrigger className="h-9">
                                        <SelectValue placeholder="Who is this?" />
                                      </SelectTrigger>
                                      <SelectContent>
                                        {household.map(h => (
                                          <SelectItem key={h.id} value={h.name}>
                                            {h.name}{h.relation !== "other" ? ` (${h.relation})` : ""}
                                          </SelectItem>
                                        ))}
                                        <SelectItem value={NEW_PERSON}>➕ Add new person…</SelectItem>
                                        {r.roles.includes("Beneficiary") && (
                                          <SelectItem value={KEEP_AS_IS}>Keep as written (trust/estate)</SelectItem>
                                        )}
                                      </SelectContent>
                                    </Select>
                                  </div>
                                  {matched && value && value !== NEW_PERSON && (
                                    <Check className="w-4 h-4 text-success shrink-0" />
                                  )}
                                </div>
                                {value === NEW_PERSON && (
                                  <div className="mt-2 ml-[8.75rem]">
                                    <Select
                                      value={newRelations[r.name] ?? "other"}
                                      onValueChange={(v) => setNewRelations(prev => ({ ...prev, [r.name]: v as Relation }))}
                                    >
                                      <SelectTrigger className="h-9"><SelectValue /></SelectTrigger>
                                      <SelectContent>
                                        <SelectItem value="self">Me</SelectItem>
                                        <SelectItem value="spouse">Spouse / Partner</SelectItem>
                                        <SelectItem value="child">Child</SelectItem>
                                        <SelectItem value="other">Other</SelectItem>
                                      </SelectContent>
                                    </Select>
                                  </div>
                                )}
                              </div>
                            );
                          })}
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>

              <div className="flex gap-3 justify-between items-center pt-2 border-t border-border/50">
                <Button variant="ghost" className="text-muted-foreground text-xs" onClick={() => setStep("review")}>
                  Skip (keep names as-is)
                </Button>
                <div className="flex items-center gap-2">
                  {!allChosen && (
                    <span className="text-[11px] text-muted-foreground">Map every name to continue</span>
                  )}
                  <Button variant="gold" onClick={applyReconcile} disabled={!allChosen}>
                    Confirm & Continue <ChevronRight className="w-4 h-4 ml-1" />
                  </Button>
                </div>
              </div>
            </>
          );
        })()}

        {step === "review" && (
          <>
            <DialogHeader>
              <div className="flex items-center gap-3 mb-2">
                <div className="w-10 h-10 rounded-lg bg-success/20 flex items-center justify-center">
                  <Check className="w-5 h-5 text-success" />
                </div>
                <div>
                  <DialogTitle className="font-display text-xl">Review Extracted Policies</DialogTitle>
                  <DialogDescription>
                    {extractedPolicies.length} unique {extractedPolicies.length === 1 ? "policy" : "policies"} from {fileStatuses.length} {fileStatuses.length === 1 ? "document" : "documents"}
                    {errorCount > 0 && ` · ${errorCount} failed`}
                  </DialogDescription>
                </div>
              </div>
            </DialogHeader>

            {recommendCoverageDoc && (
              <div className="flex items-start gap-2 rounded-lg bg-warning/10 border border-warning/30 px-3 py-2 mb-2">
                <AlertTriangle className="w-4 h-4 text-warning shrink-0 mt-0.5" />
                <p className="text-xs text-foreground/90">
                  These amounts are <span className="font-semibold">estimated</span> from the paystub. For the exact figure, also upload your official coverage document (benefits summary / SPD / enrollment confirmation).
                </p>
              </div>
            )}

            {sensitiveFileIdx.size > 0 && (
              <div className="flex items-start gap-2 rounded-lg bg-success/10 border border-success/25 px-3 py-2 mb-2">
                <ShieldCheck className="w-4 h-4 text-success shrink-0 mt-0.5" />
                <p className="text-xs text-foreground/90">
                  {sensitiveFileIdx.size} document{sensitiveFileIdx.size === 1 ? "" : "s"} showed an SSN/EIN. We used {sensitiveFileIdx.size === 1 ? "it" : "them"} for analysis but <span className="font-semibold">won't store the file</span> — your extracted policy details are saved, the sensitive original is discarded.
                </p>
              </div>
            )}

            {aiAnalysis && (
              <div className="glass-card p-4 mb-2 max-h-72 overflow-y-auto overscroll-contain">
                <div className="text-xs font-semibold tracking-[0.1em] text-accent mb-2">AI ANALYSIS</div>
                <Markdown>{aiAnalysis}</Markdown>
              </div>
            )}
            {extractedPolicies.length === 0 ? (
              <div className="py-8 text-center">
                <div className="w-12 h-12 rounded-full bg-muted flex items-center justify-center mx-auto mb-4">
                  <X className="w-6 h-6 text-muted-foreground" />
                </div>
                <p className="text-muted-foreground">Nothing new to add — the policies in these documents are already in your portfolio.</p>
                <Button variant="ghost" onClick={() => setStep("upload")} className="mt-4">Upload Different Documents</Button>
              </div>
            ) : (
              <>
                <div className="flex items-center justify-between p-3 bg-muted/30 rounded-lg text-sm gap-2">
                  <span className="text-muted-foreground min-w-0">
                    {mergeMode
                      ? <span className="text-foreground">Pick the <span className="font-semibold">2 policies that are the same</span></span>
                      : <><span className="font-semibold text-foreground">{extractedPolicies.length}</span> unique {extractedPolicies.length === 1 ? "policy" : "policies"} · <span className="text-xs">tap to edit</span></>}
                  </span>
                  {extractedPolicies.length >= 2 && (
                    <Button
                      variant={mergeMode ? "secondary" : "ghost"}
                      size="sm"
                      className="h-7 text-xs shrink-0"
                      onClick={() => { setMergeMode(m => !m); setMergeSelect(new Set()); }}
                    >
                      <GitMerge className="w-3.5 h-3.5 mr-1" />
                      {mergeMode ? "Cancel" : "Merge duplicates"}
                    </Button>
                  )}
                </div>
                <div className="flex-1 min-h-0 overflow-y-auto overscroll-contain pr-2">
                  <div className="space-y-3 py-2">
                    {extractedPolicies.map((policy, index) => {
                      const selected = mergeSelect.has(policy.id);
                      return (
                        <div key={policy.id} className={cn("relative", mergeMode && selected && "rounded-xl ring-2 ring-primary")}>
                          <ExtractedPolicyCard
                            policy={policy}
                            index={index}
                            onUpdate={handleUpdatePolicy}
                            onDelete={handleDeletePolicy}
                            people={household.map(h => h.name)}
                          />
                          {mergeMode && (
                            <button
                              type="button"
                              className="absolute inset-0 z-10 rounded-xl bg-background/10"
                              onClick={() => toggleMergeSelect(policy.id)}
                              aria-label={selected ? "Deselect" : "Select to merge"}
                            >
                              <span className={cn(
                                "absolute top-3 right-3 w-6 h-6 rounded-full border-2 flex items-center justify-center",
                                selected ? "bg-primary border-primary text-primary-foreground" : "border-muted-foreground/50 bg-background/80",
                              )}>
                                {selected && <Check className="w-4 h-4" />}
                              </span>
                            </button>
                          )}
                        </div>
                      );
                    })}
                  </div>
                </div>
                {mergeMode && (
                  <Button
                    variant="gold"
                    className="w-full"
                    disabled={mergeSelect.size !== 2}
                    onClick={handleMergeSelected}
                  >
                    <GitMerge className="w-4 h-4 mr-2" />
                    {mergeSelect.size === 2 ? "Merge these into one policy" : `Select 2 (${mergeSelect.size}/2)`}
                  </Button>
                )}
                <div className="flex gap-3 justify-between pt-2 border-t border-border/50">
                  <Button variant="ghost" onClick={() => setStep("upload")}>
                    <Upload className="w-4 h-4 mr-2" />
                    Upload More
                  </Button>
                  <Button variant="gold" onClick={handleSaveAll} disabled={isSaving || extractedPolicies.length === 0}>
                    {isSaving ? (
                      <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Saving...</>
                    ) : (
                      <><Save className="w-4 h-4 mr-2" />Save All ({extractedPolicies.length})</>
                    )}
                  </Button>
                </div>
              </>
            )}
          </>
        )}
      </DialogContent>
      <UpgradeDialog
        open={showUpgrade}
        onOpenChange={setShowUpgrade}
        title={`Free plan includes ${FREE_DOC_LIMIT} documents`}
        description={`You've uploaded ${existingDocCount} document${existingDocCount === 1 ? "" : "s"}. Unlock premium for unlimited document uploads.`}
      />
    </Dialog>
  );
}

function isValidFileType(file: File): boolean {
  return ["application/pdf", "image/png", "image/jpeg", "image/webp"].includes(file.type);
}
