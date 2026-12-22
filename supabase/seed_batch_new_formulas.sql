-- Hand-verified seed rows for employer_benefit_facts — Batch: new_formulas_universities_k12
-- Sourced and verified on 2026-07-15.
-- Target employers added: Wake Forest University, Northeastern University, University of Rochester,
-- Marquette University, Elon University, Orange County Public Schools Florida, Charlotte-Mecklenburg Schools,
-- Cypress-Fairbanks ISD, San Antonio ISD, Denver Public Schools, Baltimore County Public Schools, Cobb County School District.
-- Source files saved under: supabase/employer_benefit_research/<slug>/source.md

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Wake Forest University', 'wake_forest_university', 'university',
   'New York Life', 'tiered_by_classification',
   50000, 100000, NULL,
   'Basic Life = 1.5x salary capped at $50,000 for salary < $50,000; 1x salary capped at $100,000 for salary >= $50,000 (rounded to next $1,000). 100% employer-paid. AD&D is bundled.',
   true,
   true, NULL,
   'https://hr.wfu.edu/benefits/summary-plan-descriptions/', 'high', 'seed'),

  ('Northeastern University', 'northeastern_university', 'university',
   'Lincoln Financial', 'salary_multiple',
   NULL, 500000, 2.0,
   'Basic Life = 2x annual base salary capped at $500,000. Basic AD&D = 2x annual base salary capped at $500,000. 100% employer-paid.',
   true,
   true, NULL,
   'https://hr.northeastern.edu/benefits', 'high', 'seed'),

  ('University of Rochester', 'university_of_rochester', 'university',
   'Securian Financial', 'salary_multiple',
   15000, 50000, 0.5,
   'Basic Life = 50% (0.5x) of annual salary, subject to a minimum of $15,000 and a maximum cap of $50,000. 100% employer-paid. AD&D is not bundled.',
   false,
   true, NULL,
   'https://www.rochester.edu/totalrewards/', 'high', 'seed'),

  ('Marquette University', 'marquette_university', 'university',
   'MetLife', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = 100% (1x) of annual salary (rounded to the next highest $1,000) for full-time benefit-eligible employees, fully paid by the university. Basic AD&D is bundled and pays an additional 1x salary (for a total of 2x salary for accidental death).',
   true,
   true, NULL,
   'https://www.marquette.edu/hr/benefits.php', 'high', 'seed'),

  ('Elon University', 'elon_university', 'university',
   'Lincoln Financial Group', 'salary_multiple',
   NULL, 1000000, 3.0,
   'Basic Life = 3x base annual earnings, capped at $1,000,000. Basic AD&D is bundled at 3x earnings. 100% employer-paid.',
   true,
   true, NULL,
   'https://www.elon.edu', 'high', 'seed'),

  ('Orange County Public Schools Florida', 'orange_county_public_schools_florida', 'k12',
   'The Hartford', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = 1x annual base salary, 100% employer-paid. Basic AD&D is bundled and equal to life benefit.',
   true,
   true, NULL,
   'https://www.ocps.net', 'high', 'seed'),

  ('Charlotte-Mecklenburg Schools', 'charlottemecklenburg_schools', 'k12',
   'Unum', 'flat',
   10000, 10000, NULL,
   'Basic Life = flat $10,000, 100% employer-paid. Basic AD&D is bundled.',
   true,
   true, NULL,
   'https://www.cmsk12.org', 'high', 'seed'),

  ('Cypress-Fairbanks Independent School District', 'cypressfairbanks_independent_school_district', 'k12',
   'The Standard', 'flat',
   30000, 30000, NULL,
   'Basic Life = flat $30,000, 100% employer-paid. Basic AD&D is bundled.',
   true,
   true, NULL,
   'https://ffbenefits.ffga.com/cypressfairbanksisd', 'high', 'seed'),

  ('San Antonio Independent School District', 'san_antonio_independent_school_district', 'k12',
   'Securian', 'salary_multiple',
   25000, 100000, 1.0,
   'Basic Life = 1x annual salary, minimum benefit $25,000, maximum cap $100,000. Basic AD&D is bundled. 100% employer-paid.',
   true,
   true, NULL,
   'https://www.saisd.net', 'high', 'seed'),

  ('Denver Public Schools', 'denver_public_schools', 'k12',
   NULL, 'salary_multiple',
   NULL, 300000, 2.0,
   'Basic Life = 2x base annual earnings, capped at $300,000. Basic AD&D is bundled. 100% employer-paid.',
   true,
   true, NULL,
   'https://www.dpsk12.org', 'high', 'seed'),

  ('Baltimore County Public Schools', 'baltimore_county_public_schools', 'k12',
   'MetLife', 'flat',
   15000, 15000, NULL,
   'Basic Life = flat $15,000 for all benefit-eligible employees, 100% employer-paid. Basic AD&D is bundled.',
   true,
   true, NULL,
   'https://www.bcps.org', 'high', 'seed'),

  ('Cobb County School District', 'cobb_county_school_district', 'k12',
   NULL, 'tiered_by_classification',
   10000, 13000, NULL,
   'Basic Life = flat $13,000 for non-tobacco users, flat $10,000 for tobacco users. 100% employer-paid. Basic AD&D is bundled.',
   true,
   true, NULL,
   'http://www.mycobbbenefits.com', 'high', 'seed' )
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
