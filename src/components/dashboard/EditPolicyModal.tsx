import { useState, useEffect } from "react";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Policy } from "@/lib/mockData";
import { HouseholdPerson } from "@/hooks/useHousehold";
import { BeneficiaryPicker } from "./BeneficiaryPicker";

interface EditPolicyModalProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  policy: Policy | null;
  onSave: (policyId: string, updates: Partial<Policy>) => void;
  insuredPersons?: string[];
  payers?: string[];
  householdPeople?: HouseholdPerson[];
}

export function EditPolicyModal({
  open,
  onOpenChange,
  policy,
  onSave,
  insuredPersons = [],
  payers = [],
  householdPeople = [],
}: EditPolicyModalProps) {
  // Children (relation=child or age<18) cannot own a policy
  const ownerOptions = householdPeople.length > 0
    ? householdPeople
        .filter(p => p.relation !== "child" && parseInt(p.age || "99") >= 18)
        .map(p => p.name)
        .filter(Boolean)
    : payers;
  const [form, setForm] = useState<Partial<Policy>>({});

  useEffect(() => {
    if (policy) {
      setForm({ ...policy });
    }
  }, [policy]);

  const handleChange = (field: keyof Policy, value: string | number) => {
    setForm((prev) => ({ ...prev, [field]: value }));
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (policy) {
      onSave(policy.id, form);
      onOpenChange(false);
    }
  };

  if (!policy) return null;

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>Edit Policy</DialogTitle>
          <DialogDescription>
            Update the policy details below. Changes will be saved permanently.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-6">
          {/* Basic Info */}
          <div className="space-y-4">
            <h3 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide">
              Basic Information
            </h3>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="carrier">Carrier *</Label>
                <Input
                  id="carrier"
                  value={form.carrier || ""}
                  onChange={(e) => handleChange("carrier", e.target.value)}
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="policyNumber">Policy Number</Label>
                <Input
                  id="policyNumber"
                  value={form.policyNumber || ""}
                  onChange={(e) => handleChange("policyNumber", e.target.value)}
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="type">Policy Type *</Label>
                <Select
                  value={form.type}
                  onValueChange={(value) => handleChange("type", value)}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select type" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="Term">Term</SelectItem>
                    <SelectItem value="Whole Life">Whole Life</SelectItem>
                    <SelectItem value="Universal">Universal</SelectItem>
                    <SelectItem value="IUL">IUL</SelectItem>
                    <SelectItem value="VUL">VUL</SelectItem>
                    <SelectItem value="AD&D">AD&D</SelectItem>
                  </SelectContent>
                </Select>
              </div>
              <div className="space-y-2">
                <Label htmlFor="source">Source</Label>
                <Select
                  value={form.source}
                  onValueChange={(value) => handleChange("source", value)}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select source" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="Personal">Personal</SelectItem>
                    <SelectItem value="Employer">Employer</SelectItem>
                  </SelectContent>
                </Select>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="insuredName">Insured Person *</Label>
                <Select
                  value={form.insuredName}
                  onValueChange={(value) => handleChange("insuredName", value)}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select insured" />
                  </SelectTrigger>
                  <SelectContent>
                    {insuredPersons.map((person) => (
                      <SelectItem key={person} value={person}>
                        {person}
                      </SelectItem>
                    ))}
                    <SelectItem value="new">+ Add New Person</SelectItem>
                  </SelectContent>
                </Select>
              </div>
              <div className="space-y-2">
                <Label htmlFor="status">Status</Label>
                <Select
                  value={form.status}
                  onValueChange={(value) => handleChange("status", value)}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select status" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="Active">Active</SelectItem>
                    <SelectItem value="Expiring Soon">Expiring Soon</SelectItem>
                    <SelectItem value="Lapsed">Lapsed</SelectItem>
                  </SelectContent>
                </Select>
              </div>
            </div>
          </div>

          {/* Coverage */}
          <div className="space-y-4">
            <h3 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide">
              Coverage Details
            </h3>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="deathBenefit">Death Benefit *</Label>
                <Input
                  id="deathBenefit"
                  type="number"
                  value={form.deathBenefit || ""}
                  onChange={(e) =>
                    handleChange("deathBenefit", parseFloat(e.target.value) || 0)
                  }
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="naturalDeathBenefit">Natural Death Benefit</Label>
                <Input
                  id="naturalDeathBenefit"
                  type="number"
                  value={form.naturalDeathBenefit || ""}
                  onChange={(e) =>
                    handleChange(
                      "naturalDeathBenefit",
                      parseFloat(e.target.value) || 0
                    )
                  }
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="accidentalDeathBenefit">
                  Accidental Death Benefit
                </Label>
                <Input
                  id="accidentalDeathBenefit"
                  type="number"
                  value={form.accidentalDeathBenefit || ""}
                  onChange={(e) =>
                    handleChange(
                      "accidentalDeathBenefit",
                      parseFloat(e.target.value) || 0
                    )
                  }
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="cashValue">Cash Value</Label>
                <Input
                  id="cashValue"
                  type="number"
                  value={form.cashValue || ""}
                  onChange={(e) =>
                    handleChange("cashValue", parseFloat(e.target.value) || 0)
                  }
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="loanBalance">Loan Balance</Label>
                <Input
                  id="loanBalance"
                  type="number"
                  value={form.loanBalance || ""}
                  onChange={(e) =>
                    handleChange("loanBalance", parseFloat(e.target.value) || 0)
                  }
                />
              </div>
            </div>
          </div>

          {/* Premiums */}
          <div className="space-y-4">
            <h3 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide">
              Premium Information
            </h3>
            <div className="grid grid-cols-3 gap-4">
              <div className="space-y-2">
                <Label htmlFor="monthlyPremium">Monthly Premium</Label>
                <Input
                  id="monthlyPremium"
                  type="number"
                  value={form.monthlyPremium || ""}
                  onChange={(e) =>
                    handleChange("monthlyPremium", parseFloat(e.target.value) || 0)
                  }
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="weeklyPremium">Weekly Premium</Label>
                <Input
                  id="weeklyPremium"
                  type="number"
                  value={form.weeklyPremium || ""}
                  onChange={(e) =>
                    handleChange("weeklyPremium", parseFloat(e.target.value) || 0)
                  }
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="annualPremium">Annual Premium</Label>
                <Input
                  id="annualPremium"
                  type="number"
                  value={form.annualPremium || ""}
                  onChange={(e) =>
                    handleChange("annualPremium", parseFloat(e.target.value) || 0)
                  }
                />
              </div>
            </div>
          </div>

          {/* Beneficiaries */}
          <div className="space-y-4">
            <h3 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide">
              Beneficiaries
            </h3>
            <div className="space-y-4">
              <div className="space-y-2">
                <Label>Primary Beneficiary</Label>
                <BeneficiaryPicker
                  value={form.primaryBeneficiary || ""}
                  onChange={(v) => handleChange("primaryBeneficiary", v)}
                  householdPeople={householdPeople}
                  role="primary"
                  insuredName={form.insuredName}
                />
              </div>
              <div className="space-y-2">
                <Label>Secondary Beneficiary</Label>
                <BeneficiaryPicker
                  value={form.secondaryBeneficiary || ""}
                  onChange={(v) => handleChange("secondaryBeneficiary", v)}
                  householdPeople={householdPeople}
                  role="secondary"
                  insuredName={form.insuredName}
                />
              </div>
            </div>
          </div>

          {/* Payer */}
          <div className="space-y-4">
            <h3 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide">
              Payment
            </h3>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <Label htmlFor="payerName">Owner</Label>
                <Select
                  value={form.payerName || ""}
                  onValueChange={(value) => handleChange("payerName", value)}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select owner" />
                  </SelectTrigger>
                  <SelectContent>
                    {ownerOptions.map((payer) => (
                      <SelectItem key={payer} value={payer}>
                        {payer}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
              <div className="space-y-2">
                <Label htmlFor="employerName">Employer Name</Label>
                <Input
                  id="employerName"
                  value={form.employerName || ""}
                  onChange={(e) => handleChange("employerName", e.target.value)}
                />
              </div>
              {form.source === "Employer" && (
                <div className="space-y-2">
                  <Label htmlFor="employerCoverageType">Coverage Tier</Label>
                  <Select
                    value={form.employerCoverageType || ""}
                    onValueChange={(v) => handleChange("employerCoverageType", v)}
                  >
                    <SelectTrigger id="employerCoverageType">
                      <SelectValue placeholder="Select tier" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="Basic">Basic (employer-paid)</SelectItem>
                      <SelectItem value="Supplemental">Supplemental (you pay)</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              )}
            </div>
          </div>

          {/* Notes */}
          <div className="space-y-2">
            <Label htmlFor="notes">Notes</Label>
            <Input
              id="notes"
              value={form.notes || ""}
              onChange={(e) => handleChange("notes", e.target.value)}
            />
          </div>

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => onOpenChange(false)}
            >
              Cancel
            </Button>
            <Button type="submit" variant="gold">
              Save Changes
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
