import { useState } from "react";
import { Dialog, DialogContent, DialogTitle, DialogDescription } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { Lock, Loader2 } from "lucide-react";
import { usePremium } from "@/hooks/usePremium";
import { useToast } from "@/hooks/use-toast";

interface UpgradeDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** What the user hit the limit on, e.g. "More than 5 documents". */
  title: string;
  description: string;
}

/** Shown when a free-plan limit is hit. Subscribe via the App Store. */
export function UpgradeDialog({ open, onOpenChange, title, description }: UpgradeDialogProps) {
  const { subscribe, restore, priceString, canPurchase } = usePremium();
  const { toast } = useToast();
  const [purchasing, setPurchasing] = useState(false);

  const handleSubscribe = async () => {
    setPurchasing(true);
    try {
      const ok = await subscribe();
      if (ok) {
        toast({ title: "You're premium!", description: "All premium features unlocked." });
        onOpenChange(false);
      }
    } catch (err: any) {
      toast({ title: "Purchase failed", description: err?.message ?? "Please try again.", variant: "destructive" });
    } finally {
      setPurchasing(false);
    }
  };

  const handleRestore = async () => {
    try {
      const ok = await restore();
      if (ok) {
        toast({ title: "Purchases restored", description: "Premium is active again." });
        onOpenChange(false);
      } else {
        toast({ title: "Nothing to restore", description: "No previous purchase found for this Apple ID." });
      }
    } catch {
      toast({ title: "Restore failed", description: "Please try again.", variant: "destructive" });
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-sm text-center">
        <div className="w-14 h-14 mx-auto rounded-full bg-primary/10 flex items-center justify-center mt-2">
          <Lock className="w-6 h-6 text-primary" />
        </div>
        <DialogTitle className="font-display text-lg font-bold">{title}</DialogTitle>
        <DialogDescription className="text-sm text-muted-foreground">
          {description}
        </DialogDescription>

        {canPurchase && (
          <div className="space-y-2 mt-1">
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
          <p className="text-xs text-muted-foreground mt-1">
            Subscribe in the Policy Blackbox iOS app — premium unlocks everywhere you sign in.
          </p>
        )}
      </DialogContent>
    </Dialog>
  );
}
