import { useEffect, useMemo } from "react";
import { Link, useNavigate } from "react-router-dom";
import { playSound } from "@/lib/sound";
import { Button } from "@/components/ui/button";
import { ArrowLeft, Shield, LogOut, Users, Loader2 } from "lucide-react";
import { Logo } from "@/components/Logo";
import { calculateHealthScore, calculateBlendedHouseholdScore } from "@/lib/healthScore";
import { PaywallGate } from "@/components/PaywallGate";
import { HealthScoreGauge } from "@/components/dashboard/HealthScoreGauge";
import { ScoreBreakdownCard } from "@/components/dashboard/ScoreBreakdownCard";
import { auth } from "@/lib/firebase";
import { signOut } from "firebase/auth";
import { useToast } from "@/hooks/use-toast";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { naturalDeathPayout, formatCurrency } from "@/lib/mockData";
import { samePerson } from "@/lib/names";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";

function HealthScoreContent() {
  const { policies, isLoading } = usePolicies();
  const { household, isLoading: householdLoading } = useHousehold();
  const navigate = useNavigate();
  const { toast } = useToast();

  const loading = isLoading || householdLoading;

  // A soft shimmer every time the Health Score is opened.
  useEffect(() => { playSound("reveal"); }, []);

  // Household score — a coverage-weighted blend of each member's individual
  // score, so it always lands between the best and worst individual number.
  const portfolioScore = useMemo(
    () => calculateBlendedHouseholdScore(
      policies,
      household.people.map(p => ({ name: p.name, age: p.age ? parseInt(p.age, 10) : undefined }))
    ),
    [policies, household.people]
  );

  // Per-person scores: each household member gets their own subset of policies.
  const personScores = useMemo(() => {
    const peopleSrc =
      household.people.length > 0
        ? household.people.map(p => ({
            name: p.name,
            age: p.age ? parseInt(p.age, 10) : undefined,
          }))
        : [...new Set(policies.map(p => p.insuredName).filter(Boolean))].map(n => ({ name: n, age: undefined as number | undefined }));

    const seen = new Set<string>();
    return peopleSrc
      .filter(({ name }) => {
        const key = name.toLowerCase().trim();
        if (!key || seen.has(key)) return false;
        seen.add(key);
        return true;
      })
      .map(({ name, age }) => {
        const mine = policies.filter(p => samePerson(p.insuredName, name));
        const coverage = mine.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
        const result = mine.length > 0
          ? calculateHealthScore(mine, [name], age)
          : null;
        // Who this coverage pays out to — every named beneficiary across
        // their policies, cleaned of percentages and deduplicated.
        const seen = new Map<string, string>();
        for (const pol of mine) {
          for (const raw of [pol.primaryBeneficiary, pol.secondaryBeneficiary]) {
            if (!raw) continue;
            for (const part of raw.split(/[,&]|\band\b/i)) {
              const nm = part.replace(/\d+(?:\.\d+)?%/g, "").trim();
              if (nm.length > 1 && !seen.has(nm.toLowerCase())) seen.set(nm.toLowerCase(), nm);
            }
          }
        }
        const beneficiaries = [...seen.values()];
        return { name, age, coverage, result, policyCount: mine.length, beneficiaries };
      });
  }, [policies, household.people]);

  // A deterministic Step 1 estimate (instant, no document seen yet) is
  // enough to populate the dashboard but not enough for an honest score —
  // every figure is still a flat guess. Nudge toward Step 2 instead of
  // scoring guesses as if they were confirmed.
  const needsDocuments = !loading && (
    policies.length === 0 || policies.every(p => /ESTIMATED/i.test(p.notes || ""))
  );

  const handleLogout = async () => {
    try {
      await signOut(auth);
      navigate("/login");
    } catch (err: any) {
      toast({ title: "Error signing out", description: err.message, variant: "destructive" });
    }
  };

  return (
    <div className="min-h-screen bg-background">
      {/* Header */}
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-2 min-w-0">
              <Link to="/dashboard">
                <Button variant="ghost" size="icon">
                  <ArrowLeft className="w-5 h-5" />
                </Button>
              </Link>
              <h1 className="font-display font-bold text-base sm:text-lg truncate">Health Score Report</h1>
            </div>
            <Link to="/" className="hidden sm:flex items-center gap-2">
              <Logo className="h-6 w-6 text-primary" />
              <span className="font-display font-semibold text-sm">Policy Blackbox</span>
            </Link>
            <Button variant="ghost" size="icon" className="text-muted-foreground hover:text-foreground shrink-0" onClick={handleLogout}>
              <LogOut className="w-5 h-5" />
            </Button>
          </div>
        </div>
      </header>

      <main className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-8">
        <div>
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5">HEALTH</div>
          <h1 className="font-display text-3xl sm:text-4xl font-bold tracking-tight mb-1">How protected is your family<span className="text-gradient-gold">?</span></h1>
          <p className="text-muted-foreground">One honest score for every person — and the whole household.</p>
        </div>

        {/* Disclaimer */}
        <div className="px-4 py-2 rounded-lg bg-muted/40 border border-border/50 text-xs text-muted-foreground text-center">
          For informational purposes only. Not financial, legal, or insurance advice. Consult a licensed professional before making coverage decisions.
        </div>

        {loading ? (
          <div className="flex flex-col items-center justify-center py-24 gap-4">
            <Loader2 className="w-8 h-8 text-primary animate-spin" />
            <p className="text-muted-foreground text-sm">Analyzing your portfolio…</p>
          </div>
        ) : needsDocuments ? (
          <div className="glass-card p-8 text-center max-w-md mx-auto">
            <Shield className="w-10 h-10 mx-auto text-muted-foreground mb-3" />
            <h2 className="font-display text-lg font-bold mb-1.5">Not enough confirmed yet</h2>
            <p className="text-sm text-muted-foreground mb-5">
              {policies.length === 0
                ? "Your estimate is still on the way — finish Step 1 first."
                : "Your coverage is still an instant estimate, not a confirmed number. Upload a paystub, W-2, or policy document in Step 2 so your Health Score reflects your real coverage, not a guess."}
            </p>
            <Button variant="gold" onClick={() => navigate("/guided-setup")}>Go to Step 2</Button>
          </div>
        ) : (
          <>
            {/* ── PORTFOLIO OVERVIEW ── */}
            <section>
              <h2 className="font-display text-lg font-bold mb-4 flex items-center gap-2">
                <Shield className="w-5 h-5 text-primary" />
                Household Portfolio Score
              </h2>

              <div className="glass-card p-6 mb-6">
                <div className="flex flex-col sm:flex-row sm:items-center gap-6">
                  <div className="flex-shrink-0 mx-auto sm:mx-0">
                    <HealthScoreGauge score={portfolioScore.finalScore} size="lg" />
                  </div>
                  <div className="flex-1 text-center sm:text-left">
                    <p className="text-muted-foreground text-sm leading-relaxed max-w-md">
                      {portfolioScore.bucket === "Healthy"
                        ? "Your household is in solid shape overall, but there are still areas worth reviewing below."
                        : "Your household has gaps that could leave your family exposed. See the breakdown below for specifics."}
                    </p>
                    {portfolioScore.allTips.length > 0 && (
                      <p className="text-xs text-warning mt-2">
                        {portfolioScore.allTips.length} action item{portfolioScore.allTips.length !== 1 ? "s" : ""} found
                      </p>
                    )}
                  </div>
                </div>
              </div>

              {/* 5 breakdown cards */}
              <div className="grid sm:grid-cols-2 gap-3">
                {portfolioScore.breakdown.map(item => (
                  <ScoreBreakdownCard key={item.category} breakdown={item} />
                ))}
              </div>
            </section>

            {/* ── PER-PERSON BREAKDOWN ── */}
            {personScores.length > 0 && (
              <section>
                <h2 className="font-display text-lg font-bold mb-4 flex items-center gap-2">
                  <Users className="w-5 h-5 text-primary" />
                  Individual Scores
                </h2>
                <p className="text-sm text-muted-foreground mb-4">
                  Each person's score is calculated from their policies only — age, coverage type, and employer dependency are all factored in.
                </p>

                <Accordion type="multiple" defaultValue={personScores.map(p => p.name)} className="space-y-3 stagger">
                  {personScores.map(({ name, age, coverage, result, policyCount, beneficiaries }) => {
                    const score = result?.finalScore ?? 0;
                    const scoreColor = !result
                      ? "text-white/30"
                      : score >= 80 ? "text-success"
                      : score >= 50 ? "text-warning"
                      : "text-destructive";

                    return (
                      <AccordionItem
                        key={name}
                        value={name}
                        className="border rounded-xl px-4 bg-card"
                      >
                        <AccordionTrigger className="hover:no-underline py-4">
                          <div className="flex items-center justify-between w-full pr-4">
                            <div className="flex items-center gap-3">
                              <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center text-primary text-sm font-bold">
                                {name.trim().charAt(0).toUpperCase()}
                              </div>
                              <div className="text-left">
                                <p className="font-semibold text-sm">{name}</p>
                                <p className="text-xs text-muted-foreground">
                                  {policyCount === 0
                                    ? "No policies on record"
                                    : `${policyCount} ${policyCount === 1 ? "policy" : "policies"} · ${formatCurrency(coverage)} life coverage`}
                                  {age !== undefined ? ` · Age ${age}` : ""}
                                </p>
                                {beneficiaries.length > 0 && (
                                  <p className="text-xs text-accent/90 mt-0.5">
                                    For {beneficiaries.slice(0, 3).join(" & ")}{beneficiaries.length > 3 ? ` +${beneficiaries.length - 3} more` : ""}
                                  </p>
                                )}
                              </div>
                            </div>

                            {result ? (
                              <div className="flex flex-col items-end mr-2 shrink-0">
                                <span className={`text-2xl font-bold font-display leading-none ${scoreColor}`}>{score}</span>
                                <span className="text-[10px] text-muted-foreground mt-0.5">{score >= 70 ? "Healthy" : "Needs work"}</span>
                              </div>
                            ) : (
                              <span className="text-xs text-white/30 italic mr-2">Not covered</span>
                            )}
                          </div>
                        </AccordionTrigger>

                        <AccordionContent className="pb-4">
                          <Link
                            to={`/person/${encodeURIComponent(name)}`}
                            className="inline-flex items-center gap-1 text-xs text-primary underline mb-3"
                          >
                            View {name.split(" ")[0]}'s full profile →
                          </Link>
                          {!result ? (
                            <div className="py-4 text-center">
                              <p className="text-sm text-muted-foreground">
                                No life insurance policies are on record for {name}.
                              </p>
                              <Link to="/policies">
                                <Button variant="gold" size="sm" className="mt-3">
                                  Add a Policy
                                </Button>
                              </Link>
                            </div>
                          ) : (
                            <div className="grid sm:grid-cols-2 gap-3 pt-2">
                              {result.breakdown.map(item => (
                                <ScoreBreakdownCard key={item.category} breakdown={item} />
                              ))}
                            </div>
                          )}
                        </AccordionContent>
                      </AccordionItem>
                    );
                  })}
                </Accordion>
              </section>
            )}

            {/* CTA */}
            <div className="bg-gradient-to-r from-primary/10 via-primary/5 to-transparent rounded-2xl border border-primary/20 p-6 text-center">
              <h3 className="font-display text-xl font-bold mb-2">Ready to Improve Your Score?</h3>
              <p className="text-muted-foreground mb-4 max-w-md mx-auto text-sm">
                Review your policies, fill in missing info, and add personal coverage to reduce employer dependency.
              </p>
              <Link to="/policies">
                <Button variant="gold" size="lg">Review Your Policies</Button>
              </Link>
              <p className="text-xs text-muted-foreground mt-3">For informational purposes only — not financial advice</p>
            </div>
          </>
        )}
      </main>
    </div>
  );
}

export default function HealthScore() {
  return (
    <PaywallGate feature="Health Score">
      <HealthScoreContent />
    </PaywallGate>
  );
}
