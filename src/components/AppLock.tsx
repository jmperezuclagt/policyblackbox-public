import { useCallback, useEffect, useRef, useState } from "react";
import { Capacitor } from "@capacitor/core";
import { BiometricAuth } from "@aparajita/capacitor-biometric-auth";
import { onAuthStateChanged, type User } from "firebase/auth";
import { ScanFace } from "lucide-react";
import { auth } from "@/lib/firebase";
import { Logo } from "@/components/Logo";
import { Button } from "@/components/ui/button";

const isNative = Capacitor.isNativePlatform();

/**
 * Biometric sign-in gate (native only). When the app LAUNCHES with a restored
 * signed-in session, Face ID / Touch ID / passcode confirms it's really the
 * account owner — once. It does not re-lock on app switches, and a user who
 * just signed in manually isn't asked again.
 */
export function AppLock() {
  const [user, setUser] = useState<User | null>(auth.currentUser);
  const [available, setAvailable] = useState(false);
  const [locked, setLocked] = useState(false);
  const authenticating = useRef(false);
  // First auth emission after launch tells us whether a session was restored.
  const initialAuth = useRef<{ resolved: boolean; hadUser: boolean }>({ resolved: false, hadUser: false });
  const lockedOnce = useRef(false);

  useEffect(() => onAuthStateChanged(auth, (u) => {
    if (!initialAuth.current.resolved) {
      initialAuth.current = { resolved: true, hadUser: !!u };
    }
    setUser(u);
  }), []);

  useEffect(() => {
    if (!isNative) return;
    BiometricAuth.checkBiometry()
      .then(r => setAvailable(r.isAvailable))
      .catch(() => setAvailable(false));
  }, []);

  const unlock = useCallback(async () => {
    if (authenticating.current) return;
    authenticating.current = true;
    try {
      await BiometricAuth.authenticate({
        reason: "Unlock Policy Blackbox",
        allowDeviceCredential: true,
        iosFallbackTitle: "Use Passcode",
        cancelTitle: "Cancel",
      });
      setLocked(false);
    } catch {
      // User cancelled or failed — stay locked; button allows retry.
    } finally {
      authenticating.current = false;
    }
  }, []);

  // Lock exactly once: at launch, and only when a signed-in session was
  // restored from disk. Fresh manual sign-ins and app switches don't re-lock.
  useEffect(() => {
    if (!isNative || !available || lockedOnce.current) return;
    if (initialAuth.current.resolved && initialAuth.current.hadUser && user) {
      lockedOnce.current = true;
      setLocked(true);
    }
  }, [available, user]);

  // Prompt as soon as we lock.
  useEffect(() => {
    if (locked) unlock();
  }, [locked, unlock]);

  if (!locked || !user) return null;

  return (
    <div className="fixed inset-0 z-[200] bg-background flex flex-col items-center justify-center gap-8 px-8">
      <div className="flex flex-col items-center gap-3">
        <Logo className="h-14 w-14 text-primary" />
        <p className="font-display font-bold text-lg text-white">Policy Blackbox</p>
        <p className="text-sm text-white/40 text-center">
          Your insurance and bank data is locked
        </p>
      </div>
      <Button variant="gold" className="w-full max-w-xs" onClick={unlock}>
        <ScanFace className="w-4 h-4 mr-2" />
        Unlock
      </Button>
    </div>
  );
}
