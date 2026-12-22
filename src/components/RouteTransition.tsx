import { useLocation } from "react-router-dom";
import { type ReactNode } from "react";

/**
 * Re-mounts its children on every route change (keyed by pathname) so the
 * `.route-enter` animation replays — giving a smooth fade/slide-up as you
 * navigate between pages.
 */
export function RouteTransition({ children }: { children: ReactNode }) {
  const location = useLocation();
  return (
    <div key={location.pathname} className="route-enter">
      {children}
    </div>
  );
}
