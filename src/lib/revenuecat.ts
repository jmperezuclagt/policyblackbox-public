import { Capacitor } from "@capacitor/core";
import { Purchases, LOG_LEVEL } from "@revenuecat/purchases-capacitor";

// RevenueCat entitlement that gates Health Score, Insights, unlimited
// documents, and household members. Attached to the $4.99/yr subscription
// product in the RevenueCat dashboard.
export const ENTITLEMENT_ID = "premium";

// Public SDK key (safe to ship in the bundle — it can only be used to make
// purchases, never to grant them). Set in .env once the RevenueCat app exists.
const IOS_API_KEY = import.meta.env.VITE_REVENUECAT_IOS_KEY as string | undefined;

let configurePromise: Promise<void> | null = null;

/** True when IAP is available: native platform + SDK key present. */
export function iapAvailable(): boolean {
  return Capacitor.isNativePlatform() && !!IOS_API_KEY;
}

/** Configure the SDK once. Pass the Firebase uid so purchases follow the account.
 * Concurrent callers share one in-flight configure to avoid double-configuring. */
export async function configureRevenueCat(appUserID?: string): Promise<void> {
  if (!iapAvailable()) return;
  if (!configurePromise) {
    configurePromise = (async () => {
      await Purchases.setLogLevel({ level: LOG_LEVEL.WARN });
      await Purchases.configure({ apiKey: IOS_API_KEY!, appUserID });
    })();
  }
  return configurePromise;
}

/** Whether the store says this user has the premium entitlement. */
export async function hasPremiumEntitlement(): Promise<boolean> {
  if (!iapAvailable()) return false;
  try {
    await configureRevenueCat();
    const { customerInfo } = await Purchases.getCustomerInfo();
    return ENTITLEMENT_ID in customerInfo.entitlements.active;
  } catch (err) {
    console.error("RevenueCat entitlement check failed:", err);
    return false;
  }
}

/** Localized price of the yearly package, e.g. "$4.99" — null until offerings load. */
export async function getYearlyPriceString(): Promise<string | null> {
  if (!iapAvailable()) return null;
  try {
    await configureRevenueCat();
    const { current } = await Purchases.getOfferings();
    const pkg = current?.annual ?? current?.availablePackages[0];
    return pkg?.product.priceString ?? null;
  } catch {
    return null;
  }
}

/**
 * Launch the App Store purchase flow for the yearly subscription.
 * Returns true when the entitlement is active afterwards.
 * A user cancel resolves false without throwing.
 */
export async function purchaseYearly(): Promise<boolean> {
  if (!iapAvailable()) return false;
  await configureRevenueCat();
  const { current } = await Purchases.getOfferings();
  const pkg = current?.annual ?? current?.availablePackages[0];
  if (!pkg) throw new Error("No subscription product is configured yet.");
  try {
    const { customerInfo } = await Purchases.purchasePackage({ aPackage: pkg });
    return ENTITLEMENT_ID in customerInfo.entitlements.active;
  } catch (err: any) {
    if (err?.userCancelled) return false;
    throw err;
  }
}

/** Restore prior purchases (required by Apple). True if premium came back. */
export async function restorePurchases(): Promise<boolean> {
  if (!iapAvailable()) return false;
  await configureRevenueCat();
  const { customerInfo } = await Purchases.restorePurchases();
  return ENTITLEMENT_ID in customerInfo.entitlements.active;
}
