import { Link, useNavigate } from "react-router-dom";
import { Bell, Plus } from "lucide-react";
import { Logo } from "@/components/Logo";
import { auth } from "@/lib/firebase";
import { signOut } from "firebase/auth";
import { useToast } from "@/hooks/use-toast";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { Upload, PenLine, Landmark } from "lucide-react";
import { VerifyEmailBanner } from "@/components/VerifyEmailBanner";

interface DashboardHeaderProps {
  onAddPolicy?: () => void;
  /** Deep-link the add-policy modal to a specific flow. */
  onAddAction?: (action: "photo" | "paystub") => void;
  onManualAdd?: () => void;
  /** Open the household editor (add a person / beneficiary). */
  onManageHousehold?: () => void;
  onNotificationsClick?: () => void;
  notificationCount?: number;
  userName?: string;
}

export function DashboardHeader({ onAddPolicy, onAddAction, onManualAdd, onManageHousehold, onNotificationsClick, notificationCount = 0, userName = "J" }: DashboardHeaderProps) {
  const navigate = useNavigate();
  const { toast } = useToast();
  const initials = userName.slice(0, 2).toUpperCase();

  const handleLogout = async () => {
    try {
      await signOut(auth);
      navigate("/login");
    } catch (err: any) {
      toast({ title: "Error signing out", description: err.message, variant: "destructive" });
    }
  };

  return (
    <header className="sticky top-0 z-40 bg-background/80 backdrop-blur-xl border-b border-white/8">
      {/* Safe area spacer — pushes content below status bar / Dynamic Island */}
      <div className="h-safe-top bg-background" />
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-14">
          {/* Logo */}
          <Link to="/dashboard" className="flex items-center gap-2">
            <Logo className="h-7 w-7 text-primary" />
            <span className="font-display font-bold text-white text-base tracking-tight">Policy Blackbox</span>
          </Link>

          {/* Right actions */}
          <div className="flex items-center gap-2">
            {/* Add policy — desktop */}
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <button className="hidden sm:flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-primary text-white text-sm font-semibold hover:bg-primary/90 transition-colors">
                  <Plus className="w-4 h-4" />
                  Add Policy
                </button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="bg-popover border-white/10 text-white">
                {/* One upload entry — the modal auto-detects document vs. paystub
                    and supports camera capture, so three separate rows only added
                    choice-paralysis. */}
                <DropdownMenuItem onClick={onAddPolicy} className="hover:bg-white/10 focus:bg-white/10 cursor-pointer">
                  <Upload className="w-4 h-4 mr-2 text-primary" />
                  Upload document or paystub
                </DropdownMenuItem>
                <DropdownMenuItem onClick={() => navigate("/bank-connect")} className="hover:bg-white/10 focus:bg-white/10 cursor-pointer">
                  <Landmark className="w-4 h-4 mr-2 text-primary" />
                  Connect Bank
                </DropdownMenuItem>
                <DropdownMenuItem onClick={onManualAdd} className="hover:bg-white/10 focus:bg-white/10 cursor-pointer">
                  <PenLine className="w-4 h-4 mr-2 text-primary" />
                  Add Manually
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>

            {/* Bell */}
            <button
              onClick={onNotificationsClick}
              className="relative w-9 h-9 rounded-full bg-white/8 hover:bg-white/12 flex items-center justify-center text-white/60 hover:text-white transition-colors"
            >
              <Bell className="w-4.5 h-4.5" />
              {notificationCount > 0 && (
                <span className="absolute top-1 right-1 w-2 h-2 rounded-full bg-primary" />
              )}
            </button>

            {/* Avatar → settings */}
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <button className="w-9 h-9 rounded-full bg-gradient-to-br from-primary to-primary flex items-center justify-center text-white text-xs font-bold hover:opacity-90 transition-opacity">
                  {initials}
                </button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="bg-popover border-white/10 text-white">
                <DropdownMenuItem asChild className="hover:bg-white/10 focus:bg-white/10 cursor-pointer">
                  <Link to="/insights">Insights</Link>
                </DropdownMenuItem>
                <DropdownMenuItem asChild className="hover:bg-white/10 focus:bg-white/10 cursor-pointer">
                  <Link to="/carrier-finder">Find Carrier</Link>
                </DropdownMenuItem>
                <DropdownMenuItem asChild className="hover:bg-white/10 focus:bg-white/10 cursor-pointer">
                  <Link to="/settings">Settings</Link>
                </DropdownMenuItem>
                <DropdownMenuItem onClick={handleLogout} className="hover:bg-white/10 focus:bg-white/10 cursor-pointer text-warning">
                  Sign Out
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        </div>
      </div>
      {/* Verify-email notice sits BELOW the header bar, inside the sticky header */}
      <VerifyEmailBanner />
    </header>
  );
}
