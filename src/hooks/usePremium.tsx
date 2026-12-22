import { useState, useEffect, useCallback } from "react";
import { auth, db } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import {
  configureRevenueCat,
  hasPremiumEntitlement,
  purchaseYearly,
  restorePurchases,
  getYearlyPriceString,
  iapAvailable,
} from "@/lib/revenuecat";

// Premium (Health Score, Insights, unlimited docs, household members) is
// unlocked by the $4.99/yr App Store subscription. Lifetime entitlements
// (users/{uid}/profile/entitlements { lifetime: true }) are still honored —
// they're granted server-side/console-only; the app never writes them.

// LAUNCH MODE: every feature is free while RevenueCat/paywall messaging is
// being revisited. All subscription plumbing below is untouched — flip this
// back to false to re-enable gating with zero other changes.
const FREE_LAUNCH = true;

interface Entitlements {
  lifetime?: boolean;
}

const entitlementsCache = new Map<string, Entitlements>();
// Store entitlement is cached per session so page navigation doesn't re-hit the SDK.
let storeEntitlementCache: boolean | null = null;

function entitlementsRef(userId: string) {
  return doc(db, "users", userId, "profile", "entitlements");
}

export function usePremium() {
  const [userId, setUserId] = useState<string | null>(null);
  const [entitlements, setEntitlements] = useState<Entitlements>({});
  const [hasSubscription, setHasSubscription] = useState(storeEntitlementCache ?? false);
  const [priceString, setPriceString] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (user) => {
      setUserId(user?.uid ?? null);
      if (!user) setIsLoading(false);
    });
    return unsub;
  }, []);

  // Firestore lifetime entitlement (granted via console only)
  useEffect(() => {
    if (!userId) return;
    const cached = entitlementsCache.get(userId);
    if (cached) {
      setEntitlements(cached);
      setIsLoading(false);
      return;
    }
    (async () => {
      try {
        const snap = await getDoc(entitlementsRef(userId));
        const next: Entitlements = snap.exists() ? (snap.data() as Entitlements) : {};
        entitlementsCache.set(userId, next);
        setEntitlements(next);
      } catch (err) {
        console.error("Error loading entitlements:", err);
      } finally {
        setIsLoading(false);
      }
    })();
  }, [userId]);

  // App Store subscription entitlement (native only)
  useEffect(() => {
    if (!userId || !iapAvailable()) return;
    (async () => {
      try {
        await configureRevenueCat(userId);
        const active = await hasPremiumEntitlement();
        storeEntitlementCache = active;
        setHasSubscription(active);
        setPriceString(await getYearlyPriceString());
      } catch (err) {
        console.error("RevenueCat init failed:", err);
      }
    })();
  }, [userId]);

  const isLifetime = !!entitlements.lifetime;
  const unlocked = FREE_LAUNCH || isLifetime || hasSubscription;

  /** Launch the App Store purchase flow. True = premium now active. */
  const subscribe = useCallback(async (): Promise<boolean> => {
    const ok = await purchaseYearly();
    if (ok) {
      storeEntitlementCache = true;
      setHasSubscription(true);
    }
    return ok;
  }, []);

  /** Restore purchases (Apple requires this to be offered). */
  const restore = useCallback(async (): Promise<boolean> => {
    const ok = await restorePurchases();
    if (ok) {
      storeEntitlementCache = true;
      setHasSubscription(true);
    }
    return ok;
  }, []);

  return {
    unlocked,
    isLifetime,
    hasSubscription,
    subscribe,
    restore,
    priceString,
    canPurchase: iapAvailable(),
    isLoading,
  };
}
