-- Employer Benefit Facts — S&P MidCap 400 batch A (sector: private)
-- Primary-sourced rows only. Low hit rate (industrials rarely publish figures).
-- Landed: Williams-Sonoma, Carlisle Companies, Acuity Brands.
-- See supabase/employer_benefit_research/<slug>/source.md for audit trail.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Williams-Sonoma', 'williams sonoma', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1000000, 1.0,
   'Basic Life: 1x base earnings, employer-paid (WSI pays 100%); employees may instead elect a flat $50,000 to avoid EOI. Basic AD&D: 1x base earnings, $1,000,000 maximum, employer-paid. Both automatically enrolled. Carrier: MetLife.',
   true, true, 5.0, 1000000, 'Supplemental Life for employee: $10,000 to 5x base earnings ($5,000 increments), $1,000,000 max. Spouse/domestic partner supplemental life: $10,000 to $100,000. Dependent child supplemental life available.',
   true, true,
   'https://mywsibenefits.com/wp-content/uploads/2025/04/250407_WSI_BenefitsGuide_FINAL150_L.pdf', 'high', 'seed'),

  ('Carlisle Companies', 'carlisle companies', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.0,
   'Basic Life: 2x base annual earnings rounded up to next $1,000, not to exceed $1,000,000; company-paid and automatic (no enrollment). Basic AD&D bundled with basic life (50%-100% of coverage by loss type).',
   true, true, 8.0, 1000000, 'Supplemental Life & AD&D via Prudential: employee up to 8x base salary ($1,000,000 max); spouse $10,000/$25,000/$50,000; child flat $10,000. EOI may be required for higher amounts.',
   true, true,
   'https://carlislebenefits.com/Money/Life-Insurance', 'high', 'seed'),

  ('Acuity Brands', 'acuity brands', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Basic Life and AD&D: 2x annual salary, company-paid; no dollar cap stated on the official benefits page. AD&D bundled with basic life.',
   true, true, NULL, NULL, 'Supplemental Life and AD&D available for employee, spouse, and children; additional voluntary AD&D also offered for employee and eligible dependents.',
   true, true,
   'https://careers.acuityinc.com/content/benefits/?locale=en_US', 'high', 'seed')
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
