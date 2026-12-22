import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

// Cause of death (Natural vs Accidental) is intentionally NOT a filter here —
// the Life / AD&D tabs already split policies by exactly that distinction.
interface DashboardFiltersProps {
  insuredPersons: string[];
  selectedInsured: string;
  onInsuredChange: (value: string) => void;
  payers: string[];
  selectedPayer: string;
  onPayerChange: (value: string) => void;
}

export function DashboardFilters({
  insuredPersons,
  selectedInsured,
  onInsuredChange,
  payers,
  selectedPayer,
  onPayerChange,
}: DashboardFiltersProps) {
  return (
    <div className="flex flex-col sm:flex-row gap-4 flex-wrap w-full min-w-0">
      <div className="flex flex-col gap-1.5 min-w-0">
        <label className="text-xs text-muted-foreground font-medium">Insured Person</label>
        <Select value={selectedInsured} onValueChange={onInsuredChange}>
          <SelectTrigger className="w-full sm:w-[200px] bg-secondary border-border">
            <SelectValue placeholder="Select insured" />
          </SelectTrigger>
          <SelectContent className="bg-popover border-border">
            <SelectItem value="all">All Family Members</SelectItem>
            {insuredPersons.map((person) => (
              <SelectItem key={person} value={person}>
                {person}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>

      <div className="flex flex-col gap-1.5 min-w-0">
        <label className="text-xs text-muted-foreground font-medium">Owner</label>
        <Select value={selectedPayer} onValueChange={onPayerChange}>
          <SelectTrigger className="w-full sm:w-[200px] bg-secondary border-border">
            <SelectValue placeholder="All Owners" />
          </SelectTrigger>
          <SelectContent className="bg-popover border-border">
            <SelectItem value="all">All Owners</SelectItem>
            {payers.map((payer) => (
              <SelectItem key={payer} value={payer}>
                {payer}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>
    </div>
  );
}
