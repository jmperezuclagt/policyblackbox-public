import { useState } from "react";
import { Link } from "react-router-dom";
import { Lock, ArrowLeft, Loader2 } from "lucide-react";
import { Logo } from "@/components/Logo";
import { Button } from "@/components/ui/button";
import { usePremium } from "@/hooks/usePremium";
import { useToast } from "@/hooks/use-toast";

interface PaywallGateProps {
  /** Feature name shown on the lock screen, e.g. "Health Score". */
  feature: string;
  children: React.ReactNode;
}

/** Gates a premium page (Health Score, Insights) behind the App Store subscription. */
export function PaywallGate({ feature, children }: PaywallGateProps) {
  const { unlocked, subscribe, restore, priceString, canPurchase, isLoading } = usePremium();
  const { toast } = useToast();
  const [purchasing, setPurchasing] = useState(false);

  if (isLoading) {
    return (
      <div className="min-h-screen bg-background flex items-center justify-center">
        <Loader2 className="w-6 h-6 animate-spin text-primary" />
      </div>
    );
  }

  if (unlocked) return <>{children}</>;

  const handleSubscribe = async () => {
    setPurchasing(true);
    try {
      const ok = await subscribe();
      if (ok) toast({ title: "You're premium!", description: "All premium features unlocked." });
    } catch (err: any) {
      toast({ title: "Purchase failed", description: err?.message ?? "Please try again.", variant: "destructive" });
    } finally {
      setPurchasing(false);
    }
  };

  const handleRestore = async () => {
    try {
      const ok = await restore();
      toast(ok
        ? { title: "Purchases restored", description: "Premium is active again." }
        : { title: "Nothing to restore", description: "No previous purchase found for this Apple ID." });
    } catch {
      toast({ title: "Restore failed", description: "Please try again.", variant: "destructive" });
    }
  };

  return (
    <div className="min-h-screen bg-background flex flex-col">
      <header className="pt-[env(safe-area-inset-top)]">
        <div className="max-w-5xl mx-auto px-4 h-16 flex items-center gap-2">
          <Link to="/dashboard" className="p-2 -ml-2 text-muted-foreground hover:text-foreground">
            <ArrowLeft className="w-5 h-5" />
          </Link>
          <Logo className="h-6 w-6" />
        </div>
      </header>

      <div className="flex-1 flex items-center justify-center px-6 pb-20">
        <div className="glass-card rounded-2xl p-8 max-w-sm w-full text-center space-y-5">
          <div className="w-14 h-14 mx-auto rounded-full bg-primary/10 flex items-center justify-center">
            <Lock className="w-6 h-6 text-primary" />
          </div>
          <div>
            <h1 className="font-display font-bold text-xl mb-1.5">{feature} is a premium feature</h1>
            <p className="text-sm text-muted-foreground">
              Premium includes Health Score, Insights, unlimited documents, and household members.
            </p>
          </div>

          {canPurchase && (
            <div className="space-y-2">
              <Button
                variant="gold"
                className="w-full"
                disabled={purchasing}
                onClick={handleSubscribe}
              >
                {purchasing
                  ? <Loader2 className="w-4 h-4 animate-spin" />
                  : <>Subscribe — {priceString ?? "$4.99"}/year</>}
              </Button>
              <button
                onClick={handleRestore}
                className="text-xs text-muted-foreground hover:text-foreground transition-colors"
              >
                Restore Purchases
              </button>
            </div>
          )}

          {!canPurchase && (
            <p className="text-xs text-muted-foreground">
              Subscribe in the Policy Blackbox iOS app — premium unlocks everywhere you sign in.
            </p>
          )}

          <p className="text-[11px] text-muted-foreground/60">
            Your policies, documents, and dashboard stay free.
            Subscription renews yearly; cancel anytime in App Store settings.
          </p>
        </div>
      </div>
    </div>
  );
}
