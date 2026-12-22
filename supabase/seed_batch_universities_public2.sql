-- seed_batch_universities_public2.sql
-- Public flagship/system universities — employer-paid Basic Life / AD&D.
-- Sector: university. Idempotent (ON CONFLICT). Sources: each employer's own
-- .edu HR/benefits page or official state benefits authority (PEBA, PEBP, etc).
-- Audit trail: supabase/employer_benefit_research/<slug>/source.md
--
-- SKIPPED (no citable employer-paid basic amount from a primary source):
--   Arizona State University   — already present in DB (seed_batch_universities_a.sql)
--   University of Alabama       — UA System basic life amount not confirmable from a primary page (PDF unreadable)
--   University of Connecticut   — CT state group life is contributory/employee-cost-shared; no clear employer-paid basic amount
--   University of Massachusetts — GIC basic life is contributory (employee pays 20-25%) and varies $5k/$10k by campus
--   University of Maryland      — state/USM term life is entirely employee-paid; no employer-paid basic

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('University of Arizona', 'university of arizona', 'university',
   'The Hartford', 'flat',
   15000, 15000, NULL,
   'Employer-paid Basic Life: flat $15,000 term life (automatic enrollment for eligible employees), plus $15,000 seat-belt incentive. Basic AD&D bundled at $15,000. Carrier The Hartford, transitioning to Securian effective 1/1/2026.',
   true, true, NULL, 500000, 'Supplemental via The Hartford (ADOA) up to $500,000 and Unum (U of A) up to $500,000.',
   true, true,
   'https://hr.arizona.edu/benefits/life-insurance', 'high', 'seed'),

  ('University of Colorado', 'university of colorado', 'university',
   'The Standard', 'tiered_by_classification',
   50000, 57000, NULL,
   'University-funded, automatic enrollment. Classified Staff: $50,000 basic term life + matching $50,000 AD&D. Faculty & University Staff: $57,000 basic term life (increasing to $75,000 for 2026-27) + matching $57,000 AD&D. Carrier The Standard Insurance Company.',
   true, true, NULL, NULL, 'Optional life available.',
   NULL, NULL,
   'https://www.cu.edu/employee-services/benefits-wellness/current-employee/life-insurance/basic-term-life', 'high', 'seed'),

  ('University of Oregon', 'university of oregon', 'university',
   'The Standard', 'flat',
   10000, 10000, NULL,
   'Employer-paid Basic Life: flat $10,000 term life via PEBB. Automatic enrollment when employee enrolls in a medical plan or opts out. Carrier The Standard. AD&D offered separately as optional (not bundled).',
   false, true, NULL, NULL, 'Optional AD&D and supplemental life available via PEBB.',
   NULL, NULL,
   'https://hr.uoregon.edu/life-insurance', 'high', 'seed'),

  ('University of Kentucky', 'university of kentucky', 'university',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'Employer-paid Basic Life: 1x annual salary at no cost, effective first day of work. High earners (hired 7/1/2017+, salary > $500,000) capped at 1x salary up to $1,000,000 (insurability required). Carrier not named on page.',
   false, true, NULL, 1000000, 'Optional term life up to $1,000,000; dependent coverage $10,000-$30,000.',
   NULL, true,
   'https://hr.uky.edu/policies/life-insurance', 'high', 'seed'),

  ('University of Tennessee', 'university of tennessee', 'university',
   'Securian Financial', 'flat',
   20000, 20000, NULL,
   'Employer-paid (state provides at no cost): $20,000 Basic Term Life + $40,000 Basic Special Accident (AD&D). AD&D amount differs from life. Coverage above $20,000 salary-based is employee-paid if enrolled in health; face amount reduces at age 65+. TN Partners for Health state higher-ed plan.',
   true, true, NULL, NULL, 'Salary-based coverage above basic is employee-paid.',
   true, true,
   'https://www.utc.edu/finance-and-administration/human-resources/total-compensation/benefits/insurance/basic-term-life-and-basic-accidental-death-and-dismemberment', 'high', 'seed'),

  ('University of Missouri', 'university of missouri', 'university',
   'MetLife', 'salary_multiple',
   NULL, 1700000, 1.0,
   'Employer-paid Basic Life (Plan A): 1x annual base salary, 100% employer paid, automatic enrollment, max $1,700,000. Coverage decreases starting age 55. Plan B (2x) available as employee-paid option. Carrier MetLife.',
   false, true, 2.0, NULL, 'Plan B (2x salary) and Additional Life are employee-paid.',
   NULL, NULL,
   'https://www.umsystem.edu/totalrewards/benefits/life_insurance', 'high', 'seed'),

  ('University of Iowa', 'university of iowa', 'university',
   'Principal Financial Group', 'salary_multiple',
   NULL, NULL, 2.0,
   'Employer-paid Basic Life: 2x annual benefits salary (rounded up to next $1,000), University pays full cost; required participation for benefits-eligible employees (50%+ time). Employees may elect 2.5x or 3x and pay difference. Carrier Principal. AD&D separate voluntary (not bundled).',
   false, true, 3.0, NULL, 'Voluntary term life up to 3x salary; voluntary AD&D separate.',
   NULL, NULL,
   'https://hr.uiowa.edu/benefits/employee-benefits/regular-faculty-staff-benefits/life-disability-insurance/group-life', 'high', 'seed'),

  ('Iowa State University', 'iowa state university', 'university',
   NULL, 'salary_multiple',
   NULL, 250000, 2.0,
   'Employer-paid Basic Life: 2x University annual budgeted salary (rounded to nearest $1,000), capped at $250,000. ISU pays 100% of premium. Amount over $50,000 taxable.',
   false, true, NULL, NULL, 'Supplemental life available.',
   NULL, NULL,
   'https://hr.iastate.edu/group-life-insurance', 'high', 'seed'),

  ('University of Kansas', 'university of kansas', 'university',
   'The Standard', 'salary_multiple',
   NULL, NULL, 1.5,
   'Employer-paid Basic Life: 150% (1.5x) of annual salary, cost covered by the University. Administered by KPERS, underwritten by The Standard Insurance Company.',
   false, true, NULL, 250000, 'KPERS Optional Group Life: guaranteed $250,000 within 21 days of hire.',
   true, true,
   'https://humanresources.ku.edu/basic-group-life-insurance', 'high', 'seed'),

  ('University of Oklahoma', 'university of oklahoma', 'university',
   NULL, 'salary_multiple',
   NULL, NULL, 1.5,
   'Employer-paid Basic Life: 1.5x annual salary at no cost to full-time benefits-eligible employees (paid via Sooner Credits); alternatively a flat $50,000 university-paid life plan. Employer-paid Basic AD&D: $20,000.',
   true, true, NULL, NULL, 'Alternative flat $50,000 university-paid life plan; supplemental available.',
   NULL, NULL,
   'https://hr.ou.edu/Portals/0/Files/21972/2025_Benefits_Guide/25_OU_Benefits_Guide_100824_FINAL.pdf', 'medium', 'seed'),

  ('University of Nebraska', 'university of nebraska', 'university',
   'Assurity', 'salary_multiple',
   NULL, 120000, 1.0,
   'Employer-paid Basic Life: 1x annual salary, rounded to nearest $100, capped at $120,000, at no cost. Carrier Assurity Life Insurance Company.',
   false, true, NULL, 50000, 'Supplemental life up to $50,000 without health questionnaire at initial enrollment.',
   true, true,
   'https://nebraska.edu/faculty-and-staff/health-benefits/life-insurance', 'medium', 'seed'),

  ('University of South Carolina', 'university of south carolina', 'university',
   'S.C. PEBA', 'flat',
   3000, 3000, NULL,
   'Employer-paid Basic Life: flat $3,000, automatic at no cost with state health enrollment, matching $3,000 AD&D. Administered through SC PEBA state plan.',
   true, true, 3.0, 500000, 'Optional life up to 3x salary / $500,000.',
   true, true,
   'https://www.peba.sc.gov/life-insurance', 'high', 'seed'),

  ('Clemson University', 'clemson university', 'university',
   'S.C. PEBA', 'flat',
   3000, 3000, NULL,
   'Employer-paid Basic Life: flat $3,000 with matching $3,000 AD&D, no cost, automatic with state health enrollment. Same SC PEBA state benefit as all SC state agencies/universities.',
   true, true, 3.0, 500000, 'Optional life up to 3x salary / $500,000 via PEBA.',
   true, true,
   'https://www.clemson.edu/human-resources/benefits/insurance/state-plan-options.html', 'high', 'seed'),

  ('Auburn University', 'auburn university', 'university',
   'The Standard', 'salary_multiple',
   NULL, 35000, 1.0,
   'Employer-paid Basic Life: 1x annual base salary up to a maximum of $35,000, free of charge to all eligible employees. Carrier The Standard. AD&D is optional/employee-paid (NOT bundled with employer-paid basic life).',
   false, true, NULL, NULL, 'Optional voluntary life and optional AD&D (employee-paid) via The Standard.',
   NULL, NULL,
   'https://www.auburn.edu/administration/human_resources/benefits/life.php', 'high', 'seed'),

  ('Louisiana State University', 'louisiana state university', 'university',
   'Prudential', 'flat',
   5000, 5000, NULL,
   'Basic Plan: flat $5,000 coverage (fixed). LSU pays half the premium; employee pays the other half. State Office of Group Benefits (OGB), carrier Prudential. Partially employer-subsidized (50%), not fully employer-paid.',
   false, true, NULL, NULL, 'Higher OGB life options available (employee-paid).',
   true, true,
   'https://www.lsu.edu/hrm/benefits/financial_protection_plans/life_insurance.php', 'high', 'seed'),

  ('University of Utah', 'university of utah', 'university',
   'The Standard', 'salary_multiple',
   NULL, 25000, 1.0,
   'Employer-paid Basic Life: amount equal to annual salary, up to a maximum of $25,000, automatic at no cost to benefit-eligible employees. Carrier The Standard.',
   false, true, 5.0, 1000000, 'Additional/supplemental up to 5x salary ($1,000,000 max) with Medical History Statement.',
   true, true,
   'https://benefits.utah.edu/life-insurance/', 'high', 'seed'),

  ('University of Nevada', 'university of nevada', 'university',
   'UnitedHealthcare', 'flat',
   25000, 25000, NULL,
   'Employer-paid Basic Life: flat $25,000 term life, included at no cost with the State of Nevada PEBP medical plan. Covers professional full-time NSHE (University of Nevada) employees. Administrator UnitedHealthcare per PEBP certificate.',
   false, true, NULL, NULL, 'Optional/voluntary life available via PEBP.',
   NULL, NULL,
   'https://pebp.nv.gov/Plans/basic-life-insurance/', 'high', 'seed'),

  ('Texas A&M University', 'texas am university', 'university',
   'MetLife', 'flat',
   7500, 7500, NULL,
   'Employer-paid Basic Life: flat $7,500 Life + $5,000 AD&D, automatic when enrolled in a TAMUS health plan (A&M contributes toward premium); $5,000 dependent child life included. Carrier MetLife. Note: effective 9/1/2026 Basic Life increases to $50,000 Life / $50,000 AD&D.',
   true, true, NULL, NULL, 'Optional term life available via MetLife.',
   true, true,
   'https://employees.tamu.edu/benefits/', 'high', 'seed'),

  ('University of Minnesota', 'university of minnesota', 'university',
   'Securian Financial', 'salary_multiple',
   NULL, 200000, 1.15,
   'Employer-paid Basic Life: 115% of annual covered compensation, rounded up to next $1,000, maximum $200,000. Automatic for full-time (75-100%) benefits-eligible employees. AD&D included automatically; benefit doubles for covered accidental death. Carrier Securian Financial.',
   true, true, NULL, 25000, 'Additional life up to $25,000 without evidence of insurability at hire/qualifying event.',
   NULL, NULL,
   'https://hr.umn.edu/Benefits/Life-and-Disability-Insurance/Basic-Life-Insurance', 'high', 'seed'),

  ('Purdue University', 'purdue university', 'university',
   'Securian', 'salary_multiple',
   NULL, 500000, 1.5,
   'Employer-paid Basic Life: 1.5x annual budgeted salary, up to $500,000, Purdue pays full cost for all benefit-eligible employees. Employer-paid Basic AD&D: $15,000. Carrier Securian.',
   true, true, NULL, NULL, 'Voluntary term life in multiples of salary available.',
   NULL, NULL,
   'https://www.purdue.edu/hr/Benefits/LVB/term.php', 'high', 'seed')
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

-- Tier child rows for University of Colorado (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'university of colorado';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Classified Staff', 'classified|state classified|hourly|maintenance|custodial|technician', 'flat', 50000, NULL::numeric, NULL::integer, true, 50000::integer, 1, 'Classified staff: $50,000 basic term life + matching $50,000 AD&D, university-funded.'),
  ('Faculty & University Staff', 'faculty|professor|university staff|instructor|researcher|director|administrator', 'flat', 57000, NULL::numeric, NULL::integer, true, 57000::integer, 2, 'Faculty & university staff: $57,000 basic term life (increasing to $75,000 for 2026-27) + matching $57,000 AD&D, university-funded.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'university of colorado';
