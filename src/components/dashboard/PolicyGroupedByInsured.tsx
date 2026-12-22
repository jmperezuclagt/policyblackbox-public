import { useMemo } from "react";
import { Policy, formatCurrency, naturalDeathPayout } from "@/lib/mockData";
import { samePerson } from "@/lib/names";
import { inferEmployerCoverageType } from "@/lib/carrierIntel";
import { PolicyCard } from "./PolicyCard";
import { AnimatedCurrency } from "@/components/AnimatedCurrency";
import { Users, Briefcase, Check } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { cn } from "@/lib/utils";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";

export type PolicyGroupBy = "insured" | "owner" | "beneficiary" | "source" | "employer" | "tier";

/** Person groupings need fuzzy name matching; category groupings match exactly. */
const PERSON_GROUPINGS: PolicyGroupBy[] = ["insured", "owner", "beneficiary"];

// Stable section order for category groupings (everything else alphabetical after).
export const CATEGORY_ORDER: Record<string, number> = {
  "Personal": 0,
  "Work": 1,
  "Basic (employer-paid)": 1,
  "Supplemental (you pay)": 2,
};

interface PolicyGroupedByInsuredProps {
  policies: Policy[];
  onEditPolicy: (policy: Policy) => void;
  onRemovePolicy: (policyId: string) => void;
  /** Tapping a card opens the policy detail page (falls back to edit if absent). */
  onOpenPolicy?: (policy: Policy) => void;
  /** Which person field to group the sections by. */
  groupBy?: PolicyGroupBy;
  /** Household names — preferred canonical spelling for group headers. */
  canonicalNames?: string[];
  /** Multi-select mode: tapping a card toggles selection instead of opening it. */
  selectMode?: boolean;
  selectedIds?: Set<string>;
  onToggleSelect?: (policyId: string) => void;
}

export function groupKeyFor(policy: Policy, groupBy: PolicyGroupBy): string {
  if (groupBy === "owner") return policy.payerName?.trim() || "Owner not recorded";
  if (groupBy === "beneficiary") return policy.primaryBeneficiary?.trim() || "Beneficiary not recorded — verify with carrier";
  if (groupBy === "source") return policy.source === "Employer" ? "Work" : "Personal";
  if (groupBy === "employer") {
    return policy.source === "Employer"
      ? (policy.employerName?.trim() || "Employer not recorded")
      : "Personal";
  }
  if (groupBy === "tier") {
    const tier = inferEmployerCoverageType(policy);
    if (tier === "Basic") return "Basic (employer-paid)";
    if (tier === "Supplemental") return "Supplemental (you pay)";
    return "Personal";
  }
  return policy.insuredName?.trim() || "Unknown";
}

function toTitleCase(s: string) {
  return s.toLowerCase().replace(/\b\w/g, c => c.toUpperCase());
}

export function PolicyGroupedByInsured({
  policies,
  onEditPolicy,
  onRemovePolicy,
  onOpenPolicy,
  groupBy = "insured",
  canonicalNames,
  selectMode = false,
  selectedIds,
  onToggleSelect,
}: PolicyGroupedByInsuredProps) {
  // Group with person-aware matching so "James Perez", "JAMES M PEREZ", and
  // "James M. Perez" collapse into ONE section — preferring the household's
  // canonical spelling for the header when one matches.
  const isPersonGrouping = PERSON_GROUPINGS.includes(groupBy);

  const policiesByInsured = useMemo(() => {
    const grouped: Record<string, Policy[]> = {};
    const displays: string[] = [];
    policies.forEach(policy => {
      const raw = groupKeyFor(policy, groupBy);

      // Category groupings (source/employer/tier) match on the exact label.
      if (!isPersonGrouping) {
        if (!grouped[raw]) { grouped[raw] = []; displays.push(raw); }
        grouped[raw].push(policy);
        return;
      }

      const isPlaceholder = raw.includes("not recorded") || raw === "Unknown";

      let display: string | undefined;
      if (isPlaceholder) {
        display = raw;
      } else {
        // 1) household spelling wins; 2) else join an existing person-matched group
        display = canonicalNames?.find(n => samePerson(n, raw))
          ?? displays.find(d => samePerson(d, raw));
      }
      if (!display) display = isPlaceholder || raw.includes("—") ? raw : toTitleCase(raw);

      if (!grouped[display]) { grouped[display] = []; displays.push(display); }
      grouped[display].push(policy);
    });

    // Stable ordering for category sections: known order first, then alphabetical.
    if (!isPersonGrouping) {
      const sorted = Object.keys(grouped).sort((a, b) =>
        (CATEGORY_ORDER[a] ?? 99) - (CATEGORY_ORDER[b] ?? 99) || a.localeCompare(b)
      );
      const out: Record<string, Policy[]> = {};
      sorted.forEach(k => { out[k] = grouped[k]; });
      return out;
    }
    return grouped;
  }, [policies, groupBy, canonicalNames, isPersonGrouping]);

  // Any-cause payout only (life insurance) — AD&D isn't summed into the headline
  // number since it pays solely on accidental death.
  const getTotalBenefitForInsured = (insuredName: string) => {
    const insuredPolicies = policiesByInsured[insuredName] || [];
    return insuredPolicies.reduce((sum, p) => sum + naturalDeathPayout(p), 0);
  };

  const insuredNames = Object.keys(policiesByInsured);

  if (insuredNames.length === 0) {
    return null;
  }

  return (
    <Accordion type="multiple" defaultValue={insuredNames} className="space-y-3 stagger">
      {insuredNames.map((insuredName) => {
        const insuredPolicies = policiesByInsured[insuredName];
        return (
          <AccordionItem 
            key={insuredName} 
            value={insuredName} 
            className="border rounded-lg px-4 bg-card"
          >
            <AccordionTrigger className="hover:no-underline">
              <div className="flex items-center justify-between flex-1 min-w-0 gap-2 pr-2">
                <div className="flex items-center gap-3 min-w-0">
                  <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center shrink-0">
                    {isPersonGrouping
                      ? <Users className="w-5 h-5 text-primary" />
                      : <Briefcase className="w-5 h-5 text-primary" />}
                  </div>
                  <div className="text-left min-w-0">
                    <p className="font-semibold truncate">{insuredName}</p>
                    <p className="text-sm text-muted-foreground">
                      {insuredPolicies.length} {insuredPolicies.length === 1 ? "policy" : "policies"}
                    </p>
                  </div>
                </div>
                <Badge variant="secondary" className="shrink-0 text-xs whitespace-nowrap">
                  <AnimatedCurrency value={getTotalBenefitForInsured(insuredName)} />
                </Badge>
              </div>
            </AccordionTrigger>
            <AccordionContent>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4 pt-2 pb-4 stagger">
                {insuredPolicies.map((policy) => {
                  const selected = !!selectedIds?.has(policy.id);
                  return (
                    <div
                      key={policy.id}
                      className={cn("relative", selectMode && selected && "rounded-xl ring-2 ring-primary")}
                    >
                      <PolicyCard
                        policy={policy}
                        onClick={() => (onOpenPolicy ?? onEditPolicy)(policy)}
                        onEdit={() => onEditPolicy(policy)}
                        onRemove={() => onRemovePolicy(policy.id)}
                      />
                      {selectMode && (
                        <button
                          type="button"
                          className="absolute inset-0 z-10 rounded-xl"
                          onClick={() => onToggleSelect?.(policy.id)}
                          aria-label={selected ? "Deselect policy" : "Select policy"}
                        >
                          <span
                            className={cn(
                              "absolute top-3 right-3 w-6 h-6 rounded-full border-2 flex items-center justify-center transition-colors",
                              selected
                                ? "bg-primary border-primary text-primary-foreground"
                                : "border-muted-foreground/50 bg-background/70"
                            )}
                          >
                            {selected && <Check className="w-4 h-4" />}
                          </span>
                        </button>
                      )}
                    </div>
                  );
                })}
              </div>
            </AccordionContent>
          </AccordionItem>
        );
      })}
    </Accordion>
  );
}
