// Subtle UI sound effects — synthesized live with the Web Audio API. No audio
// files, no licensing: every tone is generated from oscillators, so it's tiny,
// works offline, and is 100% owned by Policy Blackbox. Deliberately soft and
// short — a premium "glass chime" feel, never a game-y beep.

let ctx: AudioContext | null = null;

function getCtx(): AudioContext | null {
  if (typeof window === "undefined") return null;
  if (!ctx) {
    const AC = window.AudioContext || (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
    if (!AC) return null;
    try { ctx = new AC(); } catch { return null; }
  }
  if (ctx.state === "suspended") ctx.resume().catch(() => {});
  return ctx;
}

// iOS/Safari won't start audio outside a user gesture. Resume the context on the
// first tap/click/key so later sounds (e.g. on page mount) are allowed to play.
let unlockArmed = false;
export function armAudio() {
  if (unlockArmed || typeof window === "undefined") return;
  unlockArmed = true;
  const unlock = () => {
    getCtx();
    window.removeEventListener("pointerdown", unlock);
    window.removeEventListener("touchstart", unlock);
    window.removeEventListener("keydown", unlock);
  };
  window.addEventListener("pointerdown", unlock, { once: true });
  window.addEventListener("touchstart", unlock, { once: true });
  window.addEventListener("keydown", unlock, { once: true });
}

export function soundsMuted(): boolean {
  try { return localStorage.getItem("pbb_sound_off") === "1"; } catch { return false; }
}
export function setSoundsMuted(muted: boolean) {
  try { localStorage.setItem("pbb_sound_off", muted ? "1" : "0"); } catch { /* ignore */ }
}

interface ToneOpts {
  freq: number;
  delay?: number;      // seconds from now
  dur?: number;        // seconds
  type?: OscillatorType;
  gain?: number;       // peak gain (kept low; these are subtle)
  glideTo?: number;    // optional pitch glide target
}

function tone(ac: AudioContext, dest: AudioNode, o: ToneOpts) {
  const t0 = ac.currentTime + (o.delay ?? 0);
  const dur = o.dur ?? 0.3;
  const peak = o.gain ?? 0.12;
  const osc = ac.createOscillator();
  const g = ac.createGain();
  osc.type = o.type ?? "sine";
  osc.frequency.setValueAtTime(o.freq, t0);
  if (o.glideTo) osc.frequency.exponentialRampToValueAtTime(o.glideTo, t0 + dur);
  // Fast attack, gentle exponential release — a soft bell envelope.
  g.gain.setValueAtTime(0.0001, t0);
  g.gain.exponentialRampToValueAtTime(peak, t0 + 0.012);
  g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  osc.connect(g).connect(dest);
  osc.start(t0);
  osc.stop(t0 + dur + 0.05);
}

type SoundName = "success" | "saved" | "reveal" | "tap";

const RECIPES: Record<SoundName, (ac: AudioContext, out: AudioNode) => void> = {
  // First policy saved — a warm ascending arpeggio (C5–E5–G5–C6), celebratory
  // but restrained.
  success(ac, out) {
    [523.25, 659.25, 783.99, 1046.5].forEach((f, i) =>
      tone(ac, out, { freq: f, delay: i * 0.085, dur: 0.5, type: "triangle", gain: 0.11 }),
    );
    // Soft sine "halo" under the top note.
    tone(ac, out, { freq: 1046.5, delay: 0.34, dur: 0.7, type: "sine", gain: 0.05 });
  },
  // Every other save — a quiet two-note confirmation.
  saved(ac, out) {
    tone(ac, out, { freq: 659.25, delay: 0, dur: 0.22, type: "sine", gain: 0.09 });
    tone(ac, out, { freq: 987.77, delay: 0.09, dur: 0.28, type: "sine", gain: 0.08 });
  },
  // Health Score view — a gentle shimmer: a major triad swelling in and out.
  reveal(ac, out) {
    [523.25, 659.25, 783.99].forEach(f =>
      tone(ac, out, { freq: f, delay: 0, dur: 0.9, type: "sine", gain: 0.055 }),
    );
    tone(ac, out, { freq: 1567.98, delay: 0.12, dur: 0.6, type: "sine", gain: 0.03 });
  },
  // Generic subtle tick.
  tap(ac, out) {
    tone(ac, out, { freq: 880, delay: 0, dur: 0.12, type: "sine", gain: 0.07 });
  },
};

export function playSound(name: SoundName) {
  if (soundsMuted()) return;
  const ac = getCtx();
  if (!ac) return;
  try {
    // A master gain + gentle low-pass keeps everything soft and un-harsh.
    const master = ac.createGain();
    master.gain.value = 0.9;
    const lp = ac.createBiquadFilter();
    lp.type = "lowpass";
    lp.frequency.value = 4200;
    master.connect(lp).connect(ac.destination);
    RECIPES[name](ac, master);
  } catch { /* audio not available — silently skip */ }
}
