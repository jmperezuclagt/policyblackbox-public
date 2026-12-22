import { cn } from "@/lib/utils";
import { ReactNode } from "react";

interface StatCardProps {
  label: string;
  value: string;
  subValue?: string;
  icon?: ReactNode;
  trend?: "up" | "down" | "neutral";
  trendValue?: string;
  variant?: "default" | "highlight" | "warning";
  className?: string;
}

export function StatCard({
  label,
  value,
  subValue,
  icon,
  trend,
  trendValue,
  variant = "default",
  className,
}: StatCardProps) {
  return (
    <div
      className={cn(
        "glass-card rounded-xl p-6 transition-all duration-300 hover:border-primary/30",
        variant === "highlight" && "border-primary/30 glow-gold",
        variant === "warning" && "border-warning/30",
        className
      )}
    >
      <div className="flex items-start justify-between mb-3">
        <span className="text-sm text-muted-foreground">{label}</span>
        {icon && (
          <div className={cn(
            "w-8 h-8 rounded-lg flex items-center justify-center",
            variant === "highlight" ? "bg-primary/20 text-primary" : "bg-accent text-accent-foreground"
          )}>
            {icon}
          </div>
        )}
      </div>
      <div className="stat-value text-2xl sm:text-3xl md:text-4xl text-foreground mb-1 break-words">{value}</div>
      {subValue && (
        <p className="text-sm text-muted-foreground">{subValue}</p>
      )}
      {trend && trendValue && (
        <div className={cn(
          "mt-2 inline-flex items-center gap-1 text-sm",
          trend === "up" && "text-success",
          trend === "down" && "text-destructive",
          trend === "neutral" && "text-muted-foreground"
        )}>
          {trend === "up" && "↑"}
          {trend === "down" && "↓"}
          {trendValue}
        </div>
      )}
    </div>
  );
}
