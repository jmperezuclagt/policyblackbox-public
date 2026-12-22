import { useCallback, useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { usePlaidLink } from "react-plaid-link";
import { Loader2 } from "lucide-react";
import { auth } from "@/lib/firebase";
import { invokePlaid } from "@/lib/plaidApi";
import { useToast } from "@/hooks/use-toast";
import { LINK_TOKEN_KEY } from "./BankConnect";

const STORAGE_KEY = "pbb_plaid_banks";

// OAuth banks (Wells Fargo, Chase, …) send the user to the bank's own site,
// then back here. Link must be re-initialized with the original link token and
// the current URL to resume the session.
export default function PlaidOauthCallback() {
  const navigate = useNavigate();
  const { toast } = useToast();
  const [linkToken] = useState(() => localStorage.getItem(LINK_TOKEN_KEY));

  const onSuccess = useCallback(async (publicToken: string, metadata: any) => {
    const institutionName = metadata?.institution?.name ?? "Bank";
    try {
      const { data, error } = await invokePlaid("plaid-exchange-token", { publicToken, institutionName });
      if (error || !data?.item_id) throw new Error(error?.message || "Exchange failed");
      const banks = JSON.parse(localStorage.getItem(STORAGE_KEY) || "[]");
      const updated = [
        ...banks.filter((b: any) => b.itemId !== data.item_id),
        { itemId: data.item_id, institution: institutionName },
      ];
      localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
      toast({ title: "Bank connected", description: `${institutionName} is linked.` });
    } catch (err: any) {
      toast({ title: "Connection failed", description: err.message, variant: "destructive" });
    } finally {
      navigate("/bank-connect", { replace: true });
    }
  }, [navigate, toast]);

  const { open, ready } = usePlaidLink({
    token: linkToken,
    receivedRedirectUri: window.location.href,
    onSuccess,
    onExit: () => navigate("/bank-connect", { replace: true }),
  });

  useEffect(() => {
    if (!linkToken) {
      navigate("/bank-connect", { replace: true });
      return;
    }
    if (ready) open();
  }, [linkToken, ready, open, navigate]);

  return (
    <div className="min-h-screen bg-background flex items-center justify-center gap-3 text-white/40">
      <Loader2 className="w-5 h-5 animate-spin" />
      <span className="text-sm">Finishing bank connection…</span>
    </div>
  );
}
