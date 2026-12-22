import { AlertTriangle, FileX, Users } from "lucide-react";

const stats = [
  {
    icon: AlertTriangle,
    value: "41%",
    label: "Coverage Blind Spots",
    description: "of adults aren't knowledgeable about their own life insurance",
    accent: "text-primary",
    bg: "bg-primary/10",
  },
  {
    icon: Users,
    value: "19%",
    label: "Scattered Coverage",
    description: "hold policies from more than one source — easy to lose track of",
    accent: "text-warning",
    bg: "bg-warning/10",
  },
  {
    icon: FileX,
    value: "$6B+",
    label: "Unclaimed Benefits",
    description: "reunited with families since 2016 — and much more is still lost",
    accent: "text-primary",
    bg: "bg-primary/10",
  },
];

export function MissingLayer() {
  return (
    <section className="py-12 px-4 bg-background">
      <div className="max-w-6xl mx-auto">
        <div className="text-center mb-8">
          <p className="text-sm font-semibold text-primary uppercase tracking-widest mb-3">
            The problem
          </p>
          <h2 className="font-display text-3xl sm:text-4xl md:text-5xl font-bold mb-4 text-white">
            The missing layer of finance
          </h2>
          <p className="text-white/50 max-w-xl mx-auto text-base sm:text-lg">
            Life insurance is the most important financial product families own — yet the most neglected.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {stats.map((stat) => (
            <div
              key={stat.label}
              className="bg-white/5 rounded-2xl p-8 border border-white/10 hover:border-white/20 transition-all duration-300 text-center"
            >
              <div className={`w-14 h-14 rounded-2xl ${stat.bg} flex items-center justify-center mb-5 mx-auto`}>
                <stat.icon className={`w-7 h-7 ${stat.accent}`} />
              </div>
              <p className={`font-display text-5xl font-bold mb-2 ${stat.accent}`}>{stat.value}</p>
              <h3 className="font-display font-semibold text-sm mb-2 text-white">{stat.label}</h3>
              <p className="text-xs text-white/40 leading-relaxed">{stat.description}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
