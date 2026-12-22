import { useMemo } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { ArrowLeft, Shield, Briefcase, HeartHandshake, ChevronRight } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Logo } from "@/components/Logo";
import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { usePolicies } from "@/hooks/usePolicies";
import { samePerson } from "@/lib/names";
import { formatCurrency, Policy } from "@/lib/mockData";
import { displayCarrierName } from "@/lib/carrierNames";
import { Reveal } from "@/components/Reveal";

// Does this raw name field (possibly "A & B", "Jane 50%, John 50%") include the person?
function fieldIncludes(raw: string | undefined, person: string): boolean {
  if (!raw) return false;
  return raw
    .split(/[,&]|\band\b/i)
    .map(part => part.replace(/\d+(?:\.\d+)?%/g, "").trim())
    .filter(Boolean)
    .some(part => samePerson(part, person));
}

function PolicyRow({ policy, sub }: { policy: Policy; sub: string }) {
  const navigate = useNavigate();
  return (
    <button
      onClick={() => navigate(`/policy/${policy.id}`)}
      className="w-full flex items-center gap-3 glass-card px-4 py-3 text-left hover:border-primary/40 transition-colors"
    >
      <CarrierLogo carrier={policy.carrier} className="w-9 h-9 rounded-lg shrink-0" />
      <div className="flex-1 min-w-0">
        <p className="text-sm font-semibold truncate">{displayCarrierName(policy.carrier)}{policy.type ? ` — ${policy.type}` : ""}</p>
        <p className="text-xs text-muted-foreground truncate">{sub}</p>
      </div>
      <span className="font-display font-bold text-sm shrink-0">{formatCurrency(policy.deathBenefit || 0)}</span>
      <ChevronRight className="w-4 h-4 text-muted-foreground shrink-0" />
    </button>
  );
}

export default function Person() {
  const { name = "" } = useParams();
  const personName = decodeURIComponent(name);
  const { policies } = usePolicies();

  const { insured, owned, beneficiaryOf } = useMemo(() => ({
    insured: policies.filter(p => fieldIncludes(p.insuredName, personName)),
    owned: policies.filter(p => fieldIncludes(p.payerName, personName)),
    beneficiaryOf: policies.filter(p =>
      fieldIncludes(p.primaryBeneficiary, personName) || fieldIncludes(p.secondaryBeneficiary, personName)
    ),
  }), [policies, personName]);

  const insuredTotal = insured.reduce((s, p) => s + (p.deathBenefit || 0), 0);
  const receivesTotal = beneficiaryOf.reduce((s, p) => s + (p.deathBenefit || 0), 0);

  const sections = [
    {
      icon: <Shield className="w-4 h-4 text-primary" />,
      kicker: "COVERED BY",
      title: `Policies insuring ${personName.split(" ")[0]}`,
      note: insured.length ? `${formatCurrency(insuredTotal)} pays out if something happens to them` : null,
      list: insured,
      sub: (p: Policy) => `Insured · ${p.source === "Employer" ? (p.employerName || "Employer") : "Personal"}${p.primaryBeneficiary ? ` · pays to ${p.primaryBeneficiary}` : ""}`,
      empty: "No policies insure them yet.",
    },
    {
      icon: <Briefcase className="w-4 h-4 text-primary" />,
      kicker: "OWNS",
      title: "Policies they own",
      note: null,
      list: owned,
      sub: (p: Policy) => `Owner · insured: ${p.insuredName || "—"}`,
      empty: "They don't own any policies on file.",
    },
    {
      icon: <HeartHandshake className="w-4 h-4 text-primary" />,
      kicker: "BENEFICIARY OF",
      title: "Policies that pay to them",
      note: beneficiaryOf.length ? `Up to ${formatCurrency(receivesTotal)} across ${beneficiaryOf.length} ${beneficiaryOf.length === 1 ? "policy" : "policies"}` : null,
      list: beneficiaryOf,
      sub: (p: Policy) => `Beneficiary · insured: ${p.insuredName || "—"}${fieldIncludes(p.secondaryBeneficiary, personName) && !fieldIncludes(p.primaryBeneficiary, personName) ? " · contingent" : ""}`,
      empty: "No policies name them as a beneficiary — worth reviewing.",
    },
  ];

  return (
    <div className="min-h-screen bg-background">
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-3xl mx-auto px-4 sm:px-6">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-2">
              <Button variant="ghost" size="icon" onClick={() => history.back()}>
                <ArrowLeft className="w-5 h-5" />
              </Button>
              <h1 className="font-display font-bold text-base truncate">{personName}</h1>
            </div>
            <Link to="/dashboard" className="hidden sm:flex items-center gap-2">
              <Logo className="h-6 w-6 text-primary" />
              <span className="font-display font-semibold text-sm">Policy Blackbox</span>
            </Link>
          </div>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 sm:px-6 py-8 space-y-8">
        <Reveal>
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5">PERSON</div>
          <h1 className="font-display text-3xl sm:text-4xl font-bold tracking-tight mb-1">{personName}</h1>
          <p className="text-muted-foreground">
            Everything on file involving them — as the insured, the owner, and the beneficiary.
          </p>
        </Reveal>

        {sections.map((sec, i) => (
          <Reveal key={sec.kicker} delay={i * 80}>
            <section>
              <div className="flex items-center gap-2 mb-1">
                {sec.icon}
                <span className="text-xs font-semibold tracking-[0.12em] text-accent">{sec.kicker}</span>
              </div>
              <h2 className="font-display font-semibold text-lg mb-0.5">{sec.title}</h2>
              {sec.note && <p className="text-xs text-muted-foreground mb-3">{sec.note}</p>}
              {!sec.note && <div className="mb-3" />}
              {sec.list.length === 0 ? (
                <p className="text-sm text-muted-foreground glass-card px-4 py-4">{sec.empty}</p>
              ) : (
                <div className="space-y-2">
                  {sec.list.map(p => <PolicyRow key={p.id} policy={p} sub={sec.sub(p)} />)}
                </div>
              )}
            </section>
          </Reveal>
        ))}
      </main>
    </div>
  );
}
