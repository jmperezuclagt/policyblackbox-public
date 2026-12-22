import { useEffect, useRef, useState } from "react";

/** Midnight count-up: eases a number from 0 to target on mount / target change. */
export function useCountUp(target: number, duration = 1400): number {
  const [value, setValue] = useState(0);
  const last = useRef<number | null>(null);

  useEffect(() => {
    if (last.current === target) return;
    last.current = target;
    const from = 0;
    const t0 = performance.now();
    let raf = 0;
    const tick = (t: number) => {
      const p = Math.min(1, (t - t0) / duration);
      setValue(from + (target - from) * (1 - Math.pow(1 - p, 3)));
      if (p < 1) raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [target, duration]);

  return value;
}
