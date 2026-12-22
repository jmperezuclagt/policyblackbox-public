import { useState } from "react";
import { Building2 } from "lucide-react";
import { cn } from "@/lib/utils";

// Carrier name fragment → clearbit domain
// Keys are lowercase fragments; first match wins
const CARRIER_DOMAINS: [string, string][] = [
  ["new york life", "nylife.com"],
  ["nylife", "nylife.com"],
  ["nyl", "nylife.com"],
  ["metlife", "metlife.com"],
  ["met life", "metlife.com"],
  ["metropolitan life", "metlife.com"],
  ["metropolitan", "metlife.com"],
  ["massmutual", "massmutual.com"],
  ["mass mutual", "massmutual.com"],
  ["massachusetts mutual", "massmutual.com"],
  ["prudential", "prudential.com"],
  ["northwestern mutual", "northwesternmutual.com"],
  ["nwm", "northwesternmutual.com"],
  ["guardian life", "guardianlife.com"],
  ["the guardian", "guardianlife.com"],
  ["transamerica", "transamerica.com"],
  ["lincoln financial", "lfg.com"],
  ["lincoln benefit", "lfg.com"],
  ["john hancock", "johnhancock.com"],
  ["principal life", "principal.com"],
  ["principal financial", "principal.com"],
  ["sun life", "sunlife.com"],
  ["nationwide", "nationwide.com"],
  ["state farm", "statefarm.com"],
  ["allstate", "allstate.com"],
  ["pacific life", "pacificlife.com"],
  ["penn mutual", "pennmutual.com"],
  ["mutual of omaha", "mutualofomaha.com"],
  ["banner life", "lgamerica.com"],
  ["legal & general", "lgamerica.com"],
  ["legal and general", "lgamerica.com"],
  ["protective life", "protective.com"],
  ["protective", "protective.com"],
  ["american general", "aig.com"],
  ["aig life", "aig.com"],
  ["unum", "unum.com"],
  ["globe life", "globelifeinsurance.com"],
  ["colonial penn", "colonialpenn.com"],
  ["gerber life", "gerberlife.com"],
  ["sbli", "sbli.com"],
  ["savings bank life", "sbli.com"],
  ["securian", "securian.com"],
  ["minnesota life", "securian.com"],
  // Common DOL Schedule A group-life underwriters (legal names differ from brands)
  ["life insurance company of north america", "cigna.com"], // LINA = Cigna group
  ["lina", "cigna.com"],
  ["lincoln national", "lfg.com"],
  ["standard insurance", "standard.com"],
  ["the standard", "standard.com"],
  ["reliance standard", "reliancestandard.com"],
  ["symetra", "symetra.com"],
  ["dearborn", "bcbsil.com"],
  ["continental american", "aflac.com"], // Aflac group
  ["aflac", "aflac.com"],
  ["trustmark", "trustmarkbenefits.com"],
  ["zurich", "zurichna.com"],
  ["boston mutual", "bostonmutual.com"],
  ["mutual of america", "mutualofamerica.com"],
  ["anthem life", "anthem.com"],
  ["dearborn national", "bcbsil.com"],
  ["voya", "voya.com"],
  ["genworth", "genworth.com"],
  ["north american company", "northamericancompany.com"],
  ["north american life", "northamericancompany.com"],
  ["american national", "anico.com"],
  ["united of omaha", "mutualofomaha.com"],
  ["cigna", "cigna.com"],
  ["aetna", "aetna.com"],
  ["equitable", "equitable.com"],
  ["axa", "axa.com"],
  ["national life", "nationallife.com"],
  ["ohio national", "ohionational.com"],
  ["midland national", "midlandnational.com"],
  ["american equity", "american-equity.com"],
  ["primerica", "primerica.com"],
  ["fidelity life", "fidelitylife.com"],
  ["american family", "amfam.com"],
  ["farmers", "farmers.com"],
  ["usaa", "usaa.com"],
  ["tiaa", "tiaa.org"],
  ["teachers insurance", "tiaa.org"],
  ["hartford", "thehartford.com"],
  ["the hartford", "thehartford.com"],
  ["cmfg", "cmfg.com"],
  ["cuna mutual", "cunamutual.com"],
  ["assurity", "assurity.com"],
  ["american united", "americanunitedlife.com"],
  ["foresters", "foresters.com"],
  ["royal arcanum", "royalarcanum.com"],
];

export function getDomain(carrier: string): string | null {
  const lower = carrier.toLowerCase();
  for (const [fragment, domain] of CARRIER_DOMAINS) {
    if (lower.includes(fragment)) return domain;
  }
  return null;
}

interface CarrierLogoProps {
  carrier: string;
  className?: string;
  fallback?: React.ReactNode;
}

// Logo sources in preference order — DuckDuckGo has the best coverage/quality,
// Google's favicon service is the backup. If both fail we show the fallback icon.
function logoSources(domain: string): string[] {
  return [
    // Our own proxy first — ad-blockers block the favicon services outright.
    `${import.meta.env.VITE_SUPABASE_URL}/functions/v1/logo-proxy?domain=${domain}`,
    `https://icons.duckduckgo.com/ip3/${domain}.ico`,
    `https://t2.gstatic.com/faviconV2?client=SOCIAL&type=FAVICON&fallback_opts=TYPE,SIZE,URL&url=https://${domain}&size=256`,
  ];
}

export function CarrierLogo({ carrier, className, fallback }: CarrierLogoProps) {
  const [sourceIdx, setSourceIdx] = useState(0);
  const domain = getDomain(carrier);
  const sources = domain ? logoSources(domain) : [];

  if (!domain || sourceIdx >= sources.length) {
    return (
      <div className={cn("flex items-center justify-center rounded-[inherit] bg-primary/10", className)}>
        {fallback ?? <Building2 className="w-5 h-5 text-primary/60" />}
      </div>
    );
  }

  return (
    <div
      className={cn(
        "flex items-center justify-center overflow-hidden rounded-[inherit] bg-[#F4F1EA] ring-1 ring-black/10",
        className,
      )}
    >
      <img
        src={sources[sourceIdx]}
        alt={carrier}
        className="w-full h-full object-contain p-[18%]"
        onError={() => setSourceIdx(i => i + 1)}
        loading="lazy"
      />
    </div>
  );
}
