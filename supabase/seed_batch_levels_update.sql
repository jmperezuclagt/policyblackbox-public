-- Seed batch levels updates (large tech giants)
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, source_url, confidence, verified_by)
VALUES
  ('Netflix', 'netflix', 'private',
   NULL, 'flat',
   1500000, 1500000, NULL, 'A taxable $1.5 million USD flat amount.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Meta', 'meta', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0, '3x Base Salary. Survivor Benefits for Spouse and Child.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Google', 'google', 'private',
   NULL, 'salary_multiple',
   NULL, 2500000, 3.0, 'Basic coverage at 3 times your annual base salary including commissions, to a maximum of $2,500,000. Survivor Income Benefit which provides spouses/partners with 50% of your income up to 10 years (maximum $12,500 per month) and children up to $1,000 per month.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Microsoft', 'microsoft', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0, '3x an employees annual salary.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Amazon', 'amazon', 'private',
   NULL, 'salary_multiple',
   NULL, 500000, 2.0, '2x base salary up to $500k payment max.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Intuit', 'intuit', 'private',
   NULL, 'salary_multiple',
   50000, NULL, 2.0, '2 x salary, with a minimum coverage of $50,000.',
   true,
   NULL, NULL, 'low', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name,
  formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low,
  flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple,
  tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add,
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by,
  verified_at = now()
  WHERE public.employer_benefit_facts.confidence <> 'high' OR EXCLUDED.confidence = 'high';
