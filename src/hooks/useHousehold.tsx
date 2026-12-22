import { useState, useEffect, useCallback } from "react";
import { auth, db } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import { doc, getDoc, setDoc, serverTimestamp } from "firebase/firestore";

export type Relation = "self" | "spouse" | "child" | "other";

export interface HouseholdPerson {
  id: string;
  name: string;            // canonical "First M. Last"
  nicknames?: string;      // comma-separated, e.g. "Matt"
  employer?: string;       // e.g. "Acme Corp" — used to infer the group carrier
  title?: string;          // job title — hints at plan tier/earnings definition (exec plans, base+bonus)
  salary?: string;         // ANNUAL BASE salary — anchors coverage multiples (1x–5x pay).
                           // Stays canonical even for hourly workers (annualized on entry).
  payType?: "salary" | "hourly"; // how pay was entered; downstream code always reads `salary`
  hourlyRate?: string;     // e.g. "28.50" — kept so the form can be edited later
  hoursPerWeek?: string;   // defaults to 40 when blank
  bonusPct?: string;       // optional target bonus as % of base — some plans cover base+bonus
  age?: string;            // helps analyze term lengths and coverage adequacy
  relation: Relation;
  // Structured signup-wizard answers — let the FIRST estimate be computed
  // deterministically (see src/lib/deterministicEstimate.ts) instead of
  // requiring a web-search pass just to render something. All optional so
  // older/edited-via-Settings people without them still work everywhere else.
  isGovernment?: boolean;
  isFullTime?: boolean;
  isUnion?: boolean;
  jobLevel?: "staff" | "manager" | "director";
  workState?: string;      // 2-letter state — OPTIONAL, only a tiebreaker for
                           // employer matching (never a filter; remote workers
                           // often differ from HQ state), see resolve_employer_*.
  employerTier?: string;   // classification_label chosen when the employer has a
                           // tiered plan (e.g. CSU "Faculty / Staff" vs "MPP") —
                           // picks the right benefit row, see resolve_employer_tiers.
}

/**
 * Annualize an hourly wage: rate × hours/week × 52, rounded. `salary` stays the
 * single source of truth everywhere (AI context, coverage math) — hourly entry
 * just computes it. Returns null when the rate isn't a usable number.
 */
export function annualFromHourly(hourlyRate: string, hoursPerWeek?: string): number | null {
  const rate = parseFloat((hourlyRate || "").replace(/[^0-9.]/g, ""));
  if (!isFinite(rate) || rate <= 0) return null;
  const hrs = parseFloat((hoursPerWeek || "").replace(/[^0-9.]/g, ""));
  const weekly = isFinite(hrs) && hrs > 0 ? hrs : 40;
  return Math.round(rate * weekly * 52);
}

export interface Household {
  people: HouseholdPerson[];
  completed?: boolean;     // true once the user has finished first-login setup
}

const EMPTY: Household = { people: [], completed: false };

// In-session cache — pages render the household instantly on navigation.
const householdCache = new Map<string, Household>();

function householdRef(userId: string) {
  return doc(db, "users", userId, "profile", "household");
}

export function newPerson(relation: Relation = "other"): HouseholdPerson {
  return { id: String(Date.now()) + Math.random().toString(36).slice(2, 7), name: "", relation };
}

export function useHousehold() {
  const [household, setHousehold] = useState<Household>(EMPTY);
  const [isLoading, setIsLoading] = useState(true);
  const [userId, setUserId] = useState<string | null>(null);
  // Stay "loading" until Firebase has actually resolved the auth state once —
  // otherwise the first render reports {loading:false, completed:false} and the
  // setup modal flashes open for users who already completed it.
  const [authResolved, setAuthResolved] = useState(false);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (user) => {
      setUserId(user?.uid ?? null);
      setAuthResolved(true);
    });
    return unsub;
  }, []);

  const fetchHousehold = useCallback(async () => {
    if (!userId) return;
    if (!householdCache.has(userId)) setIsLoading(true);
    try {
      const snap = await getDoc(householdRef(userId));
      const next: Household = snap.exists()
        ? { people: Array.isArray((snap.data() as Household).people) ? (snap.data() as Household).people : [], completed: !!(snap.data() as Household).completed }
        : EMPTY;
      householdCache.set(userId, next);
      setHousehold(next);
    } catch (err) {
      console.error("Error loading household:", err);
      if (!householdCache.has(userId)) setHousehold(EMPTY);
    } finally {
      setIsLoading(false);
    }
  }, [userId]);

  useEffect(() => {
    if (!authResolved) return;
    if (userId) {
      const cached = householdCache.get(userId);
      if (cached) { setHousehold(cached); setIsLoading(false); }
      fetchHousehold();
    } else { setHousehold(EMPTY); setIsLoading(false); }
  }, [authResolved, userId, fetchHousehold]);

  const saveHousehold = useCallback(async (people: HouseholdPerson[], completed = true) => {
    const cleaned = people
      .map(p => {
        // Strip undefined values — Firestore rejects them (defensive; the main
        // db init also sets ignoreUndefinedProperties).
        const person = { ...p, name: p.name.trim() } as HouseholdPerson;
        (Object.keys(person) as (keyof HouseholdPerson)[]).forEach(
          k => person[k] === undefined && delete person[k],
        );
        return person;
      })
      .filter(p => p.name.length > 0);
    const next: Household = { people: cleaned, completed };
    setHousehold(next);
    if (userId) householdCache.set(userId, next);
    if (userId) {
      try {
        await setDoc(householdRef(userId), { ...next, updatedAt: serverTimestamp() }, { merge: true });
      } catch (err) {
        console.error("Error saving household:", err);
        throw err;
      }
    }
  }, [userId]);

  return { household, isLoading, saveHousehold, refetch: fetchHousehold };
}
