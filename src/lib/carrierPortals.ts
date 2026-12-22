// Curated "grab it yourself" directory: the carriers people actually hold life
// policies with, linking to the site where they can log in and screenshot their
// policy summary. Homepages only (login paths churn; a "Log in" button doesn't).
// The guided flow tells the user what to do once they're signed in.

export interface CarrierPortal {
  name: string;
  url: string;
  /** Extra hint shown for carriers whose portal is easy to get lost in. */
  tip?: string;
}

export const CARRIER_PORTALS: CarrierPortal[] = [
  { name: "MetLife", url: "https://www.metlife.com", tip: "MyBenefits shows employer coverage" },
  { name: "Prudential", url: "https://www.prudential.com" },
  { name: "New York Life", url: "https://www.newyorklife.com" },
  { name: "Northwestern Mutual", url: "https://www.northwesternmutual.com" },
  { name: "MassMutual", url: "https://www.massmutual.com" },
  { name: "Lincoln Financial", url: "https://www.lincolnfinancial.com" },
  { name: "Principal", url: "https://www.principal.com" },
  { name: "Guardian Life", url: "https://www.guardianlife.com" },
  { name: "Securian Financial", url: "https://www.securian.com" },
  { name: "The Standard", url: "https://www.standard.com" },
  { name: "Unum", url: "https://www.unum.com" },
  { name: "Voya Financial", url: "https://www.voya.com" },
  { name: "The Hartford", url: "https://www.thehartford.com" },
  { name: "Sun Life", url: "https://www.sunlife.com/us" },
  { name: "Reliance Standard", url: "https://www.reliancestandard.com" },
  { name: "Transamerica", url: "https://www.transamerica.com" },
  { name: "Banner Life / Legal & General", url: "https://www.lgamerica.com" },
  { name: "Protective Life", url: "https://www.protective.com" },
  { name: "Pacific Life", url: "https://www.pacificlife.com" },
  { name: "John Hancock", url: "https://www.johnhancock.com" },
  { name: "Corebridge (AIG)", url: "https://www.corebridgefinancial.com" },
  { name: "Symetra", url: "https://www.symetra.com" },
  { name: "Mutual of Omaha", url: "https://www.mutualofomaha.com" },
  { name: "Aflac", url: "https://www.aflac.com" },
  { name: "Globe Life", url: "https://www.globelifeinsurance.com" },
  { name: "Primerica", url: "https://www.primerica.com" },
  { name: "State Farm", url: "https://www.statefarm.com" },
  { name: "Allstate", url: "https://www.allstate.com" },
  { name: "Farmers Insurance", url: "https://www.farmers.com" },
  { name: "Nationwide", url: "https://www.nationwide.com" },
  { name: "USAA", url: "https://www.usaa.com" },
  { name: "AAA Life", url: "https://www.aaalife.com" },
  { name: "Gerber Life", url: "https://www.gerberlife.com" },
  { name: "Colonial Penn", url: "https://www.colonialpenn.com" },
  { name: "Brighthouse Financial", url: "https://www.brighthousefinancial.com" },
  { name: "Ameriprise / RiverSource", url: "https://www.riversource.com" },
  { name: "Thrivent", url: "https://www.thrivent.com" },
  { name: "Penn Mutual", url: "https://www.pennmutual.com" },
  { name: "Ohio National", url: "https://www.ohionational.com" },
  { name: "Midland National", url: "https://www.midlandnational.com" },
  { name: "FEGLI (federal employees)", url: "https://www.opm.gov/life", tip: "Coverage shows on your LES / OPM records" },
];

export function searchPortals(query: string): CarrierPortal[] {
  const q = query.trim().toLowerCase();
  if (!q) return CARRIER_PORTALS;
  return CARRIER_PORTALS.filter(c => c.name.toLowerCase().includes(q));
}
