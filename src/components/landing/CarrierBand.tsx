import { CarrierLogo } from "@/components/ui/CarrierLogo";
import { Reveal } from "@/components/Reveal";

// Carriers whose policies the app can organize from uploaded documents.
// Premium detection uses bank transactions via Plaid — not carrier APIs.
const CARRIERS = [
  "MassMutual", "New York Life", "Northwestern Mutual", "MetLife",
  "Prudential", "John Hancock", "Lincoln Financial", "Principal Financial",
  "Transamerica", "Nationwide",
];

export function CarrierBand() {
  return (
    <section className="py-12 px-4 bg-background border-t border-border/60">
      <div className="max-w-4xl mx-auto text-center">
        <Reveal>
          <div className="text-[11px] font-semibold tracking-[0.14em] text-muted-foreground mb-6">
            SUPPORTS POLICIES FROM THE CARRIERS YOU ALREADY USE
          </div>
          <div className="flex flex-wrap items-center justify-center gap-x-7 gap-y-4">
            {CARRIERS.map((name) => (
              <div key={name} className="flex items-center gap-2 opacity-80 hover:opacity-100 transition-opacity">
                <CarrierLogo carrier={name} className="w-6 h-6 rounded-md shrink-0" />
                <span className="font-display font-semibold text-sm text-foreground whitespace-nowrap">{name}</span>
              </div>
            ))}
          </div>
          <p className="text-xs text-muted-foreground mt-6">
            Upload documents from these carriers and 75+ more. Optional bank linking via{" "}
            <span className="font-semibold text-foreground">Plaid</span>
            {" "}can detect premium payments — Policy Blackbox does not connect to carrier systems.
          </p>
        </Reveal>
      </div>
    </section>
  );
}
