-- Batch: S&P 500 banks / insurers / financial-services (sector = 'private')
-- Basic Life / AD&D amounts, primary sources only (employer's own domain/SPD).
-- Low hit rate expected: 4 landed of 34 targets. Skips documented at bottom.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Ameriprise Financial', 'ameriprise financial', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1000000, 1.0,
   'Company-paid basic life insurance of 1x Covered Compensation (base salary) at no cost, maximum $1,000,000 (2026 Life Insurance Plan SPD). Basic AD&D is not auto-bundled; AD&D is an elective/purchased coverage.',
   false, true, 8.0, 2000000,
   'Supplemental employee life up to 8x Covered Compensation to a $2M maximum; spouse/domestic partner life 1-6x up to $200,000; child life offered.',
   true, true,
   'https://www.ameriprise.com/binaries/content/assets/ampcom/ucm/p-009641.pdf', 'high', 'seed'),

  ('Voya Financial', 'voya financial', 'private',
   'Voya', 'salary_multiple',
   50000, NULL, 1.0,
   'Company-paid group term basic life AND AD&D coverage of 1x eligible pay OR $50,000 (employee-elected option), per 2024 Voya Benefit Highlights. AD&D bundled at the same amount. Also company-paid business travel accident (BTA) of 5x eligible pay, $100k min / $750k max.',
   true, true, 5.0, 1500000,
   'Supplemental personal life/AD&D up to 5x eligible pay to $1.5M; dependent spouse/domestic partner life up to $100,000; child life up to $15,000.',
   true, true,
   'https://www.voya.com/sites/www/files/2023-11/2024_Voya_Benefit_Highlights.pdf', 'high', 'seed'),

  ('T. Rowe Price', 't rowe price', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1050000, 3.0,
   'Company-provided basic life insurance of 3x annual base salary, maximum $1.05M, with basic AD&D bundled at an additional 3x annual base salary (max $1.05M), per 2026 TRP Benefits Guide.',
   true, true, 6.0, 1500000,
   'Supplemental life up to 6x annual base salary to $1.5M maximum; dependent spouse/domestic partner life up to the lesser of $300,000 or basic life amount; child life $10,000.',
   true, true,
   'https://www.mytrpwellness.com/pdfs/2026_TRP_Benefits_Guide.pdf', 'high', 'seed'),

  ('Assurant', 'assurant', 'private',
   NULL, 'salary_multiple',
   50000, NULL, 1.0,
   'Company-paid default (auto-enrolled) basic life insurance of 1x plan pay, reducible to $50,000 at any time; basic AD&D is a company-paid default. Per Assurant Health and Welfare Benefit Plan SPD (Rev. Jan 2026).',
   true, true, 8.0, NULL,
   'Supplemental life 1-8x plan pay (employee-paid); supplemental AD&D 1-8x plan pay; dependent life for spouse/domestic partner and children.',
   true, true,
   'https://www.myassurantbenefits.com/documents/librariesprovider26/plan-documents-resources/assurant-health-and-welfare-benefit-plan-summary-plan-description.pdf', 'high', 'seed')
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

-- SKIPPED (no citable primary source stating an actual dollar amount/formula):
--   Synchrony Financial, Discover Financial Services, Ally Financial, Fifth Third
--   Bancorp, KeyCorp, Regions Financial, M&T Bank, Huntington Bancshares, Zions
--   Bancorporation, Comerica, Northern Trust, State Street Corporation, BNY Mellon,
--   Raymond James Financial, T. Rowe Price (landed), Invesco, Franklin Resources,
--   Chubb Limited, Marsh McLennan, Aon plc, Arthur J. Gallagher, Globe Life,
--   Unum Group, Principal Financial Group, Lincoln National Corporation, Genworth
--   Financial, The Hartford, Willis Towers Watson, Fiserv, Global Payments.
-- Reasons: only Glassdoor/crowdsourced /Built In/PayScale (crowdsourced, disallowed)
-- carried figures; employer careers/benefits pages named "life & AD&D" without a
-- dollar amount or multiple; and the many that ARE life insurers publish product
-- pages for the plans they SELL, not their own employees' basic-life amounts.
-- No structured tier rows: none of the landed employers are tiered_by_classification.
