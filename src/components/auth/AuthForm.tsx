import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { useToast } from "@/hooks/use-toast";
import { auth } from "@/lib/firebase";
import {
  signInWithPopup,
  signInWithRedirect,
  getRedirectResult,
  signInWithCredential,
  GoogleAuthProvider,
  OAuthProvider,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  updateProfile,
  type User,
} from "firebase/auth";
import { useEffect } from "react";
import { Loader2 } from "lucide-react";
import { Capacitor } from "@capacitor/core";
import { FirebaseAuthentication } from "@capacitor-firebase/authentication";
import { invokePlaid } from "@/lib/plaidApi";
import { sendBrandedVerification } from "@/lib/verifyEmail";

interface AuthFormProps {
  onSuccess?: () => void;
  defaultMode?: "login" | "signup";
}

export function AuthForm({ onSuccess }: AuthFormProps) {
  const [isLoading, setIsLoading] = useState(false);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [mode, setMode] = useState<"login" | "signup">("login");
  const { toast } = useToast();
  const isNative = Capacitor.isNativePlatform();

  const handleEmailAuth = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    try {
      if (mode === "login") {
        await signInWithEmailAndPassword(auth, email, password);
      } else {
        const cred = await createUserWithEmailAndPassword(auth, email, password);
        // Fire-and-forget: don't block sign-up on the verification or welcome emails
        sendBrandedVerification(cred.user).catch(() => {});
        invokePlaid("send-email", { template: "welcome", to: email }).catch(() => {});
        toast({
          title: "Verify your email",
          description: `We sent a verification link to ${email}.`,
        });
      }
      onSuccess?.();
    } catch (err: any) {
      const msg =
        err.code === "auth/user-not-found" || err.code === "auth/wrong-password"
          ? "Invalid email or password."
          : err.code === "auth/email-already-in-use"
          ? "An account with this email already exists."
          : err.message;
      toast({ title: "Sign in failed", description: msg, variant: "destructive" });
    } finally {
      setIsLoading(false);
    }
  };

  // Friendly, specific web sign-in error text.
  const webAuthMessage = (err: any): string => {
    if (err?.code === "auth/unauthorized-domain")
      return "This website isn't authorized for sign-in yet. Please try email/password, or contact support.";
    if (err?.code === "auth/account-exists-with-different-credential")
      return "You already have an account with this email using a different sign-in method.";
    return err?.message ?? "Please try again.";
  };

  // True when the user dismissed the popup / native sign-in sheet — don't show an error toast.
  const isUserCancel = (err: any) =>
    err?.code === "auth/popup-closed-by-user" ||
    err?.code === "auth/cancelled-popup-request" ||
    err?.code === "1001" || // GoogleSignIn iOS cancel
    err?.code === "1000" || // ASAuthorization (Apple) cancel
    /cancel/i.test(err?.message ?? "");

  // Complete any redirect-based web sign-in that bounced back to the page.
  useEffect(() => {
    if (isNative) return;
    getRedirectResult(auth)
      .then((res) => { if (res?.user) onSuccess?.(); })
      .catch((err) => {
        if (!isUserCancel(err)) {
          toast({ title: "Sign in failed", description: webAuthMessage(err), variant: "destructive" });
        }
      });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const runOAuth = async (signIn: () => Promise<void>) => {
    setIsLoading(true);
    try {
      await signIn();
      onSuccess?.();
    } catch (err: any) {
      if (!isUserCancel(err)) {
        toast({ title: "Sign in failed", description: webAuthMessage(err), variant: "destructive" });
      }
    } finally {
      setIsLoading(false);
    }
  };

  // On the web, popups get blocked on mobile browsers and some desktops —
  // fall back to a full-page redirect, which is more reliable.
  const webSignIn = async (provider: GoogleAuthProvider | OAuthProvider) => {
    try {
      await signInWithPopup(auth, provider);
    } catch (err: any) {
      const popupIssue =
        err?.code === "auth/popup-blocked" ||
        err?.code === "auth/cancelled-popup-request" ||
        err?.code === "auth/popup-closed-by-user" ||
        err?.code === "auth/operation-not-supported-in-this-environment";
      if (popupIssue) {
        await signInWithRedirect(auth, provider); // resolves via getRedirectResult on return
        return;
      }
      throw err;
    }
  };

  // Persist the provider-supplied name onto the Firebase user so the sign-up
  // wizard can prefill it (SignupWizard reads auth.currentUser.displayName) and
  // the first-time user never has to type their name. Apple only sends the name
  // on the FIRST authorization, and the native plugin returns it separately from
  // Firebase's displayName — so `nameHint` covers that one-shot case. Never
  // overwrite an existing displayName, and never fail sign-in over this.
  const persistDisplayName = async (user: User | undefined, nameHint?: string | null) => {
    if (!user || user.displayName) return;
    const name = nameHint?.trim();
    if (!name) return;
    try {
      await updateProfile(user, { displayName: name });
    } catch {
      /* best-effort — sign-in already succeeded */
    }
  };

  const handleGoogleSignIn = () =>
    runOAuth(async () => {
      if (isNative) {
        const result = await FirebaseAuthentication.signInWithGoogle();
        const credential = GoogleAuthProvider.credential(result.credential?.idToken);
        const { user } = await signInWithCredential(auth, credential);
        await persistDisplayName(user, result.user?.displayName);
      } else {
        await webSignIn(new GoogleAuthProvider());
      }
    });

  const handleAppleSignIn = () =>
    runOAuth(async () => {
      if (isNative) {
        const result = await FirebaseAuthentication.signInWithApple({ skipNativeAuth: true });
        const provider = new OAuthProvider("apple.com");
        const credential = provider.credential({
          idToken: result.credential?.idToken,
          rawNonce: result.credential?.nonce,
        });
        const { user } = await signInWithCredential(auth, credential);
        // Apple returns the name only on the FIRST authorization; the native
        // plugin surfaces it here (as displayName), separate from Firebase's user.
        await persistDisplayName(user, result.user?.displayName);
      } else {
        const appleProvider = new OAuthProvider("apple.com");
        appleProvider.addScope("email");
        appleProvider.addScope("name");
        await webSignIn(appleProvider);
      }
    });

  return (
    <div className="space-y-3">
      <Button
        variant="outline"
        size="lg"
        className="w-full gap-3 h-12"
        onClick={handleGoogleSignIn}
        disabled={isLoading}
      >
        {isLoading ? <Loader2 className="w-5 h-5 animate-spin" /> : (
          <svg className="w-5 h-5" viewBox="0 0 24 24">
            <path fill="currentColor" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" />
            <path fill="currentColor" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" />
            <path fill="currentColor" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" />
            <path fill="currentColor" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" />
          </svg>
        )}
        Continue with Google
      </Button>

      <Button
        variant="outline"
        size="lg"
        className="w-full gap-3 h-12 bg-black text-white border-black hover:bg-black/90 hover:text-white"
        onClick={handleAppleSignIn}
        disabled={isLoading}
      >
        {isLoading ? <Loader2 className="w-5 h-5 animate-spin" /> : (
          <svg className="w-5 h-5" viewBox="0 0 24 24" fill="currentColor">
            <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.8-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11z" />
          </svg>
        )}
        Continue with Apple
      </Button>

      <div className="relative">
        <div className="absolute inset-0 flex items-center"><div className="w-full border-t border-border" /></div>
        <div className="relative flex justify-center text-xs uppercase">
          <span className="bg-card px-2 text-muted-foreground">or</span>
        </div>
      </div>

      {/* Email/password — works on all platforms */}
      <form onSubmit={handleEmailAuth} className="space-y-3">
        <Input
          type="email"
          placeholder="Email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
          disabled={isLoading}
        />
        <Input
          type="password"
          placeholder="Password (min 6 characters)"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
          disabled={isLoading}
        />
        <Button type="submit" size="lg" className="w-full h-12" disabled={isLoading}>
          {isLoading ? <Loader2 className="w-5 h-5 animate-spin" /> : mode === "login" ? "Sign In" : "Create Account"}
        </Button>
      </form>

      <p className="text-center text-sm text-muted-foreground">
        {mode === "login" ? "Don't have an account? " : "Already have an account? "}
        <button
          type="button"
          className="underline hover:text-foreground"
          onClick={() => setMode(mode === "login" ? "signup" : "login")}
        >
          {mode === "login" ? "Sign up" : "Sign in"}
        </button>
      </p>
    </div>
  );
}
