// Employer → group life carrier lookups against the employer_carriers table
// (U.S. DOL Form 5500 + Schedule A filings loaded into Supabase; public-read).

export interface EmployerCarrierHit {
  employerName: string;
  carrierName: string;
  personsCovered: number | null;
  planYear: number | null;
  filings: number | null;
  city: string | null;
  state: string | null;
  // Annual premium per covered life, computed from the same DOL Schedule A
  // filing (total premiums ÷ persons covered). Only ~4% of filings report
  // premium, so this is null far more often than not — treat null as "no
  // benchmark available," never as zero.
  premiumPerLife: number | null;
}

const BASE = import.meta.env.VITE_SUPABASE_URL;
const KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

// Big companies file under legal entity names — consumer-name → legal-entity
// aliases so "Disney" finds TWDC and "Facebook" finds Meta.
const ALIASES: Record<string, string[]> = {
  disney: ["twdc", "walt disney"],
  espn: ["twdc"], pixar: ["twdc"], hulu: ["twdc"], marvel: ["twdc"],
  facebook: ["meta platforms"], instagram: ["meta platforms"], whatsapp: ["meta platforms"], oculus: ["meta platforms"],
  google: ["alphabet"], youtube: ["alphabet"], waymo: ["alphabet"], deepmind: ["alphabet"],
  chase: ["jpmorgan"], "j.p. morgan": ["jpmorgan"], "jp morgan": ["jpmorgan"],
  "bank of america": ["bofa", "banc of america"], merrill: ["bank of america"],
  twitter: ["x corp"], x: ["x corp", "twitter"],
  gm: ["general motors"], chevy: ["general motors"], chevrolet: ["general motors"],
  hp: ["hewlett packard", "hewlett-packard"], hpe: ["hewlett packard enterprise"],
  fedex: ["federal express"], ups: ["united parcel"],
  coke: ["coca cola", "coca-cola"], pepsi: ["pepsico"],
  walmart: ["wal-mart"], "sam's club": ["wal-mart"],
  pg: ["procter"], "p&g": ["procter"], "procter and gamble": ["procter"],
  "johnson and johnson": ["johnson & johnson"], "j&j": ["johnson & johnson"], kenvue: ["johnson & johnson", "kenvue"],
  att: ["at&t"], "at and t": ["at&t"],
  citi: ["citigroup", "citibank"], citibank: ["citigroup"],
  amex: ["american express"],
  "goldman": ["goldman sachs"],
  ibm: ["international business machines"],
  ge: ["general electric"],
  "3m": ["minnesota mining", "3m company"],
  cvs: ["cvs health", "cvs pharmacy", "aetna"],
  target: ["target corporation"],
  costco: ["costco wholesale"],
  starbucks: ["starbucks corporation"],
  nike: ["nike inc"],
  apple: ["apple inc"],
  amazon: ["amazon.com", "amazon com"],
  microsoft: ["microsoft corporation"],
  netflix: ["netflix inc"],
  tesla: ["tesla inc", "tesla motors"],
  boeing: ["the boeing"],
  delta: ["delta air lines"],
  united: ["united airlines"],
  american: ["american airlines"],
  southwest: ["southwest airlines"],
  kaiser: ["kaiser permanente", "kaiser foundation"],
  exxon: ["exxon mobil", "exxonmobil"],
  chevron: ["chevron corporation"],
};

const cache = new Map<string, EmployerCarrierHit[]>();

// Server-side aggregation (trigram-indexed): one row per employer+carrier with
// filing counts — fast on 168k filings.
async function queryTerm(term: string): Promise<EmployerCarrierHit[]> {
  const resp = await fetch(`${BASE}/rest/v1/rpc/search_employer_carriers`, {
    method: "POST",
    headers: { apikey: KEY, "Content-Type": "application/json" },
    body: JSON.stringify({ q: term }),
  });
  if (!resp.ok) return [];
  const rows = await resp.json();
  if (!Array.isArray(rows)) return [];
  return rows.map((r: any) => ({
    employerName: r.employer_name,
    carrierName: r.carrier_name,
    personsCovered: r.persons_covered ?? null,
    planYear: r.latest_year ?? null,
    filings: r.filings ?? null,
    city: r.city ?? null,
    state: r.state ?? null,
    premiumPerLife: r.premium_per_life != null ? Number(r.premium_per_life) : null,
  }));
}

// Carrier directory built from the filings database — every carrier that
// actually appears in employers' Form 5500s, with reach stats.
export interface CarrierDirectoryEntry {
  carrierName: string;
  employers: number;
  persons: number | null;
  filings: number;
}

let directoryCache: CarrierDirectoryEntry[] | null = null;

export async function fetchCarrierDirectory(): Promise<CarrierDirectoryEntry[]> {
  if (directoryCache) return directoryCache;
  try {
    const resp = await fetch(`${BASE}/rest/v1/rpc/carrier_directory_stats`, {
      method: "POST",
      headers: { apikey: KEY, "Content-Type": "application/json" },
      body: "{}",
    });
    if (!resp.ok) return [];
    const rows = await resp.json();
    directoryCache = (Array.isArray(rows) ? rows : []).map((r: any) => ({
      carrierName: r.carrier_name,
      employers: Number(r.employers) || 0,
      persons: r.persons != null ? Number(r.persons) : null,
      filings: Number(r.filings) || 0,
    }));
    return directoryCache;
  } catch {
    return [];
  }
}

/**
 * Search DOL filings for an employer's group life carrier. Tries the full term,
 * then its most distinctive word, then known legal-entity aliases (e.g.
 * "Disney" files as "TWDC Enterprises"). Returns [] when nothing matches —
 * callers fall back to a general web search.
 */
export async function lookupEmployerCarriers(employer: string): Promise<EmployerCarrierHit[]> {
  const raw = employer?.trim();
  if (!raw || raw.length < 2) return [];
  const cacheKey = raw.toLowerCase();
  const cached = cache.get(cacheKey);
  if (cached) return cached;

  // Build search attempts: full name, distinctive word, aliases.
  const cleaned = raw.toLowerCase().replace(/\b(the|inc\.?|corp\.?|corporation|company|co\.?|llc|ltd\.?)\b/g, " ").trim();
  const words = cleaned.split(/\s+/).filter(w => w.length >= 4);
  const attempts = [...new Set([
    raw.toLowerCase(),
    cleaned,
    ...(words.length ? [words.sort((a, b) => b.length - a.length)[0]] : []),
    ...(ALIASES[cleaned] ?? []),
    ...words.flatMap(w => ALIASES[w] ?? []),
  ])].filter(Boolean);

  let hits: EmployerCarrierHit[] = [];
  for (const term of attempts) {
    try {
      hits = await queryTerm(term);
    } catch { hits = []; }
    if (hits.length > 0) break;
  }
  hits = dedupeHits(hits);
  cache.set(cacheKey, hits);
  return hits;
}

// The same employer files every plan year, so raw results repeat the same
// employer+carrier pair. Keep one row per pair — the most recent plan year
// (ties broken by persons covered). Different carriers for one employer are
// kept: those are genuinely separate plans (e.g. basic vs supplemental).
function dedupeHits(hits: EmployerCarrierHit[]): EmployerCarrierHit[] {
  const best = new Map<string, EmployerCarrierHit>();
  for (const hit of hits) {
    const key =
      hit.employerName.toLowerCase().replace(/[^a-z0-9]/g, "") + "|" +
      hit.carrierName.toLowerCase().replace(/[^a-z0-9]/g, "");
    const prev = best.get(key);
    if (
      !prev ||
      (hit.planYear ?? 0) > (prev.planYear ?? 0) ||
      ((hit.planYear ?? 0) === (prev.planYear ?? 0) && (hit.personsCovered ?? 0) > (prev.personsCovered ?? 0))
    ) {
      best.set(key, hit);
    }
  }
  return [...best.values()];
}

/** Compact context block for the extractor: verified carriers per household employer. */
export async function buildVerifiedCarrierContext(employers: string[]): Promise<string> {
  const unique = [...new Set(employers.map(e => e.trim()).filter(Boolean))];
  if (unique.length === 0) return "";
  const results = await Promise.all(unique.map(async e => ({ employer: e, hits: await lookupEmployerCarriers(e) })));
  const lines = results
    .filter(r => r.hits.length > 0)
    .map(r => {
      const top = r.hits[0];
      const covered = top.personsCovered ? `${top.personsCovered.toLocaleString()} covered` : "";
      const year = top.planYear ? `${top.planYear}` : "";
      const premium = top.premiumPerLife ? `filed premium ~$${top.premiumPerLife.toFixed(2)}/life/yr` : "";
      const extra = [covered, year, premium].filter(Boolean).join(", ");
      return `- ${r.employer} (files as "${top.employerName}"): ${top.carrierName}${extra ? ` (${extra})` : ""}`;
    });
  if (lines.length === 0) return "";
  return `\n\nVERIFIED GROUP LIFE CARRIERS (U.S. DOL Form 5500 filings — AUTHORITATIVE; use these instead of web-searching):
${lines.join("\n")}
Where a filed premium/life/yr is given above, it's this employer's own actual average annual premium per
covered person, straight from their DOL filing — treat it as a real benchmark, not an estimate. Use it to
sanity-check any paystub-derived premium math: if the paystub's per-person annual premium is wildly out of
line with the filed figure (more than ~3x in either direction), say so explicitly and lower confidence
rather than silently trusting either number.`;
}
