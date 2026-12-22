import { Policy, formatCurrency, calculatePortfolioStats, CauseOfDeath } from "@/lib/mockData";
import { AnimatedCurrency } from "@/components/AnimatedCurrency";
import { Skull, AlertTriangle, DollarSign, Briefcase, Zap } from "lucide-react";

interface SnapshotCardProps {
  policies: Policy[];
  causeOfDeath: CauseOfDeath;
  insuredName?: string;
}

export function SnapshotCard({ policies, causeOfDeath, insuredName }: SnapshotCardProps) {
  const stats = calculatePortfolioStats(policies, causeOfDeath);
  
  const isAccidental = causeOfDeath === "Accidental";
  const displayName = !insuredName 
    ? "Beneficiaries" 
    : insuredName.split(" ")[0] + "'s beneficiaries";

  return (
    <div className="glass-card rounded-2xl p-6 md:p-8 glow-gold animate-glow-pulse">
      <div className="flex items-center gap-3 mb-6">
        <div className={`w-12 h-12 rounded-xl flex items-center justify-center ${
          isAccidental ? "bg-destructive/20" : "bg-primary/20"
        }`}>
          {isAccidental ? (
            <Zap className="w-6 h-6 text-destructive" />
          ) : (
            <Skull className="w-6 h-6 text-primary" />
          )}
        </div>
        <div>
          <h2 className="font-display text-xl font-bold">
            If Death is {causeOfDeath}
          </h2>
          <p className="text-sm text-muted-foreground">{displayName} receive</p>
        </div>
      </div>

      <div className="mb-8">
        <AnimatedCurrency
          value={stats.netDeathBenefit}
          duration={1400}
          className="stat-value block text-3xl sm:text-4xl md:text-5xl lg:text-6xl text-gradient-gold mb-2 break-words"
        />
        <p className="text-muted-foreground">
          Net death benefit after {formatCurrency(stats.totalLoans)} in policy loans
          {isAccidental && stats.addBenefit > 0 && (
            <span className="block mt-1 text-sm text-destructive">
              Includes {formatCurrency(stats.addBenefit)} in AD&D benefits
            </span>
          )}
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="bg-secondary/50 rounded-xl p-4">
          <div className="flex items-center gap-2 mb-2">
            <DollarSign className="w-4 h-4 text-success" />
            <span className="text-sm text-muted-foreground">Immediate Liquidity</span>
          </div>
          <p className="stat-value text-lg sm:text-xl md:text-2xl text-foreground break-words">{formatCurrency(stats.availableCashValue)}</p>
          <p className="text-xs text-muted-foreground mt-1">Net cash value available</p>
        </div>

        <div className="bg-secondary/50 rounded-xl p-4">
          <div className="flex items-center gap-2 mb-2">
            <Briefcase className="w-4 h-4 text-warning" />
            <span className="text-sm text-muted-foreground">At-Risk Coverage</span>
          </div>
          <p className="stat-value text-lg sm:text-xl md:text-2xl text-foreground break-words">{formatCurrency(stats.employerCoverage)}</p>
          <p className="text-xs text-muted-foreground mt-1">Tied to employment</p>
        </div>

        <div className="bg-secondary/50 rounded-xl p-4">
          <div className="flex items-center gap-2 mb-2">
            <AlertTriangle className="w-4 h-4 text-destructive" />
            <span className="text-sm text-muted-foreground">Expiring Soon</span>
          </div>
          <p className="stat-value text-lg sm:text-xl md:text-2xl text-foreground break-words">{stats.expiringPolicies} {stats.expiringPolicies === 1 ? "policy" : "policies"}</p>
          <p className="text-xs text-muted-foreground mt-1">Review recommended</p>
        </div>
      </div>
    </div>
  );
}
