import { useState, useEffect, useCallback } from "react";
import { auth, db } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import {
  collection,
  getDocs,
  getDocsFromCache,
  addDoc,
  updateDoc,
  deleteDoc,
  doc,
  query,
  orderBy,
  serverTimestamp,
} from "firebase/firestore";
import { Policy } from "@/lib/mockData";
import { singleOwner } from "@/lib/names";
import { useToast } from "@/hooks/use-toast";

const REQUIRED_FIELDS: (keyof Policy)[] = [
  "carrier", "type", "deathBenefit", "insuredName", "primaryBeneficiary",
];

function isValidValue(value: unknown): boolean {
  if (value === null || value === undefined) return false;
  if (typeof value === "string") {
    const t = value.trim().toLowerCase();
    if (t === "n/a") return true;
    return t.length > 0;
  }
  if (typeof value === "number") return !isNaN(value);
  return true;
}

export function getMissingFields(policy: Policy): string[] {
  const labels: Record<string, string> = {
    carrier: "Carrier", type: "Policy Type", deathBenefit: "Death Benefit",
    insuredName: "Insured Name", primaryBeneficiary: "Primary Beneficiary",
  };
  // Disability (LTD/STD) has no death benefit or beneficiary — don't nag for them.
  const isDisability = /\bltd\b|\bstd\b|disability/i.test(String(policy.type || ""));
  const required = isDisability
    ? REQUIRED_FIELDS.filter(f => f !== "deathBenefit" && f !== "primaryBeneficiary")
    : REQUIRED_FIELDS;
  return required.filter(f => !isValidValue(policy[f])).map(f => labels[f] || f);
}

function policiesRef(userId: string) {
  return collection(db, "users", userId, "policies");
}

function toPolicy(id: string, d: Record<string, any>): Policy {
  return {
    id,
    carrier: d.carrier,
    policyNumber: d.policyNumber,
    type: d.type || "Term",
    source: d.source || "Personal",
    employerName: d.employerName,
    employerCoverageType: d.employerCoverageType,
    issueDate: d.issueDate,
    expirationDate: d.expirationDate,
    deathBenefit: d.deathBenefit || d.naturalDeathBenefit || d.accidentalDeathBenefit || 0,
    naturalDeathBenefit: d.naturalDeathBenefit,
    accidentalDeathBenefit: d.accidentalDeathBenefit,
    cashValue: d.cashValue,
    loanBalance: d.loanBalance || 0,
    netDeathBenefit: d.netDeathBenefit,
    monthlyPremium: d.monthlyPremium || 0,
    weeklyPremium: d.weeklyPremium,
    annualPremium: d.annualPremium,
    status: d.status || "Active",
    beneficiaries: d.beneficiaries,
    primaryBeneficiary: d.primaryBeneficiary,
    secondaryBeneficiary: d.secondaryBeneficiary,
    riders: d.riders,
    insuredName: d.insuredName || "Self",
    payerName: singleOwner(d.payerName),
    isAccidentalOnly: d.isAccidentalOnly || false,
    isEmployerPaid: d.isEmployerPaid || false,
    premiumPaidBy: d.premiumPaidBy,
    notes: d.notes,
    analysis: d.analysis,
    documents: Array.isArray(d.documents) ? d.documents : [],
  };
}

// Disability (LTD/STD) is out of scope for the app — hide any legacy records.
function notDisability(p: Policy): boolean {
  return !/\bltd\b|\bstd\b|disability/i.test(String(p.type || ""));
}

// In-session cache: pages render the last-known list instantly on navigation
// while a background refresh runs (stale-while-revalidate).
const policiesCache = new Map<string, Policy[]>();

export function usePolicies() {
  const [policies, setPolicies] = useState<Policy[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [userId, setUserId] = useState<string | null>(null);
  const { toast } = useToast();

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (user) => {
      setIsAuthenticated(!!user);
      setUserId(user?.uid ?? null);
    });
    return unsub;
  }, []);

  const fetchPolicies = useCallback(async () => {
    if (!userId) return;
    const hasWarmCache = policiesCache.has(userId);
    // Only show the loading state when we have nothing to render yet.
    if (!hasWarmCache) setIsLoading(true);
    setLoadError(null);

    const apply = (list: Policy[]) => {
      policiesCache.set(userId, list);
      setPolicies(list);
    };

    // Fast path: Firestore's persistent disk cache renders instantly on app
    // relaunch while the server fetch below refreshes in the background.
    if (!hasWarmCache) {
      try {
        const cached = await getDocsFromCache(query(policiesRef(userId), orderBy("createdAt", "desc")));
        if (!cached.empty) {
          apply(cached.docs.map(d => toPolicy(d.id, d.data())).filter(notDisability));
          setIsLoading(false);
        }
      } catch { /* nothing cached yet — wait for the server */ }
    }

    try {
      const q = query(policiesRef(userId), orderBy("createdAt", "desc"));
      const snap = await getDocs(q);
      apply(snap.docs.map(d => toPolicy(d.id, d.data())).filter(notDisability));
    } catch {
      // createdAt index may not exist yet — fallback without ordering
      try {
        const snap = await getDocs(policiesRef(userId));
        apply(snap.docs.map(d => toPolicy(d.id, d.data())).filter(notDisability));
      } catch (err: any) {
        console.error("Error fetching policies:", err);
        const msg = navigator.onLine
          ? "Unable to load policies. Please try again."
          : "You appear to be offline. Connect to the internet and try again.";
        // Keep showing cached data if we have it — only surface the error banner otherwise.
        if (!policiesCache.get(userId)?.length) setLoadError(msg);
      }
    } finally {
      setIsLoading(false);
    }
  }, [userId]);

  useEffect(() => {
    if (userId) {
      // Render the in-session cache immediately, then refresh in the background.
      const cached = policiesCache.get(userId);
      if (cached) { setPolicies(cached); setIsLoading(false); }
      fetchPolicies();
    } else { setPolicies([]); setIsLoading(false); }
  }, [userId, fetchPolicies]);

  // State + in-session cache updated together so navigation never shows stale lists.
  const mutate = (updater: (prev: Policy[]) => Policy[]) => {
    setPolicies(prev => {
      const next = updater(prev);
      if (userId) policiesCache.set(userId, next);
      return next;
    });
  };

  const addPolicy = async (newPolicy: Partial<Policy>) => {
    const policy: Policy = {
      id: String(Date.now()),
      carrier: newPolicy.carrier || "Unknown Carrier",
      policyNumber: newPolicy.policyNumber,
      type: newPolicy.type || "Term",
      source: newPolicy.source || "Personal",
      employerName: newPolicy.employerName,
      issueDate: newPolicy.issueDate,
      expirationDate: newPolicy.expirationDate,
      deathBenefit: newPolicy.deathBenefit || 0,
      naturalDeathBenefit: newPolicy.naturalDeathBenefit,
      accidentalDeathBenefit: newPolicy.accidentalDeathBenefit,
      cashValue: newPolicy.cashValue,
      loanBalance: newPolicy.loanBalance,
      netDeathBenefit: newPolicy.netDeathBenefit,
      monthlyPremium: newPolicy.monthlyPremium || 0,
      weeklyPremium: newPolicy.weeklyPremium,
      annualPremium: newPolicy.annualPremium,
      status: "Active",
      beneficiaries: newPolicy.beneficiaries,
      primaryBeneficiary: newPolicy.primaryBeneficiary,
      secondaryBeneficiary: newPolicy.secondaryBeneficiary,
      riders: newPolicy.riders,
      insuredName: newPolicy.insuredName || "Self",
      payerName: newPolicy.payerName,
      // Coverage classification — persist these so the paid-by tag, tier, and
      // AD&D flag survive a reload instead of falling back to heuristics.
      employerCoverageType: newPolicy.employerCoverageType,
      isEmployerPaid: newPolicy.isEmployerPaid,
      isAccidentalOnly: newPolicy.isAccidentalOnly,
      premiumPaidBy: newPolicy.premiumPaidBy,
      notes: newPolicy.notes,
      analysis: newPolicy.analysis,
      documents: newPolicy.documents,
    };

    if (userId) {
      try {
        const { id: _id, ...policyData } = policy;
        const cleanData = Object.fromEntries(
          Object.entries(policyData).filter(([, v]) => v !== undefined)
        );
        const docRef = await addDoc(policiesRef(userId), {
          ...cleanData,
          createdAt: serverTimestamp(),
        });
        policy.id = docRef.id;
      } catch (err) {
        console.error("Error saving policy:", err);
        toast({ title: "Error", description: "Failed to save policy.", variant: "destructive" });
      }
    }

    mutate(prev => [policy, ...prev]);
    toast({ title: "Policy Added", description: `${policy.carrier} has been added to your portfolio.` });
    return policy;
  };

  const updatePolicy = async (policyId: string, updates: Partial<Policy>) => {
    mutate(prev => prev.map(p => p.id === policyId ? { ...p, ...updates } : p));

    if (userId) {
      try {
        const { id: _id, documents: _docs, ...data } = updates as any;
        // Firestore rejects undefined values — strip them before writing.
        const cleanData = Object.fromEntries(
          Object.entries(data).filter(([, v]) => v !== undefined)
        );
        await updateDoc(doc(db, "users", userId, "policies", policyId), cleanData);
        toast({ title: "Policy Updated", description: "Your changes have been saved." });
      } catch (err) {
        console.error("Error updating policy:", err);
        toast({ title: "Error", description: "Failed to update policy.", variant: "destructive" });
      }
    }
  };

  const removePolicy = async (policyId: string) => {
    const policy = policies.find(p => p.id === policyId);

    if (userId) {
      try {
        await deleteDoc(doc(db, "users", userId, "policies", policyId));
      } catch (err) {
        console.error("Error deleting policy:", err);
        toast({ title: "Error", description: "Failed to delete policy.", variant: "destructive" });
        return;
      }
    }

    mutate(prev => prev.filter(p => p.id !== policyId));
    toast({ title: "Policy Removed", description: `${policy?.carrier || "Policy"} has been removed.` });
  };

  // Bulk delete — one confirmation, one toast, instead of removing policies one by one.
  const removePolicies = async (policyIds: string[]) => {
    if (policyIds.length === 0) return;

    if (userId) {
      try {
        await Promise.all(policyIds.map(id => deleteDoc(doc(db, "users", userId, "policies", id))));
      } catch (err) {
        console.error("Error bulk-deleting policies:", err);
        toast({ title: "Error", description: "Some policies couldn't be deleted. Refreshing list.", variant: "destructive" });
        fetchPolicies(); // resync — some deletes may have succeeded before the failure
        return;
      }
    }

    const idSet = new Set(policyIds);
    mutate(prev => prev.filter(p => !idSet.has(p.id)));
    toast({
      title: "Policies Removed",
      description: `Deleted ${policyIds.length} ${policyIds.length === 1 ? "policy" : "policies"}.`,
    });
  };

  return { policies, isLoading, loadError, isAuthenticated, addPolicy, updatePolicy, removePolicy, removePolicies, refetch: fetchPolicies };
}
