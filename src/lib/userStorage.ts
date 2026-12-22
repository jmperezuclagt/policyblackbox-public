import { auth } from "@/lib/firebase";

// Per-user localStorage. localStorage is shared by every account that signs in
// on a device, so anything account-specific (bank connections, premium links,
// notification state) MUST be namespaced by uid — otherwise the next account
// on the same device sees the previous account's data.
function scopedKey(base: string, uid: string | null): string {
  return `${base}::${uid ?? "anon"}`;
}

export function getUserItem(base: string): string | null {
  return localStorage.getItem(scopedKey(base, auth.currentUser?.uid ?? null));
}

export function setUserItem(base: string, value: string): void {
  localStorage.setItem(scopedKey(base, auth.currentUser?.uid ?? null), value);
}

export function removeUserItem(base: string): void {
  localStorage.removeItem(scopedKey(base, auth.currentUser?.uid ?? null));
}

// One-time migration + safety sweep: delete any legacy un-namespaced keys that
// leaked across accounts before scoping existed.
export function purgeLegacyKeys(bases: string[]): void {
  for (const base of bases) localStorage.removeItem(base);
}
