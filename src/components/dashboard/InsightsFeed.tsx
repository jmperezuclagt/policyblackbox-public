import { AlertTriangle, Lightbulb, TrendingUp } from "lucide-react";
import { ScrollArea } from "@/components/ui/scroll-area";

interface InsightsFeedProps {
  tips: string[];
}

export function InsightsFeed({ tips }: InsightsFeedProps) {
  const getIcon = (tip: string) => {
    if (tip.toLowerCase().includes("risk") || tip.toLowerCase().includes("cliff") || tip.toLowerCase().includes("alert")) {
      return <AlertTriangle className="w-4 h-4 text-warning flex-shrink-0" />;
    }
    if (tip.toLowerCase().includes("gap") || tip.toLowerCase().includes("missing") || tip.toLowerCase().includes("incomplete")) {
      return <Lightbulb className="w-4 h-4 text-accent flex-shrink-0" />;
    }
    return <TrendingUp className="w-4 h-4 text-primary flex-shrink-0" />;
  };

  if (tips.length === 0) {
    return (
      <div className="glass-card p-6 text-center">
        <TrendingUp className="w-8 h-8 text-accent mx-auto mb-2" />
        <p className="text-sm text-muted-foreground">
          No issues detected. Your portfolio is well-optimized!
        </p>
      </div>
    );
  }

  return (
    <div className="glass-card">
      <div className="p-4 border-b border-border">
        <h3 className="font-display font-semibold flex items-center gap-2">
          <Lightbulb className="w-4 h-4 text-primary" />
          Insights & Recommendations
        </h3>
      </div>
      <ScrollArea className="h-[280px]">
        <div className="p-4 space-y-3">
          {tips.map((tip, index) => (
            <div
              key={index}
              className="flex items-start gap-3 p-3 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors"
            >
              {getIcon(tip)}
              <p className="text-sm text-foreground/90 leading-relaxed">{tip}</p>
            </div>
          ))}
        </div>
      </ScrollArea>
    </div>
  );
}
