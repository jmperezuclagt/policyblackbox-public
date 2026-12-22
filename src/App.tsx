import { lazy, Suspense, useEffect, type ComponentType } from "react";
import { Toaster } from "@/components/ui/toaster";
import { Toaster as Sonner } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter, Routes, Route } from "react-router-dom";
import { ThemeProvider } from "@/hooks/useTheme";
import { AgeGate } from "@/components/AgeGate";
import { AppLock } from "@/components/AppLock";
import { AppChrome } from "@/components/AppChrome";
import { RouteTransition } from "@/components/RouteTransition";
import { ScrollToTop } from "@/components/ScrollToTop";
import { PageMeta } from "@/components/PageMeta";
import { armAudio } from "@/lib/sound";
import { Loader2 } from "lucide-react";
import Index from "./pages/Index";
import Login from "./pages/Login";

// After a new deploy, a tab still holding the old index.html points at chunk
// hashes that no longer exist, so the next lazy import throws
// ("Failed to fetch dynamically imported module") and trips the ErrorBoundary
// — which is exactly the "reload error" seen when resetting the experience
// (reset navigates to the lazy /welcome route). Retry once with a hard reload
// to pull the fresh bundle; a sessionStorage flag prevents an infinite loop.
function lazyWithRetry<T extends ComponentType<any>>(factory: () => Promise<{ default: T }>) {
  return lazy(async () => {
    try {
      return await factory();
    } catch (err) {
      const KEY = "pbb_chunk_reloaded";
      if (!sessionStorage.getItem(KEY)) {
        sessionStorage.setItem(KEY, "1");
        window.location.reload();
        return await new Promise<{ default: T }>(() => {}); // hold until reload
      }
      throw err;
    }
  });
}

// Dashboard is the heaviest page (charts, policy logic) — lazy-load it so
// signed-out first paint (landing, login) doesn't pay for it.
const Dashboard = lazyWithRetry(() => import("./pages/Dashboard"));

// Everything else is lazy-loaded — keeps the startup bundle small so the
// WebView parses less JS before first input. Chunks load from the local
// app bundle, so navigation cost is negligible.
const DemoDashboard = lazyWithRetry(() => import("./pages/DemoDashboard"));
const Policies = lazyWithRetry(() => import("./pages/Policies"));
const PolicyDetail = lazyWithRetry(() => import("./pages/PolicyDetail"));
const Settings = lazyWithRetry(() => import("./pages/Settings"));
const ResetPassword = lazyWithRetry(() => import("./pages/ResetPassword"));
const HealthScore = lazyWithRetry(() => import("./pages/HealthScore"));
const Terms = lazyWithRetry(() => import("./pages/Terms"));
const Privacy = lazyWithRetry(() => import("./pages/Privacy"));
const Contact = lazyWithRetry(() => import("./pages/Contact"));
const LifeChangingEvent = lazyWithRetry(() => import("./pages/LifeChangingEvent"));
const CarrierFinder = lazyWithRetry(() => import("./pages/CarrierFinder"));
const BankConnect = lazyWithRetry(() => import("./pages/BankConnect"));
const GuidedSetup = lazyWithRetry(() => import("./pages/GuidedSetup"));
const SignupWizard = lazyWithRetry(() => import("./pages/SignupWizard"));
const FullPicture = lazyWithRetry(() => import("./pages/FullPicture"));
const PlaidOauthCallback = lazyWithRetry(() => import("./pages/PlaidOauthCallback"));
const Person = lazyWithRetry(() => import("./pages/Person"));
const Insights = lazyWithRetry(() => import("./pages/Insights"));
const Stats = lazyWithRetry(() => import("./pages/Stats"));
const NotFound = lazyWithRetry(() => import("./pages/NotFound"));

const queryClient = new QueryClient();

const RouteFallback = () => (
  <div className="min-h-screen bg-background flex items-center justify-center">
    <Loader2 className="w-6 h-6 animate-spin text-primary" />
  </div>
);

const App = () => {
  // Prime the audio engine so the first user tap unlocks it (iOS requirement),
  // letting subtle UI sounds play later — even on page mount.
  useEffect(() => { armAudio(); }, []);
  // A route chunk loaded successfully — clear the one-shot retry guard so a
  // future deploy can trigger its own single reload if needed.
  useEffect(() => { sessionStorage.removeItem("pbb_chunk_reloaded"); }, []);

  return (
  <QueryClientProvider client={queryClient}>
    <ThemeProvider>
      <TooltipProvider>
        <Toaster />
        <Sonner />
        <BrowserRouter>
          <AppLock />
          <AgeGate />
          <PageMeta />
          <ScrollToTop />
          <Suspense fallback={<RouteFallback />}>
            <RouteTransition>
            <Routes>
              <Route path="/" element={<Index />} />
              <Route path="/dashboard" element={<Dashboard />} />
              <Route path="/demo" element={<DemoDashboard />} />
              <Route path="/policies" element={<Policies />} />
              <Route path="/policy/:policyId" element={<PolicyDetail />} />
              <Route path="/person/:name" element={<Person />} />
              <Route path="/settings" element={<Settings />} />
              <Route path="/login" element={<Login />} />
              <Route path="/reset-password" element={<ResetPassword />} />
              <Route path="/health-score" element={<HealthScore />} />
              <Route path="/terms" element={<Terms />} />
              <Route path="/privacy" element={<Privacy />} />
              <Route path="/contact" element={<Contact />} />
              <Route path="/emergency" element={<LifeChangingEvent />} />
              <Route path="/carrier-finder" element={<CarrierFinder />} />
              <Route path="/bank-connect" element={<BankConnect />} />
              <Route path="/guided-setup" element={<GuidedSetup />} />
              <Route path="/welcome" element={<SignupWizard />} />
              <Route path="/full-picture" element={<FullPicture />} />
              <Route path="/plaid-oauth" element={<PlaidOauthCallback />} />
              <Route path="/insights" element={<Insights />} />
              <Route path="/stats/:kind" element={<Stats />} />
              <Route path="*" element={<NotFound />} />
            </Routes>
            </RouteTransition>
          </Suspense>
          {/* Persistent bottom nav — rendered outside <Routes> so it survives
              navigation and never remounts. */}
          <AppChrome />
        </BrowserRouter>
      </TooltipProvider>
    </ThemeProvider>
  </QueryClientProvider>
  );
};

export default App;
