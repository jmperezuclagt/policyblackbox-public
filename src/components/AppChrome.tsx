import { useEffect, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { auth } from "@/lib/firebase";
import { onAuthStateChanged } from "firebase/auth";
import { BottomNav } from "@/components/dashboard/BottomNav";

// Signed-in product surfaces that should carry the persistent bottom nav.
// Marketing/legal/auth routes (/, /login, /terms, /demo, …) deliberately omit it.
const APP_ROUTES = [
  "/dashboard",
  "/policies",
  "/policy",
  "/person",
  "/settings",
  "/health-score",
  "/carrier-finder",
  "/bank-connect",
  "/insights",
  "/stats",
  "/emergency",
];

/**
 * App-level chrome rendered ONCE outside <Routes>, so the bottom nav is
 * genuinely persistent — it never unmounts on navigation, only its active
 * tab restyles. Shown on product pages when a user is signed in.
 */
export function AppChrome() {
  const location = useLocation();
  const navigate = useNavigate();
  const [signedIn, setSignedIn] = useState<boolean>(() => !!auth.currentUser);

  useEffect(() => onAuthStateChanged(auth, (u) => setSignedIn(!!u)), []);

  const onAppRoute = APP_ROUTES.some(
    (r) => location.pathname === r || location.pathname.startsWith(r + "/"),
  );
  const show = signedIn && onAppRoute;

  // Reserve space at the bottom of every page so the fixed bar never covers
  // content (individual pages no longer need their own bottom padding).
  useEffect(() => {
    document.body.classList.toggle("has-bottom-nav", show);
    return () => document.body.classList.remove("has-bottom-nav");
  }, [show]);

  if (!show) return null;

  // Add always opens the full add-policy flow on the Policies page, which owns
  // the modal + data hooks — so a new policy lands in a list you can see.
  return <BottomNav onAddPolicy={() => navigate("/policies?add=1")} />;
}
