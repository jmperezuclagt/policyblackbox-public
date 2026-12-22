import { Link } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Shield, TrendingUp, AlertTriangle, ChevronRight } from "lucide-react";
import { HealthScoreResult } from "@/lib/healthScore";

interface HealthScoreProps {
  scoreResult: HealthScoreResult;
}

export function HealthScoreBanner({ scoreResult }: HealthScoreProps) {
  const { finalScore: score, bucket, allTips } = scoreResult;
  const isHealthy = bucket === "Healthy";
  
  // Take top 3 tips to display
  const displayReasons = allTips.slice(0, 3);

  return (
    <div className="relative overflow-hidden rounded-2xl bg-gradient-to-r from-primary/10 via-primary/5 to-transparent border border-primary/20 p-4 sm:p-6 mb-6">
      {/* Background decorative elements */}
      <div className="absolute top-0 right-0 w-32 h-32 bg-primary/10 rounded-full blur-3xl -translate-y-1/2 translate-x-1/2" />
      
      <div className="relative flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
        {/* Left: Score display */}
        <div className="flex items-center gap-4 sm:gap-6">
          {/* Score Circle */}
          <div className="relative flex-shrink-0">
            <div className={`w-16 h-16 sm:w-20 sm:h-20 rounded-full flex items-center justify-center ${
              isHealthy 
                ? 'bg-gradient-to-br from-orange-500/20 to-orange-600/10 border-2 border-accent/50' 
                : 'bg-gradient-to-br from-yellow-500/20 to-yellow-600/10 border-2 border-warning/50'
            }`}>
              <span className={`font-display text-2xl sm:text-3xl font-bold ${
                isHealthy ? 'text-accent' : 'text-warning'
              }`}>
                {score}
              </span>
            </div>
            <div className={`absolute -bottom-1 -right-1 px-2 py-0.5 rounded-full text-[10px] font-semibold ${
              isHealthy 
                ? 'bg-accent/20 text-accent dark:text-accent' 
                : 'bg-warning/20 text-warning dark:text-warning'
            }`}>
              {bucket}
            </div>
          </div>

          {/* Score Info */}
          <div className="min-w-0">
            <div className="flex items-center gap-2 mb-1">
              <Shield className="w-4 h-4 text-primary flex-shrink-0" />
              <h3 className="font-display font-semibold text-sm sm:text-base text-foreground">
                Policy Blackbox Health Score
              </h3>
            </div>
            <p className="text-xs sm:text-sm text-muted-foreground mb-2 hidden sm:block">
              Your portfolio could be stronger. Here's why:
            </p>
            <ul className="space-y-1 hidden md:block">
              {displayReasons.map((reason, index) => (
                <li key={index} className="flex items-center gap-2 text-xs text-muted-foreground">
                  <AlertTriangle className="w-3 h-3 text-warning flex-shrink-0" />
                  <span className="truncate">{reason}</span>
                </li>
              ))}
            </ul>
          </div>
        </div>

        {/* Right: CTA */}
        <div className="flex flex-col sm:flex-row lg:flex-col items-start sm:items-center lg:items-end gap-2 sm:gap-4 lg:gap-2">
          <div className="text-right hidden lg:block">
            <p className="text-xs text-muted-foreground">Unlock full insights</p>
            <p className="font-display font-bold text-lg text-foreground">
              $19<span className="text-sm font-normal text-muted-foreground">/year</span>
            </p>
          </div>
          <Link to="/health-score">
            <Button variant="gold" size="sm" className="w-full sm:w-auto gap-2">
              <TrendingUp className="w-4 h-4" />
              <span className="whitespace-nowrap">Improve My Score</span>
              <ChevronRight className="w-4 h-4" />
            </Button>
          </Link>
          <p className="text-xs text-muted-foreground lg:hidden">
            Only <span className="font-semibold text-foreground">$19/year</span>
          </p>
        </div>
      </div>
    </div>
  );
}
