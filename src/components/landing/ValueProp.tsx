import { Eye, TrendingUp, Users, FileSearch, Lock } from "lucide-react";
import { Reveal } from "@/components/Reveal";

const features = [
  {
    icon: FileSearch,
    title: "AI Document Parsing",
    description: "Upload any policy document — every detail extracted automatically.",
    color: "bg-warning/10 text-warning",
  },
  {
    icon: Eye,
    title: "Total Visibility",
    description: "All policies unified — your complete coverage picture across every carrier.",
    color: "bg-accent/10 text-accent",
  },
  {
    icon: TrendingUp,
    title: "Coverage Health Score",
    description: "An intelligent score revealing continuity, portability, and efficiency gaps.",
    color: "bg-primary/10 text-primary",
  },
  {
    icon: Users,
    title: "Family Portfolio",
    description: "Every family member's coverage side by side — no one falls through the cracks.",
    color: "bg-accent/10 text-accent",
  },
];

const steps = [
  { n: "STEP 01", title: "Tell us about you", body: "Employer + pay — your first coverage estimate in seconds, no documents." },
  { n: "STEP 02", title: "Upload your documents", body: "Paystubs, W-2s, policies, even screenshots — AI confirms the exact numbers." },
  { n: "STEP 03", title: "Connect your bank", body: "Spot the premiums you're already paying and catch policies you forgot about." },
];

export function ValueProp() {
  return (
    <section className="py-10 px-4 bg-background">
      <div className="max-w-3xl mx-auto">
        {/* HOW IT WORKS — Midnight process cells */}
        <div className="mb-14">
          <div className="text-xs font-semibold tracking-[0.14em] text-accent mb-2">HOW IT WORKS</div>
          <h2 className="font-display text-3xl sm:text-4xl font-bold text-foreground mb-8">
            Three steps. Total picture.
          </h2>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
            {steps.map((s, i) => (
              <Reveal key={s.n} delay={i * 90}><div className="glass-card p-6 h-full">
                <div className="text-xs font-semibold tracking-[0.1em] text-accent">{s.n}</div>
                <h3 className="font-display font-semibold text-lg text-foreground mt-3 mb-1.5">{s.title}</h3>
                <p className="text-sm text-muted-foreground">{s.body}</p>
              </div></Reveal>
            ))}
          </div>
        </div>

        {/* Section header */}
        <div className="text-center mb-7">
          <h2 className="font-display text-3xl sm:text-4xl font-bold mb-2 text-foreground">
            Your insurance, finally{" "}
            <span className="text-gradient-gold">under control</span>
          </h2>
        </div>

        {/* Compact feature rows */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          {features.map((feature) => (
            <div
              key={feature.title}
              className="flex items-start gap-3.5 bg-card rounded-xl px-4 py-3.5 border border-border"
            >
              <div className={`w-10 h-10 shrink-0 rounded-xl flex items-center justify-center ${feature.color}`}>
                <feature.icon className="w-5 h-5" />
              </div>
              <div className="min-w-0">
                <h3 className="font-display font-semibold text-sm text-foreground">{feature.title}</h3>
                <p className="text-xs text-muted-foreground leading-relaxed mt-0.5">{feature.description}</p>
              </div>
            </div>
          ))}
        </div>

        {/* Security one-liner */}
        <p className="flex items-center justify-center gap-1.5 text-xs text-muted-foreground mt-5">
          <Lock className="w-3.5 h-3.5" />
          Encrypted in transit and at rest. We never sell your information.
        </p>

      </div>
    </section>
  );
}
