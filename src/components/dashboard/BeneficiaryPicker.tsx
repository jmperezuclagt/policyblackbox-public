import { Sparkles, X } from "lucide-react";
import { HouseholdPerson } from "@/hooks/useHousehold";
import { cn } from "@/lib/utils";

interface BeneficiaryPickerProps {
  value: string;
  onChange: (value: string) => void;
  householdPeople: HouseholdPerson[];
  role: "primary" | "secondary";
  insuredName?: string; // exclude the insured from beneficiary options
}

const SPECIAL = ["None on File", "Pending", "Estate", "Trust"];

function parse(v: string): string[] {
  if (!v) return [];
  return v.split(/\s*&\s*|\s*,\s*/).map(s => s.trim()).filter(Boolean);
}

function join(names: string[]): string {
  return names.join(" & ");
}

export function BeneficiaryPicker({
  value,
  onChange,
  householdPeople,
  role,
  insuredName,
}: BeneficiaryPickerProps) {
  const selected = parse(value);
  const isSpecial = SPECIAL.includes(value);

  const members = householdPeople.filter(p =>
    p.name &&
    p.name !== insuredName
  );

  const toggle = (name: string) => {
    if (SPECIAL.includes(name)) {
      onChange(value === name ? "" : name);
      return;
    }
    // Selecting a real person clears any special value
    const current = isSpecial ? [] : selected.filter(s => !SPECIAL.includes(s));
    if (current.includes(name)) {
      onChange(join(current.filter(s => s !== name)));
    } else {
      onChange(join([...current, name]));
    }
  };

  const autoDetect = () => {
    if (role === "primary") {
      const spouse = members.find(p => p.relation === "spouse");
      if (spouse?.name) { onChange(spouse.name); return; }
      // No spouse — suggest first adult non-child
      const adult = members.find(p => p.relation !== "child" && parseInt(p.age || "99") >= 18);
      if (adult?.name) onChange(adult.name);
    } else {
      // Secondary: children first, then others
      const children = members.filter(p => p.relation === "child" || parseInt(p.age || "99") < 18);
      if (children.length) { onChange(join(children.map(c => c.name).filter(Boolean))); return; }
      const others = members.filter(p => p.relation !== "self");
      if (others.length) onChange(join(others.map(o => o.name).filter(Boolean)));
    }
  };

  return (
    <div className="space-y-2">
      {/* Household member chips */}
      {members.length > 0 && (
        <div className="flex flex-wrap gap-1.5">
          {members.map(p => {
            const active = !isSpecial && selected.includes(p.name);
            return (
              <button
                key={p.id}
                type="button"
                onClick={() => toggle(p.name)}
                className={cn(
                  "text-xs px-2.5 py-1 rounded-full border transition-colors",
                  active
                    ? "border-primary bg-primary/15 text-primary"
                    : "border-border text-muted-foreground hover:border-primary/40 hover:text-foreground"
                )}
              >
                {p.name}
                {active && <X className="inline w-2.5 h-2.5 ml-1 -mt-0.5" />}
              </button>
            );
          })}
        </div>
      )}

      {/* Special value pills */}
      <div className="flex flex-wrap gap-1.5">
        {(role === "primary" ? ["None on File", "Pending", "Estate", "Trust"] : ["None on File", "Pending"]).map(label => (
          <button
            key={label}
            type="button"
            onClick={() => toggle(label)}
            className={cn(
              "text-xs px-2.5 py-1 rounded-full border transition-colors",
              value === label
                ? "border-primary bg-primary/15 text-primary"
                : "border-border text-muted-foreground hover:border-primary/40 hover:text-foreground"
            )}
          >
            {label}
          </button>
        ))}

        {/* Auto-detect button */}
        {members.length > 0 && (
          <button
            type="button"
            onClick={autoDetect}
            className="text-xs px-2.5 py-1 rounded-full border border-dashed border-primary/40 text-primary/70 hover:bg-primary/10 hover:text-primary transition-colors flex items-center gap-1"
          >
            <Sparkles className="w-2.5 h-2.5" />
            Auto-detect
          </button>
        )}
      </div>

      {/* Current value display (free-text fallback) */}
      {value && !isSpecial && (
        <p className="text-xs text-muted-foreground">
          Selected: <span className="text-foreground">{value}</span>
        </p>
      )}
    </div>
  );
}
