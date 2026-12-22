-- Make the DOL Form 5500 employer universe the SPINE of the benefits database.
-- Left-joins every distinct DOL life-plan filer (~61k, deduped by EIN, non-employer
-- filers removed, headcount = 2nd-highest filing to reject typos) INTO the master
-- table, carrying carrier + covers_life + employee_count. Our researched benefit
-- rows (resolved_life) ride on top; the resolver estimates the amount for the rest.
-- covers_add stays NULL until ingest_efast2_schedule_a.py runs (the AD&D indicator
-- is only in the raw EFAST2 Schedule A Part 1 file, not in the current load).
ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS covers_life boolean;
ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS covers_add  boolean;
ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS is_dol_filer boolean DEFAULT false;

WITH per_ein AS (
  SELECT ein, employer_name, carrier_name, persons_covered,
    row_number() OVER (PARTITION BY ein ORDER BY persons_covered DESC) rn,
    count(*)     OVER (PARTITION BY ein) cnt
  FROM public.employer_carriers WHERE covers_life AND persons_covered BETWEEN 1 AND 2300000
),
sized AS (
  SELECT DISTINCT ON (ein) ein, employer_name, carrier_name, persons_covered hc
  FROM per_ein WHERE rn = least(2,cnt) ORDER BY ein, persons_covered DESC
),
cleaned AS (
  SELECT ein, employer_name, carrier_name, hc,
    btrim(regexp_replace(
      regexp_replace(lower(employer_name),'\y(inc|llc|corp|corporation|company|co|lp|llp|na|n a|the|and consolidated subsidiaries|holding|holdings|group|plc|ltd)\y','','g'),
      '[^a-z0-9]+',' ','g')) AS norm
  FROM sized
  WHERE employer_name !~* 'board of trustees|welfare|health fund|benefit trust|insurance trust|joint board|committee|local [0-9]|council|,? afl|totalsource|trinet|insperity|paychex|staffing|professional employer|association|mutual benefit|fund$'
),
dedup AS (   -- one row per norm (largest wins), so ON CONFLICT can't hit twice
  SELECT DISTINCT ON (norm) ein, employer_name, carrier_name, hc, norm
  FROM cleaned WHERE length(norm) >= 3
  ORDER BY norm, hc DESC NULLS LAST
)
INSERT INTO public.employer_benefit_master
  (employer_name, employer_name_norm, dol_ein, sector, employee_count, carrier_name, covers_life, is_dol_filer)
SELECT initcap(employer_name), norm, ein, 'private', least(hc,1700000)::int, carrier_name, true, true
FROM dedup
ON CONFLICT (employer_name_norm) DO UPDATE
  SET dol_ein = COALESCE(public.employer_benefit_master.dol_ein, EXCLUDED.dol_ein),
      carrier_name = COALESCE(public.employer_benefit_master.carrier_name, EXCLUDED.carrier_name),
      employee_count = COALESCE(public.employer_benefit_master.employee_count, EXCLUDED.employee_count),
      covers_life = true, is_dol_filer = true;
