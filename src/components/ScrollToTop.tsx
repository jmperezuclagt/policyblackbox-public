import { useEffect } from "react";
import { useLocation } from "react-router-dom";

// SPA navigation doesn't reset scroll position like a real page load does —
// without this, landing on a new page (Health Score, Settings, etc.) can
// keep whatever scroll offset the previous page was at, cutting off the
// title. Runs on every pathname change, not smooth — should feel instant,
// like a fresh page.
export function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname]);
  return null;
}
