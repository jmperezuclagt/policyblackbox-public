import { useState, useMemo, useEffect } from "react";
import { useNavigate, useSearchParams } from "react-router-dom";
import { DashboardHeader } from "@/components/dashboard/DashboardHeader";
import { NotificationsSheet } from "@/components/dashboard/NotificationsSheet";
import { DashboardFilters } from "@/components/dashboard/DashboardFilters";
import { PolicyGroupedByInsured, PolicyGroupBy } from "@/components/dashboard/PolicyGroupedByInsured";
import { AddPolicyModal } from "@/components/dashboard/AddPolicyModal";
import { ManualAddPolicyModal } from "@/components/dashboard/ManualAddPolicyModal";
import { HouseholdModal } from "@/components/onboarding/HouseholdModal";
import { EditPolicyModal } from "@/components/dashboard/EditPolicyModal";
import { MissingInfoAlert } from "@/components/dashboard/MissingInfoAlert";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { getInsuredPersons, getPayers, Policy } from "@/lib/mockData";
import { Button } from "@/components/ui/button";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { FileText, Plus, AlertTriangle, CheckSquare, Trash2, X, Loader2, Zap, Users, FileDown } from "lucide-react";
import { exportPortfolioPdf } from "@/lib/portfolioPdf";
import { useToast } from "@/hooks/use-toast";

// --- Policy type buckets: Life (Whole/Term/UL...) and AD&D ---
const isADDPolicy = (p: Policy) => p.isAccidentalOnly || p.type === "AD&D";
const isLifePolicy = (p: Policy) => !isADDPolicy(p);


export default function Policies() {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const [isAddPolicyOpen, setIsAddPolicyOpen] = useState(false);
  const [addAction, setAddAction] = useState<"photo" | "paystub" | null>(null);

  // Opened from the persistent bottom-nav Add button (`/policies?add=1`, or
  // ?add=photo / ?add=paystub). Launch the flow, then strip the param so a
  // refresh or back-nav doesn't reopen it.
  useEffect(() => {
    const add = searchParams.get("add");
    if (!add) return;
    setAddAction(add === "photo" || add === "paystub" ? add : null);
    setIsAddPolicyOpen(true);
    searchParams.delete("add");
    setSearchParams(searchParams, { replace: true });
  }, [searchParams, setSearchParams]);
  const [isManualAddOpen, setIsManualAddOpen] = useState(false);
  const [isExporting, setIsExporting] = useState(false);
  const [showHousehold, setShowHousehold] = useState(false);
  const { toast } = useToast();
  const [editingPolicy, setEditingPolicy] = useState<Policy | null>(null);
  const [selectedInsured, setSelectedInsured] = useState<string>("all");
  const [selectedPayer, setSelectedPayer] = useState<string>("all");
  const [activeTab, setActiveTab] = useState("life");
  const [groupBy, setGroupBy] = useState<PolicyGroupBy>("insured");

  // Multi-select delete
  const [showNotifications, setShowNotifications] = useState(false);

  const [selectMode, setSelectMode] = useState(false);
  const [selectedIds, setSelectedIds] = useState<Set<string>>(new Set());
  const [showBulkDeleteConfirm, setShowBulkDeleteConfirm] = useState(false);
  const [isBulkDeleting, setIsBulkDeleting] = useState(false);

  const { policies, addPolicy, updatePolicy, removePolicy, removePolicies, isLoading, loadError, refetch } = usePolicies();
  const { household, saveHousehold } = useHousehold();

  const insuredPersons = useMemo(() => getInsuredPersons(policies), [policies]);
  const payers = useMemo(() => getPayers(policies), [policies]);
  // Person pickers are fed by the household (source of truth for people);
  // fall back to policy-derived names only if no household is set up yet.
  const householdNames = useMemo(
    () => household.people.map(p => p.name).filter(Boolean),
    [household.people]
  );
  const pickerPeople = householdNames.length > 0 ? householdNames : insuredPersons;
  const pickerPayers = householdNames.length > 0 ? householdNames : payers;

  const filteredPolicies = useMemo(() => {
    let filtered = policies;

    if (selectedInsured && selectedInsured !== "all") {
      filtered = filtered.filter((p) =>
        p.insuredName?.toLowerCase().trim() === selectedInsured.toLowerCase().trim()
      );
    }

    if (selectedPayer && selectedPayer !== "all") {
      filtered = filtered.filter((p) => p.payerName === selectedPayer);
    }

    return filtered;
  }, [policies, selectedInsured, selectedPayer]);

  // Bucket the filtered set by real coverage type — Life and AD&D.
  const lifePolicies = useMemo(() => filteredPolicies.filter(isLifePolicy), [filteredPolicies]);
  const addPolicies = useMemo(() => filteredPolicies.filter(isADDPolicy), [filteredPolicies]);

  const getSectionTitle = () => {
    if (selectedInsured === "all") {
      return "All Family Policies";
    }
    return `${selectedInsured}'s Policies`;
  };

  const handleEditPolicy = (policy: Policy) => {
    setEditingPolicy(policy);
  };

  const toggleSelect = (policyId: string) => {
    setSelectedIds(prev => {
      const next = new Set(prev);
      if (next.has(policyId)) next.delete(policyId);
      else next.add(policyId);
      return next;
    });
  };

  const exitSelectMode = () => {
    setSelectMode(false);
    setSelectedIds(new Set());
  };

  const handleBulkDelete = async () => {
    setIsBulkDeleting(true);
    try {
      await removePolicies([...selectedIds]);
      exitSelectMode();
    } finally {
      setIsBulkDeleting(false);
      setShowBulkDeleteConfirm(false);
    }
  };

  return (
    <div className="min-h-screen overflow-x-hidden">
      <DashboardHeader
        onAddPolicy={() => { setAddAction(null); setIsAddPolicyOpen(true); }}
        onAddAction={(a) => { setAddAction(a); setIsAddPolicyOpen(true); }}
        onManualAdd={() => setIsManualAddOpen(true)}
        onManageHousehold={() => setShowHousehold(true)}
        onNotificationsClick={() => setShowNotifications(true)}
      />

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
        {/* Page Title */}
        <div className="mb-5">
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5">PORTFOLIO</div>
          <h1 className="font-display text-3xl sm:text-4xl font-bold tracking-tight mb-1">
            Everything on file.
          </h1>
          <p className="text-muted-foreground text-sm sm:text-base">
            Every policy, every carrier, every person — one place.
          </p>
        </div>

        {/* Actions — wrap on small screens so nothing spills off-screen */}
        <div className="flex flex-wrap items-center gap-2 mb-6">
          <Button variant="gold" className="flex-1 sm:flex-none min-w-[7rem]" onClick={() => setIsAddPolicyOpen(true)}>
            <Plus className="w-4 h-4 mr-2" />
            Add Policy
          </Button>
          {!selectMode && policies.length > 0 && (
            <Button
              variant="outline"
              className="flex-1 sm:flex-none"
              disabled={isExporting}
              onClick={async () => {
                setIsExporting(true);
                try {
                  await exportPortfolioPdf(policies, household.people);
                } catch {
                  toast({ title: "Export failed", description: "Couldn't generate the PDF. Please try again.", variant: "destructive" });
                } finally {
                  setIsExporting(false);
                }
              }}
            >
              {isExporting ? <Loader2 className="w-4 h-4 mr-2 animate-spin" /> : <FileDown className="w-4 h-4 mr-2" />}
              Export PDF
            </Button>
          )}
          {!selectMode && filteredPolicies.length > 0 && (
            <Button variant="outline" className="flex-1 sm:flex-none" onClick={() => setSelectMode(true)}>
              <CheckSquare className="w-4 h-4 mr-2" />
              Select
            </Button>
          )}
        </div>

        {/* Multi-select toolbar — wraps to two rows on narrow phones instead
            of letting the two button groups collide (was overlapping). */}
        {selectMode && (
          <div className="sticky top-[calc(env(safe-area-inset-top)+3.5rem)] z-30 flex flex-wrap items-center justify-between gap-x-3 gap-y-2 rounded-xl bg-card border border-primary/30 px-4 py-3 mb-4 shadow-lg">
            <div className="flex items-center gap-2 min-w-0">
              <span className="text-sm font-semibold whitespace-nowrap">
                {selectedIds.size} selected
              </span>
              <Button
                variant="ghost"
                size="sm"
                className="text-xs shrink-0 px-2"
                onClick={() =>
                  setSelectedIds(
                    selectedIds.size === filteredPolicies.length
                      ? new Set()
                      : new Set(filteredPolicies.map(p => p.id))
                  )
                }
              >
                {selectedIds.size === filteredPolicies.length ? "Clear" : "Select all"}
              </Button>
            </div>
            <div className="flex items-center gap-2 shrink-0 ml-auto">
              <Button
                variant="destructive"
                size="sm"
                className="shrink-0"
                disabled={selectedIds.size === 0 || isBulkDeleting}
                onClick={() => setShowBulkDeleteConfirm(true)}
              >
                <Trash2 className="w-4 h-4 mr-1.5" />
                Delete{selectedIds.size > 0 ? ` (${selectedIds.size})` : ""}
              </Button>
              <Button variant="ghost" size="sm" className="shrink-0 px-2" onClick={exitSelectMode} disabled={isBulkDeleting}>
                <X className="w-4 h-4" />
              </Button>
            </div>
          </div>
        )}

        {/* Network / load error banner */}
        {loadError && (
          <div className="flex items-center justify-between gap-3 rounded-xl bg-destructive/10 border border-destructive/20 px-4 py-3 mb-4">
            <div className="flex items-center gap-2">
              <AlertTriangle className="w-4 h-4 text-destructive shrink-0" />
              <p className="text-sm text-destructive">{loadError}</p>
            </div>
            <Button variant="ghost" size="sm" onClick={() => refetch()} className="text-destructive hover:text-destructive shrink-0">
              Retry
            </Button>
          </div>
        )}

        {/* Missing Info Alerts */}
        <MissingInfoAlert policies={policies} onEditPolicy={handleEditPolicy} />

        {/* Filters */}
        <div className="mb-6">
          <DashboardFilters
            insuredPersons={insuredPersons}
            selectedInsured={selectedInsured}
            onInsuredChange={setSelectedInsured}
            payers={payers}
            selectedPayer={selectedPayer}
            onPayerChange={setSelectedPayer}
          />
        </div>

        {/* Tabs for different policy types */}
        <Tabs value={activeTab} onValueChange={setActiveTab} className="w-full">
          <TabsList className="flex flex-wrap h-auto gap-2 mb-4 bg-muted/50 p-2">
            <TabsTrigger value="life" className="flex items-center gap-1.5 text-xs sm:text-sm px-3 py-2 whitespace-nowrap">
              <FileText className="w-4 h-4 shrink-0" />
              <span className="hidden sm:inline">Life Insurance</span>
              <span className="sm:hidden">Life</span>
              <span className="text-xs bg-background/50 px-1.5 py-0.5 rounded-full">
                {lifePolicies.length}
              </span>
            </TabsTrigger>
            <TabsTrigger value="add" className="flex items-center gap-1.5 text-xs sm:text-sm px-3 py-2 whitespace-nowrap">
              <Zap className="w-4 h-4 shrink-0" />
              <span>AD&amp;D</span>
              <span className="text-xs bg-background/50 px-1.5 py-0.5 rounded-full">
                {addPolicies.length}
              </span>
            </TabsTrigger>
          </TabsList>

          {/* Group-by toggle: person groupings + category groupings */}
          <div className="flex flex-wrap items-center gap-1.5 mb-5 text-sm">
            <Users className="w-4 h-4 text-muted-foreground" />
            <span className="text-muted-foreground mr-1">Group by</span>
            {([
              { value: "insured", label: "Insured" },
              { value: "owner", label: "Owner" },
              { value: "beneficiary", label: "Beneficiary" },
              { value: "source", label: "Personal / Work" },
              { value: "employer", label: "Employer" },
              { value: "tier", label: "Basic / Supplemental" },
            ] as { value: PolicyGroupBy; label: string }[]).map(({ value, label }) => (
              <Button
                key={value}
                variant={groupBy === value ? "secondary" : "ghost"}
                size="sm"
                className="h-8 px-3"
                onClick={() => setGroupBy(value)}
              >
                {label}
              </Button>
            ))}
          </div>

          {/* Life Insurance Tab */}
          <TabsContent value="life">
            <div>
              {isLoading ? (
                <div className="text-center py-12">
                  <p className="text-muted-foreground">Loading policies...</p>
                </div>
              ) : (
                <PolicyGroupedByInsured
                  canonicalNames={householdNames}
                  onOpenPolicy={(p) => navigate(`/policy/${p.id}`)}
                  policies={lifePolicies}
                  groupBy={groupBy}
                  onEditPolicy={handleEditPolicy}
                  onRemovePolicy={removePolicy}
                  selectMode={selectMode}
                  selectedIds={selectedIds}
                  onToggleSelect={toggleSelect}
                />
              )}

              {!isLoading && lifePolicies.length === 0 && (
                <div className="text-center py-12 glass-card">
                  <FileText className="w-12 h-12 mx-auto text-muted-foreground mb-4" />
                  <p className="text-muted-foreground mb-4">
                    No life insurance policies found with the current filters.
                  </p>
                  <Button variant="gold" onClick={() => setIsAddPolicyOpen(true)}>
                    Add Your First Policy
                  </Button>
                </div>
              )}
            </div>
          </TabsContent>

          {/* AD&D Tab */}
          <TabsContent value="add">
            <div>
              {!isLoading && addPolicies.length > 0 && (
                <div className="flex items-start gap-2.5 rounded-xl border border-warning/30 bg-warning/10 px-4 py-3 mb-4">
                  <AlertTriangle className="w-4 h-4 text-warning shrink-0 mt-0.5" />
                  <p className="text-sm text-muted-foreground">
                    <span className="text-foreground font-medium">AD&amp;D only pays out for accidental death</span> — not
                    illness, not natural causes, which is how most people die. It's not a substitute for life insurance,
                    even though it often rides alongside it on the same paystub line.
                  </p>
                </div>
              )}
              {!isLoading && (
                <PolicyGroupedByInsured
                  canonicalNames={householdNames}
                  onOpenPolicy={(p) => navigate(`/policy/${p.id}`)}
                  policies={addPolicies}
                  groupBy={groupBy}
                  onEditPolicy={handleEditPolicy}
                  onRemovePolicy={removePolicy}
                  selectMode={selectMode}
                  selectedIds={selectedIds}
                  onToggleSelect={toggleSelect}
                />
              )}
              {!isLoading && addPolicies.length === 0 && (
                <div className="text-center py-12 glass-card">
                  <Zap className="w-12 h-12 mx-auto text-muted-foreground mb-4" />
                  <p className="text-muted-foreground mb-2">
                    No AD&amp;D policies found with the current filters.
                  </p>
                  <p className="text-sm text-muted-foreground">
                    AD&amp;D pays only on accidental death and is often part of employer benefits.
                  </p>
                </div>
              )}
            </div>
          </TabsContent>

        </Tabs>
      </main>

      <NotificationsSheet
        open={showNotifications}
        onOpenChange={setShowNotifications}
        policies={policies}
        people={household.people}
      />

      <AddPolicyModal
        open={isAddPolicyOpen}
        initialAction={addAction}
        onOpenChange={(o) => { setIsAddPolicyOpen(o); if (!o) setAddAction(null); }}
        onPolicyAdded={addPolicy}
        existingPolicies={policies}
        onManualAdd={() => setIsManualAddOpen(true)}
        household={household.people}
        onHouseholdChange={(people) => saveHousehold(people, true)}
      />

      <ManualAddPolicyModal
        open={isManualAddOpen}
        onOpenChange={setIsManualAddOpen}
        onPolicyAdded={addPolicy}
        insuredPersons={pickerPeople}
        payers={pickerPayers}
        householdPeople={household.people}
      />

      <EditPolicyModal
        open={!!editingPolicy}
        onOpenChange={(open) => !open && setEditingPolicy(null)}
        policy={editingPolicy}
        onSave={updatePolicy}
        insuredPersons={pickerPeople}
        payers={pickerPayers}
        householdPeople={household.people}
      />

      <HouseholdModal
        open={showHousehold}
        mode="edit"
        initialPeople={household.people}
        onOpenChange={setShowHousehold}
        onSave={(people) => saveHousehold(people, true)}
      />

      <AlertDialog open={showBulkDeleteConfirm} onOpenChange={setShowBulkDeleteConfirm}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              Delete {selectedIds.size} {selectedIds.size === 1 ? "policy" : "policies"}?
            </AlertDialogTitle>
            <AlertDialogDescription>
              This permanently removes {selectedIds.size === 1 ? "this policy" : "these policies"} from your portfolio. This cannot be undone.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={isBulkDeleting}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
              onClick={(e) => { e.preventDefault(); handleBulkDelete(); }}
              disabled={isBulkDeleting}
            >
              {isBulkDeleting ? (
                <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Deleting...</>
              ) : (
                <>Yes, delete {selectedIds.size === 1 ? "it" : "them"}</>
              )}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
