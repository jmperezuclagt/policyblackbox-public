-- Structured classification tiers for the employer_benefit_facts rows whose
-- formula_type = 'tiered_by_classification'. Each block:
--   1. deletes any existing tier rows for that employer (idempotent re-run),
--   2. inserts one row per real classification straight from the parent row's
--      hand-verified `tier_notes`.
-- `match_hint` is a lowercased pipe-delimited keyword list tested against the
-- person's title/jobLevel; no match -> caller uses the lowest-amount tier.
-- fact_id is resolved by employer_name_norm so we never hard-code identity ids.

-- Helper convention: DELETE then INSERT ... SELECT id FROM ... WHERE norm = '...'

-- ===== California State University (M98/M80/C99/... 9 tiers) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm IN ('california state university', 'csu');

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, has_add, add_amount, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, 'flat', v.flat_amount, v.has_add, v.add_amount, v.sort_order, v.notes
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Academic Professionals (R04)', 'academic professional|counselor|librarian|student services', 25000, true,  NULL::integer, 1, NULL),
  ('Physicians (R01)',             'physician|doctor|md|medical',                                   25000, true,  NULL::integer, 2, NULL),
  ('Confidential (C99)',           'confidential',                                                  50000, true,  NULL::integer, 3, NULL),
  ('Faculty (R03)',                'faculty|professor|lecturer|instructor',                         50000, true,  NULL::integer, 4, NULL),
  ('Teaching Associates (R11)',    'teaching associate|graduate assistant|teaching assistant',      50000, false, 0,             5, 'Life $50k but $0 AD&D'),
  ('Public Safety (R08)',          'police|public safety|security officer|dispatcher',              50000, true,  NULL::integer, 6, NULL),
  ('CSUEU (R02/R05/R07/R09)',      'csueu|support staff|clerical|technical|operations|admin support',50000, true, NULL::integer, 7, NULL),
  ('Management (M80)',             'management|manager|director|dean|administrator|associate vice',  100000, true, NULL::integer, 8, NULL),
  ('Executive (M98)',              'executive|chief|president|provost|vice president|vp|chancellor', 250000, true, NULL::integer, 9, NULL)
) AS v(classification_label, match_hint, flat_amount, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm IN ('california state university', 'csu');

-- ===== Los Angeles County (Retirement Plan A-D vs E) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'los angeles county';

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, has_add, add_amount, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, 'flat', v.flat_amount, true, NULL::integer, v.sort_order, NULL
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('General Members Plan A/B/C/D', 'plan a|plan b|plan c|plan d|general member', 5000, 1),
  ('Retirement Plan E',            'plan e',                                     13000, 2)
) AS v(classification_label, match_hint, flat_amount, sort_order)
WHERE f.employer_name_norm = 'los angeles county';

-- ===== Starbucks (retail hourly flat vs management/non-retail 1x pay) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'starbucks';

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, has_add, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, v.formula_type, v.flat_amount, v.salary_multiple, true, v.sort_order, NULL
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Retail hourly partners',          'barista|hourly|retail associate|shift supervisor', 'flat',            10000, NULL::numeric, 1),
  ('Management / non-retail partners','manager|shift manager|store manager|corporate|non-retail|salaried', 'salary_multiple', NULL::integer, 1.0, 2)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, sort_order)
WHERE f.employer_name_norm = 'starbucks';

-- ===== The Home Depot (US: hourly $20k, salaried $50k; small EE premium) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'the home depot';

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, has_add, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, 'flat', v.flat_amount, true, v.sort_order, NULL
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Hourly (full or part-time)', 'hourly|associate|cashier|part-time|part time', 20000, 1),
  ('Salaried',                   'salaried|manager|supervisor|corporate',        50000, 2)
) AS v(classification_label, match_hint, flat_amount, sort_order)
WHERE f.employer_name_norm = 'the home depot';

-- ===== Yale University (flat by classification) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'yale university';

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, has_add, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, 'flat', v.flat_amount, true, v.sort_order, NULL
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Clerical/Technical, Service/Maintenance', 'clerical|technical|service|maintenance|custodial', 5000,  1),
  ('Security',                                'security',                                          10000, 2),
  ('Faculty/Managerial/Professional/Police',  'faculty|professor|managerial|manager|professional|police|director', 50000, 3)
) AS v(classification_label, match_hint, flat_amount, sort_order)
WHERE f.employer_name_norm = 'yale university';

-- ===== Penn State University (faculty/staff $50k vs TSU $25k) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm IN ('penn state university', 'penn state');

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, has_add, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, 'flat', v.flat_amount, true, v.sort_order, NULL
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Technical Service Union (TSU)',        'tsu|technical service|maintenance|custodial|trades', 25000, 1),
  ('Regular full-time faculty and staff',  'faculty|professor|staff|administrator|manager|director', 50000, 2)
) AS v(classification_label, match_hint, flat_amount, sort_order)
WHERE f.employer_name_norm IN ('penn state university', 'penn state');

-- ===== Alaska (state, by bargaining unit) =====
DELETE FROM public.employer_benefit_tiers t
  USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'state of alaska';

INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, has_add, sort_order, notes)
SELECT f.id, v.classification_label, v.match_hint, 'flat', v.flat_amount, true, v.sort_order, NULL
FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('MEBA/MMP/IBU/PSEA/subdivisions', 'meba|mmp|ibu|psea|marine|licensed', 2000,  1),
  ('ACOA/APEA/ASEA/exempt/supervisory','acoa|apea|supervisory|avtecta|cea|asea|teame|ltc|exempt|confidential', 10000, 2)
) AS v(classification_label, match_hint, flat_amount, sort_order)
WHERE f.employer_name_norm = 'state of alaska';
