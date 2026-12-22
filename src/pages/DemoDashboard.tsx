import { Link } from "react-router-dom";
import { Button } from "@/components/ui/button";
import {
  Shield, FileText, DollarSign, AlertTriangle,
  TrendingUp, ArrowRight, Briefcase, Users,
  ChevronRight, ChevronUp,
} from "lucide-react";
import { HealthScoreGauge } from "@/components/dashboard/HealthScoreGauge";
import { Logo } from "@/components/Logo";
import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { displayCarrierName } from "@/lib/carrierNames";

// Sample data mirrors the shape of real policies — including employer tiers
// and a policy loan — so the demo matches what signed-in users actually see.
const demoPolicies = [
  { id: "1", carrier: "Northwestern Mutual", policyType: "Whole Life", insuredName: "John Smith", deathBenefit: 500000, cashValue: 45000, loanBalance: 8000, annualPremium: 6200, isEmployerProvided: false, tier: null as string | null },
  { id: "2", carrier: "MetLife", policyType: "Term", insuredName: "John Smith", deathBenefit: 150000, cashValue: 0, loanBalance: 0, annualPremium: 0, isEmployerProvided: true, employerName: "Tech Corp Inc.", tier: "Basic" },
  { id: "3", carrier: "Prudential", policyType: "Term", insuredName: "Sarah Smith", deathBenefit: 750000, cashValue: 0, loanBalance: 0, annualPremium: 890, isEmployerProvided: false, tier: null },
  { id: "4", carrier: "New York Life", policyType: "Universal", insuredName: "John Smith", deathBenefit: 250000, cashValue: 28000, loanBalance: 0, annualPremium: 3600, isEmployerProvided: false, tier: null },
  { id: "5", carrier: "AFLAC", policyType: "AD&D", insuredName: "John Smith", deathBenefit: 100000, cashValue: 0, loanBalance: 0, annualPremium: 180, isEmployerProvided: false, tier: null },
  { id: "6", carrier: "Lincoln Financial", policyType: "Term", insuredName: "Sarah Smith", deathBenefit: 75000, cashValue: 0, loanBalance: 0, annualPremium: 240, isEmployerProvided: true, employerName: "Healthcare Systems LLC", tier: "Supplemental" },
  { id: "7", carrier: "MassMutual", policyType: "Whole Life", insuredName: "Emily Smith", deathBenefit: 50000, cashValue: 5200, loanBalance: 0, annualPremium: 480, isEmployerProvided: false, tier: null },
];

const totalPolicies = demoPolicies.length;
// Life pays on any death; accidental-only coverage stacks on top
// solely when death is accidental — so it's excluded from the headline number.
const isAccidentalOnly = (p: { policyType: string }) => /accident|ad&d/i.test(p.policyType);
const totalLifeCoverage = demoPolicies.filter(p => !isAccidentalOnly(p)).reduce((s, p) => s + p.deathBenefit, 0);
const totalAccidentalCoverage = demoPolicies.reduce((s, p) => s + p.deathBenefit, 0);
const annualPremiums = demoPolicies.reduce((s, p) => s + p.annualPremium, 0);
const employerPolicies = demoPolicies.filter(p => p.isEmployerProvided).length;
const employerBenefit = demoPolicies.filter(p => p.isEmployerProvided).reduce((s, p) => s + p.deathBenefit, 0);
// Match the real dashboard: cash value NET of outstanding loans.
const netCashValue = demoPolicies.reduce((s, p) => s + Math.max(0, p.cashValue - p.loanBalance), 0);

// Per-person rows, mirroring the real dashboard's insured breakdown.
const insuredBreakdown = [
  { name: "John Smith", coverage: 900000, score: 74 },
  { name: "Sarah Smith", coverage: 825000, score: 81 },
  { name: "Emily Smith", coverage: 50000, score: 88 },
];

// Household score is the coverage-weighted blend of the individual scores —
// same rule as the real app, so it always lands between the lowest and
// highest member instead of contradicting them.
const householdScore = Math.round(
  insuredBreakdown.reduce((sum, p) => sum + p.score * p.coverage, 0) /
  insuredBreakdown.reduce((sum, p) => sum + p.coverage, 0)
);

const fmt = (v: number) => new Intl.NumberFormat("en-US", { style: "currency", currency: "USD", minimumFractionDigits: 0, maximumFractionDigits: 0 }).format(v);

export default function DemoDashboard() {
  return (
    <div className="min-h-screen bg-background">
      {/* Demo banner — padded below the iPhone notch/Dynamic Island */}
      <div className="bg-primary/10 border-b border-primary/20 px-4 pb-2 pt-[calc(env(safe-area-inset-top)+0.5rem)]">
        <div className="max-w-7xl mx-auto flex items-center justify-between gap-4">
          <p className="text-xs text-primary font-medium">
            Demo Mode — Sample data. Sign in to manage your real policies.
          </p>
          <Link to="/login">
            <Button variant="gold" size="sm" className="gap-1.5 rounded-full text-xs px-4">
              Sign In <ArrowRight className="w-3.5 h-3.5" />
            </Button>
          </Link>
        </div>
      </div>

      {/* Header */}
      <header className="sticky top-0 z-40 bg-background/80 backdrop-blur-xl border-b border-white/8 pt-[env(safe-area-inset-top)]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-14">
            <Link to="/" className="flex items-center gap-2">
              <Logo className="h-7 w-7 text-primary" />
              <span className="font-display font-bold text-white text-base tracking-tight">Policy Blackbox</span>
            </Link>
            <Link to="/login">
              <Button variant="gold" size="sm" className="rounded-full px-5">Create Account</Button>
            </Link>
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 space-y-4 pb-12">

        {/* Hero — Midnight gradient panel, same as the real dashboard */}
        <div className="pt-4 pb-2">
          <div className="rounded-2xl p-6 relative overflow-hidden"
               style={{ background: "linear-gradient(150deg, #231C15, #3A2A1C)" }}>
            <div className="pointer-events-none absolute -top-16 -right-16 w-56 h-56 rounded-full opacity-50"
                 style={{ background: "var(--gradient-glow)" }} />
            <h1 className="font-display text-white text-xl sm:text-2xl font-bold mb-2">Demo household portfolio</h1>
            <p className="text-white/50 text-sm font-medium mb-1">Total coverage protecting your family</p>
            <p className="stat-value text-4xl sm:text-5xl" style={{ color: "#F7C9A6" }}>{fmt(totalLifeCoverage)}</p>
            {totalAccidentalCoverage > totalLifeCoverage && (
              <p className="text-white/50 text-sm mt-1.5">
                If accidental: <span className="text-white/90 font-semibold">{fmt(totalAccidentalCoverage)}</span>
                <span className="text-white/35"> (incl. AD&D)</span>
              </p>
            )}
            <div className="inline-flex items-center gap-2 mt-4 rounded-full px-3 py-1 text-xs"
                 style={{ background: "rgba(255,255,255,.1)", color: "#F7C9A6" }}>
              ● {totalPolicies} active policies
            </div>
          </div>

          {/* Per-insured breakdown */}
          <div className="mt-4 space-y-2">
            {insuredBreakdown.map(({ name, coverage, score }) => {
              const scoreColor = score >= 80 ? "text-success" : score >= 50 ? "text-warning" : "text-destructive";
              const scoreBg = score >= 80 ? "bg-success/10" : score >= 50 ? "bg-warning/10" : "bg-destructive/10";
              return (
                <div key={name} className="flex items-center justify-between rounded-xl bg-white/5 border border-white/8 px-4 py-2.5">
                  <div className="flex items-center gap-2.5">
                    <div className="w-8 h-8 rounded-full bg-primary/15 flex items-center justify-center text-primary text-xs font-bold">
                      {name.charAt(0)}
                    </div>
                    <span className="text-white text-base font-medium">{name}</span>
                  </div>
                  <div className="flex items-center gap-3">
                    <span className="text-white/70 text-base font-semibold">{fmt(coverage)}</span>
                    <div className={`flex items-center gap-1 rounded-full px-2 py-0.5 ${scoreBg}`}>
                      <Shield className={`w-3 h-3 shrink-0 ${scoreColor}`} />
                      <span className={`text-xs font-bold ${scoreColor}`}>{score}</span>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>

        {/* Health Score Banner — one tip, matching the real layout */}
        <div className="relative overflow-hidden glass-card p-5">
          <div className="absolute top-0 right-0 w-40 h-40 bg-primary/10 rounded-full blur-3xl pointer-events-none" />
          <div className="relative flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div className="flex items-center gap-5">
              <HealthScoreGauge score={householdScore} size="md" />
              <div>
                <div className="flex items-center gap-2 mb-1.5">
                  <Shield className="w-4 h-4 text-primary" />
                  <h3 className="font-display font-semibold text-white text-base">Health Score</h3>
                </div>
                <ul className="space-y-1">
                  <li className="flex items-start gap-2 text-sm text-white/50">
                    <AlertTriangle className="w-3 h-3 text-warning shrink-0 mt-0.5" />
                    <span className="line-clamp-2">A significant share of coverage only lasts as long as this job.</span>
                  </li>
                </ul>
              </div>
            </div>
            <div className="flex flex-col items-end gap-1">
              <Link to="/login">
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

        {/* Stats Grid — identical tiles to the signed-in dashboard */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
          <StatCard icon={<FileText className="w-4 h-4" />} label="Policies" value={totalPolicies.toString()} iconColor="text-primary" iconBg="bg-primary/10" />
          <StatCard icon={<DollarSign className="w-4 h-4" />} label="Annual Premium" value={fmt(annualPremiums)} iconColor="text-accent" iconBg="bg-accent/10" />
          <StatCard icon={<TrendingUp className="w-4 h-4" />} label="Cash Value" value={fmt(netCashValue)} iconColor="text-accent" iconBg="bg-accent/10" />
          <StatCard icon={<AlertTriangle className="w-4 h-4" />} label="Employer Risk" value={fmt(employerBenefit)} iconColor="text-warning" iconBg="bg-warning/10" />
        </div>

        {/* Quick Links — Find Carrier + Emergency Guide, same as real dash */}
        <div className="grid grid-cols-2 gap-3">
          <QuickLinkCard icon={<Briefcase />} title="Find Carrier" description="Who insures your employer?" href="/login" color="text-warning" bg="bg-warning/10" />
          <QuickLinkCard icon={<Users />} title="Emergency Guide" description="Claim steps and carrier contacts" href="/login" color="text-accent" bg="bg-accent/10" />
        </div>

        {/* Portfolio — logos, colloquial names, and tier tags like the real list */}
        <div className="glass-card overflow-hidden">
          <div className="flex items-center justify-between px-5 py-4 border-b border-white/8">
            <h2 className="font-display font-semibold text-white text-base">Portfolio</h2>
            <Link to="/login">
              <button className="text-primary text-sm font-semibold flex items-center gap-1 hover:text-primary/80 transition-colors">
                View all <ArrowRight className="w-3 h-3" />
              </button>
            </Link>
          </div>
          {demoPolicies.slice(0, 3).map((policy) => (
            <Link key={policy.id} to="/login" className="w-full flex items-center justify-between px-5 py-4 hover:bg-white/4 transition-colors border-b border-white/5 last:border-0">
              <div className="flex items-center gap-3">
                <CarrierLogo
                  carrier={policy.carrier}
                  className="w-10 h-10 rounded-full shrink-0"
                  fallback={
                    policy.isEmployerProvided
                      ? <Briefcase className="w-4.5 h-4.5 text-warning" />
                      : <Shield className="w-4.5 h-4.5 text-primary" />
                  }
                />
                <div>
                  <p className="text-white text-base font-medium">{displayCarrierName(policy.carrier)}</p>
                  <p className="text-white/40 text-sm">
                    {policy.policyType} · {policy.insuredName}
                    {policy.tier && <span className="text-warning/70"> · {policy.tier}</span>}
                  </p>
                </div>
              </div>
              <div className="text-right">
                <p className="text-white text-base font-semibold">{fmt(policy.deathBenefit)}</p>
                <p className="text-white/40 text-sm">Death benefit</p>
              </div>
            </Link>
          ))}
          <Link to="/login" className="block px-5 py-3 text-center hover:bg-white/4 transition-colors">
            <p className="text-primary text-sm font-semibold">View {demoPolicies.length - 3} more policies</p>
          </Link>
        </div>

        {/* CTA */}
        <div className="text-center pt-2">
          <Link to="/login">
            <Button variant="gold" size="lg" className="gap-2 rounded-full px-8">
              Create Free Account
              <ArrowRight className="w-5 h-5" />
            </Button>
          </Link>
        </div>
      </main>
    </div>
  );
}

// Identical recipe to the real dashboard's StatCard.
function StatCard({ icon, label, value, iconColor, iconBg }: {
  icon: React.ReactNode; label: string; value: string; iconColor: string; iconBg: string;
}) {
  return (
    <div className="glass-card p-4 hover:border-white/15 transition-colors">
      <div className={`w-8 h-8 rounded-xl ${iconBg} flex items-center justify-center mb-3 ${iconColor}`}>{icon}</div>
      <p className="stat-value text-white text-xl font-bold leading-tight">{value}</p>
      <p className="text-white/40 text-sm mt-0.5">{label}</p>
    </div>
  );
}

// Identical recipe to the real dashboard's QuickLinkCard.
function QuickLinkCard({ icon, title, description, href, color, bg }: {
  icon: React.ReactNode; title: string; description: string; href: string; color: string; bg: string;
}) {
  return (
    <Link to={href} className="block h-full">
      <div className="glass-card p-4 h-full hover:border-white/15 transition-all group">
        <div className={`w-8 h-8 rounded-xl ${bg} ${color} flex items-center justify-center mb-3 group-hover:scale-105 transition-transform [&>svg]:w-4 [&>svg]:h-4`}>{icon}</div>
        <h3 className="font-display font-semibold text-white text-base leading-tight">{title}</h3>
        <p className="text-white/40 text-sm mt-0.5">{description}</p>
      </div>
    </Link>
  );
}
