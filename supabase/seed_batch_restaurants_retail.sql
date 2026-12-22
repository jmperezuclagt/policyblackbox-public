-- Batch: restaurants / retail / hospitality chains (sector = 'private')
-- Fetched 2026-07-15. Only rows with a directly-fetched primary source (the
-- employer's own benefits site or official benefits-guide PDF) stating an
-- actual dollar amount or formula are included. Raw fetched content saved under
-- supabase/employer_benefit_research/<slug>/source.md.
--
-- LOW hit rate is expected for this sector. SKIPPED (no citable primary source
-- with an actual amount/formula — only crowdsourced/secondary claims or
-- voluntary-only coverage):
--   Chipotle, Yum! Brands, Restaurant Brands Intl, Domino's, Wendy's,
--   Chick-fil-A, Panera, Dunkin, In-N-Out (official page lists "Basic Life &
--   AD&D (Company Paid)" but states no amount), Texas Roadhouse, Cheesecake
--   Factory, Dick's Sporting Goods, Lowe's (careers.lowes.com PDFs are dead-
--   hosted; only secondary), Costco (SPD not machine-readable; only secondary
--   "$1,500" claim), Target, Gap, Advance Auto Parts (official page omits the
--   amount; "2x" is secondary only), GameStop, Sephora, Petco (life is
--   voluntary-only per official 2025 OE guide).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Nordstrom', 'nordstrom', 'private',
   NULL, 'tiered_by_classification',
   35000, 35000, NULL,
   'Basic Life is employer-paid, auto-enrolled, and depends on job level. Job Levels 7-14 (both Full Time and Variable/hourly benefits classifications): flat $35,000. Job Levels 17-19 (leadership): 2x annual base salary. No employer-paid Basic AD&D is stated in these Benefits Overviews (AD&D/accident coverage appears only as employee-elected via Voya). Figures from Nordstrom''s official Benefits Overview PDFs (careers.nordstrom.com).',
   false,
   true, 2.0, NULL, 'Supplemental Life is employee-elected for you and eligible family members (higher levels get 2x base salary basic; supplemental adds on top). Voya provides employee-elected accident, critical illness and supplemental coverage.',
   true, true,
   'https://careers.nordstrom.com/pdfs/Ben_Overview_07-14_Full_Time_ES-US.pdf', 'high', 'seed'),

  ('Whole Foods Market', 'whole foods market', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid Team Member Basic Life AND Basic AD&D = 1x annual earnings, at no cost to the team member. NOTE: this employer-paid basic amount is provided only when the team member is approved for at least 1x annual earnings of Voluntary (employee-paid) Life for themselves — i.e. it is conditional on enrolling in voluntary life, not fully automatic for everyone. Source: WFM''s official benefits site (mywfmbenefits.com).',
   true,
   true, NULL, NULL, 'Voluntary Life (employee-paid) is available; enrolling in >=1x annual earnings triggers the company-paid 1x Basic Life + Basic AD&D match.',
   NULL, NULL,
   'https://www.mywfmbenefits.com/learning-library/learning-library-sections/income-protection', 'high', 'seed'),

  ('Darden Restaurants', 'darden restaurants', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid term life insurance equal to annual salary plus bonus (~1x pay), with Accidental Death & Dismemberment also covered. Source: Darden''s official Menu of Benefits PDF (darden.com). NOTE: this figure is from the Restaurant Support Center / Manager benefits menu (salaried/management); hourly restaurant crew coverage may differ and was not separately documented.',
   true,
   true, 5.0, NULL, 'Employees may elect additional term life up to 5x base salary plus bonus. Dependent term life available for spouse and children.',
   true, true,
   'https://www.darden.com/sites/default/files/2025-01/DAR-5313%20MenuOfBenefits_Manager_v1.pdf', 'high', 'seed'),

  ('Williams-Sonoma', 'williamssonoma', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1000000, 1.0,
   'WSI pays 100% of the cost for Basic Life AND Basic AD&D, each equal to 1x base earnings, $1,000,000 maximum. Employees may instead elect a flat $50,000 to avoid imputed-income taxes. Auto-enrolled. Carrier: MetLife. Source: WSI 2025-2026 Benefits Guide (mywsibenefits.com).',
   true,
   true, 5.0, NULL, 'Supplemental Life (employee-paid): $10,000 to 5x base earnings in $5,000 increments, $1,000,000 max. Whole Life also offered. Spouse/domestic-partner and child supplemental/whole life available.',
   true, true,
   'https://mywsibenefits.com/wp-content/uploads/2025/04/250407_WSI_BenefitsGuide_FINAL150_L.pdf', 'high', 'seed'),

  ('PetSmart', 'petsmart', 'private',
   'New York Life', 'salary_multiple',
   NULL, 1000000, 1.0,
   'All eligible associates receive company-paid Basic Life = 1x annual base salary at no cost, $1,000,000 combined maximum (with supplemental). Carrier: New York Life. Basic AD&D is NOT company-paid here — AD&D is employee-elected/optional ($10,000 increments up to $1,000,000), so has_add=false for the automatic basic benefit. Source: PetSmart''s official benefits site (benefits.petsmart.com).',
   false,
   true, 5.0, NULL, 'Supplemental Life (employee-paid): up to 5x annual base salary ($200,000 cap for Salon Leaders), $1,000,000 combined max; EOI required above 3x. AD&D optional in $10,000 increments up to $1,000,000.',
   NULL, NULL,
   'https://benefits.petsmart.com/us/health-benefits/life-and-accident-insurance/', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_max_multiple = EXCLUDED.supplemental_max_multiple,
  supplemental_max_flat = EXCLUDED.supplemental_max_flat,
  supplemental_notes = EXCLUDED.supplemental_notes,
  spouse_life_available = EXCLUDED.spouse_life_available,
  child_life_available = EXCLUDED.child_life_available,
  source_url = EXCLUDED.source_url, confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by, verified_at = now();

-- Tier child rows for Nordstrom (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'nordstrom';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Job Levels 7-14 (hourly/salaried)', 'hourly|associate|cashier|salesperson|sales associate|stylist|barista|retail|manager|salaried', 'flat', 35000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'Job levels 7-14, both Full Time and Variable classifications: flat $35,000, auto-enrolled, company-paid.'),
  ('Job Levels 17-19 (leadership)', 'director|vice president|vp|senior director|leadership|executive|officer', 'salary_multiple', NULL::integer, 2.0, NULL::integer, false, NULL::integer, 2, 'Job levels 17-19: employer-paid Basic Life = 2x annual base salary.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'nordstrom';
