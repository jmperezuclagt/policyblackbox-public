import { policyEndLabel } from "@/lib/policyDisplay";
import { redactSensitive } from "@/lib/redact";
import { useState, useMemo } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Logo } from "@/components/Logo";
import { EditPolicyModal } from "@/components/dashboard/EditPolicyModal";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { formatCurrency, getInsuredPersons, getPayers, type PolicyDocument } from "@/lib/mockData";
import { displayCarrierName } from "@/lib/carrierNames";
import { openPolicyDocument } from "@/lib/policyDocs";
import { Markdown } from "@/components/Markdown";
import { useToast } from "@/hooks/use-toast";
import { ArrowLeft, Pencil, FileText, Zap, Briefcase, User, ExternalLink } from "lucide-react";

function Row({ label, value }: { label: string; value?: string | null }) {
  if (!value) return null;
  return (
    <div className="flex items-start justify-between gap-4 py-2.5 border-b border-border/50 last:border-0">
      <span className="text-sm text-muted-foreground shrink-0">{label}</span>
      <span className="text-sm text-foreground text-right break-words">{value}</span>
    </div>
  );
}

export default function PolicyDetail() {
  const { policyId } = useParams<{ policyId: string }>();
  const navigate = useNavigate();
  const { policies, updatePolicy, isLoading } = usePolicies();
  const { household } = useHousehold();
  const { toast } = useToast();
  const [isEditing, setIsEditing] = useState(false);

  const policy = policies.find(p => p.id === policyId);

  const insuredPersons = useMemo(() => getInsuredPersons(policies), [policies]);
  const payers = useMemo(() => getPayers(policies), [policies]);
  const householdNames = household.people.map(p => p.name).filter(Boolean);
  const pickerPeople = householdNames.length > 0 ? householdNames : insuredPersons;
  const pickerPayers = householdNames.length > 0 ? householdNames : payers;

  const openDoc = async (doc: PolicyDocument) => {
    try {
      await openPolicyDocument(doc);
    } catch {
      toast({ title: "Couldn't open document", description: "Please try again.", variant: "destructive" });
    }
  };

  const isADD = policy?.isAccidentalOnly || policy?.type === "AD&D";
  const isDisability = /\bltd\b|\bstd\b|disability/i.test(String(policy?.type || ""));

  return (
    <div className="min-h-screen bg-background">
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-2 min-w-0">
              <Button variant="ghost" size="icon" onClick={() => navigate(-1)}>
                <ArrowLeft className="w-5 h-5" />
              </Button>
              <h1 className="font-display font-bold text-base sm:text-lg truncate">Policy Details</h1>
            </div>
            <Link to="/" className="hidden sm:flex items-center gap-2">
              <Logo className="h-6 w-6 text-primary" />
              <span className="font-display font-semibold text-sm">Policy Blackbox</span>
            </Link>
            {policy && (
              <Button variant="gold" size="sm" className="gap-1.5" onClick={() => setIsEditing(true)}>
                <Pencil className="w-4 h-4" /> Edit
              </Button>
            )}
          </div>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-6 pb-16 space-y-5">
        {isLoading && !policy ? (
          <p className="text-center text-muted-foreground py-12">Loading policy…</p>
        ) : !policy ? (
          <div className="text-center py-12">
            <p className="text-muted-foreground mb-4">Policy not found.</p>
            <Link to="/policies"><Button variant="gold">Back to My Policies</Button></Link>
          </div>
        ) : (
          <>
            {/* Header card */}
            <div className="glass-card p-5">
              <div className="flex items-center gap-3 mb-4">
                <div className="w-11 h-11 rounded-xl bg-primary/10 text-primary flex items-center justify-center">
                  {isADD ? <Zap className="w-5 h-5" /> : policy.source === "Employer" ? <Briefcase className="w-5 h-5" /> : <User className="w-5 h-5" />}
                </div>
                <div className="min-w-0">
                  <h2 className="font-display font-bold text-lg truncate">{displayCarrierName(policy.carrier)}</h2>
                  <p className="text-sm text-muted-foreground">
                    {policy.type} · {policy.source}{policy.employerName ? ` · ${policy.employerName}` : ""}
                  </p>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-3">
                {!isDisability && (
                  <div>
                    <p className="text-xs text-muted-foreground">Death Benefit</p>
                    <p className="stat-value text-2xl">{formatCurrency(policy.deathBenefit)}</p>
                  </div>
                )}
                {policy.monthlyPremium > 0 && (
                  <div>
                    <p className="text-xs text-muted-foreground">Premium</p>
                    <p className="stat-value text-2xl">
                      {policy.weeklyPremium ? `${formatCurrency(policy.weeklyPremium)}/wk` : `${formatCurrency(policy.monthlyPremium)}/mo`}
                    </p>
                  </div>
                )}
                {(policy.cashValue || 0) > 0 && (
                  <div>
                    <p className="text-xs text-muted-foreground">Cash Value</p>
                    <p className="stat-value text-2xl">{formatCurrency(policy.cashValue!)}</p>
                  </div>
                )}
                {(policy.loanBalance || 0) > 0 && (
                  <div>
                    <p className="text-xs text-muted-foreground">Loan Balance</p>
                    <p className="stat-value text-2xl text-destructive">-{formatCurrency(policy.loanBalance!)}</p>
                  </div>
                )}
              </div>
              <div className="flex gap-2 flex-wrap mt-4">
                <Badge variant="secondary">{policy.status}</Badge>
                {isADD && <Badge variant="destructive">Accidental Only</Badge>}
                {policy.isEmployerPaid && <Badge variant="outline">Employer Paid</Badge>}
              </div>
            </div>

            {/* Everything on file */}
            <div className="glass-card p-5">
              <h3 className="font-display font-semibold mb-2">Details</h3>
              <Row label="Policy #" value={policy.policyNumber} />
              <Row label="Insured" value={policy.insuredName} />
              <Row label="Owner" value={policy.payerName} />
              <Row label="Primary beneficiary" value={policy.primaryBeneficiary || "Not recorded — verify with carrier"} />
              <Row label="Secondary beneficiary" value={policy.secondaryBeneficiary} />
              <Row label="Issue date" value={policy.issueDate} />
              {(() => { const e = policyEndLabel(policy); return e ? <Row label={e.label} value={e.value} /> : null; })()}
              <Row label="Annual premium" value={policy.annualPremium ? formatCurrency(policy.annualPremium) : undefined} />
              <Row label="Net death benefit" value={policy.netDeathBenefit ? formatCurrency(policy.netDeathBenefit) : undefined} />
              <Row label="Riders" value={policy.riders?.length ? policy.riders.join(", ") : undefined} />
              <Row label="Notes" value={policy.notes ? redactSensitive(policy.notes) : policy.notes} />
            </div>

            {/* Saved AI analysis — the carrier verification + coverage math from import */}
            {policy.analysis?.trim() && (
              <div className="glass-card p-5">
                <div className="text-xs font-semibold tracking-[0.1em] text-accent mb-2">AI ANALYSIS</div>
                <div className="max-h-80 overflow-y-auto overscroll-contain">
                  <Markdown>{redactSensitive(policy.analysis)}</Markdown>
                </div>
              </div>
            )}

            {/* Document history — the policy's paper trail */}
            <div className="glass-card p-5">
              <h3 className="font-display font-semibold mb-3">Documents</h3>
              {policy.documents && policy.documents.length > 0 ? (
                <div className="space-y-2">
                  {policy.documents.map((doc, i) => (
                    <button
                      key={i}
                      type="button"
                      onClick={() => openDoc(doc)}
                      className="w-full flex items-center gap-3 rounded-xl border border-border px-3 py-2.5 text-left hover:border-primary/40 transition-colors"
                    >
                      <div className="w-9 h-9 rounded-lg bg-muted flex items-center justify-center shrink-0">
                        <FileText className="w-4 h-4 text-muted-foreground" />
                      </div>
                      <div className="min-w-0 flex-1">
                        <p className="text-sm font-medium truncate">{doc.name}</p>
                        <p className="text-xs text-muted-foreground">
                          Added {new Date(doc.uploadedAt).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" })}
                        </p>
                      </div>
                      <ExternalLink className="w-4 h-4 text-muted-foreground shrink-0" />
                    </button>
                  ))}
                </div>
              ) : (
                <p className="text-sm text-muted-foreground">
                  No documents attached yet. Documents are attached automatically when you upload and save policies — re-upload this policy's paperwork to build its history.
                </p>
              )}
            </div>
          </>
        )}
      </main>

      <EditPolicyModal
        open={isEditing}
        onOpenChange={setIsEditing}
        policy={policy ?? null}
        onSave={updatePolicy}
        insuredPersons={pickerPeople}
        payers={pickerPayers}
      />
    </div>
  );
}
