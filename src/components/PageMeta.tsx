import { useEffect } from "react";
import { useLocation } from "react-router-dom";

const SITE = "https://www.policyblackbox.com";

type RouteMeta = {
  title: string;
  description: string;
  canonicalPath: string;
  robots?: string;
};

const PUBLIC_ROUTES: Record<string, RouteMeta> = {
  "/": {
    title: "Policy Blackbox — Life Insurance Portfolio Manager",
    description:
      "All your life insurance, in one place. Track work coverage and personal policies, total household protection, and see coverage gaps clearly.",
    canonicalPath: "/",
  },
  "/demo": {
    title: "Demo household portfolio · Policy Blackbox",
    description:
      "Explore a sample Policy Blackbox household with work and personal life insurance, coverage totals, and a health score — no account required.",
    canonicalPath: "/demo",
  },
  "/login": {
    title: "Sign in · Policy Blackbox",
    description:
      "Sign in to Policy Blackbox to manage your household life insurance portfolio, upload documents, and review coverage.",
    canonicalPath: "/login",
  },
  "/privacy": {
    title: "Privacy Policy · Policy Blackbox",
    description:
      "How Policy Blackbox collects, uses, encrypts, and protects account, policy, document, and optional bank-transaction data.",
    canonicalPath: "/privacy",
  },
  "/terms": {
    title: "Terms of Service · Policy Blackbox",
    description:
      "Terms of Service for Policy Blackbox, a personal life insurance portfolio manager for organizing and understanding coverage.",
    canonicalPath: "/terms",
  },
  "/contact": {
    title: "Contact · Policy Blackbox",
    description:
      "Contact Policy Blackbox with questions about the life insurance portfolio manager, privacy, or your account.",
    canonicalPath: "/contact",
  },
};

const APP_ROUTE_PATTERNS = [
  /^\/dashboard$/,
  /^\/policies$/,
  /^\/policy\/[^/]+$/,
  /^\/person\/[^/]+$/,
  /^\/settings$/,
  /^\/reset-password$/,
  /^\/health-score$/,
  /^\/emergency$/,
  /^\/carrier-finder$/,
  /^\/bank-connect$/,
  /^\/guided-setup$/,
  /^\/welcome$/,
  /^\/full-picture$/,
  /^\/plaid-oauth$/,
  /^\/insights$/,
  /^\/stats\/[^/]+$/,
];

const APP_FALLBACK: RouteMeta = {
  title: "Policy Blackbox",
  description: "Life insurance portfolio manager for households.",
  canonicalPath: "/",
  robots: "noindex, nofollow",
};

const NOT_FOUND: RouteMeta = {
  title: "Page not found · Policy Blackbox",
  description: "This Policy Blackbox page could not be found.",
  canonicalPath: "/",
  robots: "noindex, nofollow",
};

function metaForPath(pathname: string): RouteMeta {
  if (PUBLIC_ROUTES[pathname]) return PUBLIC_ROUTES[pathname];
  if (APP_ROUTE_PATTERNS.some((pattern) => pattern.test(pathname))) {
    return { ...APP_FALLBACK, canonicalPath: pathname };
  }
  return NOT_FOUND;
}

function upsertMeta(selector: string, create: () => HTMLElement, apply: (el: HTMLElement) => void) {
  let el = document.head.querySelector(selector) as HTMLElement | null;
  if (!el) {
    el = create();
    document.head.appendChild(el);
  }
  apply(el);
}

export function PageMeta() {
  const { pathname } = useLocation();

  useEffect(() => {
    const meta = metaForPath(pathname);
    const canonical = `${SITE}${meta.canonicalPath === "/" ? "/" : meta.canonicalPath}`;

    document.title = meta.title;

    upsertMeta('meta[name="description"]', () => {
      const el = document.createElement("meta");
      el.setAttribute("name", "description");
      return el;
    }, (el) => el.setAttribute("content", meta.description));

    upsertMeta('link[rel="canonical"]', () => {
      const el = document.createElement("link");
      el.setAttribute("rel", "canonical");
      return el;
    }, (el) => el.setAttribute("href", canonical));

    upsertMeta('meta[property="og:title"]', () => {
      const el = document.createElement("meta");
      el.setAttribute("property", "og:title");
      return el;
    }, (el) => el.setAttribute("content", meta.title));

    upsertMeta('meta[property="og:description"]', () => {
      const el = document.createElement("meta");
      el.setAttribute("property", "og:description");
      return el;
    }, (el) => el.setAttribute("content", meta.description));

    upsertMeta('meta[property="og:url"]', () => {
      const el = document.createElement("meta");
      el.setAttribute("property", "og:url");
      return el;
    }, (el) => el.setAttribute("content", canonical));

    upsertMeta('meta[name="robots"]', () => {
      const el = document.createElement("meta");
      el.setAttribute("name", "robots");
      return el;
    }, (el) => el.setAttribute("content", meta.robots ?? "index, follow"));
  }, [pathname]);

  return null;
}
