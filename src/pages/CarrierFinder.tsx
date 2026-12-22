import { useState, useMemo, useEffect } from "react";
import { Link } from "react-router-dom";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Search, ExternalLink, Phone, Globe, Building2, ArrowLeft, Shield, Star, Briefcase, Loader2 } from "lucide-react";
import { Logo } from "@/components/Logo";
import { lookupEmployerCarriers, fetchCarrierDirectory, EmployerCarrierHit, CarrierDirectoryEntry } from "@/lib/carrierLookup";
import { CarrierLogo, getDomain } from "@/components/ui/CarrierLogo";

// Comprehensive insurance carrier database
const insuranceCarriers = [
  {
    id: "1",
    name: "MetLife",
    fullName: "Metropolitan Life Insurance Company",
    types: ["Life", "Disability", "Dental", "Vision"],
    phone: "1-800-638-5433",
    website: "https://www.metlife.com",
    claimsPhone: "1-800-638-5000",
    rating: "A+",
    founded: 1868,
    headquarters: "New York, NY",
  },
  {
    id: "2",
    name: "Prudential",
    fullName: "Prudential Financial, Inc.",
    types: ["Life", "Disability", "Annuities"],
    phone: "1-800-778-2255",
    website: "https://www.prudential.com",
    claimsPhone: "1-800-778-2255",
    rating: "A+",
    founded: 1875,
    headquarters: "Newark, NJ",
  },
  {
    id: "3",
    name: "Northwestern Mutual",
    fullName: "Northwestern Mutual Life Insurance Company",
    types: ["Life", "Disability", "Long-Term Care"],
    phone: "1-866-950-4644",
    website: "https://www.northwesternmutual.com",
    claimsPhone: "1-800-388-8123",
    rating: "A++",
    founded: 1857,
    headquarters: "Milwaukee, WI",
  },
  {
    id: "4",
    name: "New York Life",
    fullName: "New York Life Insurance Company",
    types: ["Life", "Disability", "Long-Term Care", "Annuities"],
    phone: "1-800-695-8324",
    website: "https://www.newyorklife.com",
    claimsPhone: "1-800-695-8324",
    rating: "A++",
    founded: 1845,
    headquarters: "New York, NY",
  },
  {
    id: "5",
    name: "MassMutual",
    fullName: "Massachusetts Mutual Life Insurance Company",
    types: ["Life", "Disability", "Retirement"],
    phone: "1-800-272-2216",
    website: "https://www.massmutual.com",
    claimsPhone: "1-800-272-2216",
    rating: "A++",
    founded: 1851,
    headquarters: "Springfield, MA",
  },
  {
    id: "6",
    name: "Lincoln Financial",
    fullName: "Lincoln National Corporation",
    types: ["Life", "Disability", "Annuities", "Retirement"],
    phone: "1-800-454-6265",
    website: "https://www.lincolnfinancial.com",
    claimsPhone: "1-800-487-1485",
    rating: "A+",
    founded: 1905,
    headquarters: "Radnor, PA",
  },
  {
    id: "7",
    name: "Principal Financial",
    fullName: "Principal Financial Group",
    types: ["Life", "Disability", "Retirement", "Dental"],
    phone: "1-800-986-3343",
    website: "https://www.principal.com",
    claimsPhone: "1-800-986-3343",
    rating: "A+",
    founded: 1879,
    headquarters: "Des Moines, IA",
  },
  {
    id: "8",
    name: "Aflac",
    fullName: "American Family Life Assurance Company",
    types: ["Life", "Disability", "Supplemental"],
    phone: "1-800-992-3522",
    website: "https://www.aflac.com",
    claimsPhone: "1-800-992-3522",
    rating: "A+",
    founded: 1955,
    headquarters: "Columbus, GA",
  },
  {
    id: "9",
    name: "Unum",
    fullName: "Unum Group",
    types: ["Disability", "Life", "Supplemental"],
    phone: "1-800-421-0344",
    website: "https://www.unum.com",
    claimsPhone: "1-800-858-6843",
    rating: "A-",
    founded: 1848,
    headquarters: "Chattanooga, TN",
  },
  {
    id: "10",
    name: "Guardian Life",
    fullName: "The Guardian Life Insurance Company of America",
    types: ["Life", "Disability", "Dental", "Vision"],
    phone: "1-888-482-7342",
    website: "https://www.guardianlife.com",
    claimsPhone: "1-800-541-7846",
    rating: "A++",
    founded: 1860,
    headquarters: "New York, NY",
  },
  {
    id: "11",
    name: "State Farm",
    fullName: "State Farm Life Insurance Company",
    types: ["Life", "Auto", "Home", "Health"],
    phone: "1-800-782-8332",
    website: "https://www.statefarm.com",
    claimsPhone: "1-800-732-5246",
    rating: "A++",
    founded: 1922,
    headquarters: "Bloomington, IL",
  },
  {
    id: "12",
    name: "Transamerica",
    fullName: "Transamerica Life Insurance Company",
    types: ["Life", "Annuities", "Long-Term Care"],
    phone: "1-800-797-2643",
    website: "https://www.transamerica.com",
    claimsPhone: "1-800-851-7555",
    rating: "A",
    founded: 1928,
    headquarters: "Cedar Rapids, IA",
  },
  {
    id: "13",
    name: "Mutual of Omaha",
    fullName: "Mutual of Omaha Insurance Company",
    types: ["Life", "Disability", "Medicare", "Long-Term Care"],
    phone: "1-800-775-6000",
    website: "https://www.mutualofomaha.com",
    claimsPhone: "1-800-775-6000",
    rating: "A+",
    founded: 1909,
    headquarters: "Omaha, NE",
  },
  {
    id: "14",
    name: "AIG",
    fullName: "American International Group",
    types: ["Life", "Disability", "Property", "Casualty"],
    phone: "1-800-858-4765",
    website: "https://www.aig.com",
    claimsPhone: "1-877-244-0304",
    rating: "A",
    founded: 1919,
    headquarters: "New York, NY",
  },
  {
    id: "15",
    name: "Nationwide",
    fullName: "Nationwide Mutual Insurance Company",
    types: ["Life", "Auto", "Home", "Retirement"],
    phone: "1-877-669-6877",
    website: "https://www.nationwide.com",
    claimsPhone: "1-800-421-3535",
    rating: "A+",
    founded: 1926,
    headquarters: "Columbus, OH",
  },
  {
    id: "16",
    name: "John Hancock",
    fullName: "John Hancock Life Insurance Company",
    types: ["Life", "Long-Term Care", "Annuities"],
    phone: "1-800-732-5543",
    website: "https://www.johnhancock.com",
    claimsPhone: "1-800-732-5543",
    rating: "A+",
    founded: 1862,
    headquarters: "Boston, MA",
  },
  {
    id: "17",
    name: "Pacific Life",
    fullName: "Pacific Life Insurance Company",
    types: ["Life", "Annuities", "Retirement"],
    phone: "1-800-800-7681",
    website: "https://www.pacificlife.com",
    claimsPhone: "1-800-800-7681",
    rating: "A+",
    founded: 1868,
    headquarters: "Newport Beach, CA",
  },
  {
    id: "18",
    name: "Cigna",
    fullName: "Cigna Corporation",
    types: ["Life", "Disability", "Health", "Dental"],
    phone: "1-800-997-1654",
    website: "https://www.cigna.com",
    claimsPhone: "1-800-244-6224",
    rating: "A",
    founded: 1982,
    headquarters: "Bloomfield, CT",
  },
  {
    id: "19",
    name: "Aetna",
    fullName: "Aetna Inc.",
    types: ["Life", "Disability", "Health", "Dental"],
    phone: "1-800-872-3862",
    website: "https://www.aetna.com",
    claimsPhone: "1-800-872-3862",
    rating: "A",
    founded: 1853,
    headquarters: "Hartford, CT",
  },
  {
    id: "20",
    name: "Allstate",
    fullName: "Allstate Life Insurance Company",
    types: ["Life", "Auto", "Home"],
    phone: "1-800-255-7828",
    website: "https://www.allstate.com",
    claimsPhone: "1-800-255-7828",
    rating: "A+",
    founded: 1931,
    headquarters: "Northbrook, IL",
  },
];

const policyTypes = ["All", "Life", "Disability", "Health", "Dental", "Vision", "Annuities", "Long-Term Care", "Retirement"];

// "METROPOLITAN LIFE INSURANCE COMPANY" -> "Metropolitan Life Insurance Company"
function titleCase(s: string): string {
  return s.toLowerCase().replace(/\b[a-z]/g, c => c.toUpperCase()).replace(/\bOf\b/g, "of").replace(/\bAnd\b/g, "and");
}
const normName = (s: string) =>
  s.toLowerCase().replace(/\b(insurance|life|company|co|of|america|the|assurance|group|inc)\b/g, "").replace(/[^a-z0-9]/g, "");

export default function CarrierFinder() {
  const [searchQuery, setSearchQuery] = useState("");
  const [selectedType, setSelectedType] = useState("All");
  // Full carrier universe from DOL filings — merged with the curated list.
  const [dbCarriers, setDbCarriers] = useState<CarrierDirectoryEntry[]>([]);
  useEffect(() => { fetchCarrierDirectory().then(setDbCarriers); }, []);

  // Live employer → carrier search against DOL Form 5500 filings (Supabase).
  const [employerQuery, setEmployerQuery] = useState("");
  const [employerHits, setEmployerHits] = useState<EmployerCarrierHit[]>([]);
  const [employerSearching, setEmployerSearching] = useState(false);
  const [employerSearched, setEmployerSearched] = useState(false);

  useEffect(() => {
    const q = employerQuery.trim();
    if (q.length < 3) { setEmployerHits([]); setEmployerSearched(false); return; }
    setEmployerSearching(true);
    const t = setTimeout(async () => {
      try {
        const hits = await lookupEmployerCarriers(q);
        setEmployerHits(hits.slice(0, 6));
      } catch {
        setEmployerHits([]);
      } finally {
        setEmployerSearching(false);
        setEmployerSearched(true);
      }
    }, 250);
    return () => clearTimeout(t);
  }, [employerQuery]);

  const filteredCarriers = useMemo(() => {
    const curatedNorms = insuranceCarriers.map(c => [normName(c.name), normName(c.fullName)]);
    const statsFor = (c: { name: string; fullName: string }) => {
      const n1 = normName(c.name), n2 = normName(c.fullName);
      return dbCarriers.find(d => {
        const dn = normName(d.carrierName);
        return dn.includes(n1) || n1.includes(dn) || dn.includes(n2) || n2.includes(dn);
      }) ?? null;
    };
    // DB carriers not covered by a curated card become directory entries of
    // their own — the comprehensive list, straight from the filings.
    const extras = dbCarriers
      .filter(d => {
        const dn = normName(d.carrierName);
        return dn.length > 2 && !curatedNorms.some(([a, b]) => dn.includes(a) || a.includes(dn) || dn.includes(b) || b.includes(dn));
      })
      .map((d, i) => ({
        id: `db-${i}`,
        name: titleCase(d.carrierName),
        fullName: titleCase(d.carrierName),
        types: ["Life"],
        phone: null as string | null,
        website: null as string | null,
        claimsPhone: null as string | null,
        rating: null as string | null,
        founded: null as number | null,
        headquarters: null as string | null,
        stats: d,
      }));
    const enriched = [
      ...insuranceCarriers.map(c => ({ ...c, phone: c.phone as string | null, website: c.website as string | null, claimsPhone: c.claimsPhone as string | null, rating: c.rating as string | null, founded: c.founded as number | null, headquarters: c.headquarters as string | null, stats: statsFor(c) })),
      ...extras,
    ];
    return enriched.filter((carrier) => {
      const matchesSearch =
        carrier.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
        carrier.fullName.toLowerCase().includes(searchQuery.toLowerCase());
      const matchesType =
        selectedType === "All" || carrier.types.includes(selectedType);
      return matchesSearch && matchesType;
    });
  }, [searchQuery, selectedType, dbCarriers]);

  return (
    <div className="min-h-screen bg-background">
      {/* Header */}
      <header className="sticky top-0 z-50 w-full border-b border-border/40 bg-background pt-[env(safe-area-inset-top)]">
        <div className="container flex h-16 items-center justify-between">
          <Link to="/dashboard" className="flex items-center gap-2">
            <ArrowLeft className="w-4 h-4" />
            <span className="text-sm text-muted-foreground">Back to Dashboard</span>
          </Link>
          <Link to="/" className="flex items-center gap-2">
            <Logo className="h-8 w-auto" />
            <span className="font-display font-bold text-lg">Policy Blackbox</span>
          </Link>
          <div className="w-32" /> {/* Spacer for centering */}
        </div>
      </header>

      <main className="container py-8">
        {/* Hero Section */}
        <div className="text-center mb-8">
          <div className="inline-flex items-center gap-2 bg-primary/10 text-primary px-4 py-2 rounded-full text-sm font-medium mb-4">
            <Shield className="w-4 h-4" />
            Insurance Carrier Directory
          </div>
          <h1 className="font-display text-3xl md:text-4xl font-bold mb-4">
            Find Your Insurance Carrier
          </h1>
          <p className="text-muted-foreground max-w-2xl mx-auto">
            Search our comprehensive database of insurance carriers to find contact information,
            claims numbers, and policy details for major insurers.
          </p>
        </div>

        {/* Employer → carrier search (DOL Form 5500 filings) */}
        <div className="max-w-3xl mx-auto mb-10">
          <div className="rounded-2xl border border-primary/25 bg-primary/5 p-5">
            <div className="flex items-center gap-2 mb-1">
              <Briefcase className="w-4 h-4 text-primary" />
              <h2 className="font-display font-semibold">Who insures your employer?</h2>
            </div>
            <p className="text-sm text-muted-foreground mb-3">
              Search U.S. Department of Labor filings to find the group life carrier behind an employer's benefits.
            </p>
            <div className="relative">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              {employerSearching && (
                <Loader2 className="absolute right-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground animate-spin" />
              )}
              <Input
                type="text"
                placeholder="Your employer's name…"
                value={employerQuery}
                onChange={(e) => setEmployerQuery(e.target.value)}
                className="pl-10 h-11 rounded-xl"
              />
            </div>

            {employerHits.length > 0 && (
              <div className="mt-3 space-y-2">
                {employerHits.map((hit, i) => {
                  const domain = getDomain(hit.carrierName);
                  const carrierUrl = domain
                    ? `https://${domain}`
                    : `https://www.google.com/search?q=${encodeURIComponent(hit.carrierName + " life insurance")}`;
                  return (
                    <div key={i} className="flex items-center justify-between gap-3 rounded-xl bg-card border border-border px-3 py-2.5">
                      <div className="min-w-0 flex-1">
                        <p className="text-sm font-medium break-words">{hit.employerName}</p>
                        <p className="text-xs text-muted-foreground break-words">
                          {hit.carrierName}
                          {hit.personsCovered ? ` · ${hit.personsCovered.toLocaleString()} covered` : ""}
                          {hit.filings ? ` · ${hit.filings} filing${hit.filings === 1 ? "" : "s"}` : ""}
                          {hit.planYear ? ` · latest ${hit.planYear}` : ""}
                        </p>
                      </div>
                      {/* Straight to the carrier's site — that's where the user's group coverage info lives */}
                      <a
                        href={carrierUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="flex items-center gap-2 shrink-0 rounded-lg border border-border px-2.5 py-1.5 hover:border-primary/40 transition-colors"
                      >
                        <CarrierLogo carrier={hit.carrierName} className="w-6 h-6 rounded" />
                        <span className="text-xs font-medium text-primary hidden sm:inline">Visit site</span>
                        <ExternalLink className="w-3.5 h-3.5 text-primary" />
                      </a>
                    </div>
                  );
                })}
                <p className="text-[11px] text-muted-foreground">Source: U.S. DOL Form 5500 / Schedule A filings. Verify with HR before filing a claim.</p>
              </div>
            )}

            {employerSearched && !employerSearching && employerHits.length === 0 && employerQuery.trim().length >= 3 && (
              <p className="mt-3 text-sm text-muted-foreground">
                No filing found under that name. Large companies often file under a parent or
                legal entity name. Try another word from the company's legal name, or ask HR
                for the plan's Summary Plan Description.
              </p>
            )}
          </div>
        </div>

        {/* Search Section */}
        <div className="max-w-3xl mx-auto mb-8">
          <div className="relative">
            <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
            <Input
              type="text"
              placeholder="Search by carrier name..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="pl-12 h-14 text-lg rounded-xl border-2 focus:border-primary"
            />
          </div>

          {/* Policy Type Filters */}
          <div className="flex flex-wrap gap-2 mt-4 justify-center">
            {policyTypes.map((type) => (
              <Button
                key={type}
                variant={selectedType === type ? "default" : "outline"}
                size="sm"
                onClick={() => setSelectedType(type)}
                className="rounded-full"
              >
                {type}
              </Button>
            ))}
          </div>
        </div>

        {/* Results Count */}
        <div className="mb-6">
          <p className="text-muted-foreground">
            Showing <span className="font-semibold text-foreground">{filteredCarriers.length}</span> carriers
          </p>
        </div>

        {/* Carrier Grid */}
        <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
          {filteredCarriers.map((carrier) => (
            <Card key={carrier.id} className="hover:border-primary/50 transition-colors">
              <CardHeader className="pb-3">
                <div className="flex items-start justify-between">
                  <div className="flex items-center gap-3 min-w-0">
                    <CarrierLogo
                      carrier={carrier.fullName || carrier.name}
                      className="w-10 h-10 rounded-lg shrink-0"
                      fallback={<Building2 className="w-5 h-5 text-primary/60" />}
                    />
                    <div className="min-w-0">
                      <CardTitle className="text-lg font-semibold">{carrier.name}</CardTitle>
                      <p className="text-sm text-muted-foreground line-clamp-1">{carrier.fullName}</p>
                    </div>
                  </div>
                  {carrier.rating && (
                    <div className="flex items-center gap-1 bg-success/10 text-success px-2 py-1 rounded-full text-xs font-medium">
                      <Star className="w-3 h-3 fill-current" />
                      {carrier.rating}
                    </div>
                  )}
                </div>
              </CardHeader>
              <CardContent className="space-y-4">
                {/* Policy Types */}
                <div className="flex flex-wrap gap-1">
                  {carrier.types.map((type) => (
                    <Badge key={type} variant="secondary" className="text-xs">
                      {type}
                    </Badge>
                  ))}
                </div>

                {/* Reach — straight from DOL filings */}
                {carrier.stats && (
                  <p className="text-xs text-muted-foreground">
                    {carrier.stats.persons ? `Covers ${carrier.stats.persons.toLocaleString()} people` : `${carrier.stats.filings.toLocaleString()} filings`}
                    {carrier.stats.employers ? ` across ${carrier.stats.employers.toLocaleString()} employers on file` : ""}
                  </p>
                )}

                {/* Contact Info */}
                <div className="space-y-2 text-sm">
                  {carrier.headquarters && (
                    <div className="flex items-center gap-2 text-muted-foreground">
                      <Building2 className="w-4 h-4" />
                      <span>{carrier.headquarters}</span>
                    </div>
                  )}
                  {carrier.phone && (
                    <div className="flex items-center gap-2">
                      <Phone className="w-4 h-4 text-muted-foreground" />
                      <a href={`tel:${carrier.phone}`} className="text-primary hover:underline">
                        {carrier.phone}
                      </a>
                    </div>
                  )}
                  {carrier.claimsPhone && carrier.claimsPhone !== carrier.phone && (
                    <div className="flex items-center gap-2">
                      <Phone className="w-4 h-4 text-muted-foreground" />
                      <span className="text-muted-foreground">Claims:</span>
                      <a href={`tel:${carrier.claimsPhone}`} className="text-primary hover:underline">
                        {carrier.claimsPhone}
                      </a>
                    </div>
                  )}
                </div>

                {/* Website Link */}
                <Button variant="outline" size="sm" className="w-full gap-2" asChild>
                  <a
                    href={carrier.website ?? (getDomain(carrier.fullName) ? `https://${getDomain(carrier.fullName)}` : `https://www.google.com/search?q=${encodeURIComponent(carrier.fullName + " life insurance")}`)}
                    target="_blank" rel="noopener noreferrer"
                  >
                    <Globe className="w-4 h-4" />
                    {carrier.website ?? getDomain(carrier.fullName) ? "Visit Website" : "Search Carrier"}
                    <ExternalLink className="w-3 h-3" />
                  </a>
                </Button>
              </CardContent>
            </Card>
          ))}
        </div>

        {/* No Results */}
        {filteredCarriers.length === 0 && (
          <div className="text-center py-12">
            <Search className="w-12 h-12 text-muted-foreground mx-auto mb-4" />
            <h3 className="text-lg font-semibold mb-2">No carriers found</h3>
            <p className="text-muted-foreground">
              Try adjusting your search or filter criteria
            </p>
          </div>
        )}
      </main>
    </div>
  );
}
