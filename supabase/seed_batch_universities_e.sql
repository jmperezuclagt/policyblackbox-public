-- Employer Benefit Facts — Batch: universities_e (private/independent + one VA public)
-- Basic Life / AD&D amounts. Sector = 'university'. verified_by = 'seed'.
-- Skipped (no citable primary figure): Johns Hopkins (already present),
--   Duke (already present), Fordham (HR pages login-gated), Seton Hall
--   (amounts only in unparseable PDFs), Wake Forest (no clean basic figure),
--   Spelman College (HR handbook page unreachable / SSL, no figure).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('University of Pittsburgh', 'university of pittsburgh', 'university',
   'The Hartford', 'salary_multiple',
   NULL, 50000, 1.0,
   'Basic term life = 1x salary up to $50,000, employer-paid, AD&D bundled at same amount. Carrier The Hartford through 6/30/2026; Securian Financial effective 7/1/2026. Supplemental up to 6x base salary (EOI).',
   true, true, 6.0, NULL, NULL, NULL, NULL,
   'https://www.hr.pitt.edu/current-employees/benefits/health-wellness/life-insurance-and-add/group-1', 'high', 'seed'),

  ('Rensselaer Polytechnic Institute', 'rensselaer polytechnic institute', 'university',
   'Guardian', 'salary_multiple',
   NULL, 300000, 2.0,
   'Basic life = 2x July 1 rate of pay or prior-year earnings (greater of), up to $300,000. AD&D bundled equal amount, employer-paid. Age reductions 65->75%, 70->50%, 75->25%, 80->5%. Voluntary life for employee/spouse/children available.',
   true, true, NULL, NULL, NULL, NULL, NULL,
   'https://hr.rpi.edu/benefits/insurances/life-insurance', 'high', 'seed'),

  ('Worcester Polytechnic Institute', 'worcester polytechnic institute', 'university',
   NULL, 'salary_multiple',
   NULL, 300000, 2.0,
   'Basic life = 2x annual salary rounded to next $1,000, up to $300,000, WPI pays entire premium. AD&D at same amount. Age 67: reduced 35%. Eligibility 28+ hrs/wk and 1,456+ hrs/yr. Supplemental life available.',
   true, true, NULL, NULL, NULL, NULL, NULL,
   'https://www.wpi.edu/offices/talent/manual/benefits', 'high', 'seed'),

  ('Rochester Institute of Technology', 'rochester institute of technology', 'university',
   'Prudential', 'tiered_by_classification',
   50000, 500000, 2.0,
   'Employer-paid Basic Term Life = 2x annual Earnings, cap varies by class: hired on/after 7/1/2013 -> $100,000; part-time -> $50,000; all other (legacy) employees -> $500,000 (may voluntarily limit to $50,000). AD&D bundled. Age reductions at 70 (65%) and 75 (50%).',
   true, true, NULL, NULL, NULL, NULL, NULL,
   'https://www.rit.edu/humanresources/life-insurance-summary-plan-description', 'high', 'seed'),

  ('Stevens Institute of Technology', 'stevens institute of technology', 'university',
   'New York Life', 'salary_multiple',
   NULL, 150000, 1.0,
   'Basic life = 1x annual earnings up to $150,000, 100% employer-paid, AD&D bundled. Supplemental 1-5x salary up to $1,000,000; spouse in $5,000 units up to lesser of 50% of own coverage or $250,000. Eligibility 30+ hrs/wk.',
   true, true, 5.0, 1000000, NULL, true, NULL,
   'https://www.stevens.edu/hr/additional-benefits', 'high', 'seed'),

  ('Illinois Institute of Technology', 'illinois institute of technology', 'university',
   'MetLife', 'salary_multiple',
   NULL, 500000, 2.0,
   'Basic term life = 2x annual salary up to $500,000, no cost, AD&D additional coverage in same amount. Carrier MetLife (formerly Dearborn National). Age-based reductions begin at 65. Supplemental life and AD&D via payroll deduction.',
   true, true, NULL, NULL, NULL, NULL, NULL,
   'https://www.iit.edu/hr/benefits/life-insurance', 'high', 'seed'),

  ('Rockefeller University', 'rockefeller university', 'university',
   NULL, 'salary_multiple',
   NULL, 50000, 1.0,
   'University provides free life insurance of base salary up to $50,000. AD&D at same coverage as group life. Employees may purchase additional AD&D $10,000-$750,000. Eligibility 910+ hrs/yr, no waiting period.',
   true, true, NULL, NULL, NULL, NULL, NULL,
   'https://www.rockefeller.edu/human-resources/benefits/', 'high', 'seed'),

  ('Tulane University', 'tulane university', 'university',
   'The Standard', 'salary_multiple',
   NULL, 50000, 1.5,
   'Basic life = 1.5x annual salary up to $50,000, automatic, no cost. AD&D bundled. Employer-provided dependent basic life: spouse and children $2,000 each. Separate death benefit of one month gross salary. Supplemental: employee up to $1,000,000, spouse up to $150,000, children $10,000/$20,000 (employee-paid).',
   true, true, 5.0, 1000000, NULL, true, true,
   'https://hr.tulane.edu/life-insurance', 'high', 'seed'),

  ('University of Richmond', 'university of richmond', 'university',
   'New York Life', 'salary_multiple',
   NULL, 100000, 2.0,
   'Basic life = 2x current base salary rounded to nearest $1,000, up to $100,000, fully University-paid, AD&D included. Age reductions: 65% at 65, 45% at 70, 30% at 75, 20% at 80. Voluntary life in $10,000 units up to lesser of 5x salary or $500,000.',
   true, true, 5.0, 500000, NULL, NULL, NULL,
   'https://hr.richmond.edu/benefits/insurance/life/basic.html', 'high', 'seed'),

  ('Creighton University', 'creighton university', 'university',
   'Mutual of Omaha', 'salary_multiple',
   NULL, 100000, 1.0,
   'Group term life & AD&D = 1x annual salary up to $100,000, employer-paid, via Mutual of Omaha. Voluntary term life and AD&D available for employee and family.',
   true, true, NULL, NULL, NULL, NULL, NULL,
   'https://www.creighton.edu/hr/benefits', 'medium', 'seed'),

  ('Saint Louis University', 'saint louis university', 'university',
   'The Hartford', 'salary_multiple',
   NULL, 400000, 1.0,
   'Basic term life = 1x base annual earnings up to $400,000, automatic, no cost. AD&D = 1x base annual salary up to $600,000. Reduces 50% at age 70. Supplemental 1-3x base salary up to $600,000; spouse $25,000; children $12,500 (employee-paid).',
   true, true, 3.0, 600000, NULL, true, true,
   'https://www.slu.edu/human-resources/benefits/health-wellness/life-death-accidents.php', 'high', 'seed'),

  ('Duquesne University', 'duquesne university', 'university',
   NULL, 'salary_multiple',
   NULL, 300000, 1.0,
   'Term life and AD&D = 1x base annual salary up to $300,000, employer-paid (no cost) for eligible faculty and staff.',
   true, NULL, NULL, NULL, NULL, NULL, NULL,
   'https://www.duq.edu/work-at-du/benefits.php', 'high', 'seed'),

  ('Loyola University Chicago', 'loyola university chicago', 'university',
   'MetLife', 'salary_multiple',
   NULL, 500000, 1.5,
   'Basic term life = 1.5x annual salary, max lesser of 1.5x salary or $500,000, Loyola pays entire cost. AD&D bundled. Supplemental 1-5x annual salary up to $500,000.',
   true, true, 5.0, 500000, NULL, NULL, NULL,
   'https://www.luc.edu/hr/life-insurance/', 'high', 'seed'),

  ('Xavier University', 'xavier university', 'university',
   NULL, 'salary_multiple',
   NULL, 150000, 1.0,
   'Basic Life and AD&D at no cost, benefit equal to annual salary up to $150,000. (Xavier University, Cincinnati OH.)',
   true, NULL, NULL, NULL, NULL, NULL, NULL,
   'https://www.xavier.edu/hr/benefits/life-insurance-and-add', 'medium', 'seed'),

  ('Providence College', 'providence college', 'university',
   NULL, 'salary_multiple',
   NULL, 300000, 1.0,
   'Group life = annual base salary (rounded to nearest $1,000) plus $5,000, up to $300,000, with matching AD&D. College pays all premiums. Supplemental: spouse $10,000, each dependent child $5,000.',
   true, true, NULL, NULL, 'Basic benefit is salary + $5,000 flat addition, cap $300,000.', true, true,
   'https://human-resources.providence.edu/benefits/life-insurance/', 'high', 'seed'),

  ('Boston College', 'boston college', 'university',
   'The Standard', 'tiered_by_classification',
   NULL, 500000, 2.0,
   'Basic Group Life fully University-paid, based on age and salary (Annual Benefits Base Rate), rounded up to next $1,000, max $500,000. Age-banded multiple: <55 = 2.00x; 55-64 = 1.50x; 65-69 = 1.00x; 70+ = 0.67x salary. Contributory group life up to 1x base salary available.',
   true, true, 1.0, NULL, NULL, NULL, NULL,
   'https://www.bc.edu/bc-web/offices/human-resources/sites/employee-handbook/benefits.html', 'high', 'seed'),

  ('College of William & Mary', 'college of william mary', 'university',
   'Securian Financial', 'salary_multiple',
   NULL, NULL, 2.0,
   'VRS Basic Group Life (employer-paid) = annual salary rounded up to next $1,000, then doubled (2x salary). Double indemnity: pays twice the value for accidental death (AD&D). Optional life up to 8x salary / $950,000. VA public institution.',
   true, true, 8.0, 950000, NULL, NULL, NULL,
   'https://www.wm.edu/offices/uhr/benefits/insurance/lifeinsurance/', 'high', 'seed'),

  ('Howard University', 'howard university', 'university',
   NULL, 'salary_multiple',
   50000, 1000000, 1.0,
   'Basic Life = 1x annual base pay, minimum $50,000, maximum $1,000,000, no cost, subject to age reduction schedule. Basic AD&D = basic coverage amount up to $1,000,000. Optional life 1-5x base salary up to $1,000,000. Eligibility 30+ hrs/wk.',
   true, true, 5.0, 1000000, NULL, NULL, NULL,
   'https://hr.howard.edu/life-insurance', 'high', 'seed')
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

-- ---------------------------------------------------------------------------
-- Tier child rows for tiered_by_classification employers
-- ---------------------------------------------------------------------------

-- Rochester Institute of Technology: caps vary by class (all 2x Earnings)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'rochester institute of technology';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Part-time employees', 'part time|part-time|adjunct', 'salary_multiple', NULL::numeric, 2.0::numeric, 50000::integer, true, NULL::integer, 1, '2x annual Earnings capped at $50,000'::text),
  ('Employees hired on/after 7/1/2013', 'full time|full-time|staff|faculty', 'salary_multiple', NULL::numeric, 2.0::numeric, 100000::integer, true, NULL::integer, 2, '2x annual Earnings capped at $100,000'::text),
  ('Legacy employees (all other)', 'legacy|grandfathered', 'salary_multiple', NULL::numeric, 2.0::numeric, 500000::integer, true, NULL::integer, 3, '2x annual Earnings capped at $500,000; may voluntarily limit to $50,000'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'rochester institute of technology';

-- Boston College: age-banded salary multiple, cap $500,000
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'boston college';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Age 70 and over', 'age 70|70+', 'salary_multiple', NULL::numeric, 0.67::numeric, 500000::integer, true, NULL::integer, 1, '0.67x salary'::text),
  ('Age 65-69', 'age 65|65-69', 'salary_multiple', NULL::numeric, 1.0::numeric, 500000::integer, true, NULL::integer, 2, '1.00x salary'::text),
  ('Age 55-64', 'age 55|55-64', 'salary_multiple', NULL::numeric, 1.5::numeric, 500000::integer, true, NULL::integer, 3, '1.50x salary'::text),
  ('Under age 55', 'under 55|age 54', 'salary_multiple', NULL::numeric, 2.0::numeric, 500000::integer, true, NULL::integer, 4, '2.00x salary'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'boston college';
