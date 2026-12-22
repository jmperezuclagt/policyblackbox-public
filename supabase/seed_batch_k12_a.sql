-- Hand-verified seed rows for employer_benefit_facts — Batch: k12 A
-- Large K-12 school districts. Each figure sourced from the district's own
-- benefits page/guide (or the district's EUTF/carrier portal) in this session
-- (2026-07-15) — not fabricated. Raw source notes saved under
-- supabase/employer_benefit_research/<slug>/source.md
-- Skipped (no primary-sourced dollar amount found): Wake County Public School
-- System, Orange County Public Schools (FL), Denver Public Schools, Baltimore
-- County Public Schools, Cypress-Fairbanks ISD, San Antonio ISD, Cobb County
-- School District.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('San Diego Unified School District', 'san diego unified school district', 'k12',
   'The Hartford', 'salary_multiple',
   NULL, 250000, 1.0,
   'District-paid basic term life = 1x annual salary; basic AD&D = 2x annual salary (accidental). Automatic for benefits-eligible employees at no cost, coverage up to $250,000 per district benefits guide.',
   true,
   true, NULL, NULL, 'Voluntary supplemental life available through The Hartford, payroll-deducted.',
   NULL, NULL,
   'https://www.sandiegounified.org/departments/benefits/life_insurance_and_add_coverage', 'high', 'seed'),

  ('Dallas Independent School District', 'dallas independent school district', 'k12',
   'Blue Cross Blue Shield of Texas', 'flat',
   10000, 10000, NULL,
   'District-paid basic life of $10,000 for all full- and part-time employees, no cost.',
   true,
   true, NULL, NULL, 'Employees may elect supplemental life + AD&D through BCBSTX, plus spouse/child (children up to age 26).',
   true, true,
   'https://www.dallasisd.org/departments/benefits', 'medium', 'seed'),

  ('Hawaii Department of Education', 'hawaii department of education', 'k12',
   'Securian Financial (Minnesota Life)', 'flat',
   33770, 33770, NULL,
   'EUTF employer-paid basic group life of $33,770 (Hawaii public school employees are covered under EUTF). Age-based reductions: $21,951 (65-69), $15,197 (70-74), $10,131 (75-79), $6,754 (80+). AD&D not stated as bundled.',
   false,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://web1.lifebenefits.com/content/lifebenefits/eutf/en/active-employees/plan-overview.html', 'high', 'seed'),

  ('Hillsborough County Public Schools', 'hillsborough county public schools', 'k12',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'District-paid basic term life = 1x annual salary (rounded to next $1,000); district-paid basic AD&D = 1x annual salary (rounded to next $1,000).',
   true,
   true, 3.0, NULL, 'Supplemental life available up to 3x salary at employee cost, plus spouse and child (dependent) life.',
   true, true,
   'https://www.hillsboroughschools.org/page/employee-benefitsinsurance', 'medium', 'seed'),

  ('Palm Beach County School District', 'palm beach county school district', 'k12',
   NULL, 'flat',
   20000, 20000, NULL,
   'Board-paid basic term life of $20,000 for employees (School District of Palm Beach County). Voluntary additional life/AD&D available.',
   false,
   true, NULL, NULL, 'Voluntary supplemental/additional life and AD&D available.',
   NULL, NULL,
   'https://resources.finalsite.net/images/v1736460530/palmbeachschoolsorg/j15d5lx3bhbad05pkr9i/2025_EmployeeBenefitsGuide.pdf', 'medium', 'seed'),

  ('Prince George''s County Public Schools', 'prince georges county public schools', 'k12',
   'MetLife', 'salary_multiple',
   NULL, 600000, 2.0,
   'Board-paid basic life = 2x annual salary, rounded up to next $1,000, max $600,000, no cost, effective on date of hire.',
   false,
   true, 5.0, 1000000, 'Voluntary supplemental (MetLife): employee $50,000 increments to $1,000,000 (max 5x salary); spouse $5,000 increments to $50,000; child $2,000 increments to $10,000.',
   true, true,
   'https://www.pgcps.org/offices/benefits/life-insurance', 'high', 'seed'),

  ('Montgomery County Public Schools Maryland', 'montgomery county public schools maryland', 'k12',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Basic employee term life = annual salary rounded to nearest $1,000 x 2 (2x salary; excludes overtime/stipends/supplemental earnings). Cost shared: MCPS pays 83%, employee 17%.',
   false,
   true, 1.0, NULL, 'Optional supplemental = 1x annual salary (rounded down to nearest $1,000), employee pays full age-based cost.',
   NULL, NULL,
   'https://www.montgomeryschoolsmd.org/departments/ersc/employees/benefits/life-insurance/employee', 'high', 'seed'),

  ('Charlotte-Mecklenburg Schools', 'charlottemecklenburg schools', 'k12',
   'Unum', 'flat',
   10000, 10000, NULL,
   'CMS-paid basic term life of $10,000, automatic enrollment for eligible employees. Supplemental through Unum.',
   false,
   true, 5.0, 1000000, 'Supplemental (Unum): employee $10,000 increments $10,000-$1,000,000 (max 5x earnings); spouse $5,000-$100,000; child $2,500-$10,000.',
   true, true,
   'https://www.cmsk12.org/human-resources/benefits/life-insurance', 'high', 'seed'),

  ('Northside Independent School District', 'northside independent school district', 'k12',
   'The Standard', 'flat',
   5000, 5000, NULL,
   'District-paid $5,000 employee basic life included with all NISD UHC medical plans (default). Opt-out alternative for "Life Insurance Only" enrollees: $50,000 or $80,000 at no cost ($80,000 option carries imputed-income tax on $30,000). Supplemental through The Standard.',
   false,
   true, NULL, NULL, 'Supplemental life for employee/spouse/children through The Standard (Standard Insurance Company).',
   true, true,
   'https://www.nisd.net/hr/benefits/insurance', 'medium', 'seed')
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
