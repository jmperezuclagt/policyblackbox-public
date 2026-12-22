import { Capacitor } from "@capacitor/core";
import { InAppReview } from "@capacitor-community/in-app-review";
import { getUserItem, setUserItem } from "@/lib/userStorage";

const ASKED_KEY = "pbb_review_requested";

/**
 * Ask for an App Store rating at a moment of value (first policy saved,
 * first bank connected). Fires at most once per install; iOS itself also
 * rate-limits the dialog, so calling is always safe.
 */
export async function maybeRequestReview(): Promise<void> {
  if (!Capacitor.isNativePlatform()) return;
  if (getUserItem(ASKED_KEY)) return;
  setUserItem(ASKED_KEY, new Date().toISOString());
  try {
    await InAppReview.requestReview();
  } catch {
    // Review controller unavailable (e.g. simulator) — never surface this.
  }
}
