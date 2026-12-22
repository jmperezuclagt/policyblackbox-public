-- Deterministic benefit ESTIMATOR — the formula-tier fallback for employers we
-- have no verified figure for (i.e. most of the long tail, which no public
-- source discloses). Instead of leaving them blank or guessing "1x salary"
-- reflexively, we serve a calibrated estimate by SECTOR × EMPLOYER SIZE,
-- clearly labeled as estimated.
--
-- Two inputs, both defensible:
--  1. OFFER RATE — probability an employer of this size/sector provides
--     employer-paid life at all. From BLS National Compensation Survey,
--     "Insurance benefits: Access", private industry by establishment size
--     (life insurance access ~42% at <100 workers, ~73% at 100-499, ~85% at
--     500+; ~80%+ for state/local government). These are the published BLS
--     access rates, not invented.
--  2. TYPICAL FORMULA — the modal formula ACTUALLY OBSERVED in Policy
--     Blackbox's own 800+ hand/verified rows, grouped by sector:
--        private    n=354 -> 1x salary 50%, 2x 24%     -> 1x salary
--        federal    n=43  -> 1x salary 97% (FEGLI)     -> 1x salary
--        state      n=64  -> flat 35%, 1x 28%          -> flat ~$25-50k
--        city/county n=80 -> 1x 38%, flat 38%          -> 1x salary (low cap)
--        university n=203 -> 1x 33%, flat 33%          -> 1x salary (low cap)
--        k12        n=48  -> flat 56%                  -> flat ~$25k
--
-- Global bias rule (same as the rest of the app): WHEN IN DOUBT, GO LOWER.
-- Under-stating someone's safety net is safe; over-stating is harmful. So caps
-- and flat amounts here sit at the conservative end of the observed range.
CREATE TABLE IF NOT EXISTS public.benefit_estimator (
  sector text NOT NULL,
  min_emp integer NOT NULL DEFAULT 0,
  max_emp integer NOT NULL DEFAULT 2147483647,
  offer_rate_pct integer NOT NULL,      -- BLS access rate for this cell
  formula_type text NOT NULL CHECK (formula_type IN ('salary_multiple','flat')),
  salary_multiple numeric,
  flat_amount integer,
  cap integer,                          -- cap on a salary_multiple result
  basis text NOT NULL,                  -- human-readable citation
  PRIMARY KEY (sector, min_emp)
);

INSERT INTO public.benefit_estimator
  (sector, min_emp, max_emp, offer_rate_pct, formula_type, salary_multiple, flat_amount, cap, basis) VALUES
  -- private, by establishment size (BLS access rates)
  ('private',      5000, 2147483647, 90, 'salary_multiple', 1.0, NULL, 500000, 'BLS NCS: 85%+ of 500+ worker private employers offer life; modal formula 1x base salary (Policy Blackbox n=354)'),
  ('private',       500,       4999, 82, 'salary_multiple', 1.0, NULL, 300000, 'BLS NCS: ~85% access at 500+ workers; modal 1x base salary, conservative cap'),
  ('private',       100,        499, 73, 'flat',            NULL, 50000, NULL,  'BLS NCS: ~73% access at 100-499 workers; flat ~$50k common at this size (IRS $50k GTL tax-free anchor)'),
  ('private',         0,         99, 45, 'flat',            NULL, 25000, NULL,  'BLS NCS: ~42% access under 100 workers; when offered, small-employer flat amounts cluster low ($10-50k), bias to $25k'),
  -- government / public sector (BLS: state & local ~80%+ access)
  ('government_federal',      0, 2147483647, 95, 'salary_multiple', 1.0, NULL, NULL,   'FEGLI (5 U.S.C. ch.87): Basic = annual pay rounded up + $2,000, ~1x salary (note: employee pays ~2/3 of Basic premium)'),
  ('government_state',        0, 2147483647, 85, 'flat',            NULL, 25000, NULL,  'BLS NCS: ~80%+ state/local access; state plans skew to a flat amount ($10-50k), bias to $25k (Policy Blackbox n=64)'),
  ('government_city_county',  0, 2147483647, 85, 'salary_multiple', 1.0, NULL, 50000,  'BLS NCS: ~85% state/local access; city/county modal 1x salary with low cap (Policy Blackbox n=80)'),
  ('university',              0, 2147483647, 90, 'salary_multiple', 1.0, NULL, 50000,  'BLS NCS education access high; university modal 1x salary or flat, conservative cap (Policy Blackbox n=203)'),
  ('k12',                     0, 2147483647, 85, 'flat',            NULL, 25000, NULL,  'BLS NCS education access high; K-12 districts skew flat board-paid ($10-50k), bias to $25k (Policy Blackbox n=48)')
ON CONFLICT (sector, min_emp) DO UPDATE SET
  offer_rate_pct=EXCLUDED.offer_rate_pct, formula_type=EXCLUDED.formula_type,
  salary_multiple=EXCLUDED.salary_multiple, flat_amount=EXCLUDED.flat_amount,
  cap=EXCLUDED.cap, basis=EXCLUDED.basis;

ALTER TABLE public.benefit_estimator ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "estimator publicly readable" ON public.benefit_estimator;
CREATE POLICY "estimator publicly readable" ON public.benefit_estimator FOR SELECT USING (true);

-- Return the estimator cell for a (sector, employee_count). Defaults to the
-- private-large cell when sector unknown. Caller applies salary to compute $.
CREATE OR REPLACE FUNCTION public.estimate_benefit(p_sector text, p_employees integer)
RETURNS public.benefit_estimator LANGUAGE sql STABLE AS $$
  SELECT * FROM public.benefit_estimator
  WHERE sector = COALESCE(NULLIF(p_sector,''),'private')
    AND COALESCE(p_employees, 0) BETWEEN min_emp AND max_emp
  ORDER BY min_emp DESC
  LIMIT 1;
$$;
