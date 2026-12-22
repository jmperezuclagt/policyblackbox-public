import { useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { HouseholdPerson } from "@/hooks/useHousehold";
import { recommendTier } from "@/lib/deterministicEstimate";
import { cn } from "@/lib/utils";

const US_STATES = ["AL","AK","AZ","AR","CA","CO","CT","DE","DC","FL","GA","HI","ID","IL","IN","IA","KS","KY","LA","ME","MD","MA","MI","MN","MS","MO","MT","NE","NV","NH","NJ","NM","NY","NC","ND","OH","OK","OR","PA","RI","SC","SD","TN","TX","UT","VT","VA","WA","WV","WI","WY"];

type Candidate = { employer_name: string; employer_name_norm: string; state: string | null; carrier_name: string | null; verified: boolean; score?: number };

// Below this RPC score the letter-match is weak enough that the semantic
// (vector) fallback is worth paying for and merging in. An exact/prefix hit
// scores 400+; pure trigram noise sits well under 300.
const SEMANTIC_FALLBACK_MAX_SCORE = 300;

// Module-level LRU result cache: retyping/backspacing repaints from memory in
// 0ms — most of the "instant search" feel. Keyed by normalized query + state.
const CACHE_MAX = 200;
const searchCache = new Map<string, Candidate[]>();
const cacheKey = (q: string, state: string | null) =>
  `${q.toLowerCase().replace(/[^a-z0-9 ]/g, "").trim()}|${state ?? ""}`;
function cacheGet(key: string): Candidate[] | undefined {
  const hit = searchCache.get(key);
  if (hit) { searchCache.delete(key); searchCache.set(key, hit); } // refresh LRU order
  return hit;
}
function cachePut(key: string, val: Candidate[]) {
  searchCache.delete(key);
  searchCache.set(key, val);
  if (searchCache.size > CACHE_MAX) searchCache.delete(searchCache.keys().next().value!);
}

/**
 * Employer entry with a live "Did you mean?" picker, shared by the signup wizard
 * and the household modal so both get the same alias-aware typeahead (exact ->
 * trigram fuzzy, state as a soft tiebreaker only) instead of a plain text box.
 * A near-miss like "University of Texas" won't silently lock onto the wrong
 * campus. State is OPTIONAL and never filters — remote workers often differ
 * from HQ state.
 *
 * `showTiers` renders the tiered-plan job-title + classification picker (CSU-style
 * plans where coverage depends on role). Callers that already have their own job
 * title field (the household modal grid) pass `showTiers={false}`.
 */
export function EmployerField({ person, updatePerson, showTiers = true, showLabel = true, autoFocus = false }: {
  person: HouseholdPerson;
  updatePerson: (id: string, patch: Partial<HouseholdPerson>) => void;
  showTiers?: boolean;
  showLabel?: boolean;
  autoFocus?: boolean;
}) {
  const [candidates, setCandidates] = useState<Candidate[]>([]);
  const [searching, setSearching] = useState(false);
  const [tiers, setTiers] = useState<Array<{ classification_label: string; match_hint: string | null; flat_amount: number | null; salary_multiple: number | null }>>([]);
  const employer = person.employer ?? "";
  const roleWord = person.relation === "self" ? "your" : `${(person.name.split(" ")[0] || "their")}'s`;

  useEffect(() => {
    const q = employer.trim();
    if (q.length < 2) { setCandidates([]); setTiers([]); setSearching(false); return; }
    let cancelled = false;
    const key = cacheKey(q, person.workState || null);

    // 0ms path: cache hit repaints instantly, no network, no debounce.
    const cached = cacheGet(key);
    if (cached) { setCandidates(cached); setSearching(false); }
    else {
      // Prefix reuse: while the RPC is in flight, narrow the previous prefix's
      // cached results client-side so the list responds to every keystroke.
      const prefixHit = cacheGet(cacheKey(q.slice(0, -1), person.workState || null));
      if (prefixHit) {
        const qn = q.toLowerCase();
        const narrowed = prefixHit.filter(c => c.employer_name.toLowerCase().includes(qn));
        if (narrowed.length) setCandidates(narrowed);
      }
      setSearching(true);
    }

    // Short debounce (skipped effect-wise on a cache hit — we still revalidate
    // so a stale cache entry can't stick). Previous candidates stay rendered
    // while the new query is in flight (stale-while-revalidate).
    const t = window.setTimeout(async () => {
      const { data } = await supabase.rpc("resolve_employer_candidates", { q, p_state: person.workState || null, p_limit: 8 });
      let cands: Candidate[] = Array.isArray(data) ? data : [];
      // Semantic (vector) fallback fires when the letter-match tier came back
      // EMPTY or merely WEAK (top score under SEMANTIC_FALLBACK_MAX_SCORE — no
      // exact/prefix hit, just trigram noise). Best-effort: a failure just
      // means no extra results.
      const topScore = cands[0]?.score ?? 0;
      if (!cancelled && (cands.length === 0 || topScore < SEMANTIC_FALLBACK_MAX_SCORE)) {
        try {
          const { data: sem } = await supabase.functions.invoke("resolve-employer-semantic", { body: { q, limit: 8 } });
          const semCands: Candidate[] = Array.isArray(sem?.candidates) ? sem.candidates : [];
          const seen = new Set(cands.map(c => c.employer_name_norm));
          cands = [...cands, ...semCands.filter(c => !seen.has(c.employer_name_norm))];
        } catch { /* semantic fallback is best-effort */ }
      }
      if (!cancelled) {
        cachePut(key, cands);
        setCandidates(cands);
        setSearching(false);
      }
      if (showTiers) {
        supabase.rpc("resolve_employer_tiers", { q, p_state: person.workState || null })
          .then(({ data }) => { if (!cancelled) setTiers(Array.isArray(data) ? data : []); });
      }
    }, cached ? 250 : 100);
    return () => { cancelled = true; window.clearTimeout(t); };
  }, [employer, person.workState, showTiers]);

  // Once the field already equals a candidate exactly, they've picked it — hide.
  const exact = candidates.some(c => c.employer_name.toLowerCase() === employer.trim().toLowerCase());
  const showPicker = candidates.length > 0 && !exact;
  // Only ask for state when it would actually break a tie — i.e. the matches
  // are ambiguous AND span 2+ different states. A clean/unique match never
  // needs it, so we don't clutter the page with it.
  const distinctStates = new Set(candidates.map(c => c.state).filter(Boolean));
  const stateHelps = showPicker && distinctStates.size >= 2;

  // The exact-matched candidate (they picked a real employer) — used to show a
  // 1:1 confirmation of which employer→carrier they locked in.
  const matched = candidates.find(c => c.employer_name.toLowerCase() === employer.trim().toLowerCase());

  return (
    <div className="space-y-3">
      <div className="space-y-2">
        {showLabel && <Label className="text-xs">Employer</Label>}
        <Input
          autoFocus={autoFocus}
          placeholder="Start typing — e.g. Apple, Cal State LA, Georgia Tech"
          value={employer}
          onChange={(e) => updatePerson(person.id, { employer: e.target.value })}
        />
        {/* Confirm the 1:1 pick once they've selected a real employer. */}
        {matched && (
          <p className="text-xs text-accent">
            ✓ {matched.employer_name}{matched.carrier_name ? ` · ${matched.carrier_name}` : matched.verified ? "" : " · carrier estimated"}
          </p>
        )}
      </div>

      {/* Typeahead — as they type, the list of real employers shrinks. Selecting
          one guarantees a 1:1 employer→carrier mapping instead of a fuzzy guess. */}
      {showPicker && (
        <div className="rounded-xl border border-border overflow-hidden divide-y divide-border">
          {candidates.map(c => (
            <button
              key={c.employer_name_norm}
              type="button"
              onClick={() => {
                updatePerson(person.id, { employer: c.employer_name });
                // Fire-and-forget: no carrier on file means no government
                // source has one —
                // queue it for real research instead of guessing live.
                if (!c.carrier_name) {
                  supabase.rpc("queue_carrier_research", { p_employer_name_norm: c.employer_name_norm }).then(() => {});
                }
              }}
              className="w-full flex items-center justify-between gap-2 px-3 py-2.5 text-left hover:bg-muted/50 transition-colors"
            >
              <div className="min-w-0">
                <p className="text-sm truncate">{c.employer_name}</p>
                <p className="text-xs text-muted-foreground truncate">
                  {c.carrier_name ? c.carrier_name : "Carrier estimated from filings"}{c.state ? ` · ${c.state}` : ""}
                </p>
              </div>
              {c.verified && <span className="shrink-0 text-[10px] font-bold uppercase tracking-wide text-accent bg-accent/10 px-1.5 py-0.5 rounded-full">Sourced</span>}
            </button>
          ))}
          <p className="px-3 py-2 text-[11px] text-muted-foreground bg-muted/30">
            {searching ? "Searching…" : "Don't see it? Keep typing your employer's full name."}
          </p>
        </div>
      )}

      {stateHelps && (
        <div className="space-y-1.5">
          <Label className="text-xs">Which state? <span className="font-normal text-muted-foreground">(narrows these matches)</span></Label>
          <select
            value={person.workState ?? ""}
            onChange={(e) => updatePerson(person.id, { workState: e.target.value || undefined })}
            className="w-full h-11 rounded-xl border border-border bg-background px-3 text-sm"
          >
            <option value="">Select a state</option>
            {US_STATES.map(s => <option key={s} value={s}>{s}</option>)}
          </select>
        </div>
      )}

      {/* Tiered plans (e.g. CSU's 9 classifications) — coverage depends on role.
          Ask for the job TITLE, recommend the matching classification (orange,
          animated), and DON'T show amounts here so the choice is made honestly
          on the title, not by chasing the bigger number. */}
      {showTiers && tiers.length > 0 && (() => {
        const recommended = recommendTier(tiers, person.title)?.classification_label;
        return (
          <div className="space-y-3">
            <div className="space-y-1.5">
              <Label className="text-xs">What's {roleWord} job title?</Label>
              <Input
                placeholder="e.g. Assistant Professor, Staff Counselor, Police Officer"
                value={person.title ?? ""}
                onChange={(e) => updatePerson(person.id, { title: e.target.value })}
              />
            </div>
            <div className="space-y-1.5">
              <Label className="text-xs">Which best describes {roleWord} role?</Label>
              <div className="flex flex-col gap-1.5">
                {tiers.map(t => {
                  const isRec = !!recommended && t.classification_label === recommended;
                  const isSel = person.employerTier === t.classification_label;
                  return (
                    <button
                      key={t.classification_label}
                      type="button"
                      onClick={() => updatePerson(person.id, { employerTier: t.classification_label })}
                      className={cn(
                        "flex items-center justify-between gap-2 rounded-lg border-2 px-3 py-2 text-left text-sm transition-colors",
                        isSel ? "bg-primary/10 border-primary"
                          : isRec ? "border-warning bg-warning/10 ring-2 ring-warning/40 animate-pulse"
                          : "border-border hover:border-primary/40"
                      )}
                    >
                      <span className="truncate">{t.classification_label}</span>
                      {isRec && !isSel && (
                        <span className="ml-2 shrink-0 text-[10px] font-bold uppercase tracking-wide text-warning bg-warning/15 px-1.5 py-0.5 rounded-full">★ Recommended</span>
                      )}
                    </button>
                  );
                })}
              </div>
              {recommended && (
                <p className="text-xs text-muted-foreground">Highlighted is our best match for that title — pick the one that fits.</p>
              )}
            </div>
          </div>
        );
      })()}
    </div>
  );
}
