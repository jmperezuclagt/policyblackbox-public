-- Structured multi-tier support for employer_benefit_facts.
--
-- WHY: many employers set Basic Life by employee classification, not a single
-- flat amount or a clean salary multiple (CSU's 9 classifications, LA County's
-- Plan A-E, Phoenix's benefit categories, etc.). The parent row can only carry
-- ONE (flat_amount_low, flat_amount_high) pair plus a free-text `tier_notes`,
-- so buildEstimateFromFact() was forced into a lossy binary manager-vs-not
-- guess that is wrong for most job titles at those employers.
--
-- This child table stores one row per real classification tier, with a
-- pipe-delimited `match_hint` keyword list matched against the person's title /
-- jobLevel. When a parent fact has tier rows, the estimate uses the matched
-- tier; when nothing matches, the caller falls back to the LOWEST tier amount
-- (the app's global "when in doubt, bias lower — never overstate coverage"
-- rule). Parent rows WITHOUT any tier children behave exactly as before.
CREATE TABLE IF NOT EXISTS public.employer_benefit_tiers (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  fact_id bigint NOT NULL REFERENCES public.employer_benefit_facts(id) ON DELETE CASCADE,
  classification_label text NOT NULL,   -- human label, e.g. "Executive (M98)", "Retirement Plan E"
  match_hint text,                      -- lowercased pipe-delimited keywords, e.g. "executive|vp|chief|officer"
  formula_type text NOT NULL DEFAULT 'flat' CHECK (formula_type IN ('flat', 'salary_multiple')),
  flat_amount integer,                  -- for formula_type='flat'
  salary_multiple numeric,              -- for formula_type='salary_multiple'
  salary_cap integer,                   -- optional cap when salary_multiple is used
  has_add boolean NOT NULL DEFAULT true,
  add_amount integer,                   -- explicit AD&D amount when it DIFFERS from life (else NULL = same as life)
  sort_order integer NOT NULL DEFAULT 0,-- lets us keep a stable display order; also used to find the "lowest/default" tier
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS employer_benefit_tiers_fact_idx
  ON public.employer_benefit_tiers (fact_id);

ALTER TABLE public.employer_benefit_tiers ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Employer benefit tiers are publicly readable" ON public.employer_benefit_tiers;
CREATE POLICY "Employer benefit tiers are publicly readable"
  ON public.employer_benefit_tiers FOR SELECT
  USING (true);
-- No public insert/update — writes go through the service-role key, same as
-- the parent table.

-- Fetch all tier rows for a matched fact, cheapest-first so the caller can
-- treat sort_order 0 (or lowest amount) as the safe default.
CREATE OR REPLACE FUNCTION public.get_employer_benefit_tiers(p_fact_id bigint)
RETURNS SETOF public.employer_benefit_tiers
LANGUAGE sql STABLE AS $$
  SELECT * FROM public.employer_benefit_tiers
  WHERE fact_id = p_fact_id
  ORDER BY sort_order ASC, flat_amount ASC NULLS LAST;
$$;
