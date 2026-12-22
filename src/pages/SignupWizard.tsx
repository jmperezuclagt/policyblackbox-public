import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { doc, setDoc, serverTimestamp } from "firebase/firestore";
import { auth, db } from "@/lib/firebase";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Slider } from "@/components/ui/slider";
import { Logo } from "@/components/Logo";
import { useHousehold, HouseholdPerson, Relation, newPerson, annualFromHourly } from "@/hooks/useHousehold";
import { usePolicies } from "@/hooks/usePolicies";
import { peekEmployerBenefit, resolveEmployerEstimate } from "@/lib/deterministicEstimate";
import { CoverageKnowledge, tierLabel } from "@/lib/coverageConfidence";
import { EmployerField } from "@/components/household/EmployerField";
import { FieldKind, isWizardEligible, buildFieldSteps } from "@/lib/householdFlow";
import { useToast } from "@/hooks/use-toast";
import { cn } from "@/lib/utils";
import { ManualAddPolicyModal } from "@/components/dashboard/ManualAddPolicyModal";
import { ArrowLeft, ArrowRight, Building2, Check, FileText, Loader2, PencilLine, Plus, ShieldCheck, Trash2, Users, Zap } from "lucide-react";

const RELATIONS: { value: Relation; label: string }[] = [
  { value: "self", label: "Me" },
  { value: "spouse", label: "Spouse / Partner" },
  { value: "child", label: "Child" },
  { value: "other", label: "Other" },
];

type Screen = { kind: "welcome" } | { kind: "household" } | { kind: FieldKind; personId: string } | { kind: "finish" };

// A one-page-per-question sign-up flow (employer, salaried/hourly, pay,
// government?, full-time?, union?) so the FIRST estimate is computed
// deterministically (src/lib/deterministicEstimate.ts) the instant the last
// answer lands — no web-search wait between finishing signup and landing on
// the dashboard. Deep research (real carrier lookup) stays available later
// from Guided Setup's Re-run, once the user wants to sharpen it.
export default function SignupWizard() {
  const navigate = useNavigate();
  const { saveHousehold } = useHousehold();
  const { addPolicy } = usePolicies();
  const { toast } = useToast();
  const [manualOpen, setManualOpen] = useState(false);

  const [people, setPeople] = useState<HouseholdPerson[]>(() => {
    const displayName = auth.currentUser?.displayName?.trim() || "";
    return [{ ...newPerson("self"), name: displayName }];
  });
  const [screens, setScreens] = useState<Screen[]>([{ kind: "welcome" }, { kind: "household" }]);
  const [screenIdx, setScreenIdx] = useState(0);
  const [finishing, setFinishing] = useState(false);
  // personId → whether their employer plan needs pay to size amounts.
  // Default true until we peek the DB after employer entry (fail-open: ask pay).
  const [needsPayByPerson, setNeedsPayByPerson] = useState<Record<string, boolean>>({});
  const [knowledgeByPerson, setKnowledgeByPerson] = useState<Record<string, CoverageKnowledge>>({});
  const [peeking, setPeeking] = useState(false);

  const updatePerson = (id: string, patch: Partial<HouseholdPerson>) =>
    setPeople(prev => prev.map(p => (p.id === id ? { ...p, ...patch } : p)));

  const addRow = () => setPeople(prev => [...prev, newPerson(prev.some(p => p.relation === "spouse") ? "child" : "spouse")]);
  const removeRow = (id: string) => setPeople(prev => prev.filter(p => p.id !== id));

  const screen = screens[screenIdx];
  const totalSteps = screens.length;

  const goBack = () => setScreenIdx(i => Math.max(0, i - 1));

  // Advance one screen, but skip a person's pay questions entirely when they have
  // no employer — "leave it blank and skip ahead" should jump past the rest of
  // that person's steps, not walk through disabled "Skipping…" screens.
  const goNext = () => setScreenIdx(i => {
    let next = i + 1;
    while (next < screens.length) {
      const s = screens[next];
      if ((s.kind === "payType" || s.kind === "payAmount")) {
        const per = people.find(p => p.id === (s as any).personId);
        if (per && !per.employer?.trim()) { next++; continue; }
      }
      break;
    }
    return Math.min(screens.length - 1, next);
  });

  const confirmHousehold = () => {
    const named = people.filter(p => p.name.trim());
    if (named.length === 0) {
      toast({ variant: "destructive", title: "Add at least your own name to continue" });
      return;
    }
    setPeople(named);
    // Start with employer-only steps; pay screens are spliced in only when the
    // matched plan is a salary multiple (see advanceAfterEmployer).
    const seedPay: Record<string, boolean> = {};
    for (const p of named.filter(isWizardEligible)) seedPay[p.id] = false;
    setNeedsPayByPerson(seedPay);
    const built: Screen[] = buildFieldSteps(named, seedPay);
    setScreens([{ kind: "welcome" }, { kind: "household" }, ...built, { kind: "finish" }]);
    setScreenIdx(2);
  };

  /** After employer is answered: peek DB → only ask pay if needed to size $. */
  const advanceAfterEmployer = async (personId: string) => {
    const person = people.find(p => p.id === personId);
    const employer = person?.employer?.trim();
    if (!employer) {
      goNext();
      return;
    }
    setPeeking(true);
    try {
      const peek = await peekEmployerBenefit(employer, person?.workState);
      setKnowledgeByPerson(prev => ({ ...prev, [personId]: peek.knowledge }));
      const nextNeeds = { ...needsPayByPerson, [personId]: peek.needsSalary };
      setNeedsPayByPerson(nextNeeds);
      const named = people.filter(p => p.name.trim());
      const built = buildFieldSteps(named, nextNeeds);
      const nextScreens: Screen[] = [{ kind: "welcome" }, { kind: "household" }, ...built, { kind: "finish" }];
      setScreens(nextScreens);
      // Land on the next step for this person (payType if needed, else finish/next person).
      const employerIdx = nextScreens.findIndex(
        s => s.kind === "employer" && (s as any).personId === personId,
      );
      let next = employerIdx + 1;
      while (next < nextScreens.length) {
        const s = nextScreens[next];
        if ((s.kind === "payType" || s.kind === "payAmount") && (s as any).personId === personId && !nextNeeds[personId]) {
          next++;
          continue;
        }
        break;
      }
      setScreenIdx(Math.min(nextScreens.length - 1, next));
    } catch {
      // Fail open — ask pay so salary-multiple plans still size.
      setNeedsPayByPerson(prev => ({ ...prev, [personId]: true }));
      const named = people.filter(p => p.name.trim());
      const nextNeeds = { ...needsPayByPerson, [personId]: true };
      const built = buildFieldSteps(named, nextNeeds);
      setScreens([{ kind: "welcome" }, { kind: "household" }, ...built, { kind: "finish" }]);
      goNext();
    } finally {
      setPeeking(false);
    }
  };

  // True when at least one working adult named an employer — i.e. there's an
  // employer plan to estimate. When nobody does, the household may still hold
  // personal policies, so we route them to add a document or connect their bank
  // instead of dropping them on an empty dashboard.
  const anyEmployer = people.some(p => isWizardEligible(p) && !!p.employer?.trim());

  // Save the household, then send the no-employer user straight to a way to add
  // their personal coverage (document upload or bank connect).
  const saveAndRoute = async (route: string) => {
    setFinishing(true);
    try {
      await saveHousehold(people, true);
      localStorage.setItem("pbb_onboarding_complete", "true");
      navigate(route);
    } catch (e) {
      toast({ variant: "destructive", title: "Something went wrong saving your answers", description: "Please try again." });
      setFinishing(false);
    }
  };

  const finish = async () => {
    setFinishing(true);
    try {
      await saveHousehold(people, true);

      const estimates: Record<string, any> = {};
      for (const person of people.filter(isWizardEligible)) {
        const policies = await resolveEmployerEstimate(person);
        if (policies.length === 0) {
          estimates[person.id] = { status: "empty", policies: [], employer: person.employer?.trim() };
          continue;
        }
        const addedIds: string[] = [];
        for (const pol of policies) {
          const saved = await addPolicy({
            carrier: pol.carrier,
            type: pol.type,
            source: pol.source,
            employerName: pol.employerName,
            employerCoverageType: pol.employerCoverageType,
            premiumPaidBy: pol.premiumPaidBy,
            isEmployerPaid: pol.isEmployerPaid,
            insuredName: pol.insuredName,
            payerName: pol.payerName,
            deathBenefit: pol.naturalDeathBenefit || pol.accidentalDeathBenefit || 0,
            naturalDeathBenefit: pol.naturalDeathBenefit,
            accidentalDeathBenefit: pol.accidentalDeathBenefit,
            cashValue: 0,
            loanBalance: 0,
            monthlyPremium: 0,
            annualPremium: 0,
            isAccidentalOnly: pol.isAccidentalOnly,
            status: "Active",
            notes: pol.notes,
            sourceUrl: pol.sourceUrl,
            documents: [],
          });
          if (saved?.id) addedIds.push(saved.id);
        }
        estimates[person.id] = {
          status: "done", policies, added: true, addedIds, employer: person.employer?.trim(),
        };
      }

      const uid = auth.currentUser?.uid;
      if (uid) {
        await setDoc(
          doc(db, "users", uid, "profile", "guidedSetup"),
          { estimates, checklist: {}, updatedAt: serverTimestamp() },
          { merge: true },
        );
      }

      navigate("/dashboard");
    } catch (e) {
      toast({ variant: "destructive", title: "Something went wrong saving your answers", description: "Please try again." });
      setFinishing(false);
    }
  };

  return (
    <div className="min-h-screen flex flex-col bg-background px-4 py-8">
      <div className="w-full max-w-md mx-auto flex-1 flex flex-col">
        <div className="flex items-center justify-center gap-2.5 mb-6">
          <Logo className="h-8 w-auto" />
          <span className="font-display font-bold text-lg">Policy Blackbox</span>
        </div>

        {/* Progress */}
        <div className="flex gap-1 mb-8">
          {screens.map((_, i) => (
            <div key={i} className={cn("h-1 flex-1 rounded-full transition-colors", i <= screenIdx ? "bg-primary" : "bg-border")} />
          ))}
        </div>

        <div className="flex-1 flex flex-col justify-center">
          {screen.kind === "welcome" && (
            <WelcomeScreen
              name={people[0]?.name?.split(" ")[0] || ""}
              onStart={() => {
                // This wizard's welcome replaces the old pop-up slides — record
                // it so the Dashboard never shows the pop-up on top afterwards.
                localStorage.setItem("pbb_onboarding_complete", "true");
                setScreenIdx(i => Math.min(screens.length - 1, i + 1));
              }}
            />
          )}
          {screen.kind === "household" && (
            <HouseholdScreen people={people} updatePerson={updatePerson} addRow={addRow} removeRow={removeRow} onContinue={confirmHousehold} />
          )}
          {screen.kind !== "welcome" && screen.kind !== "household" && screen.kind !== "finish" && (
            <FieldScreen
              screen={screen}
              person={people.find(p => p.id === (screen as any).personId)!}
              updatePerson={updatePerson}
              peeking={peeking}
              onNext={
                screen.kind === "employer"
                  ? () => advanceAfterEmployer((screen as any).personId)
                  : goNext
              }
              onBack={goBack}
            />
          )}
          {screen.kind === "finish" && anyEmployer && (
            <div className="text-center space-y-5">
              <div className="w-14 h-14 mx-auto rounded-full bg-accent/10 flex items-center justify-center">
                {finishing ? <Loader2 className="w-6 h-6 text-accent animate-spin" /> : <Check className="w-6 h-6 text-accent" />}
              </div>
              <div>
                <h1 className="font-display text-xl font-bold mb-1.5">
                  {finishing ? "Building your first estimate…" : "That's everything we need"}
                </h1>
                <p className="text-sm text-muted-foreground">
                  {finishing
                    ? "This is instant — no waiting on a search. Taking you to your dashboard."
                    : "We'll estimate Basic Life & AD&D from what we already know — then take you to your dashboard. Upload a paystub or document later to sharpen it."}
                </p>
                {Object.values(knowledgeByPerson).length > 0 && (
                  <div className="mt-3 space-y-1.5 text-left">
                    {people.filter(isWizardEligible).map(p => {
                      const k = knowledgeByPerson[p.id];
                      if (!k) return null;
                      return (
                        <p key={p.id} className="text-xs rounded-lg border border-border px-3 py-2">
                          <span className="font-semibold text-accent">Tier {k.tier} · {tierLabel(k.tier)}</span>
                          <span className="text-muted-foreground"> — {k.summary}</span>
                        </p>
                      );
                    })}
                  </div>
                )}
              </div>
              {!finishing && (
                <div className="flex gap-3">
                  <Button variant="outline" className="flex-1" onClick={goBack}>
                    <ArrowLeft className="w-4 h-4 mr-1.5" />Back
                  </Button>
                  <Button variant="gold" className="flex-1" onClick={finish}>
                    Finish
                  </Button>
                </div>
              )}
            </div>
          )}
          {/* No employer named → no employer plan to estimate, but the household
              may hold personal policies. Offer the two ways to bring them in. */}
          {screen.kind === "finish" && !anyEmployer && (
            <div className="text-center space-y-5">
              <div className="w-14 h-14 mx-auto rounded-full bg-primary/10 flex items-center justify-center">
                {finishing ? <Loader2 className="w-6 h-6 text-primary animate-spin" /> : <ShieldCheck className="w-6 h-6 text-primary" />}
              </div>
              <div>
                <h1 className="font-display text-xl font-bold mb-1.5">Let's add your coverage</h1>
                <p className="text-sm text-muted-foreground">
                  No employer plan to estimate — but if you have personal policies, add a document or connect your bank and we'll pull them in.
                </p>
              </div>
              <div className="space-y-3">
                <button
                  type="button"
                  disabled={finishing}
                  onClick={() => saveAndRoute("/guided-setup")}
                  className="w-full flex items-center gap-3 rounded-xl border border-border p-3.5 text-left hover:border-primary/40 transition-colors disabled:opacity-50"
                >
                  <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                    <FileText className="w-4 h-4 text-primary" />
                  </div>
                  <div className="min-w-0">
                    <p className="text-sm font-semibold">Add a document</p>
                    <p className="text-xs text-muted-foreground mt-0.5">Upload a policy, paystub, or benefits summary — we'll read the details.</p>
                  </div>
                </button>
                <button
                  type="button"
                  disabled={finishing}
                  onClick={() => saveAndRoute("/bank-connect")}
                  className="w-full flex items-center gap-3 rounded-xl border border-border p-3.5 text-left hover:border-primary/40 transition-colors disabled:opacity-50"
                >
                  <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                    <Building2 className="w-4 h-4 text-primary" />
                  </div>
                  <div className="min-w-0">
                    <p className="text-sm font-semibold">Connect your bank</p>
                    <p className="text-xs text-muted-foreground mt-0.5">We'll spot recurring insurance premiums and add those policies for you.</p>
                  </div>
                </button>
                <button
                  type="button"
                  disabled={finishing}
                  onClick={() => setManualOpen(true)}
                  className="w-full flex items-center gap-3 rounded-xl border border-border p-3.5 text-left hover:border-primary/40 transition-colors disabled:opacity-50"
                >
                  <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                    <PencilLine className="w-4 h-4 text-primary" />
                  </div>
                  <div className="min-w-0">
                    <p className="text-sm font-semibold">Enter it manually</p>
                    <p className="text-xs text-muted-foreground mt-0.5">Know the details? Add a policy one quick question at a time.</p>
                  </div>
                </button>
              </div>
              <div className="flex gap-3">
                <Button variant="outline" className="flex-1" onClick={goBack} disabled={finishing}>
                  <ArrowLeft className="w-4 h-4 mr-1.5" />Back
                </Button>
                <Button variant="ghost" className="flex-1" onClick={() => saveAndRoute("/dashboard")} disabled={finishing}>
                  Skip for now
                </Button>
              </div>
            </div>
          )}
        </div>
      </div>

      <ManualAddPolicyModal
        open={manualOpen}
        onOpenChange={setManualOpen}
        insuredPersons={people.map(p => p.name).filter(Boolean)}
        payers={people.map(p => p.name).filter(Boolean)}
        householdPeople={people}
        onPolicyAdded={async (policy) => {
          setManualOpen(false);
          try {
            await addPolicy(policy);
          } catch { /* still route — they can retry from the dashboard */ }
          await saveAndRoute("/dashboard");
        }}
      />
    </div>
  );
}

// Welcome is now the FIRST screen of the wizard itself — same container, logo
// and progress dots as every other step — instead of a separate Dialog pop-up
// that jarringly hands off to a full page. One continuous flow, one look.
function WelcomeScreen({ name, onStart }: { name: string; onStart: () => void }) {
  const points = [
    { icon: Zap, title: "An instant estimate", desc: "Answer a few taps and we estimate your employer life & AD&D coverage on the spot — no waiting, no upload needed." },
    { icon: ShieldCheck, title: "Verified carriers", desc: "We match your employer to real DOL filings and published benefits — so you see the actual carrier, not a guess." },
    { icon: FileText, title: "Exact figures when ready", desc: "Add a paystub or benefits doc later to turn the estimate into your plan's precise numbers." },
  ];
  return (
    <div className="space-y-6">
      <div className="text-center">
        <h1 className="font-display text-2xl font-bold mb-1.5">
          {name ? `Welcome, ${name}.` : "Welcome to Policy Blackbox."}
        </h1>
        <p className="text-sm text-muted-foreground">Let's find out what you're actually covered for. Takes about a minute.</p>
      </div>
      <div className="space-y-3">
        {points.map(p => (
          <div key={p.title} className="flex items-start gap-3 rounded-xl border border-border p-3.5">
            <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
              <p.icon className="w-4 h-4 text-primary" />
            </div>
            <div className="min-w-0">
              <p className="text-sm font-semibold">{p.title}</p>
              <p className="text-xs text-muted-foreground mt-0.5">{p.desc}</p>
            </div>
          </div>
        ))}
      </div>
      <Button variant="gold" className="w-full" onClick={onStart}>
        Get started<ArrowRight className="w-4 h-4 ml-1.5" />
      </Button>
    </div>
  );
}

function HouseholdScreen({ people, updatePerson, addRow, removeRow, onContinue }: {
  people: HouseholdPerson[];
  updatePerson: (id: string, patch: Partial<HouseholdPerson>) => void;
  addRow: () => void;
  removeRow: (id: string) => void;
  onContinue: () => void;
}) {
  return (
    <div className="space-y-5">
      <div className="text-center">
        <Users className="w-8 h-8 mx-auto text-primary mb-2" />
        <h1 className="font-display text-xl font-bold mb-1.5">Who's in your household?</h1>
        <p className="text-sm text-muted-foreground">Start with yourself — add your dependents if you want their coverage included too.</p>
      </div>
      <div className="space-y-3">
        {people.map((p) => (
          p.relation === "self" ? (
            // Self: just a name (prefilled from Google/Apple sign-in when we have
            // it). No box, no "Me" toggle — keeps this reading as one clean
            // question, consistent with the tap-pages that follow.
            <div key={p.id} className="space-y-1.5">
              <Label className="text-xs">Your name</Label>
              <Input autoFocus={!p.name} placeholder="Your name" value={p.name} onChange={(e) => updatePerson(p.id, { name: e.target.value })} />
            </div>
          ) : (
            <div key={p.id} className="space-y-2.5">
              <div className="flex items-center gap-2">
                <Input className="flex-1" placeholder="Their name" value={p.name} onChange={(e) => updatePerson(p.id, { name: e.target.value })} />
                <button type="button" onClick={() => removeRow(p.id)} className="shrink-0 p-2 text-muted-foreground hover:text-destructive transition-colors" aria-label="Remove person">
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
              <div className="grid grid-cols-3 gap-2">
                {RELATIONS.filter(r => r.value !== "self").map(r => (
                  <button
                    key={r.value}
                    type="button"
                    onClick={() => updatePerson(p.id, { relation: r.value })}
                    className={cn(
                      "h-11 rounded-xl border text-sm font-semibold transition-colors",
                      p.relation === r.value ? "bg-primary text-primary-foreground border-primary" : "border-border text-foreground hover:border-primary/40"
                    )}
                  >
                    {r.value === "spouse" ? "Spouse" : r.value === "child" ? "Child" : "Other"}
                  </button>
                ))}
              </div>
            </div>
          )
        ))}
        <Button variant="outline" className="w-full gap-2" onClick={addRow}>
          <Plus className="w-4 h-4" />Add a dependent
        </Button>
      </div>
      <Button variant="gold" className="w-full" onClick={onContinue}>
        Continue<ArrowRight className="w-4 h-4 ml-1.5" />
      </Button>
    </div>
  );
}
function FieldScreen({ screen, person, updatePerson, onNext, onBack, peeking }: {
  screen: Extract<Screen, { kind: FieldKind }>;
  person: HouseholdPerson;
  updatePerson: (id: string, patch: Partial<HouseholdPerson>) => void;
  onNext: () => void;
  onBack: () => void;
  peeking?: boolean;
}) {
  const who = person.relation === "self" ? "you" : person.name.split(" ")[0];
  const possessive = person.relation === "self" ? "your" : `${person.name.split(" ")[0]}'s`;

  // Pick an option and auto-advance to the next page — the whole point of the
  // wizard is one tap per question, no separate "Next" for button choices. The
  // brief delay lets the selection highlight register before the page turns.
  const selectNext = (patch: Partial<HouseholdPerson>) => {
    updatePerson(person.id, patch);
    window.setTimeout(onNext, 160);
  };

  let title = "";
  let body: React.ReactNode = null;
  let canAdvance = true;

  if (screen.kind === "employer") {
    title = who === "you" ? "Who do you work for?" : `Who does ${who} work for?`;
    // Employer is optional — leaving it blank is the "not currently working" skip
    // the hint promises, so Next must stay enabled either way (blank -> skip the
    // rest of this person's pay questions; see employerBlank below).
    canAdvance = true;
    body = (
      <div className="space-y-3">
        <EmployerField person={person} updatePerson={updatePerson} autoFocus />
        <p className="text-xs text-muted-foreground">Not currently working? Leave it blank — the button becomes “No employer? Skip.”</p>
      </div>
    );
  } else if (screen.kind === "payType") {
    title = `Is ${possessive} pay salaried or hourly?`;
    canAdvance = !!person.payType;
    body = (
      <div className="grid grid-cols-2 gap-3">
        {(["salary", "hourly"] as const).map(v => (
          <button
            key={v}
            type="button"
            onClick={() => selectNext({ payType: v })}
            className={cn(
              "h-14 rounded-xl border text-base font-semibold capitalize transition-colors",
              person.payType === v ? "bg-primary text-primary-foreground border-primary" : "border-border text-foreground hover:border-primary/40"
            )}
          >
            {v}
          </button>
        ))}
      </div>
    );
  } else if (screen.kind === "payAmount") {
    title = `What's ${possessive} pay?`;
    // No typing — drag the slider(s) to set pay. We seed a sensible default so the
    // value is always valid and Next is enabled.
    canAdvance = true;
    body = person.payType === "hourly"
      ? <HourlyPicker person={person} updatePerson={updatePerson} possessive={possessive} />
      : <SalaryPicker person={person} updatePerson={updatePerson} possessive={possessive} />;
  }

  const employerBlank = !person.employer?.trim() && screen.kind !== "employer";
  // On the employer step itself, a blank field means "skip ahead" — label the
  // action button "Skip" so the option the hint describes is actually visible.
  const isEmployerSkip = screen.kind === "employer" && !person.employer?.trim();

  return (
    <div className="space-y-5">
      <div className="text-center">
        <Building2 className="w-7 h-7 mx-auto text-primary mb-2" />
        <h1 className="font-display text-xl font-bold">{title}</h1>
      </div>
      {employerBlank ? (
        <p className="text-sm text-muted-foreground text-center">Skipping the rest of {possessive} questions — no employer means no employer plan to estimate.</p>
      ) : body}
      <div className="flex gap-3">
        <Button variant="outline" className="flex-1" onClick={onBack}>
          <ArrowLeft className="w-4 h-4 mr-1.5" />Back
        </Button>
        <Button variant="gold" className="flex-1" onClick={onNext} disabled={peeking || (!employerBlank && !canAdvance)}>
          {peeking ? <Loader2 className="w-4 h-4 mr-1.5 animate-spin" /> : null}
          {isEmployerSkip ? "No employer? Skip" : peeking ? "Checking plan…" : "Next"}
          {!peeking && <ArrowRight className="w-4 h-4 ml-1.5" />}
        </Button>
      </div>
    </div>
  );
}

const CHIP = "px-3 py-1.5 rounded-full border text-sm font-semibold transition-colors";

// Set annual salary by slider (coarse) OR exact keyboard entry (precise). Slider
// spans $0–$2M with fine steps; the manual field takes any exact figure and can
// exceed $2M. Seeds an $80k default. `salary` stays the canonical "$120,000"
// string the rest of the app reads.
function SalaryPicker({ person, updatePerson, possessive }: {
  person: HouseholdPerson;
  updatePerson: (id: string, patch: Partial<HouseholdPerson>) => void;
  possessive: string;
}) {
  const MIN = 0, MAX = 2000000, STEP = 1000, DEFAULT = 80000;
  const parsed = parseInt(String(person.salary ?? "").replace(/[^0-9]/g, ""), 10);
  const value = Number.isFinite(parsed) && parsed >= 0 ? parsed : DEFAULT;
  const set = (v: number) => updatePerson(person.id, { salary: `$${Math.max(0, v).toLocaleString()}` });
  // Seed the default once so Next is enabled without the user having to touch it.
  useEffect(() => { if (!person.salary?.trim()) set(DEFAULT); }, []); // eslint-disable-line react-hooks/exhaustive-deps
  const clamped = Math.min(Math.max(value, MIN), MAX);
  return (
    <div className="space-y-6">
      <div className="text-center">
        <p className="font-display text-4xl font-bold">${value.toLocaleString()}</p>
        <p className="text-xs text-muted-foreground mt-1">Drag to set {possessive} annual base salary</p>
      </div>
      <Slider min={MIN} max={MAX} step={STEP} value={[clamped]} onValueChange={([v]) => set(v)} />
      <div className="flex justify-between text-[11px] text-muted-foreground"><span>$0</span><span>$2M+</span></div>
      {/* Precise manual entry — takes any exact figure, including above $2M. */}
      <div className="flex items-center gap-2 justify-center">
        <span className="text-xs text-muted-foreground">Or type exact:</span>
        <div className="relative">
          <span className="absolute left-3 top-1/2 -translate-y-1/2 text-sm text-muted-foreground pointer-events-none">$</span>
          <Input
            inputMode="numeric"
            className="w-40 pl-6"
            value={value ? value.toLocaleString() : ""}
            onChange={(e) => {
              const n = parseInt(e.target.value.replace(/[^0-9]/g, ""), 10);
              set(Number.isFinite(n) ? n : 0);
            }}
          />
        </div>
      </div>
      <div className="flex flex-wrap gap-2 justify-center">
        {[50000, 100000, 250000, 500000, 1000000].map(v => (
          <button key={v} type="button" onClick={() => set(v)}
            className={cn(CHIP, value === v ? "bg-primary text-primary-foreground border-primary" : "border-border text-foreground hover:border-primary/40")}>
            {v >= 1000000 ? `$${v / 1000000}M` : `$${v / 1000}k`}
          </button>
        ))}
      </div>
    </div>
  );
}

// Drag-to-set hourly rate + hours/week — no keyboard. Keeps `salary` canonical by
// annualizing on every change (rate × hours × 52).
function HourlyPicker({ person, updatePerson, possessive }: {
  person: HouseholdPerson;
  updatePerson: (id: string, patch: Partial<HouseholdPerson>) => void;
  possessive: string;
}) {
  const RATE_MIN = 10, RATE_MAX = 150, RATE_STEP = 0.5, RATE_DEF = 25;
  const HRS_MIN = 10, HRS_MAX = 60, HRS_STEP = 1, HRS_DEF = 40;
  const rate = parseFloat(String(person.hourlyRate ?? "").replace(/[^0-9.]/g, "")) || RATE_DEF;
  const hrs = parseFloat(String(person.hoursPerWeek ?? "").replace(/[^0-9.]/g, "")) || HRS_DEF;
  const write = (r: number, h: number) => {
    const annual = annualFromHourly(String(r), String(h));
    updatePerson(person.id, { hourlyRate: String(r), hoursPerWeek: String(h), salary: annual ? `$${annual.toLocaleString()}` : "" });
  };
  useEffect(() => { if (!person.hourlyRate?.trim()) write(RATE_DEF, HRS_DEF); }, []); // eslint-disable-line react-hooks/exhaustive-deps
  const annual = annualFromHourly(String(rate), String(hrs));
  return (
    <div className="space-y-6">
      <div className="text-center">
        <p className="font-display text-4xl font-bold">${rate.toFixed(2)}<span className="text-lg font-semibold text-muted-foreground">/hr</span></p>
        {annual && <p className="text-xs text-accent mt-1">≈ ${annual.toLocaleString()}/yr at {hrs} hrs/week</p>}
      </div>
      <div className="space-y-2">
        <div className="flex justify-between text-xs"><span className="text-muted-foreground">Hourly rate</span><span className="font-semibold">${rate.toFixed(2)}</span></div>
        <Slider min={RATE_MIN} max={RATE_MAX} step={RATE_STEP} value={[Math.min(Math.max(rate, RATE_MIN), RATE_MAX)]} onValueChange={([v]) => write(v, hrs)} />
      </div>
      <div className="space-y-2">
        <div className="flex justify-between text-xs"><span className="text-muted-foreground">Hours / week</span><span className="font-semibold">{hrs}</span></div>
        <Slider min={HRS_MIN} max={HRS_MAX} step={HRS_STEP} value={[Math.min(Math.max(hrs, HRS_MIN), HRS_MAX)]} onValueChange={([v]) => write(rate, v)} />
      </div>
    </div>
  );
}
