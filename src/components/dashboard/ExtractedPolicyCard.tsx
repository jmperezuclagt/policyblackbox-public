import { Markdown } from "@/components/Markdown";
import { useState } from "react";
import { Card, CardContent, CardHeader } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Trash2, ChevronDown, ChevronUp, Briefcase, User, Zap, AlertTriangle } from "lucide-react";
import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { inferEmployerCoverageType } from "@/lib/carrierIntel";
import { singleOwner } from "@/lib/names";
import { cn } from "@/lib/utils";

export interface ExtractedPolicy {
  id: string;
  carrier: string;
  policyNumber?: string;
  type: string;
  source: "Personal" | "Employer";
  employerName?: string;
  /** Employer coverage tier — extracted from subtype/premium or set by the user. */
  employerCoverageType?: "Basic" | "Supplemental";
  /** Extractor's clarifying label, e.g. "Basic Life", "Supplemental Life". */
  policy_subtype?: string | null;
  isEmployerPaid?: boolean;
  premiumPaidBy?: "Employer" | "Employee";
  insuredName: string;
  payerName?: string;
  naturalDeathBenefit?: number;
  accidentalDeathBenefit?: number;
  cashValue?: number;
  loanBalance?: number;
  monthlyPremium?: number;
  weeklyPremium?: number;
  annualPremium?: number;
  primaryBeneficiary?: string;
  secondaryBeneficiary?: string;
  issueDate?: string;
  expirationDate?: string;
  isAccidentalOnly?: boolean;
  notes?: string;
  /** Indexes of the uploaded files this policy was extracted from. */
  sourceFileIdx?: number[];
}

interface ExtractedPolicyCardProps {
  policy: ExtractedPolicy;
  index: number;
  onUpdate: (id: string, updates: Partial<ExtractedPolicy>) => void;
  onDelete: (id: string) => void;
  /** Household names — when provided, Insured/Owner become person pickers (humans only). */
  people?: string[];
}

export function ExtractedPolicyCard({ policy, index, onUpdate, onDelete, people }: ExtractedPolicyCardProps) {
  const [isExpanded, setIsExpanded] = useState(false);
  
  const isADD = policy.isAccidentalOnly || policy.type === "AD&D";
  const isEmployer = policy.source === "Employer";

  const handleChange = (field: keyof ExtractedPolicy, value: string | number | boolean) => {
    onUpdate(policy.id, { [field]: value });
  };

  const formatCurrency = (value?: number) => {
    if (!value) return "—";
    return `$${value.toLocaleString()}`;
  };

  return (
    <Card className={cn(
      "glass-card border-border/50 transition-all duration-200",
      isADD && "border-destructive/30"
    )}>
      <CardHeader className="p-4 pb-2">
        <div className="flex items-start justify-between gap-4">
          <div className="flex items-center gap-3 flex-1 min-w-0">
            <CarrierLogo
              carrier={policy.carrier || ""}
              className="w-10 h-10 rounded-lg shrink-0"
              fallback={
                isADD ? <Zap className="w-5 h-5 text-destructive" /> :
                isEmployer ? <Briefcase className="w-5 h-5 text-muted-foreground" /> :
                <User className="w-5 h-5 text-primary" />
              }
            />
            <div className="min-w-0 flex-1">
              <div className="flex items-center gap-2 flex-wrap">
                <Badge variant="outline" className="text-xs">Policy {index + 1}</Badge>
                {isADD && (
                  <Badge variant="destructive" className="text-xs">
                    <Zap className="w-3 h-3 mr-1" />
                    AD&D Only
                  </Badge>
                )}
              </div>
              <h3 className="font-semibold text-foreground truncate mt-1">
                {policy.carrier || "Unknown Carrier"}
              </h3>
              <p className="text-sm text-muted-foreground">
                {policy.type || "Unknown Type"} • {isEmployer ? (policy.employerName?.trim() || "Employer") : "Personal"} • {policy.insuredName || "Unknown Insured"}
              </p>
            </div>
          </div>
          
          <div className="flex items-center gap-2 shrink-0">
            <Button
              variant="ghost"
              size="icon"
              onClick={() => onDelete(policy.id)}
              className="text-muted-foreground hover:text-destructive hover:bg-destructive/10"
            >
              <Trash2 className="w-4 h-4" />
            </Button>
            <Button
              variant="ghost"
              size="icon"
              onClick={() => setIsExpanded(!isExpanded)}
              className="text-muted-foreground hover:text-primary"
            >
              {isExpanded ? <ChevronUp className="w-4 h-4" /> : <ChevronDown className="w-4 h-4" />}
            </Button>
          </div>
        </div>

        {/* Quick stats row */}
        <div className="grid grid-cols-3 gap-4 mt-3 pt-3 border-t border-border/50">
          <div>
            <p className="text-xs text-muted-foreground">
              {isADD ? "Accidental Death" : "Death Benefit"}
            </p>
            <p className="text-sm font-semibold text-foreground">
              {isADD
                ? formatCurrency(policy.accidentalDeathBenefit ?? policy.naturalDeathBenefit)
                : formatCurrency(policy.naturalDeathBenefit)}
            </p>
          </div>
          <div>
            <p className="text-xs text-muted-foreground">Cash Value</p>
            <p className="text-sm font-semibold text-foreground">
              {formatCurrency(policy.cashValue)}
            </p>
          </div>
          <div>
            <p className="text-xs text-muted-foreground">Premium</p>
            <p className="text-sm font-semibold text-foreground">
              {policy.monthlyPremium
                ? `${formatCurrency(policy.monthlyPremium)}/mo`
                : policy.annualPremium
                ? `${formatCurrency(policy.annualPremium)}/yr`
                : isEmployer
                ? "Employer"
                : "—"}
            </p>
          </div>
        </div>
      </CardHeader>

      {isExpanded && (
        <CardContent className="p-4 pt-2 space-y-4">
          {/* Basic Info */}
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-1.5">
              <Label className="text-xs">Carrier</Label>
              <Input
                value={policy.carrier || ""}
                onChange={(e) => handleChange("carrier", e.target.value)}
                className="h-8 text-sm"
              />
            </div>
            <div className="space-y-1.5">
              <Label className="text-xs">Policy Number</Label>
              <Input
                value={policy.policyNumber || ""}
                onChange={(e) => handleChange("policyNumber", e.target.value)}
                className="h-8 text-sm"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-1.5">
              <Label className="text-xs">Type</Label>
              <Select 
                value={policy.type} 
                onValueChange={(v) => handleChange("type", v)}
              >
                <SelectTrigger className="h-8 text-sm">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="Term">Term</SelectItem>
                  <SelectItem value="Whole Life">Whole Life</SelectItem>
                  <SelectItem value="Universal">Universal</SelectItem>
                  <SelectItem value="IUL">IUL</SelectItem>
                  <SelectItem value="VUL">VUL</SelectItem>
                  <SelectItem value="AD&D">AD&D</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-1.5">
              <Label className="text-xs">Source</Label>
              <Select 
                value={policy.source} 
                onValueChange={(v) => handleChange("source", v)}
              >
                <SelectTrigger className="h-8 text-sm">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="Personal">Personal</SelectItem>
                  <SelectItem value="Employer">Employer</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>

          {policy.source === "Employer" && (
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1.5">
                <Label className="text-xs">Employer Name</Label>
                <Input
                  value={policy.employerName || ""}
                  onChange={(e) => handleChange("employerName", e.target.value)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Coverage Tier</Label>
                <Select
                  value={policy.employerCoverageType ?? inferEmployerCoverageType(policy) ?? ""}
                  onValueChange={(v) => handleChange("employerCoverageType", v)}
                >
                  <SelectTrigger className="h-8 text-sm">
                    <SelectValue placeholder="Select tier" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="Basic">Basic (employer-paid)</SelectItem>
                    <SelectItem value="Supplemental">Supplemental (you pay)</SelectItem>
                  </SelectContent>
                </Select>
              </div>
            </div>
          )}

          {/* Who is insured — tap household members to select one or MORE (joint coverage). */}
          <div className="space-y-1.5">
            <Label className="text-xs">Who is insured? <span className="text-muted-foreground">(tap all that apply)</span></Label>
            {people && people.length > 0 ? (
              <div className="flex flex-wrap gap-1.5">
                {people.map((name) => {
                  const selected = (policy.insuredName || "")
                    .split(/\s*&\s*/)
                    .map(s => s.trim())
                    .filter(Boolean);
                  const isOn = selected.some(s => s.toLowerCase() === name.toLowerCase());
                  return (
                    <button
                      key={name}
                      type="button"
                      onClick={() => {
                        const next = isOn
                          ? selected.filter(s => s.toLowerCase() !== name.toLowerCase())
                          : [...selected.filter(s => people.some(p => p.toLowerCase() === s.toLowerCase())), name];
                        handleChange("insuredName", next.join(" & "));
                      }}
                      className={cn(
                        "px-3 py-1.5 rounded-full text-xs font-medium border transition-colors",
                        isOn
                          ? "bg-primary text-primary-foreground border-primary"
                          : "bg-transparent text-foreground border-border hover:border-primary/40"
                      )}
                    >
                      {name}
                    </button>
                  );
                })}
              </div>
            ) : (
              <Input
                value={policy.insuredName || ""}
                onChange={(e) => handleChange("insuredName", e.target.value)}
                className="h-8 text-sm"
              />
            )}
          </div>

          {/* Owner — a single household member. */}
          <div className="space-y-1.5">
            <Label className="text-xs">Who is the owner?</Label>
            {people && people.length > 0 ? (
              <Select
                value={singleOwner(policy.payerName) ?? ""}
                onValueChange={(v) => handleChange("payerName", v)}
              >
                <SelectTrigger className="h-8 text-sm">
                  <SelectValue placeholder="Select person…" />
                </SelectTrigger>
                <SelectContent>
                  {people.map((name) => (
                    <SelectItem key={name} value={name}>{name}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            ) : (
              <Input
                value={policy.payerName || ""}
                onChange={(e) => handleChange("payerName", e.target.value)}
                className="h-8 text-sm"
              />
            )}
          </div>

          {/* Death Benefits */}
          <div className="border-t border-border/50 pt-3">
            <h4 className="text-xs font-medium text-muted-foreground mb-2">Death Benefits</h4>
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1.5">
                <Label className="text-xs">Natural Death ($)</Label>
                <Input
                  type="number"
                  value={policy.naturalDeathBenefit || ""}
                  onChange={(e) => handleChange("naturalDeathBenefit", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Accidental Death ($)</Label>
                <Input
                  type="number"
                  value={policy.accidentalDeathBenefit || ""}
                  onChange={(e) => handleChange("accidentalDeathBenefit", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
            </div>
          </div>

          {/* Cash Value & Loans */}
          <div className="border-t border-border/50 pt-3">
            <h4 className="text-xs font-medium text-muted-foreground mb-2">Cash Value & Loans</h4>
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1.5">
                <Label className="text-xs">Cash Value ($)</Label>
                <Input
                  type="number"
                  value={policy.cashValue || ""}
                  onChange={(e) => handleChange("cashValue", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Loan Balance ($)</Label>
                <Input
                  type="number"
                  value={policy.loanBalance || ""}
                  onChange={(e) => handleChange("loanBalance", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
            </div>
          </div>

          {/* Premiums */}
          <div className="border-t border-border/50 pt-3">
            <h4 className="text-xs font-medium text-muted-foreground mb-2">Premiums</h4>
            <div className="grid grid-cols-3 gap-3">
              <div className="space-y-1.5">
                <Label className="text-xs">Monthly ($)</Label>
                <Input
                  type="number"
                  value={policy.monthlyPremium || ""}
                  onChange={(e) => handleChange("monthlyPremium", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Weekly ($)</Label>
                <Input
                  type="number"
                  value={policy.weeklyPremium || ""}
                  onChange={(e) => handleChange("weeklyPremium", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Annual ($)</Label>
                <Input
                  type="number"
                  value={policy.annualPremium || ""}
                  onChange={(e) => handleChange("annualPremium", parseFloat(e.target.value) || 0)}
                  className="h-8 text-sm"
                />
              </div>
            </div>
          </div>

          {/* Beneficiaries */}
          <div className="border-t border-border/50 pt-3">
            <h4 className="text-xs font-medium text-muted-foreground mb-2">Beneficiaries</h4>
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1.5">
                <Label className="text-xs">Primary</Label>
                <Input
                  value={policy.primaryBeneficiary || ""}
                  onChange={(e) => handleChange("primaryBeneficiary", e.target.value)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Secondary</Label>
                <Input
                  value={policy.secondaryBeneficiary || ""}
                  onChange={(e) => handleChange("secondaryBeneficiary", e.target.value)}
                  className="h-8 text-sm"
                />
              </div>
            </div>
          </div>

          {/* Dates */}
          <div className="border-t border-border/50 pt-3">
            <h4 className="text-xs font-medium text-muted-foreground mb-2">Dates</h4>
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1.5">
                <Label className="text-xs">Issue Date</Label>
                <Input
                  type="date"
                  value={policy.issueDate || ""}
                  onChange={(e) => handleChange("issueDate", e.target.value)}
                  className="h-8 text-sm"
                />
              </div>
              <div className="space-y-1.5">
                <Label className="text-xs">Expiration Date</Label>
                <Input
                  type="date"
                  value={policy.expirationDate || ""}
                  onChange={(e) => handleChange("expirationDate", e.target.value)}
                  className="h-8 text-sm"
                />
              </div>
            </div>
          </div>

          {/* Notes */}
          {policy.notes && (
            <div className="border-t border-border/50 pt-3">
              <div className="flex items-start gap-2 text-xs text-muted-foreground bg-muted/30 rounded-lg p-2">
                <AlertTriangle className="w-3.5 h-3.5 text-warning shrink-0 mt-0.5" />
                <Markdown className="[&_p]:my-0.5">{policy.notes}</Markdown>
              </div>
            </div>
          )}
        </CardContent>
      )}
    </Card>
  );
}
