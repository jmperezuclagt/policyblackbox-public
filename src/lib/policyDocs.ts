import { ref, getBlob, getDownloadURL } from "firebase/storage";
import { Capacitor } from "@capacitor/core";
import { Browser } from "@capacitor/browser";
import { storage } from "@/lib/firebase";
import type { PolicyDocument } from "@/lib/mockData";

/**
 * Open a stored policy document securely. Access is always gated by Firebase
 * Storage rules (owner-only): we never persist a public URL.
 *
 * - Web: pull the bytes through the authenticated SDK (`getBlob`) so no shareable
 *   token is ever created. If the bucket lacks CORS for that, fall back to a
 *   freshly-minted, rule-gated download URL (still never stored).
 * - Native: open a freshly-minted download URL in the in-app browser.
 * - Legacy docs with only an old stored `url` still open via that URL.
 */
export async function openPolicyDocument(doc: PolicyDocument): Promise<void> {
  const path = doc.path;

  if (Capacitor.isNativePlatform()) {
    const url = path ? await getDownloadURL(ref(storage, path)) : doc.url;
    if (!url) throw new Error("Document unavailable");
    await Browser.open({ url });
    return;
  }

  // Web — prefer a true authenticated fetch (no token minted at all).
  if (path) {
    try {
      const blob = await getBlob(ref(storage, path));
      const objectUrl = URL.createObjectURL(blob);
      window.open(objectUrl, "_blank", "noopener");
      setTimeout(() => URL.revokeObjectURL(objectUrl), 60_000);
      return;
    } catch {
      // getBlob needs bucket CORS for the web origin; if unset, fall through to
      // an on-demand URL (rule-gated, not persisted).
      try {
        const url = await getDownloadURL(ref(storage, path));
        window.open(url, "_blank", "noopener");
        return;
      } catch { /* fall through to legacy url */ }
    }
  }

  if (doc.url) {
    window.open(doc.url, "_blank", "noopener");
    return;
  }
  throw new Error("Document unavailable");
}
