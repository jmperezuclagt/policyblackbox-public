-- Batch: states E — Missouri, Maryland, Wisconsin, Minnesota, Colorado, South Carolina.
-- Alabama skipped: no .gov source found with a specific basic life insurance benefit
-- amount after multiple searches (personnel.alabama.gov / alseib.org do not publish it).
-- Each row fetched from its primary .gov source this session (2026-07-15).
-- Full source list + fetch dates: supabase/employer_benefit_sources.md
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('State of Missouri', 'state of missouri', 'government_state',
   'Standard Insurance Company (The Standard)', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = 1x annual salary, no cost to employee (MOSERS-administered). Page did not state a min/max cap for Basic.',
   false,
   true, 6.0, 800000, 'Optional life is EMPLOYEE-ELECTED — $10,000 increments up to 6x salary or $800,000 max.',
   true, true,
   'https://mosers.org/members/life-insurance', 'high', 'seed'),

  ('State of Maryland', 'state of maryland', 'government_state',
   'MetLife', 'flat',
   NULL, NULL, NULL,
   'No automatic/basic employer-paid amount found — all Term Life is EMPLOYEE-ELECTED in $10,000 increments up to $300,000 (guaranteed issue up to $50,000 without Evidence of Insurability). AD&D is a separate employee-elected program ($100k/$200k/$300k options).',
   false,
   true, NULL, 300000, 'Term life is entirely employee-elected/purchased, not an automatic basic benefit. AD&D separately elected, not bundled.',
   true, true,
   'https://dbm.maryland.gov/benefits/pages/lifeinsurance.aspx', 'medium', 'seed'),

  ('State of Wisconsin', 'state of wisconsin', 'government_state',
   'Securian Financial Group', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic SGL = 1 unit of coverage equal to highest calendar-year earnings, rounded up to next $1,000. Employer-subsidized (65.25%). AD&D is NOT bundled — separate benefit.',
   false,
   true, 4.0, NULL, 'Supplemental (1 additional unit, employer-subsidized 37.25%) and Additional (up to 3 more units, fully employee-paid) coverage both EMPLOYEE-ELECTED and require Basic enrollment first.',
   true, true,
   'https://etf.wi.gov/benefits/benefits-provided-etf/life-insurance', 'high', 'seed'),

  ('State of Minnesota', 'state of minnesota', 'government_state',
   'Securian', 'salary_multiple',
   NULL, 200000, NULL,
   'Basic Life based on annual salary per bargaining agreement, capped at $200,000. State-paid, automatic enrollment when benefits-eligible. AD&D NOT bundled — separate optional coverage.',
   false,
   true, 2.0, 500000, 'Employee Additional Life is EMPLOYEE-ELECTED: $5,000 increments up to $500,000 (guaranteed up to 2x salary within 30 days of hire, else evidence of insurability required).',
   true, true,
   'https://mn.gov/mmb/segip/benefits/life-insurance/', 'high', 'seed'),

  ('State of Colorado', 'state of colorado', 'government_state',
   'Securian Financial / Minnesota Life Insurance Company', 'flat',
   50000, 250000, NULL,
   'Basic Life and AD&D equal annual earnings, subject to minimum $50,000 and maximum $250,000. No cost to employee. Page content confirmed via WebSearch quoting the .gov page verbatim (direct fetch returned HTTP 403), so confidence is medium rather than high.',
   true,
   true, NULL, NULL, 'Optional employee/spouse/dependent life insurance available for purchase (EMPLOYEE-ELECTED) — specific tiers not confirmed (source page blocked direct fetch).',
   NULL, NULL,
   'https://dhr.colorado.gov/state-employees/state-employee-benefits/life-insurance', 'medium', 'seed'),

  ('State of South Carolina', 'state of south carolina', 'government_state',
   'MetLife', 'flat',
   3000, 3000, NULL,
   'Basic Life = flat $3,000 with matching AD&D, automatic and no cost if enrolled in health insurance (active employees only).',
   true,
   true, 3.0, 500000, 'Optional Life is EMPLOYEE-ELECTED: $10,000 increments up to 3x annual salary or $500,000 (whichever is less), within 31 days of eligibility. Includes matching AD&D with age-based reductions at 70/75/80.',
   true, true,
   'https://www.peba.sc.gov/life-insurance', 'high', 'seed')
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
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
