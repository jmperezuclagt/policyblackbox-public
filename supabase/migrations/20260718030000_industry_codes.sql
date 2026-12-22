-- Real industry-code columns for the industry_sector_likeness_matching
-- estimator (replaces the current 9-cell sector×size lookup, which has no
-- real industry granularity — `sector` is "private" for nearly everything).
--
-- naics_code: 6-digit NAICS from Form 5500's BUSINESS_CODE (DOL spine +
-- Form 5500 base filers, matched via dol_ein).
-- ntee_code: nonprofit category from IRS BMF's NTEE_CD (IRS-sourced rows,
-- matched via dol_ein, which also stores plain EIN for non-DOL rows —
-- see ingest_irs_bmf.py).

ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS naics_code text;
ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS ntee_code  text;

CREATE INDEX IF NOT EXISTS employer_benefit_master_naics_idx ON public.employer_benefit_master (naics_code);
CREATE INDEX IF NOT EXISTS employer_benefit_master_ntee_idx  ON public.employer_benefit_master (ntee_code);

CREATE TABLE IF NOT EXISTS public.ein_naics_staging (ein text PRIMARY KEY, naics_code text);
CREATE TABLE IF NOT EXISTS public.ein_ntee_staging  (ein text PRIMARY KEY, ntee_code text);
