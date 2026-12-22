import { useState, useEffect } from "react";
import { AlertTriangle, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Policy } from "@/lib/mockData";
import { getMissingFields } from "@/hooks/usePolicies";

const STORAGE_KEY = "pbb_dismissed_alerts";

function getDismissed(): Set<string> {
  try {
    return new Set(JSON.parse(localStorage.getItem(STORAGE_KEY) || "[]"));
  } catch {
    return new Set();
  }
}

function saveDismissed(set: Set<string>) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify([...set]));
}

interface MissingInfoAlertProps {
  policies: Policy[];
  onEditPolicy: (policy: Policy) => void;
}

export function MissingInfoAlert({ policies, onEditPolicy }: MissingInfoAlertProps) {
  const [dismissed, setDismissed] = useState<Set<string>>(getDismissed);

  // If a formerly-dismissed policy now has all fields filled, auto-clear it from
  // dismissed so it doesn't show a ghost entry if info goes missing again later.
  useEffect(() => {
    const filledIds = policies
      .filter(p => getMissingFields(p).length === 0)
      .map(p => p.id);
    if (filledIds.some(id => dismissed.has(id))) {
      setDismissed(prev => {
        const next = new Set(prev);
        filledIds.forEach(id => next.delete(id));
        saveDismissed(next);
        return next;
      });
    }
  }, [policies]);

  const dismiss = (policyId: string) => {
    setDismissed(prev => {
      const next = new Set(prev);
      next.add(policyId);
      saveDismissed(next);
      return next;
    });
  };

  const needsAttention = policies
    .map(policy => ({ policy, missingFields: getMissingFields(policy) }))
    .filter(({ policy, missingFields }) => missingFields.length > 0 && !dismissed.has(policy.id));

  if (needsAttention.length === 0) return null;

  return (
    <div className="mb-6 rounded-xl border border-warning/30 bg-warning/5 overflow-hidden">
      {/* Header */}
      <div className="flex items-center gap-2 px-4 py-3 border-b border-warning/20">
        <AlertTriangle className="w-4 h-4 text-warning shrink-0" />
        <p className="text-sm font-semibold text-warning">
          {needsAttention.length} {needsAttention.length === 1 ? "policy" : "policies"} to complete
        </p>
        <span className="text-xs text-white/30 ml-auto">
          Missing info from your documents
        </span>
      </div>

      {/* Per-policy rows */}
      <div className="divide-y divide-white/5">
        {needsAttention.slice(0, 5).map(({ policy, missingFields }) => (
          <div
            key={policy.id}
            className="flex items-center gap-3 px-4 py-3 hover:bg-white/2 transition-colors"
          >
            <AlertTriangle className="w-3.5 h-3.5 text-warning/70 shrink-0" />
            <div className="flex-1 min-w-0">
              <span className="text-sm font-medium text-white truncate block">
                {policy.carrier}
              </span>
              <span className="text-xs text-white/40 truncate block">
                Confirm: {missingFields.join(", ")}
              </span>
            </div>
            <div className="flex items-center gap-1.5 shrink-0">
              <Button
                variant="outline"
                size="sm"
                className="h-7 text-xs px-2.5 border-warning/30 text-warning hover:bg-warning/10 hover:text-warning"
                onClick={() => onEditPolicy(policy)}
              >
                Complete
              </Button>
              <button
                onClick={() => dismiss(policy.id)}
                title="Dismiss this alert"
                className="w-6 h-6 flex items-center justify-center rounded-md text-white/30 hover:text-white/60 hover:bg-white/8 transition-colors"
              >
                <X className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        ))}
      </div>

      {/* Footer note */}
      <div className="px-4 py-2 bg-white/2 border-t border-white/5">
        <p className="text-xs text-white/30 leading-relaxed">
          A blank beneficiary here doesn't mean none is on file — your carrier may have one your
          documents don't show. You can mark it "None on File" or "Pending" if unknown.
        </p>
      </div>
    </div>
  );
}
