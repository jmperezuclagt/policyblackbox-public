-- Batch: private airlines/logistics (Delta, United, American, FedEx, UPS)
-- Scope for this batch: Delta Air Lines, United Airlines, American Airlines, FedEx, UPS.
--
-- Only American Airlines yielded a citable, specific basic-life-insurance figure.
-- Delta, United, FedEx, UPS: official pages confirm basic life insurance exists as a
-- benefit but none published a specific dollar amount, salary multiple, or formula
-- that could be fetched and verified in this session. See
-- supabase/employer_benefit_research/<company>/source.md for what was checked.
-- Full source list + fetch dates: supabase/employer_benefit_sources.md

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('American Airlines', 'american airlines', 'private',
   NULL, 'salary_multiple',
   NULL, 70000, 2.0,
   'Basic life insurance is company-paid at 2x annual pay, capped at $70,000 (employee may elect a lower amount). Pilots are a distinct workgroup, auto-enrolled at the $750,000 coverage level by default if no affirmative election is made — not modeled by the salary-multiple fields above, flag for pilots specifically.',
   false,
   true, 'Additional/supplemental life and accident insurance available at group rates; specific supplemental multiples/caps not verified in this session.',
   'https://my.aa.com/life-accident', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();

-- No rows for Delta Air Lines, United Airlines, FedEx, UPS — no citable exact
-- dollar amount/formula found for basic life insurance. Do not fabricate.
