-- seed_batch_states_retry.sql
-- Retry of previously-skipped state employee group life plans (sector='government_state').
-- Employer-provided BASIC life / AD&D amounts, primary sources only (.gov / official carrier).
-- 10 rows landed. Skipped: Georgia, North Carolina, Alabama, North Dakota, Arkansas (see report).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('State of Arizona', 'state of arizona', 'government_state',
   'Securian Financial', 'flat',
   15000, 15000, NULL,
   'ADOA Benefit Options: State provides $15,000 Basic Life plus $15,000 Basic AD&D to benefits-eligible employees, employer-paid. Voluntary supplemental life/AD&D in $5,000 units up to lesser of 3x earnings or $500,000.',
   true, true, NULL, 500000, 'Supplemental life & AD&D up to lesser of 3x annual earnings or $500,000.',
   NULL, NULL,
   'https://benefitoptions.az.gov/lifeinsurance', 'medium', 'seed'),

  ('State of Hawaii', 'state of hawaii', 'government_state',
   'Securian Financial (Minnesota Life)', 'flat',
   33770, 33770, NULL,
   'EUTF active employee Basic Group Life = $33,770 for employees under age 65, employer-paid at no cost. Age reductions: $21,951 (65-69), $15,197 (70-74), $10,131 (75-79), $6,754 (80+).',
   false, false, NULL, NULL, NULL,
   NULL, NULL,
   'https://web1.lifebenefits.com/content/lifebenefits/eutf/en/active-employees/plan-overview.html', 'high', 'seed'),

  ('State of New Mexico', 'state of new mexico', 'government_state',
   'Securian Financial (Minnesota Life)', 'flat',
   50000, 50000, NULL,
   'SoNM Group Benefits: eligible state employees automatically enrolled in $50,000 Basic Life, State pays 100% of premiums. Voluntary supplemental life available.',
   false, true, NULL, NULL, 'Voluntary supplemental life available (Securian).',
   NULL, NULL,
   'https://www.mybenefitsnm.com/documents/Securian-Minnesota-Life-Insurance-SOB.pdf', 'medium', 'seed'),

  ('State of Kansas', 'state of kansas', 'government_state',
   'Standard Insurance Company', 'salary_multiple',
   NULL, NULL, 1.5,
   'KPERS employer-paid Basic Group Life = 150% of annual compensation. Optional Group Life (employee-elected) up to $400,000 (GI $250,000 within 30 days of hire); spouse up to $100,000 (GI $25,000); child $10,000 or $20,000.',
   false, true, NULL, 400000, 'Optional Group Life up to $400,000; spouse up to $100,000; child $10,000/$20,000.',
   true, true,
   'https://www.kspers.gov/optionallife', 'medium', 'seed'),

  ('State of Oklahoma', 'state of oklahoma', 'government_state',
   'HealthChoice (EGID)', 'flat',
   20000, 20000, NULL,
   'EGID HealthChoice Basic Life = $20,000 with AD&D, funded through the state flexible benefit allowance (74 O.S. 1370). Max EGID supplemental life $500,000.',
   true, true, NULL, 500000, 'Supplemental HealthChoice life up to $500,000 maximum.',
   NULL, NULL,
   'https://oklahoma.gov/egid/life-insurance.html', 'medium', 'seed'),

  ('State of Vermont', 'state of vermont', 'government_state',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Vermont DHR basic group term life = 2x annual base salary (rounded down to nearest $100); AD&D = additional 2x salary. State pays 75% of premium, employee 25%. Automatic enrollment. Supplemental term life up to 8x salary, max $1,000,000.',
   true, true, 8, 1000000, 'Supplemental term life up to 8x annual salary, max $1,000,000.',
   NULL, NULL,
   'https://humanresources.vermont.gov/benefits-wellness/life-insurance', 'medium', 'seed'),

  ('State of Nevada', 'state of nevada', 'government_state',
   'UnitedHealthcare', 'flat',
   25000, 25000, NULL,
   'PEBP Basic Term Life = $25,000 at no cost to eligible active full-time state employees (and NSHE professionals), employer-paid. Voluntary supplemental life offered separately.',
   false, true, NULL, NULL, 'Voluntary supplemental life offered separately through PEBP.',
   NULL, NULL,
   'https://www.pebp.nv.gov/plans/basic-life-insurance-the-member-assistance-program-travel-assistance/', 'high', 'seed'),

  ('State of Idaho', 'state of idaho', 'government_state',
   'Principal', 'salary_multiple',
   NULL, NULL, 1.0,
   'Idaho OGI Basic Life = 1x annual salary (rounded up to next $1,000), state pays premium. Basic plan also includes $10,000 spouse life and $5,000 child life. Optional voluntary term life 1x/2x/3x salary, max $500,000.',
   false, true, 3, 500000, 'Optional voluntary term life 1x/2x/3x salary, max $500,000.',
   true, true,
   'https://ogi.idaho.gov/life-insurance-plans/', 'high', 'seed'),

  ('State of Montana', 'state of montana', 'government_state',
   'Blue Cross Blue Shield of Montana', 'flat',
   14000, 14000, NULL,
   'Montana State Plan provides $14,000 basic term life via employer contribution (no employee contribution). Fully-insured Group Term Life + AD&D underwritten by BCBSMT. Optional/voluntary life available.',
   true, true, NULL, NULL, 'Optional/voluntary life available through HCBD.',
   NULL, NULL,
   'https://benefits.mt.gov/life-and-accident/', 'high', 'seed'),

  ('State of Wyoming', 'state of wyoming', 'government_state',
   'Standard Insurance Company', 'flat',
   50000, 50000, NULL,
   'Wyoming EGI Basic (Core) Life provided by Standard Insurance Company, employer-paid via employer contribution. Death benefit $50,000 through age 59, declining thereafter per age-reduction schedule. Voluntary supplemental life available.',
   false, true, NULL, NULL, 'Voluntary supplemental life available through EGI (The Standard).',
   NULL, NULL,
   'https://ai.wyo.gov/divisions/human-resources/group-insurance/active-employees/basic-core-benefits', 'medium', 'seed')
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
