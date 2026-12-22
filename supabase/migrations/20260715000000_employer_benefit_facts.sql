-- Employer -> actual life/AD&D benefit AMOUNT & formula, distinct from
-- employer_carriers (which only says WHO underwrites the plan, not how much
-- it pays). Two sources fill this table:
--   1. Hand-verified seed rows (public sources: CalHR, CSU/UC systemwide
--      benefits pages, FEGLI, etc.) — `verified_by = 'seed'`.
--   2. Cached results from estimate-benefits' own LLM research —
--      `verified_by = 'llm_cache'` — so every real search performed for one
--      user makes the NEXT user's identical lookup instant and free. This is
--      the realistic path to "comprehensive": the database grows from real
--      usage instead of requiring an impossible one-time scrape of every US
--      employer.
CREATE TABLE IF NOT EXISTS public.employer_benefit_facts (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employer_name text NOT NULL,           -- as commonly searched (not necessarily the DOL legal entity name)
  employer_name_norm text NOT NULL,      -- lowercased, punctuation-stripped, for exact/prefix matching
  sector text NOT NULL DEFAULT 'private' CHECK (sector IN ('private', 'government_state', 'government_federal', 'government_city_county', 'university', 'k12')),
  carrier_name text,                     -- null when only the amount/formula is known, not the underwriter
  formula_type text NOT NULL CHECK (formula_type IN ('flat', 'salary_multiple', 'tiered_by_classification')),
  flat_amount_low integer,               -- e.g. 25000
  flat_amount_high integer,              -- e.g. 50000 (same as low when there's one flat amount, not a range)
  salary_multiple numeric,               -- e.g. 1.0, 2.0
  tier_notes text,                       -- e.g. "managerial/supervisory/confidential get $50k, rank-and-file $25k"
  has_add boolean NOT NULL DEFAULT true, -- Basic AD&D almost always bundled at the same amount as Basic Life
  source_url text,
  confidence text NOT NULL DEFAULT 'medium' CHECK (confidence IN ('high', 'medium', 'low')),
  verified_by text NOT NULL DEFAULT 'seed' CHECK (verified_by IN ('seed', 'llm_cache')),
  verified_at timestamptz NOT NULL DEFAULT now(),
  hit_count integer NOT NULL DEFAULT 0,  -- how many times this row has answered a lookup — surfaces what's worth hand-verifying next
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (employer_name_norm)
);

CREATE INDEX IF NOT EXISTS employer_benefit_facts_norm_idx ON public.employer_benefit_facts (employer_name_norm);
CREATE INDEX IF NOT EXISTS employer_benefit_facts_trgm_idx
  ON public.employer_benefit_facts USING gin (employer_name_norm gin_trgm_ops);

ALTER TABLE public.employer_benefit_facts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Employer benefit facts are publicly readable" ON public.employer_benefit_facts;
CREATE POLICY "Employer benefit facts are publicly readable"
  ON public.employer_benefit_facts FOR SELECT
  USING (true);
-- No public insert/update policy: writes go through the service-role key
-- from estimate-benefits only (both the seed load and the LLM-cache
-- write-back), never directly from the client.

-- Fast fuzzy lookup, same trigram pattern as search_employer_carriers.
-- Exact-normalized match first (fast path for the common case), then
-- trigram similarity as a fallback for spelling variants.
CREATE OR REPLACE FUNCTION public.search_employer_benefit_facts(q text)
RETURNS SETOF public.employer_benefit_facts
LANGUAGE sql STABLE AS $$
  WITH norm AS (
    SELECT lower(regexp_replace(q, '[^a-zA-Z0-9 ]', '', 'g')) AS n
  )
  SELECT f.* FROM public.employer_benefit_facts f, norm
  WHERE f.employer_name_norm = norm.n
     OR f.employer_name_norm % norm.n
  ORDER BY (f.employer_name_norm = norm.n) DESC, similarity(f.employer_name_norm, norm.n) DESC
  LIMIT 3;
$$;

-- Log every lookup that found NOTHING, so future seed passes target
-- whatever's actually being searched for instead of guessing blind.
CREATE TABLE IF NOT EXISTS public.employer_benefit_lookup_misses (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employer_name text NOT NULL,
  searched_at timestamptz NOT NULL DEFAULT now(),
  miss_count integer NOT NULL DEFAULT 1,
  UNIQUE (employer_name)
);
ALTER TABLE public.employer_benefit_lookup_misses ENABLE ROW LEVEL SECURITY;
-- Service-role only — no public policy at all (write + read both via edge function).
