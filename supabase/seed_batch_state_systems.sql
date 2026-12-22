-- Batch: Public university systems & large state entities sharing state group-life plans
-- Sector: government_state
-- Every row cites a primary/official source (see supabase/employer_benefit_research/<slug>/source.md)

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Texas A&M University System', 'texas am university system', 'government_state',
   'The Hartford', 'flat',
   7500, 7500, NULL,
   'Basic Life is included with all A&M System health plans: $7,500 term life plus $5,000 AD&D, employer-paid, underwritten by The Hartford. Alternate Basic Life (2x salary, voluntary; reduces to $30,000 at retirement) and Optional Life (flat increments) are employee-paid. Dependent Life up to $10,000 per child.',
   true, true, NULL, NULL,
   'Voluntary Optional Life sold in flat increments; Alternate Basic Life = 2x salary. Dependent Life covers spouse and children.',
   true, true,
   'https://assets.system.tamus.edu/files/benefits/website/SPDs/SPDLife.pdf', 'high', 'seed'),

  ('University System of Georgia', 'university system of georgia', 'government_state',
   'MetLife', 'flat',
   25000, 25000, NULL,
   '$25,000 Basic Life Insurance with matching AD&D, employer-paid at no cost to the employee.',
   true, true, 8, 2500000,
   'Employee supplemental life 1x-8x annual salary up to $2,500,000; voluntary AD&D up to $500,000. Spouse life in $10,000 increments to $500,000; child life in $5,000 increments to $15,000.',
   true, true,
   'https://benefits.usg.edu/money-and-financial-protection/life-insurance', 'high', 'seed'),

  ('University of Wisconsin System', 'university of wisconsin system', 'government_state',
   'Securian Financial', 'salary_multiple',
   NULL, NULL, 1.0,
   'Wisconsin State Group Life Insurance (administered by ETF, underwritten by Securian). Basic coverage = one unit = highest calendar-year earnings rounded up to the next $1,000. Contributory plan: the Universities of Wisconsin contribute 65.25% of the Basic premium.',
   false, true, 1, NULL,
   'Supplemental coverage = one additional unit of highest calendar-year earnings; additional employer/spouse/dependent plans available.',
   true, true,
   'https://www.wisconsin.edu/ohrwd/benefits/life/sgl/', 'high', 'seed'),

  ('Minnesota State Colleges and Universities', 'minnesota state colleges and universities', 'government_state',
   'Securian Financial', 'salary_multiple',
   NULL, 200000, 1.0,
   'SEGIP Basic Life is employer-paid (state pays full cost). Amount is based on annual salary per the applicable collective bargaining agreement (commonly equal to annual salary), maximum $200,000. Underwritten by Minnesota Life / Securian. AD&D is optional (not part of basic).',
   false, true, NULL, 500000,
   'Employee additional life up to $500,000; spouse life up to $500,000; child life $10,000 fixed. Optional employee/spouse AD&D.',
   true, true,
   'https://mn.gov/mmb/segip/benefits/life-insurance/', 'high', 'seed'),

  ('Los Angeles Community College District', 'los angeles community college district', 'government_state',
   NULL, 'flat',
   50000, 50000, NULL,
   'District provides a $50,000 Basic Life policy free of charge to each employee.',
   false, NULL, NULL, NULL, NULL, NULL, NULL,
   'https://www.laccd.edu/offices/pc/job-app-center/salary-benefits', 'medium', 'seed'),

  ('Northern Virginia Community College', 'northern virginia community college', 'government_state',
   'Securian Financial', 'salary_multiple',
   NULL, NULL, 2.0,
   'VRS Basic Group Life: natural-death benefit = annual salary rounded up to the next $1,000, then doubled (2x salary); accidental death = 4x salary. Employer pays 100% of the Basic coverage cost. Administered by Securian for the Virginia Retirement System.',
   true, true, 4, 700000,
   'Optional Group Life 1x-4x annual salary up to $700,000.',
   true, true,
   'https://www.varetire.org/benefits-and-programs/benefits/life-insurance/basic-group-life-insurance/', 'high', 'seed'),

  ('Ivy Tech Community College', 'ivy tech community college', 'government_state',
   'The Standard', 'salary_multiple',
   NULL, NULL, 1.0,
   'College-paid Basic Life = 100% of basic annual salary rounded up to the next $1,000, with matching AD&D. Carrier: The Standard.',
   true, true, NULL, 700000,
   'Additional employee life up to $700,000 in $10,000 increments; spouse $10,000; child $5,000.',
   true, true,
   'https://www.ivytech.edu/about-ivy-tech/college-operations/human-resources/benefits/disability-and-life-insurance/', 'high', 'seed'),

  ('Lone Star College', 'lone star college', 'government_state',
   'Securian Financial', 'flat',
   5000, 5000, NULL,
   'Participates in the ERS Texas Group Benefits Program: $5,000 Basic Term Life plus $5,000 AD&D, provided to employees enrolled in a health plan. State pays 100% of the premium for full-time (50% for part-time).',
   true, true, 4, NULL,
   'ERS Optional Term Life up to 4x annual salary; Dependent Term Life $5,000.',
   true, true,
   'https://www.lonestar.edu/ers-benefits.htm', 'high', 'seed'),

  ('Austin Community College', 'austin community college', 'government_state',
   'Securian Financial', 'salary_multiple',
   NULL, NULL, 1.0,
   'ACC pays Basic Life = 1x annual salary for full-time employees, plus $55,000 AD&D for all eligible full-time employees. Administered through the ERS Texas Group Benefits Program.',
   true, true, 4, NULL,
   'Optional life up to 4x annual salary; Dependent life $5,000 per dependent plus $5,000 AD&D.',
   true, true,
   'https://offices.austincc.edu/human-resources/life-insurance-programs-for-employees/', 'high', 'seed'),

  ('Portland Community College', 'portland community college', 'government_state',
   'The Standard', 'tiered_by_classification',
   20000, 50000, NULL,
   'Employer-paid Basic Life and matching AD&D through The Standard: $20,000 for Classified, Faculty, and Academic Professionals; $50,000 for Management and Confidential employees.',
   true, true, NULL, 200000,
   'Optional employee life up to $200,000 guaranteed issue; spouse $10,000-$500,000; child up to $10,000.',
   true, true,
   'https://www.pcc.edu/hr/benefits/life-disability/', 'high', 'seed'),

  ('Broward College', 'broward college', 'government_state',
   'Securian Financial', 'salary_multiple',
   25000, NULL, 1.0,
   'Florida State Group Insurance: $25,000 state-paid Basic Life; Broward College adds coverage equal to 1x salary minus $25,000, so total employer-paid coverage is approximately 1x annual salary (minimum $25,000). Underwritten by Minnesota Life / Securian.',
   false, true, 7, 1000000,
   'Optional employee life up to 7x salary ($1,000,000 max); spouse life up to $20,000; child life $10,000.',
   true, true,
   'https://www.broward.edu/jobs/benefits/', 'high', 'seed'),

  ('Miami Dade College', 'miami dade college', 'government_state',
   NULL, 'salary_multiple',
   NULL, 400000, 1.0,
   'Employer-paid Basic Life = 1x annual base salary rounded to the next lower $100, maximum $400,000, with matching AD&D. Age-based reductions begin at age 60.',
   true, true, 3, 400000,
   'Supplemental life 1x-3x annual base salary ($400,000 max); spouse/domestic partner $15,000; child $7,500.',
   true, true,
   'https://www.mdc.edu/humanresources/benefits.aspx', 'high', 'seed'),

  ('Valencia College', 'valencia college', 'government_state',
   NULL, 'flat',
   25000, 25000, NULL,
   'Valencia pays 100% of the premium for $25,000 Basic Life through the Florida State Group Insurance Program (SGIP).',
   false, true, NULL, NULL,
   'Supplemental life for employee and dependents available at group rates.',
   NULL, NULL,
   'https://valenciacollege.edu/employees/human-resources/benefits.php', 'medium', 'seed'),

  ('Maricopa County Community College District', 'maricopa county community college district', 'government_state',
   'MetLife', 'flat',
   20000, 20000, NULL,
   '$20,000 MetLife Basic Life at no cost to eligible employees, plus employer-paid basic AD&D.',
   true, true, NULL, 500000,
   'Voluntary supplemental life / AD&D (portable) up to $500,000.',
   true, true,
   'https://www.maricopa.edu/about/careers/benefits', 'medium', 'seed')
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

-- Tier child rows for Portland Community College (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'portland community college';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Classified / Faculty / Academic Professional', 'classified|faculty|instructor|professor|academic professional|staff', 'flat', 20000, NULL::numeric, NULL::integer, true, 20000::integer, 1, 'Employer-paid Basic Life + matching AD&D through The Standard.'),
  ('Management / Confidential', 'management|manager|confidential|director|administrator|dean|executive', 'flat', 50000, NULL::numeric, NULL::integer, true, 50000::integer, 2, 'Employer-paid Basic Life + matching AD&D through The Standard.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'portland community college';
