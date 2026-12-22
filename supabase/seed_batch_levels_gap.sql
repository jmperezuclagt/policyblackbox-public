-- Seed crowdsourced gap list scraper updates
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, source_url, confidence, verified_by)
VALUES
  ('Moderna', 'moderna', 'private', NULL, 'salary_multiple', NULL, 900000, 2.0, '2X annual earnings to a maximum of $900,000.', true, NULL, NULL, 'low', 'seed'),
  ('Principal Financial Group', 'principal financial group', 'private', NULL, 'salary_multiple', NULL, 1000000, 1.5, '1.5x salary up to $1M.', true, NULL, NULL, 'low', 'seed'),
  ('Zimmer Biomet', 'zimmer biomet', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, '2x salary, up to $1 million.', true, NULL, NULL, 'low', 'seed'),
  ('Southwest Airlines', 'southwest airlines', 'private', NULL, 'flat', 50000, 50000, NULL, '$50,000 basic term life insurance.', true, NULL, NULL, 'low', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now()
  WHERE public.employer_benefit_facts.confidence <> 'high';
