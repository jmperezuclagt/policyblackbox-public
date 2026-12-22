import { useMemo, useState } from "react";
import { useNavigate } from "react-router-dom";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Policy } from "@/lib/mockData";
import { HouseholdPerson } from "@/hooks/useHousehold";
import { cn } from "@/lib/utils";
import { ArrowLeft, ArrowRight, Plus, Upload } from "lucide-react";

interface ManualAddPolicyModalProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onPolicyAdded: (policy: Partial<Policy>) => void;
  insuredPersons: string[];
  payers: string[];
  householdPeople?: HouseholdPerson[];
  prefill?: {
    carrier?: string;
    weeklyPremium?: number;
    monthlyPremium?: number;
    annualPremium?: number;
    source?: Policy["source"];
    insuredName?: string;
    // True when this prefill came from a detected bank payment — a real
    // premium, carrier guess, and cadence, but never a coverage amount. The
    // death-benefit step becomes skippable and points the user at document
    // upload instead of asking them to guess their own coverage.
    fromBankDetection?: boolean;
  };
}

// Policy types the quick flow asks about, in the order they read. "Cash-value"
// types (Whole/Universal/IUL/VUL) get a cash-value page; Term gets an expiry
// page; AD&D skips both — so the questions after "type" are specific to the
// kind of policy the user picked, not a one-size form.
const POLICY_TYPES: { value: Policy["type"]; label: string; hint: string }[] = [
  { value: "Term", label: "Term", hint: "Fixed period, no cash value" },
  { value: "Whole Life", label: "Whole Life", hint: "Permanent, builds cash value" },
  { value: "Universal", label: "Universal", hint: "Flexible permanent" },
  { value: "IUL", label: "IUL", hint: "Indexed universal" },
  { value: "VUL", label: "VUL", hint: "Variable universal" },
  { value: "AD&D", label: "AD&D", hint: "Accidental death only" },
];

const CASH_VALUE_TYPES: Policy["type"][] = ["Whole Life", "Universal", "IUL", "VUL"];

// The single-question steps, assembled per policy type. This mirrors the sign-up
// wizard: one question per page, choice pages auto-advance on tap.
type StepKind = "type" | "insured" | "carrier" | "amount" | "cashValue" | "expiration" | "premium" | "review";

const emptyForm = {
  type: "" as Policy["type"] | "",
  insuredName: "",
  carrier: "",
  naturalDeathBenefit: "",
  cashValue: "",
  expirationDate: "",
  weeklyPremium: "",
  monthlyPremium: "",
};
type Form = typeof emptyForm;

export function ManualAddPolicyModal({
  open,
  onOpenChange,
  onPolicyAdded,
  insuredPersons,
  payers,
  householdPeople = [],
  prefill,
}: ManualAddPolicyModalProps) {
  const navigate = useNavigate();
  const [form, setForm] = useState<Form>({
    ...emptyForm,
    carrier: prefill?.carrier ?? "",
    insuredName: prefill?.insuredName ?? "",
    weeklyPremium: prefill?.weeklyPremium ? String(prefill.weeklyPremium) : "",
    monthlyPremium: prefill?.monthlyPremium ? String(prefill.monthlyPremium) : "",
  });
  const [stepIdx, setStepIdx] = useState(0);
  const fromBank = !!prefill?.fromBankDetection;

  // Bank-detected flow: close this modal and send the user to document
  // upload instead of asking them to type a coverage amount they don't know.
  const goUploadDocument = () => {
    close();
    navigate("/policies?add=photo");
  };

  const set = (patch: Partial<Form>) => setForm(prev => ({ ...prev, ...patch }));

  // Named adults we can offer as "who's covered" chips; fall back to a free text
  // field when there's no household on hand.
  const coveredOptions = useMemo(
    () =>
      householdPeople
        .filter(p => p.relation !== "child" && parseInt(p.age || "99") >= 18)
        .map(p => p.name)
        .filter(Boolean),
    [householdPeople],
  );

  const isCashValue = CASH_VALUE_TYPES.includes(form.type as Policy["type"]);

  const steps = useMemo<StepKind[]>(() => {
    const s: StepKind[] = ["type", "insured", "carrier", "amount"];
    if (isCashValue) s.push("cashValue");
    else if (form.type === "Term") s.push("expiration");
    s.push("premium", "review");
    return s;
  }, [form.type, isCashValue]);

  const step = steps[Math.min(stepIdx, steps.length - 1)];
  const goNext = () => setStepIdx(i => Math.min(steps.length - 1, i + 1));
  const goBack = () => setStepIdx(i => Math.max(0, i - 1));

  // Pick a choice and advance to the next page — the point of the flow is one
  // tap per question. The brief delay lets the highlight register.
  const selectNext = (patch: Partial<Form>) => {
    set(patch);
    window.setTimeout(goNext, 160);
  };

  const reset = () => {
    setForm({ ...emptyForm });
    setStepIdx(0);
  };

  const close = () => {
    onOpenChange(false);
    // Reset after the dialog animates out so the last page doesn't flash.
    window.setTimeout(reset, 200);
  };

  const submit = () => {
    const monthly = parseFloat(form.monthlyPremium) || 0;
    const newPolicy: Partial<Policy> = {
      carrier: form.carrier.trim() || "Unknown Carrier",
      type: (form.type as Policy["type"]) || "Term",
      source: prefill?.source ?? "Personal",
      insuredName: form.insuredName.trim() || insuredPersons[0] || "Self",
      payerName: form.insuredName.trim() || payers[0] || "Self",
      deathBenefit: parseFloat(form.naturalDeathBenefit) || 0,
      naturalDeathBenefit: parseFloat(form.naturalDeathBenefit) || 0,
      accidentalDeathBenefit: parseFloat(form.naturalDeathBenefit) || 0,
      cashValue: isCashValue ? parseFloat(form.cashValue) || 0 : 0,
      loanBalance: 0,
      weeklyPremium: parseFloat(form.weeklyPremium) || undefined,
      monthlyPremium: monthly,
      annualPremium: prefill?.annualPremium ?? monthly * 12,
      expirationDate: form.type === "Term" ? form.expirationDate || undefined : undefined,
      status: "Active",
    };
    onPolicyAdded(newPolicy);
    close();
  };

  // Per-step config: title, body, and whether Next is allowed. Choice pages set
  // their own onClick to selectNext and don't need the footer Next button.
  const who = form.insuredName.split(/\s*&\s*/).map(s => s.trim()).filter(Boolean);
  const toggleCovered = (name: string) => {
    const on = who.some(s => s.toLowerCase() === name.toLowerCase());
    const next = on ? who.filter(s => s.toLowerCase() !== name.toLowerCase()) : [...who, name];
    set({ insuredName: next.join(" & ") });
  };

  let title = "";
  let body: React.ReactNode = null;
  let canAdvance = true;
  let hideFooterNext = false;
  let optional = false;

  if (step === "type") {
    title = "What kind of policy is it?";
    hideFooterNext = true;
    body = (
      <div className="grid grid-cols-2 gap-2.5">
        {POLICY_TYPES.map(t => (
          <button
            key={t.value}
            type="button"
            onClick={() => selectNext({ type: t.value })}
            className={cn(
              "rounded-xl border p-3 text-left transition-colors",
              form.type === t.value ? "bg-primary text-primary-foreground border-primary" : "border-border hover:border-primary/40",
            )}
          >
            <span className="block text-sm font-semibold">{t.label}</span>
            <span className={cn("block text-xs mt-0.5", form.type === t.value ? "text-primary-foreground/80" : "text-muted-foreground")}>{t.hint}</span>
          </button>
        ))}
      </div>
    );
  } else if (step === "insured") {
    title = "Who does it cover?";
    if (coveredOptions.length > 0) {
      body = (
        <div className="flex flex-wrap gap-2 justify-center">
          {coveredOptions.map(name => {
            const on = who.some(s => s.toLowerCase() === name.toLowerCase());
            return (
              <button
                key={name}
                type="button"
                onClick={() => toggleCovered(name)}
                className={cn(
                  "px-4 py-2 rounded-full text-sm font-medium border transition-colors",
                  on ? "bg-primary text-primary-foreground border-primary" : "border-border text-foreground hover:border-primary/40",
                )}
              >
                {name}
              </button>
            );
          })}
        </div>
      );
      canAdvance = who.length > 0;
    } else {
      body = (
        <Input autoFocus placeholder="Insured person's name" value={form.insuredName}
          onChange={e => set({ insuredName: e.target.value })} />
      );
      canAdvance = !!form.insuredName.trim();
    }
  } else if (step === "carrier") {
    title = "Who's the carrier?";
    body = (
      <Input autoFocus placeholder="e.g., MassMutual" value={form.carrier}
        onChange={e => set({ carrier: e.target.value })} />
    );
    canAdvance = !!form.carrier.trim();
  } else if (step === "amount") {
    title = "What's the death benefit?";
    // Bank-detected premiums never carry a coverage amount — we have the real
    // premium, not a guess, and we're not going to turn that into a guessed
    // death benefit either. Make this step skippable and point at the actual
    // source of truth: the policy document itself.
    optional = fromBank;
    body = (
      <div className="space-y-3">
        <Input autoFocus inputMode="numeric" placeholder="$250,000" value={form.naturalDeathBenefit}
          onChange={e => set({ naturalDeathBenefit: e.target.value.replace(/[^0-9.]/g, "") })} />
        {fromBank && (
          <div className="rounded-xl border border-primary/25 bg-primary/5 px-4 py-3">
            <p className="text-sm font-semibold text-white mb-1">Don't know the exact number?</p>
            <p className="text-xs text-white/50 mb-3">
              We found the premium — {form.carrier || "this carrier"} — from your bank, but a premium
              can't tell us the coverage amount. Upload the policy document or a benefits statement and
              we'll read the real figure straight from it, instead of guessing.
            </p>
            <Button type="button" variant="outline" size="sm" className="w-full" onClick={goUploadDocument}>
              <Upload className="w-3.5 h-3.5 mr-1.5" />
              Upload document instead
            </Button>
          </div>
        )}
      </div>
    );
    canAdvance = !!form.naturalDeathBenefit.trim();
  } else if (step === "cashValue") {
    title = "Any cash value so far?";
    optional = true;
    body = (
      <Input autoFocus inputMode="numeric" placeholder="$0 (optional)" value={form.cashValue}
        onChange={e => set({ cashValue: e.target.value.replace(/[^0-9.]/g, "") })} />
    );
  } else if (step === "expiration") {
    title = "When does the term end?";
    optional = true;
    body = (
      <Input autoFocus type="date" value={form.expirationDate}
        onChange={e => set({ expirationDate: e.target.value })} />
    );
  } else if (step === "premium") {
    title = "What's the monthly premium?";
    optional = true;
    body = (
      <div className="space-y-2">
        <Input autoFocus inputMode="numeric" placeholder="$ per month (optional)" value={form.monthlyPremium}
          onChange={e => set({ monthlyPremium: e.target.value.replace(/[^0-9.]/g, "") })} />
        {fromBank && (form.weeklyPremium || form.monthlyPremium) && (
          <p className="text-xs text-white/40 text-center">
            From your bank: {form.weeklyPremium ? `$${Number(form.weeklyPremium).toLocaleString()}/wk · ` : ""}
            {form.monthlyPremium ? `$${Number(form.monthlyPremium).toLocaleString()}/mo · ` : ""}
            {prefill?.annualPremium ? `$${Number(prefill.annualPremium).toLocaleString()}/yr` : ""}
          </p>
        )}
      </div>
    );
  } else if (step === "review") {
    title = "Add this policy?";
    hideFooterNext = true;
    const dollars = (v: string) => (v ? `$${Number(v).toLocaleString()}` : "—");
    body = (
      <div className="rounded-xl border border-border divide-y divide-border text-sm">
        {[
          ["Type", form.type || "Term"],
          ["Covers", form.insuredName || "Self"],
          ["Carrier", form.carrier || "Unknown Carrier"],
          ["Death benefit", form.naturalDeathBenefit ? dollars(form.naturalDeathBenefit) : (fromBank ? "Not yet known — upload document" : "—")],
          ...(isCashValue ? [["Cash value", dollars(form.cashValue)] as const] : []),
          ...(form.type === "Term" && form.expirationDate ? [["Term ends", form.expirationDate] as const] : []),
          ["Monthly premium", dollars(form.monthlyPremium)],
        ].map(([k, v]) => (
          <div key={k} className="flex items-center justify-between px-3.5 py-2.5">
            <span className="text-muted-foreground">{k}</span>
            <span className="font-medium">{v}</span>
          </div>
        ))}
      </div>
    );
  }

  return (
    <Dialog open={open} onOpenChange={(o) => (o ? onOpenChange(o) : close())}>
      <DialogContent className="sm:max-w-md glass-card border-border/50">
        <DialogHeader className="sr-only">
          <DialogTitle>Add a policy</DialogTitle>
          <DialogDescription>Answer one question at a time to add a policy.</DialogDescription>
        </DialogHeader>

        {/* Progress dots — same language as the sign-up wizard. */}
        <div className="flex gap-1 mb-2">
          {steps.map((_, i) => (
            <div key={i} className={cn("h-1 flex-1 rounded-full transition-colors", i <= stepIdx ? "bg-primary" : "bg-border")} />
          ))}
        </div>

        <div className="py-4 space-y-5">
          <h2 className="font-display text-xl font-bold text-center">{title}</h2>
          {body}

          <div className="flex gap-3">
            <Button variant="outline" className="flex-1" onClick={stepIdx === 0 ? () => close() : goBack}>
              {stepIdx === 0 ? "Cancel" : (<><ArrowLeft className="w-4 h-4 mr-1.5" />Back</>)}
            </Button>
            {step === "review" ? (
              <Button variant="gold" className="flex-1" onClick={submit}>
                <Plus className="w-4 h-4 mr-1.5" />Add policy
              </Button>
            ) : !hideFooterNext ? (
              <Button variant={optional && !canAdvanceOptional(step, form) ? "outline" : "gold"} className="flex-1" onClick={goNext} disabled={!optional && !canAdvance}>
                {optional && !canAdvanceOptional(step, form) ? "Skip" : "Next"}
                <ArrowRight className="w-4 h-4 ml-1.5" />
              </Button>
            ) : null}
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}

// An optional step shows "Skip" until the user types something, then "Next" —
// purely cosmetic, both advance. Keeps the flow honest about what's required.
function canAdvanceOptional(step: StepKind, form: Form): boolean {
  if (step === "amount") return !!form.naturalDeathBenefit.trim();
  if (step === "cashValue") return !!form.cashValue.trim();
  if (step === "expiration") return !!form.expirationDate.trim();
  if (step === "premium") return !!form.monthlyPremium.trim();
  return false;
}
