import { Layers, Briefcase, Calculator, ClipboardCheck, Users, LucideIcon } from "lucide-react";
import { ScoreBreakdown } from "@/lib/healthScore";

interface ScoreBreakdownCardProps {
  breakdown: ScoreBreakdown;
}

const iconMap: Record<string, LucideIcon> = {
  layers: Layers,
  briefcase: Briefcase,
  calculator: Calculator,
  "clipboard-check": ClipboardCheck,
  users: Users,
};

export function ScoreBreakdownCard({ breakdown }: ScoreBreakdownCardProps) {
  const Icon = iconMap[breakdown.icon] || Layers;
  const percentage = (breakdown.earnedPoints / breakdown.maxPoints) * 100;
  const isGood = percentage >= 80;
  const isMid = percentage >= 50 && percentage < 80;

  const colors = isGood
    ? { bg: "bg-success/10", text: "text-success", bar: "bg-success" }
    : isMid
    ? { bg: "bg-warning/10", text: "text-warning", bar: "bg-warning" }
    : { bg: "bg-destructive/10", text: "text-destructive", bar: "bg-destructive" };

  return (
    <div className="glass-card p-4 hover:shadow-md transition-shadow flex flex-col gap-3">
      {/* Header row */}
      <div className="flex items-start gap-3">
        <div className={`w-10 h-10 rounded-lg flex items-center justify-center flex-shrink-0 ${colors.bg}`}>
          <Icon className={`w-5 h-5 ${colors.text}`} />
        </div>

        <div className="flex-1 min-w-0">
          <div className="flex items-center justify-between mb-0.5">
            <h4 className="font-display font-semibold text-sm">{breakdown.category}</h4>
            <span className={`font-display font-bold text-sm ${colors.text}`}>
              {breakdown.earnedPoints}/{breakdown.maxPoints}
            </span>
          </div>
          <p className="text-xs text-muted-foreground leading-snug mb-2">{breakdown.description}</p>
          <div className="h-1.5 bg-muted/30 rounded-full overflow-hidden">
            <div
              className={`h-full rounded-full transition-all duration-500 ${colors.bar}`}
              style={{ width: `${percentage}%` }}
            />
          </div>
        </div>
      </div>

      {/* Tips in plain English */}
      {breakdown.tips.length > 0 && (
        <div className="space-y-2 border-t border-border/50 pt-3">
          {breakdown.tips.map((tip, i) => (
            <p
              key={i}
              className={`text-xs leading-relaxed ${
                breakdown.deductions === 0 ? "text-success" : "text-foreground/75"
              }`}
            >
              {breakdown.deductions > 0 && (
                <span className="text-warning font-semibold mr-1">→</span>
              )}
              {tip}
            </p>
          ))}
        </div>
      )}

      {breakdown.deductions === 0 && breakdown.tips.length === 0 && (
        <p className="text-xs text-success border-t border-border/50 pt-3">
          ✓ No issues in this category.
        </p>
      )}
    </div>
  );
}
