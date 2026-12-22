import { Navbar } from "@/components/landing/Navbar";
import { Hero } from "@/components/landing/Hero";
import { ValueProp } from "@/components/landing/ValueProp";
import { CTA } from "@/components/landing/CTA";
import { CarrierBand } from "@/components/landing/CarrierBand";
import { Footer } from "@/components/landing/Footer";

export default function Landing() {
  return (
    <div className="min-h-screen">
      <Navbar />
      <main>
        <Hero />
        {/* MissingLayer removed — its problem stats duplicated the hero's stat row */}
        <ValueProp />
        <CTA />
        {/* Carrier logos band — bottom of the page, above the footer */}
        <CarrierBand />
      </main>
      <Footer />
    </div>
  );
}
