import { useMemo } from "react";
import { Link } from "react-router-dom";
import { ArrowLeft, TrendingUp, ShieldCheck, ShieldAlert, Scale, Info } from "lucide-react";
import { Logo } from "@/components/Logo";
import { CarrierLogo, getDomain } from "@/components/ui/CarrierLogo";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import { PaywallGate } from "@/components/PaywallGate";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { naturalDeathPayout, formatCurrency, Policy } from "@/lib/mockData";
import { samePerson } from "@/lib/names";
import {
  getCarrierStrength,
  benchmarkTermMonthly,
  parseSalary,
  COVERAGE_MULTIPLE,
} from "@/lib/carrierIntel";
import { cn } from "@/lib/utils";
import { displayCarrierName } from "@/lib/carrierNames";

const isLife = (p: Policy) => !(p.isAccidentalOnly || p.type === "AD&D");

/** Effective monthly premium regardless of how it was entered. */
function monthlyCost(p: Policy): number {
  if (p.monthlyPremium > 0) return p.monthlyPremium;
  if (p.weeklyPremium && p.weeklyPremium > 0) return (p.weeklyPremium * 52) / 12;
  if (p.annualPremium && p.annualPremium > 0) return p.annualPremium / 12;
  return 0;
}

/** Small tap-friendly info bubble (tooltips don't fire on touch). */
function InfoHint({ children }: { children: React.ReactNode }) {
  return (
    <Popover>
      <PopoverTrigger asChild>
        <button type="button" className="p-1 -m-1 text-muted-foreground hover:text-foreground">
          <Info className="w-3.5 h-3.5" />
        </button>
      </PopoverTrigger>
      <PopoverContent side="top" className="max-w-[260px] w-auto text-xs p-3">
        {children}
      </PopoverContent>
    </Popover>
  );
}

function InsightsContent() {
  const { policies } = usePolicies();
  const { household } = useHousehold();

  // ── Coverage adequacy per earning household member ─────────────────────────
  const coverageRows = useMemo(() => {
    return household.people
      .map(person => {
        const income = parseSalary(person.salary);
        if (!income) return null;
        const coverage = policies
          .filter(isLife)
          .filter(p => samePerson(p.insuredName, person.name))
          .reduce((sum, p) => sum + naturalDeathPayout(p), 0);
        const target = income * COVERAGE_MULTIPLE;
        return { name: person.name, income, coverage, target, pct: Math.min(100, (coverage / target) * 100) };
      })
      .filter(Boolean) as { name: string; income: number; coverage: number; target: number; pct: number }[];
  }, [household.people, policies]);

  // ── Premium check: every policy with a premium, benchmarked when possible ──
  const premiumRows = useMemo(() => {
    return policies
      .map(p => {
        const monthly = monthlyCost(p);
        if (monthly <= 0) return null;
        let typical: number | null = null;
        if (p.type === "Term" && p.deathBenefit > 0) {
          const person = household.people.find(hp => samePerson(hp.name, p.insuredName));
          const age = person?.age ? parseInt(person.age, 10) : NaN;
          if (isFinite(age)) typical = benchmarkTermMonthly(age, p.deathBenefit);
        }
        return { policy: p, monthly, typical, ratio: typical ? monthly / typical : null };
      })
      .filter(Boolean) as { policy: Policy; monthly: number; typical: number | null; ratio: number | null }[];
  }, [policies, household.people]);

  const totalMonthly = premiumRows.reduce((sum, r) => sum + r.monthly, 0);

  // ── Carrier strength — dedup by resolved identity, not raw name ────────────
  // "MetLife" and "Metropolitan Life Insurance Company" are the same carrier;
  // the matched logo domain (or rating fragment) is the canonical identity.
  const carrierRows = useMemo(() => {
    const seen = new Set<string>();
    return policies
      .map(p => ({
        carrier: p.carrier,
        strength: getCarrierStrength(p.carrier),
        identity: getDomain(p.carrier) ?? p.carrier.toLowerCase().replace(/[^a-z0-9]/g, ""),
      }))
      .filter(row => {
        if (!row.identity || seen.has(row.identity)) return false;
        seen.add(row.identity);
        return true;
      });
  }, [policies]);

  return (
    <div className="min-h-screen bg-background">
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-2 min-w-0">
              <Link to="/dashboard" className="p-2 -ml-2 text-muted-foreground hover:text-foreground">
                <ArrowLeft className="w-5 h-5" />
              </Link>
              <Logo className="h-6 w-6" />
              <h1 className="font-display font-bold text-lg truncate">Insights</h1>
            </div>
          </div>
        </div>
      </header>

      <main className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8 pb-28 space-y-8">
        <div>
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5">INSIGHTS</div>
          <h1 className="font-display text-3xl sm:text-4xl font-bold tracking-tight mb-1">What your coverage is telling you.</h1>
          <p className="text-muted-foreground">Adequacy, efficiency, and gaps — measured, not guessed.</p>
        </div>


        {/* ── Coverage adequacy ── */}
        <section>
          <div className="flex items-center gap-2 mb-4">
            <Scale className="w-5 h-5 text-primary" />
            <h2 className="font-display font-semibold text-lg">Coverage vs. Income</h2>
            <InfoHint>
              Financial planners commonly recommend life coverage of about {COVERAGE_MULTIPLE}× annual income.
              Based on salaries saved in your Household settings.
            </InfoHint>
          </div>

          {coverageRows.length === 0 ? (
            <div className="glass-card rounded-xl p-5 text-sm text-muted-foreground">
              Add salaries to your household members in{" "}
              <Link to="/settings" className="text-primary underline">Settings</Link>{" "}
              to see coverage adequacy.
            </div>
          ) : (
            <div className="space-y-3">
              {coverageRows.map(row => (
                <div key={row.name} className="glass-card rounded-xl p-4">
                  <div className="flex items-center justify-between mb-2">
                    <span className="font-medium text-base">{row.name}</span>
                    <span className={cn(
                      "text-xs font-semibold",
                      row.pct >= 100 ? "text-success" : row.pct >= 50 ? "text-warning" : "text-destructive"
                    )}>
                      {formatCurrency(row.coverage)} of {formatCurrency(row.target)}
                    </span>
                  </div>
                  <div className="h-2 rounded-full bg-muted overflow-hidden">
                    <div
                      className={cn(
                        "h-full rounded-full transition-all",
                        row.pct >= 100 ? "bg-success" : row.pct >= 50 ? "bg-warning" : "bg-destructive"
                      )}
                      style={{ width: `${row.pct}%` }}
                    />
                  </div>
                </div>
              ))}
            </div>
          )}
        </section>

        {/* ── Premium check ── */}
        <section>
          <div className="flex items-center gap-2 mb-4">
            <TrendingUp className="w-5 h-5 text-primary" />
            <h2 className="font-display font-semibold text-lg">Premium Check</h2>
            <InfoHint>
              All policies you pay premiums on. Term policies are compared against typical
              market rates for a healthy non-smoker of the same age and coverage amount.
            </InfoHint>
            {totalMonthly > 0 && (
              <span className="ml-auto text-xs font-semibold text-muted-foreground">
                {formatCurrency(Math.round(totalMonthly))}/mo total
              </span>
            )}
          </div>

          {premiumRows.length === 0 ? (
            <div className="glass-card rounded-xl p-5 text-sm text-muted-foreground">
              No policies with premiums yet.
            </div>
          ) : (
            <div className="space-y-3">
              {premiumRows.map(({ policy, monthly, typical, ratio }) => (
                <div key={policy.id} className="glass-card rounded-xl p-4 flex items-center gap-3">
                  <CarrierLogo carrier={policy.carrier} className="w-9 h-9 rounded-lg shrink-0" />
                  <div className="min-w-0 flex-1">
                    <p className="text-base font-medium truncate">{displayCarrierName(policy.carrier)}</p>
                    <p className="text-xs text-muted-foreground truncate">
                      {policy.type} • {formatCurrency(policy.deathBenefit)} • {policy.insuredName}
                    </p>
                  </div>
                  <div className="text-right shrink-0">
                    <p className="text-sm font-semibold">
                      {formatCurrency(Math.round(monthly))}/mo
                    </p>
                    {typical && ratio ? (
                      <p className={cn(
                        "text-xs font-medium",
                        ratio <= 1.15 ? "text-success" : ratio <= 1.6 ? "text-warning" : "text-destructive"
                      )}>
                        typical ~{formatCurrency(typical)}/mo
                      </p>
                    ) : (
                      <p className="text-xs text-muted-foreground/60">no benchmark</p>
                    )}
                  </div>
                </div>
              ))}
            </div>
          )}
        </section>

        {/* ── Carrier strength ── */}
        <section>
          <div className="flex items-center gap-2 mb-4">
            <ShieldCheck className="w-5 h-5 text-primary" />
            <h2 className="font-display font-semibold text-lg">Carrier Strength</h2>
            <InfoHint>
              AM Best financial strength ratings — a measure of an insurer's
              ability to pay claims. A++ and A+ are "Superior".
            </InfoHint>
          </div>

          {carrierRows.length === 0 ? (
            <div className="glass-card rounded-xl p-5 text-sm text-muted-foreground">
              Add policies to see your carriers' financial strength ratings.
            </div>
          ) : (
            <div className="space-y-3">
              {carrierRows.map(({ carrier, strength, identity }) => {
                const strong = strength && ["A++", "A+", "A"].includes(strength.rating);
                return (
                  <div key={identity} className="glass-card rounded-xl p-4 flex items-center gap-3">
                    <CarrierLogo carrier={carrier} className="w-9 h-9 rounded-lg shrink-0" />
                    <p className="text-base font-medium truncate flex-1">{displayCarrierName(carrier)}</p>
                    {strength ? (
                      <span className={cn(
                        "inline-flex items-center gap-1 text-xs font-bold px-2 py-1 rounded-full border shrink-0",
                        strong
                          ? "text-success border-success/30 bg-success/10"
                          : "text-warning border-warning/30 bg-warning/10"
                      )}>
                        {strong ? <ShieldCheck className="w-3.5 h-3.5" /> : <ShieldAlert className="w-3.5 h-3.5" />}
                        {strength.rating} · {strength.label}
                      </span>
                    ) : (
                      <span className="text-xs text-muted-foreground shrink-0">No rating on file</span>
                    )}
                  </div>
                );
              })}
            </div>
          )}
        </section>

        <p className="text-[11px] text-muted-foreground/60 leading-relaxed">
          Ratings and market rates are informational estimates, not financial advice.
          AM Best ratings snapshotted 2025; verify current ratings at ambest.com.
        </p>
      </main>
    </div>
  );
}

export default function Insights() {
  return (
    <PaywallGate feature="Insights">
      <InsightsContent />
    </PaywallGate>
  );
}
