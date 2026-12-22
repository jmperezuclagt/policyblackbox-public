import { useMemo, useState } from "react";
import { Link, useParams, Navigate } from "react-router-dom";
import { ArrowLeft, FileText, DollarSign, TrendingUp, AlertTriangle, Info } from "lucide-react";
import { Logo } from "@/components/Logo";
import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { usePolicies } from "@/hooks/usePolicies";
import { formatCurrency, naturalDeathPayout, Policy } from "@/lib/mockData";
import { cn } from "@/lib/utils";
import { displayCarrierName } from "@/lib/carrierNames";
import { inferEmployerCoverageType } from "@/lib/carrierIntel";
import { groupKeyFor, CATEGORY_ORDER, PolicyGroupBy } from "@/components/dashboard/PolicyGroupedByInsured";
import { Button } from "@/components/ui/button";

/** Effective monthly premium regardless of how it was entered. */
function monthlyCost(p: Policy): number {
  if (p.monthlyPremium > 0) return p.monthlyPremium;
  if (p.weeklyPremium && p.weeklyPremium > 0) return (p.weeklyPremium * 52) / 12;
  if (p.annualPremium && p.annualPremium > 0) return p.annualPremium / 12;
  return 0;
}

const TITLES: Record<string, string> = {
  summary: "Policies",
  premiums: "Premiums",
  "cash-value": "Cash Value",
  "employer-risk": "Employer Risk",
};

export default function Stats() {
  const { kind } = useParams<{ kind: string }>();
  const { policies } = usePolicies();

  if (!kind || !(kind in TITLES)) return <Navigate to="/dashboard" replace />;

  return (
    <div className="min-h-screen bg-background">
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-3xl mx-auto px-4 sm:px-6">
          <div className="flex items-center gap-2 h-16">
            <Link to="/dashboard" className="p-2 -ml-2 text-muted-foreground hover:text-foreground">
              <ArrowLeft className="w-5 h-5" />
            </Link>
            <Logo className="h-6 w-6" />
            <h1 className="font-display font-bold text-lg truncate">{TITLES[kind]}</h1>
          </div>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 sm:px-6 py-6 pb-28">
        {kind === "summary" && <SummaryView policies={policies} />}
        {kind === "premiums" && <PremiumsView policies={policies} />}
        {kind === "cash-value" && <CashValueView policies={policies} />}
        {kind === "employer-risk" && <EmployerRiskView policies={policies} />}
      </main>
    </div>
  );
}

/* ── Policies: short-and-sweet summary with the same groupings as My Policies ── */
const GROUP_OPTIONS: { value: PolicyGroupBy; label: string }[] = [
  { value: "insured", label: "Insured" },
  { value: "owner", label: "Owner" },
  { value: "source", label: "Personal / Work" },
  { value: "employer", label: "Employer" },
  { value: "tier", label: "Basic / Supplemental" },
];

function SummaryView({ policies }: { policies: Policy[] }) {
  const [groupBy, setGroupBy] = useState<PolicyGroupBy>("insured");
  const totalCoverage = useMemo(
    () => policies.reduce((s, p) => s + naturalDeathPayout(p), 0),
    [policies]
  );

  const groups = useMemo(() => {
    const grouped: Record<string, Policy[]> = {};
    policies.forEach(p => {
      const key = groupKeyFor(p, groupBy);
      (grouped[key] ??= []).push(p);
    });
    const keys = Object.keys(grouped).sort((a, b) =>
      (CATEGORY_ORDER[a] ?? 99) - (CATEGORY_ORDER[b] ?? 99) || a.localeCompare(b)
    );
    return keys.map(key => ({
      key,
      policies: grouped[key],
      total: grouped[key].reduce((s, p) => s + naturalDeathPayout(p), 0),
    }));
  }, [policies, groupBy]);

  return (
    <div className="space-y-4">
      <div className="text-center py-2">
        <p className="text-base text-muted-foreground">Total life coverage</p>
        <p className="stat-value text-4xl">{formatCurrency(totalCoverage)}</p>
        <p className="text-xs text-muted-foreground mt-1">
          {policies.length} {policies.length === 1 ? "policy" : "policies"}
        </p>
      </div>

      {/* Same group-by toggle as My Policies */}
      <div className="flex flex-wrap items-center gap-1.5 text-sm">
        <span className="text-muted-foreground mr-1">Group by</span>
        {GROUP_OPTIONS.map(({ value, label }) => (
          <Button
            key={value}
            variant={groupBy === value ? "secondary" : "ghost"}
            size="sm"
            className="h-8 px-3"
            onClick={() => setGroupBy(value)}
          >
            {label}
          </Button>
        ))}
      </div>

      {groups.map(({ key, policies: groupPolicies, total }) => (
        <div key={key} className="space-y-2">
          <div className="flex items-center justify-between pt-1">
            <p className="text-sm font-semibold text-muted-foreground">{key}</p>
            <p className="text-sm font-semibold">{formatCurrency(total)}</p>
          </div>
          {groupPolicies.map(p => (
            <Link
              key={p.id}
              to={`/policy/${p.id}`}
              className="flex items-center gap-3 glass-card rounded-xl p-3 hover:border-primary/30 transition-colors"
            >
              <CarrierLogo carrier={p.carrier} className="w-9 h-9 rounded-lg shrink-0" />
              <div className="min-w-0 flex-1">
                <p className="text-base font-medium truncate">{displayCarrierName(p.carrier)}</p>
                <p className="text-sm text-muted-foreground truncate">{p.type} • {p.insuredName}</p>
              </div>
              <p className="text-base font-semibold shrink-0">{formatCurrency(p.deathBenefit)}</p>
            </Link>
          ))}
        </div>
      ))}

      {policies.length === 0 && (
        <p className="text-center text-sm text-muted-foreground py-8">No policies yet.</p>
      )}
    </div>
  );
}

/* ── Premiums: weekly / monthly / annual breakout ── */
function PremiumsView({ policies }: { policies: Policy[] }) {
  const rows = useMemo(
    () => policies
      .map(p => ({ policy: p, monthly: monthlyCost(p) }))
      .filter(r => r.monthly > 0)
      .sort((a, b) => b.monthly - a.monthly),
    [policies]
  );
  const monthly = rows.reduce((s, r) => s + r.monthly, 0);
  const weekly = (monthly * 12) / 52;
  const annual = monthly * 12;

  return (
    <div className="space-y-5">
      <div className="grid grid-cols-3 gap-3">
        {[
          { label: "Weekly", value: weekly },
          { label: "Monthly", value: monthly },
          { label: "Annual", value: annual },
        ].map(({ label, value }) => (
          <div key={label} className="glass-card rounded-xl p-4 text-center">
            <p className="stat-value text-lg">{formatCurrency(Math.round(value))}</p>
            <p className="text-xs text-muted-foreground mt-0.5">{label}</p>
          </div>
        ))}
      </div>

      <div className="space-y-2">
        {rows.map(({ policy, monthly }) => (
          <div key={policy.id} className="flex items-center gap-3 glass-card rounded-xl p-3">
            <CarrierLogo carrier={policy.carrier} className="w-9 h-9 rounded-lg shrink-0" />
            <div className="min-w-0 flex-1">
              <p className="text-base font-medium truncate">{displayCarrierName(policy.carrier)}</p>
              <p className="text-sm text-muted-foreground truncate">{policy.type} • {policy.insuredName}</p>
            </div>
            <div className="text-right shrink-0">
              <p className="text-base font-semibold">{formatCurrency(Math.round(monthly))}/mo</p>
              <p className="text-[11px] text-muted-foreground">{formatCurrency(Math.round(monthly * 12))}/yr</p>
            </div>
          </div>
        ))}
      </div>
      {rows.length === 0 && (
        <p className="text-center text-sm text-muted-foreground py-8">
          No premiums recorded — employer-paid coverage costs you nothing.
        </p>
      )}
    </div>
  );
}

/* ── Cash value: what could you withdraw ── */
function CashValueView({ policies }: { policies: Policy[] }) {
  const rows = useMemo(
    () => policies
      .filter(p => (p.cashValue ?? 0) > 0)
      .map(p => ({
        policy: p,
        cash: p.cashValue ?? 0,
        loan: p.loanBalance ?? 0,
        available: Math.max(0, (p.cashValue ?? 0) - (p.loanBalance ?? 0)),
      }))
      .sort((a, b) => b.available - a.available),
    [policies]
  );
  const totalAvailable = rows.reduce((s, r) => s + r.available, 0);

  return (
    <div className="space-y-5">
      <div className="text-center py-2">
        <p className="text-base text-muted-foreground">Available to access</p>
        <p className="stat-value text-4xl text-success">{formatCurrency(totalAvailable)}</p>
        <p className="text-xs text-muted-foreground mt-1">cash value minus outstanding loans</p>
      </div>

      <div className="space-y-2">
        {rows.map(({ policy, cash, loan, available }) => (
          <div key={policy.id} className="glass-card rounded-xl p-3">
            <div className="flex items-center gap-3">
              <CarrierLogo carrier={policy.carrier} className="w-9 h-9 rounded-lg shrink-0" />
              <div className="min-w-0 flex-1">
                <p className="text-base font-medium truncate">{displayCarrierName(policy.carrier)}</p>
                <p className="text-sm text-muted-foreground truncate">{policy.type} • {policy.insuredName}</p>
              </div>
              <p className="text-base font-semibold text-success shrink-0">{formatCurrency(available)}</p>
            </div>
            {loan > 0 && (
              <p className="text-[11px] text-muted-foreground mt-1.5 ml-12">
                {formatCurrency(cash)} cash value − {formatCurrency(loan)} loan
              </p>
            )}
          </div>
        ))}
      </div>

      {rows.length === 0 ? (
        <p className="text-center text-sm text-muted-foreground py-8">
          No cash value yet — term and AD&D policies don't build cash value.
        </p>
      ) : (
        <div className="flex items-start gap-2 text-[11px] text-muted-foreground/70 leading-relaxed">
          <Info className="w-3.5 h-3.5 shrink-0 mt-0.5" />
          <p>
            Accessing cash value (withdrawal or loan) can reduce your death benefit
            and may have tax consequences — confirm terms with your carrier first.
          </p>
        </div>
      )}
    </div>
  );
}

/* ── Employer risk: personal vs employer coverage scale ── */
function EmployerRiskView({ policies }: { policies: Policy[] }) {
  const life = useMemo(() => policies.filter(p => !(p.isAccidentalOnly || p.type === "AD&D")), [policies]);
  const employer = life.filter(p => p.source === "Employer");
  const personal = life.filter(p => p.source !== "Employer");
  const employerTotal = employer.reduce((s, p) => s + naturalDeathPayout(p), 0);
  const personalTotal = personal.reduce((s, p) => s + naturalDeathPayout(p), 0);
  const total = employerTotal + personalTotal;
  const employerPct = total > 0 ? Math.round((employerTotal / total) * 100) : 0;
  const risky = employerPct > 40;

  return (
    <div className="space-y-5">
      <div className="text-center py-2">
        <p className="text-base text-muted-foreground">Coverage tied to a job</p>
        <p className={cn("stat-value text-4xl", risky ? "text-warning" : "text-success")}>
          {employerPct}%
        </p>
        <p className="text-xs text-muted-foreground mt-1">
          {risky
            ? "If the job ends, this share of coverage ends with it."
            : "Healthy — most of your coverage is yours regardless of employment."}
        </p>
      </div>

      {/* Scale */}
      <div className="space-y-1.5">
        <div className="h-3 rounded-full overflow-hidden flex bg-muted">
          <div className="bg-success h-full" style={{ width: `${100 - employerPct}%` }} />
          <div className="bg-warning h-full" style={{ width: `${employerPct}%` }} />
        </div>
        <div className="flex justify-between text-xs">
          <span className="text-success font-medium">
            Personal {formatCurrency(personalTotal)}
          </span>
          <span className="text-warning font-medium">
            Employer {formatCurrency(employerTotal)}
          </span>
        </div>
      </div>

      {employer.length > 0 && (
        <div className="space-y-2">
          <p className="text-xs font-medium text-muted-foreground uppercase tracking-wide">At-risk policies</p>
          {employer.map(p => (
            <div key={p.id} className="flex items-center gap-3 glass-card rounded-xl p-3 border-warning/20">
              <CarrierLogo carrier={p.carrier} className="w-9 h-9 rounded-lg shrink-0" />
              <div className="min-w-0 flex-1">
                <p className="text-base font-medium truncate">{displayCarrierName(p.carrier)}</p>
                <p className="text-sm text-muted-foreground truncate">
                  {p.insuredName}
                  {p.employerName ? ` • ${p.employerName}` : ""}
                  {inferEmployerCoverageType(p) ? ` · ${inferEmployerCoverageType(p)}` : ""}
                </p>
              </div>
              <p className="text-base font-semibold shrink-0">{formatCurrency(naturalDeathPayout(p))}</p>
            </div>
          ))}
        </div>
      )}

      {risky && (
        <div className="flex items-start gap-2 rounded-xl bg-warning/10 border border-warning/20 p-3 text-xs text-warning leading-relaxed">
          <AlertTriangle className="w-4 h-4 shrink-0 mt-0.5" />
          <p>
            A personal policy stays with you through job changes, layoffs, and benefit
            cuts — consider building a personal base so your family never depends on an employer.
          </p>
        </div>
      )}
    </div>
  );
}
