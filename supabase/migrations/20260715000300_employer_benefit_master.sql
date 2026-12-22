-- Master employer benefit view/table in the "one row per employer, three
-- parallel sources" layout requested for the ops dashboard:
--
--   dol_ein | employer_name | sector | employee_count
--   V1 (webscrape) : life / add / spouse-child / source_url
--   V2 (crowdsourced): life / add / spouse-child / source_url
--   formula        : life / add / spouse-child / source_url
--   resolved_*     : chosen by priority  V2 levels -> V1 web -> formula
--
-- WHY a physical table (not a view): the three source blocks are populated by
-- three DIFFERENT pipelines (the levels scraper, the web-research agents, and
-- the deterministic FEGLI/50k baseline) that each run on their own cadence.
-- A table lets each pipeline UPSERT just its own columns without clobbering the
-- others, and lets us sort the whole thing by employee_count cheaply.
--
-- Rename note: what earlier sessions called "the levels work" is column-family
-- v2_* here; the hand-researched web/SPD work is v1_*. This is the canonical
-- home for both going forward.
CREATE TABLE IF NOT EXISTS public.employer_benefit_master (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employer_name text NOT NULL,
  employer_name_norm text NOT NULL UNIQUE,
  dol_ein text,                         -- from employer_carriers when matched
  sector text,
  employee_count integer,               -- Form 5500 persons_covered, sanity-capped

  -- V1: web scrape (SPDs, benefits guides, SEC proxies) -----------------
  v1_life text,
  v1_add text,
  v1_spouse_child text,
  v1_employee_range text,
  v1_source_url text,

  -- V2: crowdsourced comp data -----------------------------------------
  v2_life text,
  v2_add text,
  v2_spouse_child text,
  v2_employee_range text,
  v2_source_url text,

  -- formula: deterministic baseline (FEGLI, IRS $50k GTL, salary multiple)
  f_life text,
  f_add text,
  f_spouse_child text,
  f_employee_range text,
  f_source_url text,

  -- resolved: priority V2 levels -> V1 web -> formula --------------------
  resolved_life text,
  resolved_source text CHECK (resolved_source IN ('v2_levels','v1_web','formula',NULL)),
  aligned boolean DEFAULT false,        -- true when all present sources agree

  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS employer_benefit_master_norm_idx
  ON public.employer_benefit_master (employer_name_norm);
CREATE INDEX IF NOT EXISTS employer_benefit_master_headcount_idx
  ON public.employer_benefit_master (employee_count DESC NULLS LAST);

ALTER TABLE public.employer_benefit_master ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "master publicly readable" ON public.employer_benefit_master;
CREATE POLICY "master publicly readable"
  ON public.employer_benefit_master FOR SELECT USING (true);
