import { useMemo } from "react";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
} from "@/components/ui/sheet";
import { Badge } from "@/components/ui/badge";
import { Policy, naturalDeathPayout } from "@/lib/mockData";
import { HouseholdPerson } from "@/hooks/useHousehold";
import { samePerson } from "@/lib/names";
import { AlertTriangle, Clock, Briefcase, Shield, UserX, CheckCircle2 } from "lucide-react";

interface Notification {
  id: string;
  type: "warning" | "info" | "danger";
  icon: React.ReactNode;
  title: string;
  body: string;
}

function buildNotifications(policies: Policy[], people: HouseholdPerson[]): Notification[] {
  const notes: Notification[] = [];

  // 1. Expiring soon
  const now = Date.now();
  const ninetyDays = 90 * 24 * 60 * 60 * 1000;
  policies.forEach(p => {
    if (!p.expirationDate) return;
    const exp = new Date(p.expirationDate).getTime();
    const daysLeft = Math.ceil((exp - now) / (24 * 60 * 60 * 1000));
    if (daysLeft > 0 && daysLeft <= 90) {
      notes.push({
        id: `expiring-${p.id}`,
        type: "warning",
        icon: <Clock className="w-4 h-4" />,
        title: "Policy Expiring Soon",
        body: `${p.carrier} (${p.insuredName}) expires in ${daysLeft} days on ${new Date(p.expirationDate).toLocaleDateString()}.`,
      });
    } else if (daysLeft <= 0) {
      notes.push({
        id: `expired-${p.id}`,
        type: "danger",
        icon: <AlertTriangle className="w-4 h-4" />,
        title: "Policy Expired",
        body: `${p.carrier} (${p.insuredName}) expired on ${new Date(p.expirationDate).toLocaleDateString()}.`,
      });
    }
  });

  // 2. Missing primary beneficiary
  const noBene = policies.filter(p => !p.primaryBeneficiary);
  if (noBene.length > 0) {
    notes.push({
      id: "missing-bene",
      type: "warning",
      icon: <AlertTriangle className="w-4 h-4" />,
      title: "Missing Beneficiary",
      body: `${noBene.length} ${noBene.length === 1 ? "policy has" : "policies have"} no primary beneficiary recorded: ${noBene.map(p => p.carrier).slice(0, 3).join(", ")}${noBene.length > 3 ? "…" : ""}.`,
    });
  }

  // 3. Employer dependency
  const totalLife = policies.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
  const employerLife = policies
    .filter(p => p.source === "Employer")
    .reduce((sum, p) => sum + naturalDeathPayout(p), 0);
  const pct = totalLife > 0 ? Math.round((employerLife / totalLife) * 100) : 0;
  if (pct > 60) {
    notes.push({
      id: "employer-risk",
      type: "danger",
      icon: <Briefcase className="w-4 h-4" />,
      title: "High Employer Dependency",
      body: `${pct}% of your life coverage is tied to employment. If you change jobs, you could lose most of your protection.`,
    });
  } else if (pct > 40) {
    notes.push({
      id: "employer-risk",
      type: "warning",
      icon: <Briefcase className="w-4 h-4" />,
      title: "Moderate Employer Dependency",
      body: `${pct}% of coverage depends on your employer. Consider adding personal policies.`,
    });
  }

  // 4. Household members with no coverage
  if (people.length > 0) {
    const uncovered = people.filter(person =>
      !policies.some(p => samePerson(p.insuredName, person.name))
    );
    if (uncovered.length > 0) {
      notes.push({
        id: "uncovered-members",
        type: "info",
        icon: <UserX className="w-4 h-4" />,
        title: "Household Members Without Coverage",
        body: `${uncovered.map(p => p.name).join(", ")} ${uncovered.length === 1 ? "has" : "have"} no life insurance policy on record.`,
      });
    }
  }

  // 5. No personal (portable) coverage at all
  const hasPersonal = policies.some(p => p.source === "Personal");
  if (policies.length > 0 && !hasPersonal) {
    notes.push({
      id: "no-personal",
      type: "danger",
      icon: <Shield className="w-4 h-4" />,
      title: "No Personal Policies",
      body: "All of your coverage is employer-provided and not portable. Add at least one personal policy to protect your family if you switch jobs.",
    });
  }

  return notes;
}

const typeStyles: Record<Notification["type"], { border: string; bg: string; badge: string; badgeClass: string }> = {
  danger: {
    border: "border-destructive/30",
    bg: "bg-destructive/5",
    badge: "Critical",
    badgeClass: "bg-destructive/20 text-destructive border-destructive/30",
  },
  warning: {
    border: "border-warning/30",
    bg: "bg-warning/5",
    badge: "Action Needed",
    badgeClass: "bg-warning/20 text-warning border-warning/30",
  },
  info: {
    border: "border-primary/30",
    bg: "bg-primary/5",
    badge: "Info",
    badgeClass: "bg-primary/20 text-primary border-primary/30",
  },
};

interface NotificationsSheetProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  policies: Policy[];
  people: HouseholdPerson[];
}

export function NotificationsSheet({ open, onOpenChange, policies, people }: NotificationsSheetProps) {
  const notifications = useMemo(
    () => buildNotifications(policies, people),
    [policies, people]
  );

  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      {/* pt-safe keeps the header clear of the notch / Dynamic Island */}
      <SheetContent side="right" className="w-full sm:max-w-md bg-background border-white/10 text-white p-0 flex flex-col pt-[env(safe-area-inset-top)]">
        <SheetHeader className="px-5 pt-6 pb-4 border-b border-white/8">
          <div className="flex items-center justify-between">
            <SheetTitle className="text-white font-display font-bold text-lg">
              Notifications
            </SheetTitle>
            {notifications.length > 0 && (
              <Badge className="bg-primary/20 text-primary border-primary/30 text-xs">
                {notifications.length} alert{notifications.length !== 1 ? "s" : ""}
              </Badge>
            )}
          </div>
          <p className="text-white/40 text-xs mt-1">Policy alerts and action items for your household</p>
        </SheetHeader>

        <div className="flex-1 overflow-y-auto px-5 py-4 space-y-3">
          {notifications.length === 0 ? (
            <div className="flex flex-col items-center justify-center py-16 text-center">
              <div className="w-14 h-14 rounded-full bg-success/10 flex items-center justify-center mb-4">
                <CheckCircle2 className="w-7 h-7 text-success" />
              </div>
              <p className="text-white font-semibold mb-1">All Clear</p>
              <p className="text-white/40 text-sm">No action items found for your current policies.</p>
            </div>
          ) : (
            notifications.map(n => {
              const s = typeStyles[n.type];
              return (
                <div
                  key={n.id}
                  className={`rounded-xl border ${s.border} ${s.bg} p-4 space-y-2`}
                >
                  <div className="flex items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      <span className={`${n.type === "danger" ? "text-destructive" : n.type === "warning" ? "text-warning" : "text-primary"}`}>
                        {n.icon}
                      </span>
                      <p className="text-white text-sm font-semibold">{n.title}</p>
                    </div>
                    <span className={`text-[10px] px-1.5 py-0.5 rounded-full border font-medium ${s.badgeClass}`}>
                      {s.badge}
                    </span>
                  </div>
                  <p className="text-white/60 text-xs leading-relaxed">{n.body}</p>
                </div>
              );
            })
          )}
        </div>

        <div className="px-5 py-4 border-t border-white/8">
          <p className="text-white/25 text-[10px] text-center">For informational purposes only · Not financial advice</p>
        </div>
      </SheetContent>
    </Sheet>
  );
}
