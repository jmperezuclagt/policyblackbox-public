-- Hand-verified seed rows for employer_benefit_facts — Batch: universities A
-- SUNY, University of Texas System, Ohio State University, Penn State University,
-- Indiana University, University of Florida, University of Washington, University of Wisconsin.
-- Each fetched from its primary .edu (or state benefits portal) source in this session
-- (2026-07-15) — not fabricated. Full source pages saved under
-- supabase/employer_benefit_research/<university_slug>/source.md
-- Fetch log: supabase/employer_benefit_sources.md ("Batch: universities A")

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('SUNY', 'suny', 'university',
   'Securian Life Insurance Company', 'flat',
   50000, 50000, NULL,
   'Flat $50,000 basic life for all eligible regular/postdoctoral employees (RF-administered), no cost to employee.',
   true,
   true, 'Supplemental is EMPLOYEE-ELECTED: 1-7x annual salary rounded to next $1,000, up to $300,000.',
   'https://benefits.rfsuny.org/regular--postdoctoral-employees/life-insurance/basic-life-insurance/', 'high', 'seed'),

  ('University of Texas System', 'university of texas system', 'university',
   'Blue Cross and Blue Shield of Texas (BCBSTX)', 'flat',
   50000, 50000, NULL,
   'Flat $50,000 basic GTL, automatic for full-time employees enrolled in UT SELECT Medical, no cost, no EOI required.',
   false,
   true, 'AD&D relationship to basic life not clearly confirmed as automatically bundled — treated as false pending verification. Supplemental is EMPLOYEE-ELECTED: Employee Voluntary GTL 1-10x annual compensation up to $2,000,000; Dependent Voluntary GTL $10,000 per spouse/child; Additional Spouse Voluntary GTL $15,000 or $40,000. EOI required above 3x salary or for spouse supplemental.',
   'https://www.utsystem.edu/offices/employee-benefits/insurance-0/life-insurance', 'medium', 'seed'),

  ('UT System', 'ut system', 'university',
   'Blue Cross and Blue Shield of Texas (BCBSTX)', 'flat',
   50000, 50000, NULL,
   'Same plan as University of Texas System (alias) — see that row.',
   false,
   true, 'See University of Texas System row.',
   'https://www.utsystem.edu/offices/employee-benefits/insurance-0/life-insurance', 'medium', 'seed'),

  ('Ohio State University', 'ohio state university', 'university',
   'Minnesota Life (Securian Financial)', 'salary_multiple',
   NULL, 250000, 2.5,
   'GTLI = 2.5x annual regular base pay, capped at $250,000, no cost to eligible faculty/staff. Subject to age-based reductions beginning at 65.',
   true,
   true, 'Supplemental is EMPLOYEE-ELECTED and employee-paid: Voluntary Group Term Life (VGTLI) up to $1,000,000 for self; spouse $25,000-$300,000; dependent children to age 26. Guaranteed issue at initial eligibility.',
   'https://hr.osu.edu/benefits/life-insurance/', 'high', 'seed'),

  ('Ohio State', 'ohio state', 'university',
   'Minnesota Life (Securian Financial)', 'salary_multiple',
   NULL, 250000, 2.5,
   'Same plan as Ohio State University (alias) — see that row.',
   true,
   true, 'See Ohio State University row.',
   'https://hr.osu.edu/benefits/life-insurance/', 'high', 'seed'),

  ('Penn State University', 'penn state university', 'university',
   'Prudential', 'tiered_by_classification',
   25000, 50000, NULL,
   'Regular full-time faculty and staff: $50,000 flat, no cost. Technical Service Union (TSU) members: $25,000 flat, no cost.',
   false,
   true, 'Supplemental is EMPLOYEE-ELECTED: employees enrolled in optional life insurance may increase coverage by 1x salary during annual Open Enrollment (November). AD&D not confirmed on source page.',
   'https://www.psu.edu/news/human-resources/story/changes-coming-university-paid-basic-life-insurance', 'medium', 'seed'),

  ('Penn State', 'penn state', 'university',
   'Prudential', 'tiered_by_classification',
   25000, 50000, NULL,
   'Same plan as Penn State University (alias) — see that row.',
   false,
   true, 'See Penn State University row.',
   'https://www.psu.edu/news/human-resources/story/changes-coming-university-paid-basic-life-insurance', 'medium', 'seed'),

  ('Indiana University', 'indiana university', 'university',
   'The Standard', 'flat',
   50000, 50000, NULL,
   'Flat $50,000 basic group life for all benefits-eligible employees, no cost. Automatic dependent coverage included: spouse $3,000, each eligible child (birth-age 25) $1,000.',
   true,
   true, 'AD&D matches basic life amount ($50,000). Supplemental is EMPLOYEE-ELECTED: Supplemental Group Life Insurance for self/family plus separate supplemental AD&D available for purchase.',
   'https://hr.iu.edu/benefits/current-employee/life-insurance/basic.html', 'high', 'seed'),

  ('University of Florida', 'university of florida', 'university',
   'MetLife', 'flat',
   25000, 25000, NULL,
   'University of Florida participates in the State of Florida group insurance program for Basic Life: flat $25,000, employer-paid for full-time employees (part-time pays pro-rated premium by FTE). Effective Jan 1 2026, State term life basic plan no longer includes AD&D (only UFSelect term life via The Standard includes AD&D).',
   false,
   true, 'Supplemental is EMPLOYEE-ELECTED and employee-paid: additional term life 1-7x base annual earnings up to $1,000,000 via People First; also UFSelect term life through The Standard for permanent employees working >=20 hrs/week (.50 FTE+).',
   'https://www.mybenefits.myflorida.com/myhealth/life_insurance_plans', 'medium', 'seed'),

  ('UF', 'uf', 'university',
   'MetLife', 'flat',
   25000, 25000, NULL,
   'Same plan as University of Florida (alias) — see that row.',
   false,
   true, 'See University of Florida row.',
   'https://www.mybenefits.myflorida.com/myhealth/life_insurance_plans', 'medium', 'seed'),

  ('University of Washington', 'university of washington', 'university',
   'MetLife', 'flat',
   35000, 35000, NULL,
   'Flat $35,000 basic life, no cost to employee. Basic AD&D of $5,000 bundled separately (see has_add).',
   true,
   true, 'Supplemental is EMPLOYEE-ELECTED: Employee Optional Life in $10,000 increments up to $500,000 guaranteed issue (up to $1,000,000 with underwriting); Spouse/Domestic Partner Optional Life up to $100,000 guaranteed issue (max 50% of employee optional); Child Optional Life up to $20,000; Optional AD&D for employee/spouse/children up to $250,000.',
   'https://hr.uw.edu/benefits/insurance/other/life-insurance-accidental-death-dismemberment/', 'high', 'seed'),

  ('UW', 'uw', 'university',
   'MetLife', 'flat',
   35000, 35000, NULL,
   'Same plan as University of Washington (alias) — see that row.',
   true,
   true, 'See University of Washington row.',
   'https://hr.uw.edu/benefits/insurance/other/life-insurance-accidental-death-dismemberment/', 'high', 'seed'),

  ('University of Wisconsin', 'university of wisconsin', 'university',
   'Securian Financial Group', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic (one unit) = highest calendar year earnings rounded up to next $1,000 (~1x salary), no explicit cap found. Employer contributes 65.25% of Basic premium (employee pays remainder — not fully employer-paid).',
   true,
   true, 'AD&D integrated: accidental death doubles the benefit; partial benefit for dismemberment. Supplemental is EMPLOYEE-ELECTED: Supplemental unit (1 additional unit, requires Basic), Additional coverage (1-3 more units), Spouse coverage up to $10,000, Dependent child coverage up to $5,000/unit (max 2 units) — employee pays full cost of Additional/Spouse/Dependent.',
   'https://www.wisconsin.edu/ohrwd/benefits/life/sgl/', 'medium', 'seed'),

  ('UW-Madison', 'uw madison', 'university',
   'Securian Financial Group', 'salary_multiple',
   NULL, NULL, 1.0,
   'Same plan as University of Wisconsin (alias) — see that row.',
   true,
   true, 'See University of Wisconsin row.',
   'https://www.wisconsin.edu/ohrwd/benefits/life/sgl/', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
