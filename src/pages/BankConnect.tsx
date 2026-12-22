import { useState, useCallback, useEffect, useRef } from "react";
import { Link, useNavigate } from "react-router-dom";
import { usePlaidLink } from "react-plaid-link";
import { Capacitor } from "@capacitor/core";
import { Browser } from "@capacitor/browser";
import { App as CapApp } from "@capacitor/app";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import {
  ArrowLeft, Building2, Loader2, X, CheckCircle2,
  AlertTriangle, Plus, Landmark, TrendingUp, RefreshCw,
} from "lucide-react";
import { auth } from "@/lib/firebase";
import { invokePlaid } from "@/lib/plaidApi";
import { usePolicies } from "@/hooks/usePolicies";
import { useHousehold } from "@/hooks/useHousehold";
import { formatCurrency, Policy } from "@/lib/mockData";
import { useToast } from "@/hooks/use-toast";
import { Logo } from "@/components/Logo";
import { ManualAddPolicyModal } from "@/components/dashboard/ManualAddPolicyModal";
import { maybeRequestReview } from "@/lib/appReview";
import { getUserItem, setUserItem, purgeLegacyKeys } from "@/lib/userStorage";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";

const PLAID_CLIENT_ID = import.meta.env.VITE_PLAID_CLIENT_ID as string;
const PLAID_ENV = (import.meta.env.VITE_PLAID_ENV as string) || "sandbox";

type Frequency = "weekly" | "biweekly" | "monthly" | "annual" | "unknown";

interface DetectedPremium {
  merchantName: string;
  amount: number;
  frequency: Frequency;
  lastDate: string;
  occurrences: number;
  category: string;
  weeklyAmount: number;
  monthlyAmount: number;
  annualAmount: number;
}

function normalizeCadence(amount: number, frequency: Frequency) {
  const annual =
    frequency === "weekly" ? amount * 52 :
    frequency === "biweekly" ? amount * 26 :
    frequency === "annual" ? amount :
    amount * 12;
  return {
    weeklyAmount: Math.round((annual / 52) * 100) / 100,
    monthlyAmount: Math.round((annual / 12) * 100) / 100,
    annualAmount: Math.round(annual * 100) / 100,
  };
}

const FREQUENCY_LABEL: Record<Frequency, string> = {
  weekly: "wk", biweekly: "2wk", monthly: "mo", annual: "yr", unknown: "payment",
};

interface ConnectedBank {
  itemId: string;
  institution: string;
}

interface RawTransaction {
  date: string;
  name: string;
  amount: number;
  category: string;
  bank: string;
}

const txKey = (t: RawTransaction) => `${t.date}|${t.name}|${t.amount}`;

// Client-side cadence inference for hand-picked transactions.
function inferFrequencyFromDates(dates: string[]): Frequency {
  if (dates.length < 2) return "unknown";
  const ms = dates.map(d => new Date(d).getTime()).sort((a, b) => a - b);
  const gaps = ms.slice(1).map((t, i) => (t - ms[i]) / 86_400_000);
  const avg = gaps.reduce((s, g) => s + g, 0) / gaps.length;
  if (avg < 10) return "weekly";
  if (avg < 20) return "biweekly";
  if (avg < 45) return "monthly";
  if (avg > 300) return "annual";
  return "unknown";
}

// All keys are namespaced per-user via userStorage — never read/write these
// through raw localStorage, or one account's data leaks to the next.
const STORAGE_KEY = "pbb_plaid_banks";
export const LINK_TOKEN_KEY = "pbb_plaid_link_token";
const PREMIUM_LINKS_KEY = "pbb_premium_links";
const NOTIFIED_KEY = "pbb_lapse_notified";
// Legacy un-namespaced keys from before per-user scoping — purge on mount.
const LEGACY_KEYS = [STORAGE_KEY, LINK_TOKEN_KEY, PREMIUM_LINKS_KEY, NOTIFIED_KEY];

function loadPremiumLinks(): Record<string, string> {
  try { return JSON.parse(getUserItem(PREMIUM_LINKS_KEY) || "{}"); }
  catch { return {}; }
}

const isNative = Capacitor.isNativePlatform();

// Insurers verified to be connectable through Plaid with transaction data —
// searching their name inside the Plaid window links them like any bank.
const CONNECTABLE_INSURERS = [
  "MassMutual", "New York Life", "Northwestern Mutual", "MetLife",
  "Prudential", "John Hancock", "Lincoln Financial", "Principal",
  "Transamerica", "Nationwide", "Corebridge",
];

function loadBanks(): ConnectedBank[] {
  try { return JSON.parse(getUserItem(STORAGE_KEY) || "[]"); }
  catch { return []; }
}

function saveBanks(b: ConnectedBank[]) {
  setUserItem(STORAGE_KEY, JSON.stringify(b));
}

// A premium is "possibly lapsed" when the last payment is well past its cadence:
// weekly → none in 21 days; biweekly → none in 35 days; monthly → none in 60
// days; annual → none in 400 days. Unknown cadence uses the monthly threshold
// only when we've seen 3+ payments (a real pattern).
function isPossibleLapse(p: DetectedPremium): boolean {
  const daysSince = (Date.now() - new Date(p.lastDate).getTime()) / 86_400_000;
  if (p.frequency === "weekly") return daysSince > 21;
  if (p.frequency === "biweekly") return daysSince > 35;
  if (p.frequency === "monthly") return daysSince > 60;
  if (p.frequency === "annual") return daysSince > 400;
  return p.occurrences >= 3 && daysSince > 60;
}

// Normalise a merchant/carrier name for comparison — strip common suffixes
function normaliseName(s: string): string {
  return s
    .toLowerCase()
    .replace(/\b(life ins(urance)?|insurance|ins|co(mpany)?|grp|group|assurance|financial|mutual)\b/g, "")
    .replace(/[^a-z0-9 ]/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

// Returns the existing policy that matches this merchant, or null
function findMatchingPolicy(merchant: string, amount: number, policies: Policy[]): Policy | null {
  const norm = normaliseName(merchant);
  for (const p of policies) {
    const pNorm = normaliseName(p.carrier);
    // Name match: both share at least one meaningful token
    const merchantTokens = norm.split(" ").filter(t => t.length > 2);
    const policyTokens = pNorm.split(" ").filter(t => t.length > 2);
    const nameMatch = merchantTokens.some(t => policyTokens.includes(t));
    if (!nameMatch) continue;
    // Amount match: within 15% of monthly or annual premium
    const monthly = p.monthlyPremium ?? 0;
    const annual = p.annualPremium ?? 0;
    const amountMatch =
      (monthly > 0 && Math.abs(monthly - amount) / monthly < 0.15) ||
      (annual > 0 && Math.abs(annual - amount) / annual < 0.15) ||
      (monthly === 0 && annual === 0); // no premium on file — name match alone is enough
    if (amountMatch) return p;
  }
  return null;
}

export default function BankConnect() {
  const navigate = useNavigate();
  const { toast } = useToast();
  const { addPolicy, policies } = usePolicies();
  const { household } = useHousehold();
  const userId = auth.currentUser?.uid;

  const householdNames = household.people.map(p => p.name).filter(Boolean);

  const [linkToken, setLinkToken] = useState<string | null>(null);
  const [hostedUrl, setHostedUrl] = useState<string | null>(null);
  const [banks, setBanks] = useState<ConnectedBank[]>(loadBanks);
  const [premiums, setPremiums] = useState<DetectedPremium[]>([]);
  const [candidates, setCandidates] = useState<DetectedPremium[]>([]);
  const [showCandidates, setShowCandidates] = useState(false);
  // Transaction browser: hand-pick specific transactions and tag them
  const [showBrowse, setShowBrowse] = useState(false);
  const [browseTx, setBrowseTx] = useState<RawTransaction[]>([]);
  const [loadingBrowse, setLoadingBrowse] = useState(false);
  const [selectedTx, setSelectedTx] = useState<Set<string>>(new Set());
  const [txSearch, setTxSearch] = useState("");
  // "Already on file" linking
  const [premiumLinks, setPremiumLinks] = useState<Record<string, string>>(loadPremiumLinks);
  const [linkTarget, setLinkTarget] = useState<DetectedPremium | null>(null);
  const [dismissed, setDismissed] = useState<Set<string>>(new Set());
  const [added, setAdded] = useState<Set<string>>(new Set());
  const [loadingToken, setLoadingToken] = useState(false);
  const [loadingPremiums, setLoadingPremiums] = useState(false);
  const [exchanging, setExchanging] = useState(false);
  const [manualPremium, setManualPremium] = useState<DetectedPremium | null>(null);

  // ── Fetch link token ──────────────────────────────────────────────────────
  const fetchLinkToken = useCallback(async () => {
    if (!userId) return;
    setLoadingToken(true);
    try {
      const { data, error } = await invokePlaid("plaid-link-token", { platform: isNative ? Capacitor.getPlatform() : "web" });
      if (error || !data?.link_token) throw new Error(error?.message || "No link token");
      setLinkToken(data.link_token);
      setHostedUrl(data.hosted_link_url ?? null);
      // The OAuth callback page (web) needs the original token to resume Link
      setUserItem(LINK_TOKEN_KEY, data.link_token);
    } catch (err: any) {
      toast({ title: "Couldn't start bank connection", description: err.message, variant: "destructive" });
    } finally {
      setLoadingToken(false);
    }
  }, [userId, toast]);

  // ── Fetch detected premiums ───────────────────────────────────────────────
  const fetchPremiums = useCallback(async () => {
    if (!userId || banks.length === 0) return;
    setLoadingPremiums(true);
    try {
      const { data, error } = await invokePlaid("plaid-transactions");
      if (error) throw new Error(error.message);
      setPremiums(data?.premiums ?? []);
      setCandidates(data?.candidates ?? []);

      // Email a lapse warning once per detected stream (max 2 per scan).
      const email = auth.currentUser?.email;
      if (email) {
        let notified: string[] = [];
        try { notified = JSON.parse(getUserItem(NOTIFIED_KEY) || "[]"); } catch { /* fresh */ }
        const lapsedNew = (data?.premiums ?? [])
          .filter((p: DetectedPremium) => isPossibleLapse(p) && !notified.includes(`${p.merchantName}|${p.amount}`))
          .slice(0, 2);
        for (const p of lapsedNew) {
          invokePlaid("send-email", {
            template: "lapse-warning",
            to: email,
            data: { carrier: p.merchantName, lastDate: new Date(p.lastDate).toLocaleDateString() },
          }).catch(() => {});
          notified.push(`${p.merchantName}|${p.amount}`);
        }
        if (lapsedNew.length) setUserItem(NOTIFIED_KEY, JSON.stringify(notified));
      }
    } catch (err: any) {
      toast({ title: "Couldn't load transactions", description: err.message, variant: "destructive" });
    } finally {
      setLoadingPremiums(false);
    }
  }, [userId, banks.length, toast]);

  // Reload account-scoped state whenever the signed-in user changes, and purge
  // any legacy un-namespaced keys that leaked across accounts before scoping.
  useEffect(() => {
    purgeLegacyKeys(LEGACY_KEYS);
    setBanks(loadBanks());
    setPremiumLinks(loadPremiumLinks());
    setPremiums([]);
    setCandidates([]);
    setBrowseTx([]);
    setAdded(new Set());
    setDismissed(new Set());
  }, [userId]);

  useEffect(() => { fetchLinkToken(); }, [fetchLinkToken]);
  useEffect(() => { fetchPremiums(); }, [fetchPremiums]);

  // ── Plaid Link callbacks ──────────────────────────────────────────────────
  const onSuccess = useCallback(async (publicToken: string, metadata: any) => {
    setExchanging(true);
    const institutionName = metadata?.institution?.name ?? "Bank";
    try {
      const { data, error } = await invokePlaid("plaid-exchange-token", { publicToken, institutionName });
      if (error || !data?.item_id) throw new Error(error?.message || "Exchange failed");

      const conn: ConnectedBank = { itemId: data.item_id, institution: institutionName };
      const updated = [...banks.filter(b => b.itemId !== conn.itemId), conn];
      setBanks(updated);
      saveBanks(updated);
      toast({ title: "Bank connected", description: `${institutionName} is linked. Scanning for insurance payments…` });
      maybeRequestReview();
      // Refresh premiums after a short delay (Plaid needs a moment to sync)
      setTimeout(fetchPremiums, 2000);
    } catch (err: any) {
      toast({ title: "Connection failed", description: err.message, variant: "destructive" });
    } finally {
      setExchanging(false);
      // Refresh link token for next use
      fetchLinkToken();
    }
  }, [userId, banks, fetchPremiums, fetchLinkToken, toast]);

  const { open: openPlaid, ready: plaidReady } = usePlaidLink({
    token: linkToken,
    onSuccess,
  });

  // ── Hosted Link (native) ──────────────────────────────────────────────────
  // On iOS the whole Link flow runs in the system browser (required for OAuth
  // banks like Wells Fargo). When it finishes we're called back either via the
  // policyblackbox:// redirect or when the browser sheet closes, then we fetch
  // the result server-side.
  const linkTokenRef = useRef<string | null>(null);
  const hostedUrlRef = useRef<string | null>(null);
  const hostedActiveRef = useRef(false);
  useEffect(() => { linkTokenRef.current = linkToken; }, [linkToken]);
  useEffect(() => { hostedUrlRef.current = hostedUrl; }, [hostedUrl]);

  const pollRef = useRef<ReturnType<typeof setInterval> | null>(null);
  const stopPolling = () => {
    if (pollRef.current) { clearInterval(pollRef.current); pollRef.current = null; }
  };

  // Check whether the hosted session produced a bank connection. `announce`
  // controls whether a definitive end (user closed the sheet) surfaces a
  // "not connected" message — the background poll passes false so it stays
  // silent until it actually succeeds.
  const collectHostedResult = useCallback(async (announce: boolean) => {
    if (!hostedActiveRef.current || !linkTokenRef.current) return;
    try {
      const { data, error } = await invokePlaid("plaid-hosted-result", { linkToken: linkTokenRef.current });
      if (error) throw new Error(error.message);
      if (data?.public_token) {
        // Connected — auto-close the sheet and load transactions. No manual exit.
        hostedActiveRef.current = false;
        stopPolling();
        await Browser.close().catch(() => {});
        await onSuccess(data.public_token, { institution: { name: data.institution_name } });
        return;
      }
      if (announce) {
        hostedActiveRef.current = false;
        stopPolling();
        toast({
          title: "Bank not connected",
          description: "The connection didn't finish. Try again, or pick a different institution.",
        });
        fetchLinkToken();
      }
    } catch (err: any) {
      if (announce) {
        hostedActiveRef.current = false;
        stopPolling();
        toast({ title: "Connection failed", description: err.message, variant: "destructive" });
        fetchLinkToken();
      }
    }
  }, [onSuccess, fetchLinkToken, toast]);

  useEffect(() => {
    if (!isNative) return;
    const urlSub = CapApp.addListener("appUrlOpen", async ({ url }) => {
      if (!url.startsWith("policyblackbox://plaid")) return;
      // Mid-flow OAuth return: the bank sent the user back with an oauth_state_id.
      // The browser navigated away from Plaid to reach the bank, so re-open the
      // hosted URL and Plaid resumes where the user left off.
      if (url.includes("oauth_state_id=")) {
        if (hostedActiveRef.current && hostedUrlRef.current) {
          await Browser.close().catch(() => {});
          await Browser.open({ url: hostedUrlRef.current });
        }
        return;
      }
      // Final completion redirect — collect the result (auto-closes the sheet).
      collectHostedResult(true);
    });
    const closeSub = Browser.addListener("browserFinished", () => collectHostedResult(true));
    return () => {
      urlSub.then(s => s.remove());
      closeSub.then(s => s.remove());
      stopPolling();
    };
  }, [collectHostedResult]);

  const openHostedLink = useCallback(async () => {
    if (!hostedUrl) return;
    hostedActiveRef.current = true;
    await Browser.open({ url: hostedUrl });
    // Poll for completion so the sheet closes and transactions load
    // automatically — don't depend on the completion redirect firing.
    stopPolling();
    pollRef.current = setInterval(() => { collectHostedResult(false); }, 2500);
  }, [hostedUrl, collectHostedResult]);

  const disconnect = async (itemId: string) => {
    // Revoke first: invalidates the token at Plaid and deletes it server-side
    const { error } = await invokePlaid("plaid-disconnect", { itemId });
    if (error) {
      toast({ title: "Couldn't disconnect", description: "Revoking access failed — please try again.", variant: "destructive" });
      return;
    }
    const updated = banks.filter(b => b.itemId !== itemId);
    setBanks(updated);
    saveBanks(updated);
    if (updated.length === 0) setPremiums([]);
    toast({ title: "Bank disconnected", description: "Access revoked and connection deleted." });
  };

  const dismiss = (name: string) => setDismissed(prev => new Set([...prev, name]));

  // ── Transaction browser ───────────────────────────────────────────────────
  const openBrowse = async () => {
    setShowBrowse(true);
    if (browseTx.length > 0 || loadingBrowse) return;
    setLoadingBrowse(true);
    try {
      const { data, error } = await invokePlaid("plaid-transactions", { mode: "all" });
      if (error) throw new Error(error.message);
      setBrowseTx(data?.transactions ?? []);
    } catch (err: any) {
      toast({ title: "Couldn't load transactions", description: err.message, variant: "destructive" });
      setShowBrowse(false);
    } finally {
      setLoadingBrowse(false);
    }
  };

  const toggleTx = (t: RawTransaction) => {
    const k = txKey(t);
    setSelectedTx(prev => {
      const next = new Set(prev);
      next.has(k) ? next.delete(k) : next.add(k);
      return next;
    });
  };

  const tagSelectedAsInsurance = () => {
    const sel = browseTx.filter(t => selectedTx.has(txKey(t)));
    if (sel.length === 0) return;
    const byDate = [...sel].sort((a, b) => a.date.localeCompare(b.date));
    const latest = byDate[byDate.length - 1];
    const frequency = inferFrequencyFromDates(byDate.map(t => t.date));
    setManualPremium({
      merchantName: latest.name,
      amount: latest.amount,
      frequency,
      lastDate: latest.date,
      occurrences: sel.length,
      category: latest.category || "Insurance",
      ...normalizeCadence(latest.amount, frequency),
    });
    setSelectedTx(new Set());
    setShowBrowse(false);
  };

  const filteredBrowseTx = txSearch.trim()
    ? browseTx.filter(t => t.name.toLowerCase().includes(txSearch.trim().toLowerCase()))
    : browseTx;

  const premiumKey = (p: DetectedPremium) => `${p.merchantName}|${p.amount}`;

  const linkPremiumToPolicy = (premium: DetectedPremium, policyId: string) => {
    const next = { ...premiumLinks, [premiumKey(premium)]: policyId };
    setPremiumLinks(next);
    setUserItem(PREMIUM_LINKS_KEY, JSON.stringify(next));
    setLinkTarget(null);
    toast({ title: "Linked", description: "This payment is now matched to your policy on file." });
  };

  // Manual link wins; otherwise fall back to the fuzzy matcher.
  const matchForPremium = (p: DetectedPremium): Policy | null => {
    const linkedId = premiumLinks[premiumKey(p)];
    if (linkedId) {
      const linked = policies.find(pol => pol.id === linkedId);
      if (linked) return linked;
    }
    return findMatchingPolicy(p.merchantName, p.amount, policies);
  };
  const visiblePremiums = premiums.filter(p => !dismissed.has(premiumKey(p)) && !added.has(premiumKey(p)));
  const visibleCandidates = candidates.filter(p => !dismissed.has(premiumKey(p)) && !added.has(premiumKey(p)));

  return (
    <div className="min-h-screen bg-background">
      {/* Header */}
      <header className="border-b border-border bg-background/80 backdrop-blur-xl sticky top-0 z-40 pt-[env(safe-area-inset-top)]">
        <div className="max-w-3xl mx-auto px-4 sm:px-6">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-2">
              {/* Goes back to wherever the user actually came from (guided
                  setup, dashboard, settings, …) instead of a fixed page. */}
              <Button variant="ghost" size="icon" onClick={() => navigate(-1)}>
                <ArrowLeft className="w-5 h-5" />
              </Button>
              <h1 className="font-display font-bold text-base">Connect Bank</h1>
            </div>
            <Link to="/" className="hidden sm:flex items-center gap-2">
              <Logo className="h-6 w-6 text-primary" />
              <span className="font-display font-semibold text-sm">Policy Blackbox</span>
            </Link>
          </div>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 sm:px-6 py-8 space-y-6">
        <div>
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-1.5">CONNECTIONS</div>
          <h1 className="font-display text-3xl sm:text-4xl font-bold tracking-tight mb-1">Find premiums automatically.</h1>
          <p className="text-muted-foreground">Link a bank or insurer — we surface every insurance payment you already make.</p>
        </div>


        {/* ── DETECTED PREMIUMS ─────────────────────────────────────────────── */}
        {banks.length > 0 && (
          <section>
            <div className="flex items-center justify-between mb-3">
              <h2 className="font-display font-semibold text-sm text-white/60 uppercase tracking-wide">
                Detected Insurance Payments
              </h2>
              <button
                onClick={fetchPremiums}
                disabled={loadingPremiums}
                className="text-white/30 hover:text-white/60 transition-colors"
              >
                <RefreshCw className={`w-4 h-4 ${loadingPremiums ? "animate-spin" : ""}`} />
              </button>
            </div>

            {loadingPremiums ? (
              <div className="flex items-center justify-center py-10 gap-3 text-white/40">
                <Loader2 className="w-5 h-5 animate-spin" />
                <span className="text-sm">Scanning your transactions…</span>
              </div>
            ) : visiblePremiums.length === 0 ? (
              <div className="glass-card px-5 py-6 text-center">
                <CheckCircle2 className="w-8 h-8 text-success mx-auto mb-2" />
                <p className="text-sm text-white font-semibold">No unmatched payments found</p>
                <p className="text-xs text-white/40 mt-1">
                  All detected insurance payments are already in your portfolio, or none were found in the last 2 years.
                </p>
              </div>
            ) : (
              <div className="space-y-2">
                {visiblePremiums.map(p => {
                  const match = matchForPremium(p);
                  const lapsed = isPossibleLapse(p);
                  return (
                    <div key={premiumKey(p)} className={`rounded-xl bg-card border px-4 py-3 ${lapsed ? "border-destructive/40" : "border-white/8"}`}>
                      <div className="flex items-center gap-3">
                        <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center shrink-0">
                          <TrendingUp className="w-4 h-4 text-primary" />
                        </div>
                        <div className="flex-1 min-w-0">
                          <p className="text-sm font-semibold text-white truncate">{p.merchantName}</p>
                          <p className="text-xs text-white/40">
                            {formatCurrency(p.amount)}/{FREQUENCY_LABEL[p.frequency]} · {formatCurrency(p.monthlyAmount)}/mo · {formatCurrency(p.annualAmount)}/yr · Last paid {new Date(p.lastDate).toLocaleDateString()} · {p.occurrences}x seen
                          </p>
                          {match && (
                            <p className="text-xs text-success mt-0.5">
                              Matches: {match.carrier} — insured {match.insuredName}
                            </p>
                          )}
                          {lapsed && (
                            <p className="text-xs text-destructive mt-0.5 flex items-center gap-1">
                              <AlertTriangle className="w-3 h-3" />
                              Payments stopped — possible policy lapse. Check with the carrier.
                            </p>
                          )}
                        </div>
                        <div className="flex items-center gap-1.5 shrink-0">
                          {match ? (
                            <Badge className="bg-success/15 text-success border-success/30 text-xs">In Portfolio</Badge>
                          ) : (
                            <div className="flex flex-col items-end gap-1">
                              <Button
                                size="sm"
                                variant="outline"
                                className="h-7 text-xs px-2.5"
                                onClick={() => setManualPremium(p)}
                              >
                                <Plus className="w-3 h-3 mr-1" />
                                Add Policy
                              </Button>
                              <button
                                onClick={() => setLinkTarget(p)}
                                className="text-[10px] text-white/30 hover:text-white/60 underline transition-colors"
                              >
                                already on file?
                              </button>
                            </div>
                          )}
                          <button
                            onClick={() => dismiss(premiumKey(p))}
                            className="w-6 h-6 flex items-center justify-center rounded-md text-white/25 hover:text-white/50 hover:bg-white/8 transition-colors"
                          >
                            <X className="w-3.5 h-3.5" />
                          </button>
                        </div>
                      </div>
                    </div>
                  );
                })}

                {dismissed.size > 0 && (
                  <button
                    className="text-xs text-white/25 hover:text-white/40 transition-colors w-full text-center pt-1"
                    onClick={() => setDismissed(new Set())}
                  >
                    Show {dismissed.size} dismissed
                  </button>
                )}
              </div>
            )}

            {/* Full menu: every other recurring payment — the user knows their
                insurers better than any pattern list. */}
            {!loadingPremiums && visibleCandidates.length > 0 && (
              <div className="mt-4">
                <button
                  onClick={() => setShowCandidates(v => !v)}
                  className="w-full flex items-center justify-between glass-card px-4 py-3 text-left"
                >
                  <div>
                    <p className="text-sm font-semibold text-white">
                      Don't see one of your insurers?
                    </p>
                    <p className="text-xs text-white/40">
                      Browse {visibleCandidates.length} other recurring payments and pick any that are insurance
                    </p>
                  </div>
                  <span className="text-white/40 text-xs shrink-0 ml-3">{showCandidates ? "Hide" : "Show"}</span>
                </button>

                {showCandidates && (
                  <div className="space-y-2 mt-2" data-candidates-list>
                    {visibleCandidates.map(p => (
                      <div key={premiumKey(p)} className="glass-card px-4 py-3">
                        <div className="flex items-center gap-3">
                          <div className="flex-1 min-w-0">
                            <p className="text-sm font-medium text-white truncate">{p.merchantName}</p>
                            <p className="text-xs text-white/40">
                              {formatCurrency(p.amount)}/{FREQUENCY_LABEL[p.frequency]} · Last paid {new Date(p.lastDate).toLocaleDateString()} · {p.occurrences}x seen
                            </p>
                          </div>
                          <div className="flex items-center gap-1.5 shrink-0">
                            <Button
                              size="sm"
                              variant="outline"
                              className="h-7 text-xs px-2.5"
                              onClick={() => setManualPremium(p)}
                            >
                              <Plus className="w-3 h-3 mr-1" />
                              It's insurance
                            </Button>
                            <button
                              onClick={() => dismiss(premiumKey(p))}
                              className="w-6 h-6 flex items-center justify-center rounded-md text-white/25 hover:text-white/50 hover:bg-white/8 transition-colors"
                            >
                              <X className="w-3.5 h-3.5" />
                            </button>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            )}

            {!loadingPremiums && (
              <button
                onClick={openBrowse}
                className="w-full text-center text-xs text-primary/70 hover:text-primary underline pt-3"
              >
                Or browse every transaction and pick them yourself
              </button>
            )}
          </section>
        )}

        {/* ── CONNECTED BANKS ──────────────────────────────────────────────── */}
        {banks.length > 0 && (
          <section>
            <h2 className="font-display font-semibold text-sm text-white/60 uppercase tracking-wide mb-3">Connected Banks</h2>
            <div className="space-y-2">
              {banks.map(bank => (
                <div key={bank.itemId} className="flex items-center gap-3 glass-card px-4 py-3">
                  <div className="w-9 h-9 rounded-lg bg-success/10 flex items-center justify-center shrink-0">
                    <Building2 className="w-4.5 h-4.5 text-success" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-semibold text-white truncate">{bank.institution}</p>
                    <p className="text-xs text-white/40">Scanning for insurance payments</p>
                  </div>
                  <div className="flex items-center gap-1.5 shrink-0">
                    <Badge className="bg-success/15 text-success border-success/30 text-xs">Active</Badge>
                    <button
                      onClick={() => disconnect(bank.itemId)}
                      className="w-7 h-7 flex items-center justify-center rounded-md text-white/25 hover:text-white/50 hover:bg-white/8 transition-colors"
                    >
                      <X className="w-3.5 h-3.5" />
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>
        )}

        {/* ── ADD BANK ─────────────────────────────────────────────────────── */}
        <section>
          <h2 className="font-display font-semibold text-sm text-white/60 uppercase tracking-wide mb-3">
            {banks.length > 0 ? "Add Another Bank" : "Connect Your Bank"}
          </h2>

          <div className="glass-card overflow-hidden">
            <div className="px-5 pt-5 pb-4">
              <div className="flex items-center gap-3 mb-3">
                <div className="w-10 h-10 rounded-xl bg-primary/10 flex items-center justify-center">
                  <Landmark className="w-5 h-5 text-primary" />
                </div>
                <div>
                  <p className="text-white font-semibold text-sm">Find Insurance Payments in Your Bank</p>
                  <p className="text-white/40 text-xs">We scan your transactions to find life insurance premiums you're already paying</p>
                </div>
              </div>

              <ul className="space-y-1.5 mb-5">
                {[
                  "Detects payments to 75+ carriers, plus anything your bank tags as insurance",
                  "Browse all recurring payments and tag the ones that are insurance",
                  "Alerts you if a premium payment stops — potential lapse indicator",
                  "Read-only access — we can never move money",
                ].map(t => (
                  <li key={t} className="flex items-start gap-2 text-xs text-white/50">
                    <CheckCircle2 className="w-3.5 h-3.5 text-primary mt-0.5 shrink-0" />
                    {t}
                  </li>
                ))}
              </ul>

              {exchanging ? (
                <div className="flex items-center justify-center gap-2 py-3 text-white/40">
                  <Loader2 className="w-4 h-4 animate-spin" />
                  <span className="text-sm">Connecting…</span>
                </div>
              ) : (
                <Button
                  variant="gold"
                  className="w-full"
                  disabled={loadingToken || !PLAID_CLIENT_ID || (isNative && hostedUrl ? false : !plaidReady)}
                  onClick={() => (isNative && hostedUrl ? openHostedLink() : openPlaid())}
                >
                  {loadingToken ? (
                    <><Loader2 className="w-4 h-4 mr-2 animate-spin" />Preparing…</>
                  ) : (
                    "Connect Bank or Insurer"
                  )}
                </Button>
              )}

              {/* Insurers verified connectable via Plaid with transaction data */}
              <div className="mt-4 rounded-xl border border-primary/20 bg-primary/5 px-4 py-3">
                <p className="text-xs font-semibold text-white mb-0.5">
                  Your insurer connects directly too
                </p>
                <p className="text-[11px] text-white/40 mb-2">
                  These carriers link like a bank — search their name in the secure Plaid window to pull premium payments straight from the source:
                </p>
                <div className="flex flex-wrap gap-1.5">
                  {CONNECTABLE_INSURERS.map(name => (
                    <button
                      key={name}
                      onClick={() => (isNative && hostedUrl ? openHostedLink() : openPlaid())}
                      disabled={loadingToken || !PLAID_CLIENT_ID}
                      className="px-2.5 py-1 rounded-full text-[11px] font-medium border border-primary/30 bg-primary/10 text-primary hover:bg-primary/20 transition-colors"
                    >
                      {name}
                    </button>
                  ))}
                </div>
              </div>

              {!PLAID_CLIENT_ID && (
                <div className="mt-3 rounded-lg bg-warning/10 border border-warning/20 px-3 py-2">
                  <p className="text-xs text-warning">
                    Add <code className="bg-white/10 px-1 rounded">VITE_PLAID_CLIENT_ID</code> to <code className="bg-white/10 px-1 rounded">.env.local</code> to enable this feature.
                  </p>
                </div>
              )}
            </div>

            <div className="px-5 py-3 border-t border-white/5 bg-white/2">
              <p className="text-xs text-white/25 text-center">
                Read-only · 256-bit encryption · Powered by{" "}
                <span className="text-white/40">Plaid</span>
              </p>
            </div>
          </div>
        </section>

        <div className="text-center pt-1">
          <p className="text-xs text-white/25">
            Don't want to connect a bank?{" "}
            <Link to="/policies" className="text-primary/70 hover:text-primary underline">
              Upload a document instead
            </Link>
          </p>
        </div>
      </main>

      {/* Link a detected payment to a policy already on file */}
      <Dialog open={!!linkTarget} onOpenChange={(o) => { if (!o) setLinkTarget(null); }}>
        <DialogContent className="glass-card border-border/50 sm:max-w-md">
          <DialogHeader>
            <DialogTitle className="font-display text-lg">Link to a policy on file</DialogTitle>
            <DialogDescription>
              {linkTarget ? `${linkTarget.merchantName} · ${formatCurrency(linkTarget.amount)}/${FREQUENCY_LABEL[linkTarget.frequency]}` : ""} — pick the policy this payment belongs to.
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-2 max-h-[50vh] overflow-y-auto overscroll-contain pr-1">
            {policies.length === 0 ? (
              <p className="text-sm text-white/40 text-center py-4">No policies on file yet.</p>
            ) : (
              policies.map(pol => (
                <button
                  key={pol.id}
                  onClick={() => linkTarget && linkPremiumToPolicy(linkTarget, pol.id)}
                  className="w-full rounded-lg border border-white/8 bg-card px-3 py-2 text-left hover:border-primary/40 transition-colors"
                >
                  <p className="text-sm text-white">{pol.carrier}{pol.type ? ` — ${pol.type}` : ""}</p>
                  <p className="text-xs text-white/40">
                    Insured {pol.insuredName || "—"} · {formatCurrency(pol.deathBenefit || 0)} coverage
                  </p>
                </button>
              ))
            )}
          </div>
        </DialogContent>
      </Dialog>

      {/* Transaction browser — hand-pick transactions and tag them as insurance */}
      <Dialog open={showBrowse} onOpenChange={setShowBrowse}>
        <DialogContent className="glass-card border-border/50 flex flex-col max-h-[85vh] sm:max-w-lg overflow-hidden">
          <DialogHeader>
            <DialogTitle className="font-display text-xl">Your Transactions</DialogTitle>
            <DialogDescription>
              Select the payments that are insurance premiums, then tag them. Read-only — nothing changes at your bank.
            </DialogDescription>
          </DialogHeader>

          <Input
            placeholder="Search by name (e.g. AIG)"
            value={txSearch}
            onChange={(e) => setTxSearch(e.target.value)}
            className="h-9"
          />

          <div className="flex-1 min-h-0 overflow-y-auto overscroll-contain pr-1">
            {loadingBrowse ? (
              <div className="flex items-center justify-center py-10 gap-3 text-white/40">
                <Loader2 className="w-5 h-5 animate-spin" />
                <span className="text-sm">Loading transactions…</span>
              </div>
            ) : filteredBrowseTx.length === 0 ? (
              <p className="text-sm text-white/40 text-center py-8">No transactions match.</p>
            ) : (
              <div className="space-y-1.5 py-1">
                {filteredBrowseTx.map(t => {
                  const selected = selectedTx.has(txKey(t));
                  return (
                    <button
                      key={txKey(t)}
                      onClick={() => toggleTx(t)}
                      className={`w-full flex items-center gap-3 rounded-lg border px-3 py-2 text-left transition-colors ${
                        selected ? "border-primary bg-primary/10" : "border-white/8 bg-card hover:border-white/20"
                      }`}
                    >
                      <div className={`w-4 h-4 rounded border shrink-0 flex items-center justify-center ${
                        selected ? "bg-primary border-primary" : "border-white/30"
                      }`}>
                        {selected && <CheckCircle2 className="w-3 h-3 text-primary-foreground" />}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-sm text-white truncate">{t.name}</p>
                        <p className="text-[11px] text-white/40">
                          {new Date(t.date).toLocaleDateString()} · {t.bank}
                        </p>
                      </div>
                      <span className="text-sm text-white shrink-0">{formatCurrency(t.amount)}</span>
                    </button>
                  );
                })}
              </div>
            )}
          </div>

          <div className="flex items-center justify-between pt-2 border-t border-border/50">
            <span className="text-xs text-white/40">{selectedTx.size} selected</span>
            <Button variant="gold" size="sm" disabled={selectedTx.size === 0} onClick={tagSelectedAsInsurance}>
              <Plus className="w-4 h-4 mr-1" />
              Tag as insurance
            </Button>
          </div>
        </DialogContent>
      </Dialog>

      {/* Manual Add Policy modal — pre-filled from detected premium */}
      {manualPremium && (
        <ManualAddPolicyModal
          key={manualPremium.merchantName}
          open={!!manualPremium}
          onOpenChange={(open) => { if (!open) setManualPremium(null); }}
          onPolicyAdded={(p) => {
            addPolicy(p);
            setAdded(prev => new Set([...prev, `${manualPremium.merchantName}|${manualPremium.amount}`]));
            setManualPremium(null);
          }}
          insuredPersons={householdNames}
          payers={householdNames}
          householdPeople={household.people}
          prefill={{
            carrier: manualPremium.merchantName,
            source: "Personal",
            // Always pass the real, bank-observed premium normalized to all
            // three cadences — never a guessed coverage amount. The modal
            // itself is responsible for not forcing a death-benefit guess.
            weeklyPremium: manualPremium.weeklyAmount,
            monthlyPremium: manualPremium.monthlyAmount,
            annualPremium: manualPremium.annualAmount,
            fromBankDetection: true,
          }}
        />
      )}
    </div>
  );
}
