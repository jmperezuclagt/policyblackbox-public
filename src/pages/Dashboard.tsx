import { useState, useMemo, useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { DashboardHeader } from "@/components/dashboard/DashboardHeader";
import { AddPolicyModal } from "@/components/dashboard/AddPolicyModal";
import { ManualAddPolicyModal } from "@/components/dashboard/ManualAddPolicyModal";
import { HealthScoreGauge } from "@/components/dashboard/HealthScoreGauge";
import { EditPolicyModal } from "@/components/dashboard/EditPolicyModal";
import { NotificationsSheet } from "@/components/dashboard/NotificationsSheet";
import { OnboardingModal } from "@/components/onboarding/OnboardingModal";
import { useAgeVerified } from "@/components/AgeGate";
import { HouseholdModal } from "@/components/onboarding/HouseholdModal";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import {
  calculatePortfolioStats,
  formatCurrency,
  getInsuredPersons,
  getPayers,
  naturalDeathPayout,
  Policy,
} from "@/lib/mockData";
import { calculateHealthScore, calculateBlendedHouseholdScore } from "@/lib/healthScore";
import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { displayCarrierName } from "@/lib/carrierNames";
import { inferEmployerCoverageType } from "@/lib/carrierIntel";
import { samePerson } from "@/lib/names";
import { useCountUp } from "@/hooks/useCountUp";
import {
  Shield,
  FileText,
  DollarSign,
  AlertTriangle,
  TrendingUp,
  ArrowRight,
  Briefcase,
  Users,
  ChevronRight,
  ChevronUp,
  UserPlus,
} from "lucide-react";
import { Button } from "@/components/ui/button";

export default function Dashboard() {
  const navigate = useNavigate();
  const [isAddPolicyOpen, setIsAddPolicyOpen] = useState(false);
  const [addAction, setAddAction] = useState<"photo" | "paystub" | null>(null);
  const [isManualAddOpen, setIsManualAddOpen] = useState(false);
  const [editingPolicy, setEditingPolicy] = useState<Policy | null>(null);
  const [showOnboarding, setShowOnboarding] = useState(false);
  const [showHousehold, setShowHousehold] = useState(false);
  const [householdMode, setHouseholdMode] = useState<"setup" | "edit">("setup");
  const [showNotifications, setShowNotifications] = useState(false);

  const { policies, addPolicy, updatePolicy, isLoading, loadError, refetch } = usePolicies();
  const { household, isLoading: householdLoading, saveHousehold } = useHousehold();

  // Neither auto-opened dialog may appear while the age gate is up: an open
  // Radix Dialog disables pointer events on <body> and traps focus, freezing
  // the (visually top-most) age-gate form — hit by every fresh signup.
  const ageVerified = useAgeVerified();

  useEffect(() => {
    if (!ageVerified || householdLoading) return;
    const hasSeenOnboarding = localStorage.getItem("pbb_onboarding_complete");
    // Brand-new users (empty household) get the unified welcome that now lives
    // INSIDE the signup wizard, so we skip this pop-up for them — no jarring
    // pop-up → full-page handoff. Only returning users who somehow never saw
    // the intro (already have people on file) still get the slides.
    if (!hasSeenOnboarding && household.people.length > 0) setShowOnboarding(true);
  }, [ageVerified, householdLoading, household.people.length]);

  // After the intro slides, brand-new users go through the page-by-page
  // signup wizard (household + employer/coverage questions → an instant
  // deterministic first estimate, no web-search wait) instead of the old
  // single-form household modal. Only fires for a genuinely empty household
  // (never seen setup) — someone who already has people on file but hasn't
  // hit "completed" (e.g. closed the old modal mid-edit) gets the lighter
  // inline modal instead of being dropped back into the full wizard.
  useEffect(() => {
    if (showOnboarding || householdLoading || !ageVerified) return;
    if (household.completed) return;
    if (household.people.length === 0) { navigate("/welcome"); return; }
    setHouseholdMode("setup");
    setShowHousehold(true);
  }, [showOnboarding, householdLoading, household.completed, household.people.length, ageVerified, navigate]);

  const handleOnboardingComplete = () => {
    localStorage.setItem("pbb_onboarding_complete", "true");
    setShowOnboarding(false);
  };

  const insuredPersons = useMemo(() => getInsuredPersons(policies), [policies]);
  const payers = useMemo(() => getPayers(policies), [policies]);
  // Person pickers are fed by the household (source of truth for people);
  // fall back to policy-derived names only if no household is set up yet.
  const householdNames = useMemo(
    () => household.people.map(p => p.name).filter(Boolean),
    [household.people]
  );
  const pickerPeople = householdNames.length > 0 ? householdNames : insuredPersons;
  const pickerPayers = householdNames.length > 0 ? householdNames : payers;

  const stats = useMemo(() => calculatePortfolioStats(policies, "Natural"), [policies]);
  // Midnight count-up on the hero coverage figure
  const animatedCoverage = useCountUp(stats.totalLifeCoverage);
  const healthScore = useMemo(
    () => calculateBlendedHouseholdScore(
      policies,
      household.people.map(p => ({ name: p.name, age: p.age ? parseInt(p.age, 10) : undefined }))
    ),
    [policies, household.people]
  );

  const employerBenefit = policies
    .filter((p) => p.source === "Employer")
    .reduce((sum, p) => sum + p.deathBenefit, 0);
  const employerPoliciesCount = policies.filter((p) => p.source === "Employer").length;

  // What the cash value is actually worth to the family — outstanding loans
  // come out of it (and out of the death benefit) if unpaid.
  const netCashValue = useMemo(
    () => policies.reduce((sum, p) => sum + Math.max(0, (p.cashValue ?? 0) - (p.loanBalance ?? 0)), 0),
    [policies]
  );

  // Per-insured coverage breakdown — show every household member (or every unique
  // insured name from policies if no household is set up). Always shows all people,
  // even those with zero policies (so missing coverage is visible at a glance).
  const insuredBreakdown = useMemo(() => {
    type Row = { name: string; coverage: number; score: number; hasPolicies: boolean };
    const rows: Row[] = [];
    const seen = new Set<string>();

    // Prefer household (canonical names + age data); fall back to policy insured names.
    const peopleSrc: { name: string; age?: number }[] =
      household.people.length > 0
        ? household.people.map(p => ({
            name: p.name,
            age: p.age ? parseInt(p.age, 10) : undefined,
          }))
        : [...new Set(policies.map(p => p.insuredName).filter(Boolean))].map(n => ({ name: n }));

    peopleSrc.forEach(({ name, age }) => {
      const key = name.toLowerCase().trim();
      if (!key || seen.has(key)) return;
      seen.add(key);

      // Match policies to this person using samePerson (handles name variants).
      const mine = policies.filter(p => samePerson(p.insuredName, name));
      const coverage = mine.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
      const score = mine.length > 0
        ? calculateHealthScore(mine, [name], age).finalScore
        : 0;
      rows.push({ name, coverage, score, hasPolicies: mine.length > 0 });
    });
    return rows;
  }, [policies, household.people]);

  // Count actionable notifications for the bell badge.
  const notificationCount = useMemo(() => {
    let n = 0;
    const now = Date.now();
    policies.forEach(p => {
      if (p.expirationDate) {
        const daysLeft = Math.ceil((new Date(p.expirationDate).getTime() - now) / 86400000);
        if (daysLeft <= 90) n++;
      }
      if (!p.primaryBeneficiary) n++;
    });
    const totalLife = policies.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
    const employerLife = policies.filter(p => p.source === "Employer").reduce((sum, p) => sum + naturalDeathPayout(p), 0);
    if (totalLife > 0 && employerLife / totalLife > 0.4) n++;
    const uncovered = household.people.filter(person =>
      !policies.some(p => samePerson(p.insuredName, person.name))
    );
    if (uncovered.length > 0) n++;
    return n;
  }, [policies, household.people]);

  return (
    <div className="min-h-screen bg-background">
      <DashboardHeader
        onAddPolicy={() => { setAddAction(null); setIsAddPolicyOpen(true); }}
        onAddAction={(a) => { setAddAction(a); setIsAddPolicyOpen(true); }}
        onManualAdd={() => setIsManualAddOpen(true)}
        onManageHousehold={() => { setHouseholdMode("edit"); setShowHousehold(true); }}
        onNotificationsClick={() => setShowNotifications(true)}
        notificationCount={notificationCount}
      />

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 space-y-4">

        {/* Network / load error banner */}
        {loadError && (
          <div className="flex items-center justify-between gap-3 rounded-xl bg-destructive/10 border border-destructive/20 px-4 py-3">
            <div className="flex items-center gap-2">
              <AlertTriangle className="w-4 h-4 text-destructive shrink-0" />
              <p className="text-sm text-destructive">{loadError}</p>
            </div>
            <Button variant="ghost" size="sm" onClick={() => refetch()} className="text-destructive hover:text-destructive shrink-0">
              Retry
            </Button>
          </div>
        )}

        {/* Hero — Midnight gradient panel: what your family receives on any-cause
            death (life insurance only). AD&D stacks on top ONLY if death is
            accidental, so it's shown separately. */}
        <div className="pt-4 pb-2">
          <div className="rounded-2xl p-6 relative overflow-hidden"
               style={{ background: "linear-gradient(150deg, #231C15, #3A2A1C)" }}>
            <div className="pointer-events-none absolute -top-16 -right-16 w-56 h-56 rounded-full opacity-50"
                 style={{ background: "var(--gradient-glow)" }} />
            <p className="text-white/50 text-sm font-medium mb-1">Total coverage protecting your family</p>
            {isLoading ? (
              <div className="h-12 w-48 rounded-lg bg-white/10 animate-pulse" />
            ) : (
              <p className="stat-value text-4xl sm:text-5xl" style={{ color: "#F7C9A6" }}>
                {formatCurrency(Math.round(animatedCoverage))}
              </p>
            )}
            {!isLoading && stats.totalAccidentalCoverage > stats.totalLifeCoverage && (
              <p className="text-white/50 text-sm mt-1.5">
                If accidental: <span className="text-white/90 font-semibold">{formatCurrency(stats.totalAccidentalCoverage)}</span>
                <span className="text-white/35"> (incl. AD&D)</span>
              </p>
            )}
            <div className="inline-flex items-center gap-2 mt-4 rounded-full px-3 py-1 text-xs"
                 style={{ background: "rgba(255,255,255,.1)", color: "#F7C9A6" }}>
              ● {isLoading ? "Loading…" : `${policies.length} active ${policies.length === 1 ? "policy" : "policies"}`}
            </div>
          </div>

          {/* Per-insured breakdown */}
          {!isLoading && insuredBreakdown.length > 0 && (
            <div className="mt-4 space-y-2 stagger">
              {insuredBreakdown.map(({ name, coverage, score, hasPolicies }) => {
                const scoreColor = !hasPolicies
                  ? "text-white/30"
                  : score >= 80 ? "text-success"
                  : score >= 50 ? "text-warning"
                  : "text-destructive";
                const scoreBg = !hasPolicies
                  ? "bg-white/5"
                  : score >= 80 ? "bg-success/10"
                  : score >= 50 ? "bg-warning/10"
                  : "bg-destructive/10";
                return (
                  <button
                    key={name}
                    onClick={() => navigate(`/person/${encodeURIComponent(name)}`)}
                    className="w-full flex items-center justify-between rounded-xl bg-white/5 border border-white/8 px-4 py-2.5 text-left hover:border-primary/40 transition-colors"
                  >
                    <div className="flex items-center gap-2.5">
                      <div className="w-8 h-8 rounded-full bg-primary/15 flex items-center justify-center text-primary text-xs font-bold">
                        {name.trim().charAt(0).toUpperCase()}
                      </div>
                      <span className="text-white text-base font-medium">{name}</span>
                    </div>
                    <div className="flex items-center gap-3">
                      {hasPolicies ? (
                        <>
                          <span className="text-white/70 text-base font-semibold">{formatCurrency(coverage)}</span>
                          <div className={`flex items-center gap-1 rounded-full px-2 py-0.5 ${scoreBg}`}>
                            <Shield className={`w-3 h-3 shrink-0 ${scoreColor}`} />
                            <span className={`text-xs font-bold ${scoreColor}`}>{score}</span>
                          </div>
                        </>
                      ) : (
                        <span className="text-white/30 text-sm italic">No coverage</span>
                      )}
                    </div>
                  </button>
                );
              })}
              {/* Household editing lives with the people, not in the Add Policy
                  menu — adding a dependent isn't adding a policy. */}
              <button
                onClick={() => { setHouseholdMode("edit"); setShowHousehold(true); }}
                className="w-full flex items-center justify-center gap-2 rounded-xl border border-dashed border-white/12 px-4 py-2.5 text-sm text-white/60 hover:text-white hover:border-primary/40 transition-colors"
              >
                <UserPlus className="w-4 h-4" />
                Edit household or add a dependent
              </button>
            </div>
          )}
        </div>

        {/* Health Score Banner */}
        <div className="relative overflow-hidden glass-card p-5">
          <div className="absolute top-0 right-0 w-40 h-40 bg-primary/10 rounded-full blur-3xl pointer-events-none" />
          <div className="relative flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div className="flex items-center gap-5">
              <HealthScoreGauge score={healthScore.finalScore} size="md" />
              <div>
                <div className="flex items-center gap-2 mb-1.5">
                  <Shield className="w-4 h-4 text-primary" />
                  <h3 className="font-display font-semibold text-white text-base">Health Score</h3>
                </div>
                <ul className="space-y-1">
                  {healthScore.allTips.slice(0, 1).map((tip, i) => (
                    <li key={i} className="flex items-start gap-2 text-sm text-white/50">
                      <AlertTriangle className="w-3 h-3 text-warning shrink-0 mt-0.5" />
                      <span className="line-clamp-2">{tip}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </div>
            <div className="flex flex-col items-end gap-1">
              <Link to="/health-score">
                <Button variant="gold" size="sm" className="gap-2 shrink-0 rounded-full">
                  <TrendingUp className="w-4 h-4" />
                  Full Report
                  <ChevronRight className="w-4 h-4" />
                </Button>
              </Link>
              <p className="text-white/25 text-[10px] text-right">For info only · Not financial advice</p>
            </div>
          </div>
        </div>

        {/* Stats Grid — each tile opens its dedicated breakdown page */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 stagger">
          <StatCard
            icon={<FileText className="w-4 h-4" />}
            label="Policies"
            value={stats.totalPolicies.toString()}
            sublabel="Active"
            iconColor="text-primary"
            iconBg="bg-primary/10"
            href="/stats/summary"
          />
          <StatCard
            icon={<DollarSign className="w-4 h-4" />}
            label="Annual Premium"
            value={formatCurrency(stats.annualPremiums)}
            sublabel="Per year"
            iconColor="text-accent"
            iconBg="bg-accent/10"
            href="/stats/premiums"
          />
          <StatCard
            icon={<TrendingUp className="w-4 h-4" />}
            label="Cash Value"
            value={formatCurrency(netCashValue)}
            sublabel="After loans"
            iconColor="text-accent"
            iconBg="bg-accent/10"
            href="/stats/cash-value"
          />
          <StatCard
            icon={<AlertTriangle className="w-4 h-4" />}
            label="Employer Risk"
            value={formatCurrency(employerBenefit)}
            sublabel={`${employerPoliciesCount} ${employerPoliciesCount === 1 ? "policy" : "policies"}`}
            iconColor="text-warning"
            iconBg="bg-warning/10"
            href="/stats/employer-risk"
          />
        </div>

        {/* Quick Links */}
        <div className="grid grid-cols-2 gap-3">
          <QuickLinkCard
            icon={<Briefcase className="w-5 h-5" />}
            title="Find Carrier"
            description="Who insures your employer?"
            href="/carrier-finder"
            color="text-warning"
            bg="bg-warning/10"
          />
          <QuickLinkCard
            icon={<Users className="w-5 h-5" />}
            title="Emergency Guide"
            description="Claim steps and carrier contacts"
            href="/emergency"
            color="text-accent"
            bg="bg-accent/10"
          />
        </div>

        {/* Policy list */}
        <div className="glass-card overflow-hidden">
          <div className="flex items-center justify-between px-5 py-4 border-b border-white/8">
            <h2 className="font-display font-semibold text-white text-base">Portfolio</h2>
            <Link to="/policies">
              <button className="text-primary text-sm font-semibold flex items-center gap-1 hover:text-primary/80 transition-colors">
                View all <ArrowRight className="w-3 h-3" />
              </button>
            </Link>
          </div>

          {policies.length === 0 ? (
            <div className="text-center py-12 px-4">
              <div className="w-14 h-14 rounded-full bg-primary/10 flex items-center justify-center mx-auto mb-4">
                <Shield className="w-7 h-7 text-primary" />
              </div>
              <p className="text-white/50 text-sm mb-4">No policies yet. Add your first one.</p>
              <Button variant="gold" size="sm" onClick={() => setIsAddPolicyOpen(true)} className="rounded-full">
                Add First Policy
              </Button>
            </div>
          ) : (
            <div>
              {policies.slice(0, 3).map((policy, i) => (
                <button
                  key={policy.id}
                  onClick={() => navigate("/policies")}
                  className="w-full flex items-center justify-between px-5 py-4 hover:bg-white/4 transition-colors border-b border-white/5 last:border-0 text-left"
                >
                  <div className="flex items-center gap-3">
                    <CarrierLogo
                      carrier={policy.carrier}
                      className="w-10 h-10 rounded-full shrink-0"
                      fallback={
                        policy.source === "Employer"
                          ? <Briefcase className="w-4.5 h-4.5 text-warning" />
                          : <Shield className="w-4.5 h-4.5 text-primary" />
                      }
                    />
                    <div>
                      <p className="text-white text-base font-medium">{displayCarrierName(policy.carrier)}</p>
                      <p className="text-white/40 text-sm">
                        {policy.type} · {policy.insuredName}
                        {inferEmployerCoverageType(policy) && (
                          <span className="text-warning/70"> · {inferEmployerCoverageType(policy)}</span>
                        )}
                      </p>
                    </div>
                  </div>
                  <div className="text-right">
                    <p className="text-white text-base font-semibold">{formatCurrency(policy.deathBenefit)}</p>
                    <p className="text-white/40 text-sm">Death benefit</p>
                  </div>
                </button>
              ))}
              {policies.length > 3 && (
                <Link to="/policies" className="block px-5 py-3 text-center hover:bg-white/4 transition-colors">
                  <p className="text-primary text-sm font-semibold">View {policies.length - 3} more policies</p>
                </Link>
              )}
            </div>
          )}
        </div>
      </main>

      <AddPolicyModal
        open={isAddPolicyOpen}
        initialAction={addAction}
        onOpenChange={(o) => { setIsAddPolicyOpen(o); if (!o) setAddAction(null); }}
        onPolicyAdded={addPolicy}
        existingPolicies={policies}
        onManualAdd={() => setIsManualAddOpen(true)}
        household={household.people}
        onHouseholdChange={(people) => saveHousehold(people, true)}
      />
      <ManualAddPolicyModal
        open={isManualAddOpen}
        onOpenChange={setIsManualAddOpen}
        onPolicyAdded={addPolicy}
        insuredPersons={pickerPeople}
        payers={pickerPayers}
      />
      <EditPolicyModal
        open={!!editingPolicy}
        onOpenChange={(open) => !open && setEditingPolicy(null)}
        policy={editingPolicy}
        onSave={updatePolicy}
        insuredPersons={pickerPeople}
        payers={pickerPayers}
      />
      <NotificationsSheet
        open={showNotifications}
        onOpenChange={setShowNotifications}
        policies={policies}
        people={household.people}
      />
      <OnboardingModal open={showOnboarding} onComplete={handleOnboardingComplete} />
      <HouseholdModal
        open={showHousehold}
        mode={householdMode}
        initialPeople={household.people}
        onOpenChange={setShowHousehold}
        onSave={(people) => saveHousehold(people, true)}
        onSkip={() => saveHousehold(household.people, true)}
      />
    </div>
  );
}

// eslint-disable-next-line
function StatCard({ icon, label, value, sublabel, iconColor, iconBg, href }: {
  icon: React.ReactNode;
  label: string;
  value: string;
  sublabel: string;
  iconColor: string;
  iconBg: string;
  href?: string;
}) {
  const card = (
    <div className="glass-card p-4 hover:border-white/15 transition-colors">
      <div className={`w-8 h-8 rounded-xl ${iconBg} flex items-center justify-center mb-3 ${iconColor}`}>
        {icon}
      </div>
      <p className="stat-value text-white text-xl font-bold leading-tight">{value}</p>
      <p className="text-white/40 text-sm mt-0.5">{label}</p>
    </div>
  );
  return href ? <Link to={href} className="block">{card}</Link> : card;
}

// Same box dimensions as StatCard so every dashboard cell reads uniform:
// p-4, 8×8 icon tile, two lines of text.
function QuickLinkCard({ icon, title, description, href, color, bg }: {
  icon: React.ReactNode;
  title: string;
  description: string;
  href: string;
  color: string;
  bg: string;
}) {
  return (
    <Link to={href} className="block h-full">
      <div className="glass-card p-4 h-full hover:border-white/15 transition-all group">
        <div className={`w-8 h-8 rounded-xl ${bg} ${color} flex items-center justify-center mb-3 group-hover:scale-105 transition-transform [&>svg]:w-4 [&>svg]:h-4`}>
          {icon}
        </div>
        <h3 className="font-display font-semibold text-white text-base leading-tight">{title}</h3>
        <p className="text-white/40 text-sm mt-0.5">{description}</p>
      </div>
    </Link>
  );
}
