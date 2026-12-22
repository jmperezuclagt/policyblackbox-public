import { useEffect, useRef, useState } from "react";
import { formatCurrency } from "@/lib/mockData";
import { cn } from "@/lib/utils";

/**
 * A currency figure that rolls up from $0 to its value the first time it
 * scrolls into view — then holds. Respects reduced-motion (renders instantly).
 */
export function AnimatedCurrency({
  value,
  className,
  duration = 1100,
}: {
  value: number;
  className?: string;
  duration?: number;
}) {
  const ref = useRef<HTMLSpanElement>(null);
  const [display, setDisplay] = useState(0);
  const played = useRef(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;

    const reduce = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
    if (reduce) { setDisplay(value); return; }

    const run = () => {
      if (played.current) return;
      played.current = true;
      const t0 = performance.now();
      let raf = 0;
      const tick = (t: number) => {
        const p = Math.min(1, (t - t0) / duration);
        setDisplay(value * (1 - Math.pow(1 - p, 3)));
        if (p < 1) raf = requestAnimationFrame(tick);
      };
      raf = requestAnimationFrame(tick);
      return () => cancelAnimationFrame(raf);
    };

    const io = new IntersectionObserver(
      (entries) => entries.forEach((e) => { if (e.isIntersecting) { run(); io.disconnect(); } }),
      { threshold: 0.35 },
    );
    io.observe(el);
    return () => io.disconnect();
    // Re-arm if the underlying value changes (e.g. edited policy).
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [value, duration]);

  return (
    <span ref={ref} className={cn("tabular-nums", className)}>
      {formatCurrency(Math.round(display))}
    </span>
  );
}
