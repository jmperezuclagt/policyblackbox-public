import { useEffect, useRef, useState } from "react";
import { Button } from "@/components/ui/button";
import { Link } from "react-router-dom";

const stats = [
  {
    value: "$16B+",
    label: "in lost life insurance and annuity benefits matched for consumers since 2016.",
    source: "NAIC Life Insurance Policy Locator, as of July 31, 2026",
    href: "https://content.naic.org/article/naic-life-insurance-policy-locator-tool-helps-match-consumers-more-16-billion-lost-and-unclaimed",
  },
  {
    value: "36%",
    label: "of U.S. workers are not fully aware they have life insurance through their employer.",
    source: "LIMRA 2025 Insurance Barometer / workplace benefits research",
    href: "https://www.limra.com/siteassets/newsroom/liam/2025/2025_facts_about_life_insurance_workplace_benefits.pdf",
  },
  {
    value: "19%",
    label: "of insured Americans hold both personal and workplace life insurance — coverage that only makes sense viewed together.",
    source: "LIMRA / Life Happens 2025 Insurance Barometer Study",
    href: "https://lifehappens.org/blog/research_years/2025/",
  },
];

// Demo household used on /demo: John $900k + Sarah $825k + Emily $50k = $1.775M.
const HERO_MEMBERS = [
  { init: "JS", name: "John", coverage: 900_000, policies: 3, score: 74, color: "#C98A1E" },
  { init: "SS", name: "Sarah", coverage: 825_000, policies: 2, score: 81, color: "#3F6B54" },
  { init: "ES", name: "Emily", coverage: 50_000, policies: 1, score: 88, color: "#4A6FA5" },
];
const HERO_COVERAGE = HERO_MEMBERS.reduce((sum, p) => sum + p.coverage, 0);
const HERO_SCORE = Math.round(
  HERO_MEMBERS.reduce((sum, p) => sum + p.score * p.coverage, 0) / HERO_COVERAGE,
);

function formatCoverageMillions(amount: number): string {
  const millions = amount / 1_000_000;
  const hundredths = Math.round(millions * 100) / 100;
  return Math.abs(millions - hundredths) < 0.0005 ? hundredths.toFixed(2) : millions.toFixed(3);
}

// Count-up that starts near the final figure so mid-animation frames never
// flash misleadingly low totals (e.g. $0.50M) or scores (e.g. 14).
function useCountUp(target: number, duration = 1500, startRatio = 0.82) {
  const startValue = target * startRatio;
  const [value, setValue] = useState(startValue);
  const started = useRef(false);
  useEffect(() => {
    if (started.current) return;
    started.current = true;
    const t0 = performance.now();
    const tick = (t: number) => {
      const p = Math.min(1, (t - t0) / duration);
      const eased = 1 - Math.pow(1 - p, 3);
      setValue(startValue + (target - startValue) * eased);
      if (p < 1) requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }, [target, duration, startValue]);
  return value;
}

export function Hero() {
  const coverage = useCountUp(HERO_COVERAGE);
  const score = useCountUp(HERO_SCORE, 1800, 0.78);
  const RING_C = 238; // 2πr for r=38

  return (
    <section className="relative min-h-[92vh] flex flex-col justify-center px-6 pt-[calc(env(safe-area-inset-top)+5rem)] pb-16 bg-background overflow-hidden">
      {/* Midnight glow backdrop */}
      <div className="pointer-events-none absolute -top-40 right-[-10%] w-[640px] h-[640px] rounded-full opacity-60"
           style={{ background: "var(--gradient-glow)" }} />
      <div className="pointer-events-none absolute bottom-[-30%] left-[-15%] w-[520px] h-[520px] rounded-full opacity-40"
           style={{ background: "var(--gradient-glow)" }} />

      <div className="relative max-w-6xl mx-auto w-full grid lg:grid-cols-[1.1fr_1fr] gap-12 items-center">
        <div>
          <h1 className="font-display text-5xl sm:text-7xl font-bold text-foreground tracking-tight leading-[1.02] mb-6">
            All your life insurance,<br />
            <span className="text-gradient-anim">in one place.</span>
          </h1>

          <p className="text-muted-foreground text-lg max-w-md mb-9 leading-relaxed">
            Work coverage and personal policies — tracked, totaled, and clearly explained. Start with nothing but your employer's name.
          </p>

          <div className="flex items-center gap-5">
            <Link to="/login">
              <Button variant="gold" className="h-12 px-9 rounded-xl text-base">
                Get started free
              </Button>
            </Link>
            <Link to="/demo" className="text-muted-foreground hover:text-foreground font-semibold text-sm">
              View demo →
            </Link>
          </div>

          <div className="mt-12 grid sm:grid-cols-3 gap-5 border-t border-border pt-6">
            {stats.map((s) => (
              <p key={s.label} className="text-sm leading-relaxed text-muted-foreground">
                <span className="font-display text-2xl sm:text-3xl font-bold text-primary tabular-nums block mb-1">{s.value}</span>
                {s.label}{" "}
                <a
                  href={s.href}
                  target="_blank"
                  rel="noreferrer"
                  className="text-xs text-muted-foreground/80 underline underline-offset-2 hover:text-foreground"
                >
                  {s.source}
                </a>
              </p>
            ))}
          </div>
        </div>

        {/* Floating glass dashboard — the product, right in the hero */}
        <div className="glass-card p-6 animate-[float_7s_ease-in-out_infinite]">
          <div className="rounded-2xl p-5 mb-4" style={{ background: "linear-gradient(150deg, #231C15, #3A2A1C)" }}>
            <div className="text-xs font-medium text-white/60">Total coverage</div>
            <div className="font-display text-4xl font-bold mt-1 tabular-nums" style={{ color: "#F7C9A6" }}>
              ${formatCoverageMillions(coverage)}M
            </div>
            <div className="inline-flex items-center gap-2 mt-4 rounded-full px-3 py-1 text-xs"
                 style={{ background: "rgba(255,255,255,.1)", color: "#F7C9A6" }}>
              ● {HERO_MEMBERS.length} people protected · 1 gap to review
            </div>
          </div>

          <div className="flex items-center gap-4 mb-4">
            <div className="relative flex items-center justify-center shrink-0">
              <svg className="w-[92px] h-[92px] -rotate-90" viewBox="0 0 96 96">
                <circle cx="48" cy="48" r="38" fill="none" strokeWidth="9" className="stroke-muted" />
                <circle cx="48" cy="48" r="38" fill="none" strokeWidth="9" strokeLinecap="round"
                        stroke="hsl(var(--accent))"
                        strokeDasharray={RING_C}
                        strokeDashoffset={RING_C - (RING_C * score) / 100} />
              </svg>
              <div className="absolute font-display font-bold text-2xl tabular-nums">{Math.round(score)}</div>
            </div>
            <div>
              <div className="font-semibold">Household Health</div>
              <div className="text-sm text-muted-foreground">Healthy · top 20%</div>
            </div>
          </div>

          <div className="space-y-2">
            {HERO_MEMBERS.map(p => (
              <div key={p.init} className="flex items-center gap-3 rounded-xl border border-border bg-card px-3.5 py-2.5">
                <div className="w-9 h-9 rounded-full flex items-center justify-center text-white text-xs font-bold shrink-0"
                     style={{ background: p.color }}>{p.init}</div>
                <div className="flex-1 min-w-0">
                  <div className="text-sm font-semibold">{p.name}</div>
                  <div className="text-xs text-muted-foreground">
                    ${Math.round(p.coverage / 1000)}k · {p.policies} {p.policies === 1 ? "policy" : "policies"}
                  </div>
                </div>
                <div className="font-display font-bold tabular-nums" style={{ color: "#E9B36A" }}>{p.score}</div>
              </div>
            ))}
            <div className="rounded-xl px-3.5 py-2.5 text-xs font-semibold"
                 style={{ background: "hsl(18 100% 64% / 0.12)", color: "hsl(18 100% 68%)" }}>
              ▲ 1 coverage gap to review
            </div>
          </div>
        </div>
      </div>

    </section>
  );
}
