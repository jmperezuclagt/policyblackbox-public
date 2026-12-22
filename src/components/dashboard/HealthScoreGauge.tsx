import { useEffect, useState } from "react";
import { useCountUp } from "@/hooks/useCountUp";

interface HealthScoreGaugeProps {
  score: number;
  size?: "sm" | "md" | "lg";
}

export function HealthScoreGauge({ score, size = "lg" }: HealthScoreGaugeProps) {
  const [animatedScore, setAnimatedScore] = useState(0);
  const displayScore = useCountUp(score, 1200);
  
  useEffect(() => {
    const timer = setTimeout(() => {
      setAnimatedScore(score);
    }, 100);
    return () => clearTimeout(timer);
  }, [score]);

  const getColor = (score: number) => {
    if (score >= 80) return { stroke: "stroke-success", text: "text-success", bg: "bg-success/10" };
    if (score >= 50) return { stroke: "stroke-accent", text: "text-accent", bg: "bg-accent/10" };
    return { stroke: "stroke-warning", text: "text-warning", bg: "bg-warning/10" };
  };

  const colors = getColor(score);
  const bucket = score >= 70 ? "Healthy" : "Needs Work";

  const sizeClasses = {
    sm: { container: "w-24 h-24", text: "text-2xl", label: "text-xs" },
    md: { container: "w-32 h-32", text: "text-4xl", label: "text-sm" },
    lg: { container: "w-48 h-48", text: "text-6xl", label: "text-base" }
  };

  const dimensions = {
    sm: { size: 96, strokeWidth: 6, radius: 42 },
    md: { size: 128, strokeWidth: 8, radius: 56 },
    lg: { size: 192, strokeWidth: 10, radius: 86 }
  };

  const { size: svgSize, strokeWidth, radius } = dimensions[size];
  const circumference = 2 * Math.PI * radius;
  const progress = (animatedScore / 100) * circumference;
  const dashOffset = circumference - progress;

  return (
    <div className={`relative shrink-0 ${sizeClasses[size].container} flex items-center justify-center`}>
      <svg
        className="absolute transform -rotate-90"
        width={svgSize}
        height={svgSize}
      >
        {/* Background circle */}
        <circle
          cx={svgSize / 2}
          cy={svgSize / 2}
          r={radius}
          fill="none"
          stroke="currentColor"
          strokeWidth={strokeWidth}
          className="text-muted/20"
        />
        {/* Progress circle */}
        <circle
          cx={svgSize / 2}
          cy={svgSize / 2}
          r={radius}
          fill="none"
          strokeWidth={strokeWidth}
          strokeLinecap="round"
          className={`${colors.stroke} transition-all duration-1000 ease-out`}
          strokeDasharray={circumference}
          strokeDashoffset={dashOffset}
        />
      </svg>
      
      <div className="flex flex-col items-center z-10">
        <span className={`font-display font-bold ${sizeClasses[size].text} ${colors.text}`}>
          {Math.round(displayScore)}
        </span>
        <span className={`font-medium ${sizeClasses[size].label} text-muted-foreground`}>
          {bucket}
        </span>
      </div>
    </div>
  );
}
