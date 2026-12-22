import { useEffect, useState } from "react";
import { onAuthStateChanged, type User } from "firebase/auth";
import { MailWarning, X } from "lucide-react";
import { auth } from "@/lib/firebase";
import { sendBrandedVerification } from "@/lib/verifyEmail";
import { useToast } from "@/hooks/use-toast";

/**
 * Banner shown to every signed-in account until its email is verified. Rendered
 * in normal document flow so it never overlaps page content — it pushes the
 * content below it. Dismissable for the session; reappears next launch until
 * the address is actually verified. Polls so it clears itself once verified.
 */
export function VerifyEmailBanner() {
  const [user, setUser] = useState<User | null>(auth.currentUser);
  const [verified, setVerified] = useState(auth.currentUser?.emailVerified ?? true);
  const [dismissed, setDismissed] = useState(false);
  const [sending, setSending] = useState(false);
  const { toast } = useToast();

  useEffect(() => onAuthStateChanged(auth, (u) => {
    setUser(u);
    setVerified(u?.emailVerified ?? true);
  }), []);

  useEffect(() => {
    if (!user || verified) return;
    const id = setInterval(async () => {
      try {
        await user.reload();
        if (auth.currentUser?.emailVerified) setVerified(true);
      } catch { /* offline — try again next tick */ }
    }, 15_000);
    return () => clearInterval(id);
  }, [user, verified]);

  if (!user || verified || dismissed || !user.email) return null;

  const resend = async () => {
    setSending(true);
    try {
      await sendBrandedVerification(user);
      toast({ title: "Verification email sent", description: `Check ${user.email}.` });
    } catch {
      toast({ title: "Couldn't send", description: "Please try again in a minute.", variant: "destructive" });
    } finally {
      setSending(false);
    }
  };

  return (
    // Rendered inside the sticky header, below the header bar (the header
    // already clears the notch), so it's never above the header or on the notch.
    <div className="bg-warning border-t border-warning/30">
      <div className="max-w-5xl mx-auto flex items-center gap-3 px-4 py-2">
        <MailWarning className="w-5 h-5 text-black/80 shrink-0" />
        <div className="flex-1 min-w-0">
          <p className="text-sm font-bold text-black leading-tight">Verify your email</p>
          <p className="text-xs text-black/70 truncate">We sent a link to {user.email}</p>
        </div>
        <button
          onClick={resend}
          disabled={sending}
          className="shrink-0 rounded-lg bg-black/85 text-white text-xs font-semibold px-3 py-1.5 disabled:opacity-50"
        >
          {sending ? "Sending…" : "Resend"}
        </button>
        <button
          onClick={() => setDismissed(true)}
          aria-label="Dismiss"
          className="shrink-0 w-7 h-7 flex items-center justify-center rounded-md text-black/50 hover:text-black hover:bg-black/10 transition-colors"
        >
          <X className="w-4 h-4" />
        </button>
      </div>
    </div>
  );
}
