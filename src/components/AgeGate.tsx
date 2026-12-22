import { useState, useEffect } from "react";
import { auth, db } from "@/lib/firebase";
import { onAuthStateChanged, signOut, User } from "firebase/auth";
import { doc, getDoc, setDoc, serverTimestamp } from "firebase/firestore";
import { ShieldAlert } from "lucide-react";
import { Logo } from "@/components/Logo";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Input } from "@/components/ui/input";

// Every new account must attest they're 18+ before using the app. Under-18
// accounts are signed out.
const MIN_AGE = 18;

// localStorage key so a verified user never sees the gate again — no Firestore
// read on the hot path (that read was what froze the screen on signup).
const cacheKey = (uid: string) => `pbb_age_ok_${uid}`;

function ageVerificationRef(userId: string) {
  return doc(db, "users", userId, "profile", "ageVerification");
}

// Fired whenever the gate clears, so deferred UI can proceed immediately.
export const AGE_VERIFIED_EVENT = "pbb-age-verified";

/**
 * True once the signed-in user has cleared the age gate (or nobody is signed
 * in). Pages that AUTO-OPEN a Radix Dialog on mount (dashboard onboarding,
 * household setup) must wait for this: an open Dialog sets
 * pointer-events:none on <body> and traps focus, which left the age-gate
 * form visible but frozen for every fresh email/password signup — new uid
 * means the gate and the setup dialog fired at the same time.
 */
export function useAgeVerified(): boolean {
  const [ok, setOk] = useState(() => {
    const u = auth.currentUser;
    if (!u) return true;
    try { return !!localStorage.getItem(cacheKey(u.uid)); } catch { return true; }
  });
  useEffect(() => {
    const compute = () => {
      const u = auth.currentUser;
      if (!u) { setOk(true); return; }
      try { setOk(!!localStorage.getItem(cacheKey(u.uid))); } catch { setOk(true); }
    };
    const unsub = onAuthStateChanged(auth, compute);
    window.addEventListener(AGE_VERIFIED_EVENT, compute);
    return () => { unsub(); window.removeEventListener(AGE_VERIFIED_EVENT, compute); };
  }, []);
  return ok;
}

function yearsBetween(birthDate: Date): number {
  const now = new Date();
  let age = now.getFullYear() - birthDate.getFullYear();
  const m = now.getMonth() - birthDate.getMonth();
  if (m < 0 || (m === 0 && now.getDate() < birthDate.getDate())) age--;
  return age;
}

export function AgeGate() {
  const [user, setUser] = useState<User | null>(null);
  const [needsVerification, setNeedsVerification] = useState(false);
  const [dob, setDob] = useState(""); // native date input value, "YYYY-MM-DD"
  const [saving, setSaving] = useState(false);
  const [blocked, setBlocked] = useState(false);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (u) => {
      setUser(u);
      if (!u) { setNeedsVerification(false); return; }

      // Instant path: if this device already knows they're verified, never gate.
      let cached = false;
      try { cached = !!localStorage.getItem(cacheKey(u.uid)); } catch { /* storage blocked */ }
      if (cached) {
        setNeedsVerification(false);
        return;
      }

      // Show the form immediately — do NOT block on Firestore (that caused the
      // freeze). Check the server in the background in case they verified on
      // another device; a hung read must never keep the form from appearing, so
      // it's fully fire-and-forget with no await anywhere on this path.
      setNeedsVerification(true);
      getDoc(ageVerificationRef(u.uid))
        .then((snap) => {
          if (snap.exists() && (snap.data() as { verified?: boolean }).verified) {
            try { localStorage.setItem(cacheKey(u.uid), "1"); } catch { /* ignore */ }
            setNeedsVerification(false);
            window.dispatchEvent(new Event(AGE_VERIFIED_EVENT));
          }
        })
        .catch(() => { /* offline / slow — the form stays, which is fine */ });
    });
    return unsub;
  }, []);

  // Parse the native date input (guaranteed YYYY-MM-DD when set).
  const birthDate = dob ? new Date(`${dob}T00:00:00`) : null;
  const dobValid = !!birthDate && !isNaN(birthDate.getTime());
  const todayStr = new Date().toISOString().slice(0, 10);

  const handleConfirm = () => {
    if (!user || !birthDate || isNaN(birthDate.getTime())) return;

    if (yearsBetween(birthDate) < MIN_AGE) {
      setBlocked(true);
      signOut(auth).catch(() => {});
      return;
    }

    // Let them in immediately; persist in the background (never awaited, so the
    // UI can't hang on a slow write).
    setSaving(true);
    try { localStorage.setItem(cacheKey(user.uid), "1"); } catch { /* ignore */ }
    setDoc(ageVerificationRef(user.uid), { verified: true, verifiedAt: serverTimestamp() }, { merge: true })
      .catch(() => {});
    setNeedsVerification(false);
    setSaving(false);
    window.dispatchEvent(new Event(AGE_VERIFIED_EVENT));
  };

  // pointer-events-auto is load-bearing on both overlays: a Radix Dialog open
  // underneath (Dashboard auto-opens household setup for brand-new accounts)
  // sets pointer-events:none on <body>, which this plain fixed div inherits —
  // leaving the form visible but completely inert. Fresh email/password
  // signups always hit that overlap (new uid → age gate + setup dialog at
  // once), which froze the date-of-birth screen.
  if (blocked) {
    return (
      <div className="fixed inset-0 z-[100] pointer-events-auto bg-background flex items-center justify-center px-6">
        <div className="glass-card rounded-2xl p-8 max-w-sm w-full text-center space-y-4">
          <div className="w-14 h-14 mx-auto rounded-full bg-destructive/10 flex items-center justify-center">
            <ShieldAlert className="w-6 h-6 text-destructive" />
          </div>
          <h1 className="font-display font-bold text-xl">Policy Blackbox is 18+</h1>
          <p className="text-sm text-muted-foreground">
            You must be at least 18 years old to use Policy Blackbox. Your session has been signed out.
          </p>
          <Button
            variant="outline"
            className="w-full"
            onClick={() => { setBlocked(false); setDob(""); }}
          >
            Back to sign in
          </Button>
        </div>
      </div>
    );
  }

  if (!user || !needsVerification) return null;

  return (
    <div className="fixed inset-0 z-[100] pointer-events-auto bg-background flex items-center justify-center px-6">
      <div className="glass-card rounded-2xl p-8 max-w-sm w-full text-center space-y-5">
        <Logo className="h-10 w-10 mx-auto" />
        <div>
          <h1 className="font-display font-bold text-xl mb-1.5">Confirm your age</h1>
          <p className="text-sm text-muted-foreground">
            Policy Blackbox manages financial information and requires users to be at least {MIN_AGE} years old.
          </p>
        </div>
        <div className="space-y-1.5 text-left">
          <Label className="text-xs" htmlFor="dob">Date of birth</Label>
          <Input
            id="dob"
            type="date"
            value={dob}
            max={todayStr}
            min="1900-01-01"
            onChange={(e) => setDob(e.target.value)}
            aria-label="Date of birth"
            className="w-full [color-scheme:dark]"
          />
        </div>
        <Button variant="gold" className="w-full" disabled={!dobValid || saving} onClick={handleConfirm}>
          Continue
        </Button>
        <p className="text-[11px] text-muted-foreground/60">
          We only store that you confirmed you're {MIN_AGE}+, not your birth date.
        </p>
      </div>
    </div>
  );
}
