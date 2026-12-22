import { Link, useLocation } from "react-router-dom";
import { LayoutDashboard, FileText, Plus, TrendingUp, Settings } from "lucide-react";
import { cn } from "@/lib/utils";

interface BottomNavProps {
  onAddPolicy?: () => void;
}

const tabs = [
  { label: "Home", icon: LayoutDashboard, href: "/dashboard" },
  { label: "Policies", icon: FileText, href: "/policies" },
  { label: "Score", icon: TrendingUp, href: "/health-score" },
  { label: "Settings", icon: Settings, href: "/settings" },
];

export function BottomNav({ onAddPolicy }: BottomNavProps) {
  const location = useLocation();

  return (
    <nav className="fixed bottom-0 left-0 right-0 z-50 bg-card/80 backdrop-blur-xl border-t border-white/8 pb-safe">
      <div className="flex items-end justify-around px-2 h-16">
        {/* First two tabs */}
        {tabs.slice(0, 2).map((tab) => {
          const active = location.pathname === tab.href;
          return (
            <Link
              key={tab.href}
              to={tab.href}
              className="flex flex-col items-center gap-1 flex-1 py-2"
            >
              <tab.icon className={cn("w-5 h-5 transition-colors", active ? "text-primary" : "text-white/40")} />
              <span className={cn("text-[10px] font-medium transition-colors", active ? "text-primary" : "text-white/40")}>
                {tab.label}
              </span>
            </Link>
          );
        })}

        {/* Center Add button */}
        <button
          onClick={onAddPolicy}
          className="flex flex-col items-center gap-1 flex-1 py-2 -mt-4"
        >
          <div className="w-12 h-12 rounded-full bg-gradient-to-br from-primary to-primary flex items-center justify-center shadow-lg shadow-primary/30 hover:scale-105 active:scale-95 transition-transform">
            <Plus className="w-6 h-6 text-white" />
          </div>
          <span className="text-[10px] font-medium text-white/40 mt-1">Add</span>
        </button>

        {/* Last two tabs */}
        {tabs.slice(2).map((tab) => {
          const active = location.pathname === tab.href;
          return (
            <Link
              key={tab.href}
              to={tab.href}
              className="flex flex-col items-center gap-1 flex-1 py-2"
            >
              <tab.icon className={cn("w-5 h-5 transition-colors", active ? "text-primary" : "text-white/40")} />
              <span className={cn("text-[10px] font-medium transition-colors", active ? "text-primary" : "text-white/40")}>
                {tab.label}
              </span>
            </Link>
          );
        })}
      </div>
    </nav>
  );
}
