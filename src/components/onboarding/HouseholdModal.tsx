import { useState, useEffect } from "react";
import { Dialog, DialogContent, DialogTitle, DialogDescription } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Users, Plus, Trash2, Check, Loader2, ChevronDown, ChevronRight } from "lucide-react";
import { auth } from "@/lib/firebase";
import { useToast } from "@/hooks/use-toast";
import { HouseholdPerson, Relation, newPerson, annualFromHourly } from "@/hooks/useHousehold";
import { EmployerField } from "@/components/household/EmployerField";
import { usePremium } from "@/hooks/usePremium";
import { UpgradeDialog } from "@/components/UpgradeDialog";

interface HouseholdModalProps {
  open: boolean;
  initialPeople: HouseholdPerson[];
  onOpenChange: (open: boolean) => void;
  onSave: (people: HouseholdPerson[]) => Promise<void>;
  /** First-login setup can be skipped (data minimization); Settings edit can cancel. */
  mode?: "setup" | "edit";
  /** Setup mode only: dismiss without entering any personal info. */
  onSkip?: () => void;
}

const RELATIONS: { value: Relation; label: string }[] = [
  { value: "self", label: "Me" },
  { value: "spouse", label: "Spouse / Partner" },
  { value: "child", label: "Child" },
  { value: "other", label: "Other" },
];

export function HouseholdModal({ open, initialPeople, onOpenChange, onSave, mode = "edit", onSkip }: HouseholdModalProps) {
  const [people, setPeople] = useState<HouseholdPerson[]>([]);
  const [isSaving, setIsSaving] = useState(false);
  const [showUpgrade, setShowUpgrade] = useState(false);
  // "Do you have a spouse or children?" — answered No hides the prompt.
  const [dependentsDeclined, setDependentsDeclined] = useState(false);
  // Editing a household of 3+ meant scrolling past every already-filled-in
  // person to reach the one you actually wanted to change. Already-named
  // people collapse to a summary row; a freshly-added blank row stays
  // expanded since there's nothing to summarize yet.
  const [collapsedIds, setCollapsedIds] = useState<Set<string>>(new Set());
  const toggleCollapsed = (id: string) => setCollapsedIds(prev => {
    const next = new Set(prev);
    next.has(id) ? next.delete(id) : next.add(id);
    return next;
  });
  const { toast } = useToast();
  const { unlocked } = usePremium();

  // Seed the form when opened: existing people, or a single "self" row pre-filled with the account name.
  useEffect(() => {
    if (!open) return;
    if (initialPeople.length > 0) {
      setPeople(initialPeople.map(p => ({ ...p })));
      setCollapsedIds(new Set(initialPeople.filter(p => p.name?.trim()).map(p => p.id)));
    } else {
      const displayName = auth.currentUser?.displayName?.trim() || "";
      setPeople([{ ...newPerson("self"), name: displayName }]);
    }
  }, [open, initialPeople]);

  const update = (id: string, field: keyof HouseholdPerson, value: string) =>
    setPeople(prev => prev.map(p => (p.id === id ? { ...p, [field]: value } : p)));

  // Patch-merge form used by the shared EmployerField (it sets employer +
  // workState/employerTier together as it resolves candidates).
  const updatePatch = (id: string, patch: Partial<HouseholdPerson>) =>
    setPeople(prev => prev.map(p => (p.id === id ? { ...p, ...patch } : p)));

  // Hourly entry keeps `salary` canonical: any change to rate/hours recomputes
  // the annualized figure, so coverage math and AI context never special-case pay type.
  const updatePay = (id: string, patch: Partial<HouseholdPerson>) =>
    setPeople(prev => prev.map(p => {
      if (p.id !== id) return p;
      const next = { ...p, ...patch };
      if (next.payType === "hourly") {
        const annual = annualFromHourly(next.hourlyRate ?? "", next.hoursPerWeek);
        next.salary = annual ? `$${annual.toLocaleString()}` : "";
      }
      return next;
    }));

  // Free plan covers one person; adding household members is premium.
  // Existing multi-person households keep working — only ADDING is gated.
  const addRow = () => {
    if (!unlocked && people.length >= 1) {
      setShowUpgrade(true);
      return;
    }
    setPeople(prev => [...prev, newPerson(prev.some(p => p.relation === "spouse") ? "child" : "spouse")]);
  };

  const removeRow = (id: string) => setPeople(prev => prev.filter(p => p.id !== id));

  const handleSave = async () => {
    const valid = people.filter(p => p.name.trim());
    if (valid.length === 0) {
      toast({ title: "Add at least one person", description: "Enter your name so we can match your documents.", variant: "destructive" });
      return;
    }
    // Setup requires employer + salary for working adults — the AI needs the
    // employer to identify the group carrier and the salary to resolve
    // "2× pay" coverage from a paystub. Children are exempt.
    if (mode === "setup") {
      const incomplete = valid.filter(p => p.relation !== "child" && (!p.employer?.trim() || !String(p.salary ?? "").trim()));
      if (incomplete.length > 0) {
        toast({
          title: "Add employer and salary",
          description: `We need ${incomplete[0].name.trim() || "each working adult"}'s employer and annual salary to analyze documents and paystubs accurately.`,
          variant: "destructive",
        });
        return;
      }
    }
    setIsSaving(true);
    try {
      await onSave(valid);
      toast({ title: "Household saved", description: "We'll use this to match names and carriers on your documents." });
      onOpenChange(false);
    } catch {
      toast({ title: "Couldn't save", description: "Please try again.", variant: "destructive" });
    } finally {
      setIsSaving(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={(o) => { if (mode === "edit" && !o) onOpenChange(false); }}>
      <DialogContent
        className="sm:max-w-lg p-0 gap-0 overflow-hidden flex flex-col max-h-[90vh]"
        onPointerDownOutside={(e) => mode === "setup" && e.preventDefault()}
        onEscapeKeyDown={(e) => mode === "setup" && e.preventDefault()}
      >
        {/* Header */}
        <div className="px-6 pt-6 pb-4 text-center border-b border-border">
          <div className="w-14 h-14 rounded-2xl bg-accent/10 flex items-center justify-center mx-auto mb-3">
            <Users className="w-7 h-7 text-accent" />
          </div>
          <DialogTitle className="font-display text-xl font-bold mb-1">Who's in your household?</DialogTitle>
          <DialogDescription className="text-sm text-muted-foreground max-w-sm mx-auto">
            Add yourself and your dependents. Some employers automatically cover spouses and
            children with basic life &amp; AD&amp;D, and we can only find that coverage if we
            know they exist.
          </DialogDescription>
        </div>

        {/* People rows */}
        <div className="px-6 py-4 space-y-4 overflow-y-auto">
          {people.map((p, idx) => {
            const collapsed = collapsedIds.has(p.id);
            if (collapsed) {
              return (
                <button
                  key={p.id}
                  type="button"
                  onClick={() => toggleCollapsed(p.id)}
                  className="w-full flex items-center justify-between gap-3 rounded-xl border border-border p-3 text-left hover:border-primary/40 transition-colors animate-in fade-in slide-in-from-bottom-2 duration-500"
                >
                  <div className="min-w-0">
                    <p className="text-sm font-medium truncate">
                      {p.name || `Person ${idx + 1}`}
                      <span className="text-muted-foreground font-normal"> · {RELATIONS.find(r => r.value === p.relation)?.label ?? p.relation}</span>
                    </p>
                    {p.employer && <p className="text-xs text-muted-foreground truncate">{p.employer}{p.title ? ` · ${p.title}` : ""}</p>}
                  </div>
                  <ChevronRight className="w-4 h-4 text-muted-foreground shrink-0" />
                </button>
              );
            }
            return (
            <div key={p.id} className="rounded-xl border border-border p-3 space-y-3 animate-in fade-in slide-in-from-bottom-2 duration-500">
              <div className="flex items-center justify-between">
                <button
                  type="button"
                  onClick={() => toggleCollapsed(p.id)}
                  className="flex items-center gap-1 text-xs font-semibold text-muted-foreground uppercase tracking-wide hover:text-foreground transition-colors"
                >
                  <ChevronDown className="w-3.5 h-3.5" />
                  Person {idx + 1}
                </button>
                {people.length > 1 && (
                  <button
                    type="button"
                    onClick={() => removeRow(p.id)}
                    className="text-muted-foreground hover:text-destructive transition-colors"
                    aria-label="Remove person"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                )}
              </div>

              <div className="grid gap-3 sm:grid-cols-2">
                <div className="space-y-1.5">
                  <Label className="text-xs">Full name</Label>
                  <Input
                    placeholder="Jane M. Smith"
                    value={p.name}
                    onChange={(e) => update(p.id, "name", e.target.value)}
                  />
                </div>
                <div className="space-y-1.5">
                  <Label className="text-xs">Relationship</Label>
                  <Select value={p.relation} onValueChange={(v) => update(p.id, "relation", v)}>
                    <SelectTrigger><SelectValue /></SelectTrigger>
                    <SelectContent>
                      {RELATIONS.map(r => <SelectItem key={r.value} value={r.value}>{r.label}</SelectItem>)}
                    </SelectContent>
                  </Select>
                </div>
                <div className="space-y-1.5">
                  <Label className="text-xs">Also known as <span className="text-muted-foreground">(optional)</span></Label>
                  <Input
                    placeholder="Janie"
                    value={p.nicknames ?? ""}
                    onChange={(e) => update(p.id, "nicknames", e.target.value)}
                  />
                </div>
                <div className="space-y-1.5">
                  <Label className="text-xs">
                    Employer {mode === "setup" && p.relation !== "child"
                      ? <span className="text-accent">*</span>
                      : <span className="text-muted-foreground">(optional)</span>}
                  </Label>
                  {/* Shared typeahead — same 1:1 employer→carrier picker as the
                      signup wizard. Tiers off here since the grid has its own
                      job-title field just below. */}
                  <EmployerField person={p} updatePerson={updatePatch} showTiers={false} showLabel={false} />
                </div>
                <div className="space-y-1.5">
                  <Label className="text-xs">Job title <span className="text-muted-foreground">(optional)</span></Label>
                  <Input
                    placeholder="e.g. Senior Analyst"
                    value={p.title ?? ""}
                    onChange={(e) => update(p.id, "title", e.target.value)}
                  />
                </div>
                <div className="space-y-1.5 sm:col-span-2">
                  <div className="flex items-center justify-between">
                    <Label className="text-xs">
                      Pay {mode === "setup" && p.relation !== "child"
                        ? <span className="text-accent">*</span>
                        : <span className="text-muted-foreground">(optional)</span>}
                    </Label>
                    <div className="flex rounded-md border border-border overflow-hidden text-[11px]">
                      {([["salary", "Salary"], ["hourly", "Hourly"]] as const).map(([v, label]) => (
                        <button
                          key={v}
                          type="button"
                          onClick={() => updatePay(p.id, { payType: v })}
                          className={(p.payType ?? "salary") === v
                            ? "px-2.5 py-1 bg-primary text-primary-foreground font-semibold"
                            : "px-2.5 py-1 text-muted-foreground hover:text-foreground"}
                        >
                          {label}
                        </button>
                      ))}
                    </div>
                  </div>
                  {(p.payType ?? "salary") === "hourly" ? (
                    <>
                      <div className="grid grid-cols-2 gap-3">
                        <Input
                          inputMode="decimal"
                          placeholder="$ per hour, e.g. 28.50"
                          value={p.hourlyRate ?? ""}
                          onChange={(e) => updatePay(p.id, { hourlyRate: e.target.value })}
                        />
                        <Input
                          inputMode="numeric"
                          placeholder="Hours/week (40)"
                          maxLength={5}
                          value={p.hoursPerWeek ?? ""}
                          onChange={(e) => updatePay(p.id, { hoursPerWeek: e.target.value })}
                        />
                      </div>
                      {p.salary?.trim() && (
                        <p className="text-[10px] text-accent">≈ {p.salary}/yr — coverage multiples are computed from this.</p>
                      )}
                    </>
                  ) : (
                    <div className="grid grid-cols-2 gap-3">
                      <Input
                        inputMode="numeric"
                        placeholder="$120,000 base salary"
                        value={p.salary ?? ""}
                        onChange={(e) => update(p.id, "salary", e.target.value)}
                      />
                      <Input
                        inputMode="numeric"
                        placeholder="Bonus % (optional)"
                        maxLength={3}
                        value={p.bonusPct ?? ""}
                        onChange={(e) => update(p.id, "bonusPct", e.target.value)}
                      />
                    </div>
                  )}
                </div>
                <p className="text-xs text-muted-foreground -mt-1">Employer identifies your group carrier; job title maps you to the right plan tier (executive and union plans differ); coverage is anchored to pay (1×–5× annual).</p>
                {/* Age isn't a coverage-estimate input, so first-run setup skips
                    it (matching the signup wizard). It stays editable here in
                    Settings, where it sharpens the portability score (55+) and
                    beneficiary sorting. */}
                {mode === "edit" && (
                  <div className="space-y-1.5">
                    <Label className="text-xs">Age <span className="text-muted-foreground">(optional)</span></Label>
                    <Input
                      inputMode="numeric"
                      placeholder="38"
                      maxLength={3}
                      value={p.age ?? ""}
                      onChange={(e) => update(p.id, "age", e.target.value)}
                    />
                  </div>
                )}
              </div>
            </div>
            );
          })}

          {people.length === 1 && !dependentsDeclined ? (
            // Explicit dependents ask — Yes pops the second person's form.
            <div className="rounded-xl border border-primary/40 bg-primary/5 p-4 space-y-2 animate-in fade-in slide-in-from-bottom-2 duration-500">
              <p className="text-sm font-semibold text-foreground">Do you have a spouse or children?</p>
              <p className="text-xs text-muted-foreground">
                Some employers cover them automatically with basic life &amp; AD&amp;D — we can only
                find that coverage if they're listed here.
              </p>
              <div className="flex gap-2">
                <Button variant="gold" size="sm" className="flex-1" onClick={addRow}>
                  <Plus className="w-4 h-4 mr-1" />Yes — add them
                </Button>
                <Button variant="outline" size="sm" className="flex-1" onClick={() => setDependentsDeclined(true)}>
                  No, just me
                </Button>
              </div>
            </div>
          ) : (
            <Button variant="outline" className="w-full gap-2" onClick={addRow}>
              <Plus className="w-4 h-4" />
              Add a dependent
            </Button>
          )}
        </div>

        {/* Actions */}
        <div className="px-6 py-4 border-t border-border flex items-center justify-between gap-3">
          {mode === "edit" ? (
            <Button variant="ghost" onClick={() => onOpenChange(false)} disabled={isSaving}>
              Cancel
            </Button>
          ) : (
            <p className="text-[11px] text-muted-foreground max-w-[55%]">
              Required to analyze your documents and paystubs accurately.
            </p>
          )}
          <Button variant="gold" className="gap-2 shrink-0" onClick={handleSave} disabled={isSaving}>
            {isSaving ? <Loader2 className="w-4 h-4 animate-spin" /> : <Check className="w-4 h-4" />}
            {mode === "setup" ? "Save & continue" : "Save"}
          </Button>
        </div>
      </DialogContent>
      <UpgradeDialog
        open={showUpgrade}
        onOpenChange={setShowUpgrade}
        title="Household members are premium"
        description="The free plan tracks policies for one person. Unlock premium to add your spouse, children, and other household members."
      />
    </Dialog>
  );
}
