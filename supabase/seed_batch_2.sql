-- Second seed batch — researched directly (2026-07-15) after the subagent
-- fleet approach hit permission-prompt issues and was stopped; see
-- supabase/employer_benefit_sources.md for the full fetch log this appends to.
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   source_url, confidence, verified_by)
VALUES
  ('State of Texas', 'state of texas', 'government_state',
   'Securian Financial', 'flat',
   5000, 5000, NULL,
   'Active employees enrolled in a Group Benefits Program (GBP) health plan get $5,000 Basic Term Life + $5,000 AD&D automatically, state-paid, full-time employees. Not available to family members.',
   true, true, 4.0, 400000, 'Optional Term Life (employee-elected) available up to 4x annual salary, capped at $400,000.',
   'https://www.ers.texas.gov/active-employees/health-benefits/basic-term-life-insurance', 'high', 'seed'),

  ('New York City', 'new york city', 'government_city_county',
   NULL, 'salary_multiple',
   15000, 50000, 1.0,
   'NYC Management Benefits Fund (MBF, managerial/non-union employees): Basic Life = 1x annual salary, min $15,000 / max $50,000, no cost to employee. Reduces to 66.67% of salary (min $10k/max $34k) at age 65-69, 50% (min $7.5k/max $25k) at 70+. Retirees: flat $5,000. This is the MBF plan specifically -- other NYC unions/bargaining units likely have separate plans not yet confirmed. AD&D bundling not confirmed from this source.',
   false, NULL, NULL, NULL, NULL,
   'https://www.nyc.gov/site/olr/mbf/mbf-basic-life-and-add-insurance.page', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name,
  formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low,
  flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple,
  tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add,
  supplemental_available = EXCLUDED.supplemental_available,
  supplemental_max_multiple = EXCLUDED.supplemental_max_multiple,
  supplemental_max_flat = EXCLUDED.supplemental_max_flat,
  supplemental_notes = EXCLUDED.supplemental_notes,
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by,
  verified_at = now();
