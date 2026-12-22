import { Button } from "@/components/ui/button";
import { ArrowRight } from "lucide-react";
import { Link } from "react-router-dom";

export function CTA() {
  return (
    <section className="py-8 px-4 bg-background">
      <div className="max-w-4xl mx-auto">
        {/* Full-bleed CTA card */}
        <div className="relative overflow-hidden rounded-3xl bg-background p-8 sm:p-12 text-center">
          {/* Glow blobs */}
          <div className="absolute top-0 left-1/4 w-72 h-72 bg-primary/25 rounded-full blur-[80px] pointer-events-none" />
          <div className="absolute bottom-0 right-1/4 w-72 h-72 bg-primary/20 rounded-full blur-[80px] pointer-events-none" />

          <div className="relative z-10">
            <span className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-primary/15 border border-primary/25 text-primary text-sm font-semibold mb-6">
              <span className="w-2 h-2 rounded-full bg-primary" />
              Free to start — no credit card
            </span>

            <h2 className="font-display text-3xl sm:text-4xl md:text-5xl font-bold text-white mb-4 leading-tight">
              Take control of your{" "}
              <span className="text-gradient-gold">coverage today</span>
            </h2>

            <p className="text-white/50 mb-7 max-w-md mx-auto text-base sm:text-lg">
              Start with just your employer — no documents needed. Have policies of your own? Add them and see everything together.
            </p>

            <div className="flex flex-col sm:flex-row gap-3 justify-center">
              <Link to="/login">
                <Button variant="gold" size="lg" className="w-full sm:w-auto text-base px-10 h-13 rounded-xl animate-glow-pulse">
                  Get Started Free
                  <ArrowRight className="w-5 h-5" />
                </Button>
              </Link>
              <Link to="/demo">
                <Button size="lg" className="w-full sm:w-auto text-base px-8 h-13 rounded-xl bg-white/10 border border-white/20 text-white hover:bg-white/20 transition-all">
                  See Demo First
                </Button>
              </Link>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
