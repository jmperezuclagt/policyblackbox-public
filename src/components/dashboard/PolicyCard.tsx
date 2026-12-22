import { Policy, formatCurrency } from "@/lib/mockData";
import { AnimatedCurrency } from "@/components/AnimatedCurrency";
import { cn } from "@/lib/utils";
import { Briefcase, User, AlertTriangle, Zap, Trash2, Pencil, ShieldCheck, ShieldAlert, ExternalLink } from "lucide-react";
import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { getCarrierStrength, inferEmployerCoverageType } from "@/lib/carrierIntel";
import { displayCarrierName } from "@/lib/carrierNames";
import { policyEndLabel } from "@/lib/policyDisplay";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from "@/components/ui/alert-dialog";

interface PolicyCardProps {
  policy: Policy;
  onClick?: () => void;
  onRemove?: () => void;
  onEdit?: () => void;
}

export function PolicyCard({ policy, onClick, onRemove, onEdit }: PolicyCardProps) {
  const netBenefit = policy.deathBenefit - (policy.loanBalance || 0);
  const isExpiring = policy.status === "Expiring Soon";
  const isEmployer = policy.source === "Employer";
  const isADD = policy.isAccidentalOnly || policy.type === "AD&D";
  const strength = getCarrierStrength(policy.carrier);
  const strongCarrier = strength && (strength.rating === "A++" || strength.rating === "A+" || strength.rating === "A");
  // Untagged employer policies still get a tier from premium/paid-by heuristics.
  const coverageTier = inferEmployerCoverageType(policy);
  // Source link: prefer the explicit field, else pull the first URL out of the
  // notes (the estimate embeds "Source: <benefits page>"). BLS is the generic
  // estimate basis, not a plan document, so label it differently.
  const sourceUrl = policy.sourceUrl || policy.notes?.match(/https?:\/\/[^\s)]+/)?.[0] || null;
  const sourceIsPlanDoc = !!sourceUrl && !/bls\.gov/i.test(sourceUrl);

  return (
    <div
      className={cn(
        "glass-card lift shine rounded-xl p-5 group relative overflow-hidden",
        "hover:border-primary/30",
        isExpiring && "border-warning/40",
        isADD && "border-destructive/30"
      )}
    >
      {/* Action buttons */}
      <div className="absolute top-3 right-3 flex gap-1">
        {onEdit && (
          <Button
            variant="ghost"
            size="icon"
            onClick={(e) => {
              e.stopPropagation();
              onEdit();
            }}
            className="opacity-0 group-hover:opacity-100 transition-opacity text-muted-foreground hover:text-primary hover:bg-primary/10"
          >
            <Pencil className="w-4 h-4" />
          </Button>
        )}
        {onRemove && (
          <AlertDialog>
            <AlertDialogTrigger asChild>
              <Button
                variant="ghost"
                size="icon"
                onClick={(e) => e.stopPropagation()}
                className="opacity-0 group-hover:opacity-100 transition-opacity text-muted-foreground hover:text-destructive hover:bg-destructive/10"
              >
                <Trash2 className="w-4 h-4" />
              </Button>
            </AlertDialogTrigger>
            <AlertDialogContent>
              <AlertDialogHeader>
                <AlertDialogTitle>Remove Policy</AlertDialogTitle>
                <AlertDialogDescription>
                  Are you sure you want to remove {policy.carrier} from your portfolio? This action cannot be undone.
                </AlertDialogDescription>
              </AlertDialogHeader>
              <AlertDialogFooter>
                <AlertDialogCancel>Cancel</AlertDialogCancel>
                <AlertDialogAction onClick={onRemove} className="bg-destructive text-destructive-foreground hover:bg-destructive/90">
                  Remove
                </AlertDialogAction>
              </AlertDialogFooter>
            </AlertDialogContent>
          </AlertDialog>
        )}
      </div>

      <div className="flex items-start justify-between mb-4 cursor-pointer min-w-0" onClick={onClick}>
        <div className="flex items-center gap-3 min-w-0">
          <CarrierLogo
            carrier={policy.carrier}
            className="w-10 h-10 rounded-lg shrink-0"
            fallback={
              isADD ? <Zap className="w-5 h-5 text-destructive" /> :
              isEmployer ? <Briefcase className="w-5 h-5 text-muted-foreground" /> :
              <User className="w-5 h-5 text-primary" />
            }
          />
          <div className="min-w-0">
            <h3 className="font-semibold text-foreground pr-16 group-hover:text-primary transition-colors line-clamp-2 break-words">
              {displayCarrierName(policy.carrier)} {policy.policyNumber && <span className="text-muted-foreground font-normal">({policy.policyNumber})</span>}
              {strength && (
                <Popover>
                  <PopoverTrigger asChild>
                    <button
                      type="button"
                      onClick={(e) => e.stopPropagation()}
                      className={cn(
                        "inline-flex items-center gap-0.5 ml-1.5 align-middle text-[10px] font-bold px-1.5 py-0.5 rounded-full border",
                        strongCarrier
                          ? "text-success border-success/30 bg-success/10"
                          : "text-warning border-warning/30 bg-warning/10"
                      )}
                    >
                      {strongCarrier
                        ? <ShieldCheck className="w-3 h-3" />
                        : <ShieldAlert className="w-3 h-3" />}
                      {strength.rating}
                    </button>
                  </PopoverTrigger>
                  <PopoverContent
                    side="top"
                    className="max-w-[240px] w-auto text-xs p-3"
                    onClick={(e) => e.stopPropagation()}
                  >
                    AM Best financial strength: {strength.rating} ({strength.label}).
                    Reflects the carrier's ability to pay claims.
                  </PopoverContent>
                </Popover>
              )}
            </h3>
            <p className="text-sm text-muted-foreground truncate">
              {policy.type} • {isEmployer ? (policy.employerName?.trim() || "Employer") : "Personal"}
              {coverageTier && ` · ${coverageTier}`}
            </p>
          </div>
        </div>
      </div>

      {/* People on the policy — names truncate so long ones never overflow */}
      <div className="text-sm text-muted-foreground mb-4 space-y-0.5">
        <p className="truncate">Insured: <span className="text-foreground">{policy.insuredName}</span></p>
        {policy.payerName && (
          <p className="truncate">Owner: <span className="text-foreground">{policy.payerName}</span></p>
        )}
        <p className="truncate">
          Beneficiary:{" "}
          {policy.primaryBeneficiary ? (
            <span className="text-foreground">{policy.primaryBeneficiary}</span>
          ) : (
            <span className="text-warning">Not recorded — verify with carrier</span>
          )}
        </p>
      </div>

      {/* Coverage — death benefit is the hero number; cash/loan/net are secondary */}
      <div className="mb-4 min-w-0">
        <p className="text-xs text-muted-foreground mb-0.5">Death Benefit</p>
        <AnimatedCurrency
          value={policy.deathBenefit}
          className="stat-value block text-2xl sm:text-3xl text-foreground leading-none truncate"
        />
        {((policy.cashValue ?? 0) > 0 || (policy.loanBalance ?? 0) > 0) && (
          <div className="flex flex-wrap gap-x-6 gap-y-2 mt-3">
            {(policy.cashValue ?? 0) > 0 && (
              <div className="min-w-0">
                <p className="text-[11px] text-muted-foreground">Cash Value</p>
                <p className="stat-value text-base text-foreground tabular-nums truncate">{formatCurrency(policy.cashValue!)}</p>
              </div>
            )}
            {(policy.loanBalance ?? 0) > 0 && (
              <div className="min-w-0">
                <p className="text-[11px] text-muted-foreground">Loan</p>
                <p className="stat-value text-base text-destructive tabular-nums truncate">-{formatCurrency(policy.loanBalance!)}</p>
              </div>
            )}
            {(policy.loanBalance ?? 0) > 0 && (
              <div className="min-w-0">
                <p className="text-[11px] text-muted-foreground">Net Benefit</p>
                <p className="stat-value text-base text-foreground tabular-nums truncate">{formatCurrency(netBenefit)}</p>
              </div>
            )}
          </div>
        )}
      </div>

      <div className="flex items-center justify-between gap-2 flex-wrap">
        <div className="flex gap-2 flex-wrap min-w-0">
          {isADD && (
            <Badge variant="destructive" className="text-xs">
              <Zap className="w-3 h-3 mr-1" />
              Accidental Only
            </Badge>
          )}
          <Badge variant={isExpiring ? "destructive" : "secondary"} className="text-xs">
            {isExpiring && <AlertTriangle className="w-3 h-3 mr-1" />}
            {policy.status}
          </Badge>
          {policy.monthlyPremium > 0 && (
            <Badge variant="outline" className="text-xs">
              {policy.weeklyPremium ? `${formatCurrency(policy.weeklyPremium)}/wk` : `${formatCurrency(policy.monthlyPremium)}/mo`}
            </Badge>
          )}
          {(() => {
            // Explicit paid-by. Prefer the field set from a paystub; otherwise
            // infer: no premium on an employer plan = employer-paid; a premium
            // on an employer plan = you pay it (supplemental).
            const paidBy = policy.premiumPaidBy
              ?? (isEmployer ? (policy.monthlyPremium > 0 ? "Employee" : "Employer") : undefined);
            if (!paidBy) return null;
            return (
              <Badge
                variant="outline"
                className={`text-xs ${paidBy === "Employer" ? "border-success/40 text-success" : "border-accent/40 text-accent"}`}
              >
                {paidBy === "Employer" ? "Employer-paid" : "You pay"}
              </Badge>
            );
          })()}
        </div>
        {(() => {
          const end = policyEndLabel(policy);
          if (!end) return null;
          return (
            <span className={cn("text-xs shrink-0 whitespace-nowrap", end.warn ? "text-warning" : "text-muted-foreground")}>
              {end.label}: {end.value}
            </span>
          );
        })()}
      </div>

      {/* Traceability — link straight to the benefits page / SPD the figure was
          verified against (or the estimate basis), so the number is checkable. */}
      {sourceUrl && (
        <a
          href={sourceUrl}
          target="_blank"
          rel="noopener noreferrer"
          onClick={(e) => e.stopPropagation()}
          className="mt-3 inline-flex items-center gap-1 text-xs text-primary hover:text-primary/80 transition-colors"
        >
          <ExternalLink className="w-3 h-3" />
          {sourceIsPlanDoc ? "View benefits source" : "How this was estimated"}
        </a>
      )}
    </div>
  );
}
