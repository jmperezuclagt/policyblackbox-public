-- Batch: private_tech2 (large private tech / unicorns + big private employers)
-- Primary-source only. Sector = 'private'. 5 rows landed; most targets skipped (no primary source).
-- See supabase/employer_benefit_research/<slug>/source.md for audit trail.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('SAS Institute', 'sas institute', 'private',
   'Mutual of Omaha', 'salary_multiple',
   NULL, 600000, 3.0,
   'Company-paid basic life insurance = 3x annual base salary, up to a $600,000 guaranteed-issue cap (may apply for additional coverage up to $700,000 with evidence of insurability). Company-paid basic AD&D = 2x annual base salary up to $700,000. Coverage reduces 55% at age 70.',
   true, NULL, NULL, NULL, 'Voluntary supplemental/term life available via payroll deduction for employees and eligible dependents.',
   true, true,
   'https://www.sas.com/content/dam/SAS/documents/legal-employee-services/employee-services/sas-hq/fulltime-employee-benefits-program-booklet.pdf', 'high', 'seed'),

  ('Bloomberg', 'bloomberg', 'private',
   NULL, 'salary_multiple',
   NULL, 200000, 2.0,
   'Basic life insurance for all employees = 2x base salary, up to a $200,000 maximum, paid 100% by the company. AD&D (business travel) automatically provided at 10x base salary up to $1,000,000 at no cost.',
   true, true, 8.0, 2000000, 'Supplemental life purchasable 1x-8x total compensation up to $2,000,000; spouse and child supplemental life available.',
   true, true,
   'https://www.bloomberg.com/company/careers/working-here/employee-benefits/united-states/', 'medium', 'seed'),

  ('Cargill', 'cargill', 'private',
   'Prudential', 'salary_multiple',
   NULL, NULL, 2.0,
   'Company-paid Basic Life insurance = 2x salary, automatic enrollment at no cost (no published cap). Separate AD&D plan exists (not confirmed company-paid at same amount).',
   false, true, 5.0, NULL, 'Employee Additional Life 1x-5x salary; Spouse Additional Life up to $250,000 in $25,000 increments; Dependent Life $2,000 per dependent. Carrier: Prudential.',
   true, true,
   'https://www.cargill.com/page/my-health/mh-life-insurance', 'medium', 'seed'),

  ('Siemens Healthineers', 'siemens healthineers', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'Employee Basic Life Insurance = 1x pay, company-paid, $1,000,000 maximum benefit. Total coverage (company-paid plus elected additional) capped at $1,000,000. Personal Accident (AD&D) offered as employee/family elective, not confirmed as company-paid basic. Siemens Healthineers US entity.',
   false, true, 12.0, 1000000, 'Additional/supplemental life available at 3x-12x pay (combined cap $1,000,000); spouse/domestic-partner and child life available (post-tax payroll deduction).',
   true, true,
   'https://cache.hacontent.com/ybr/R516/09408_ybr_ybrfndt/downloads/HGBActiveSPDSiemHlth.pdf', 'high', 'seed'),

  ('Cox Enterprises', 'cox enterprises', 'private',
   NULL, 'salary_multiple',
   NULL, 2000000, 1.0,
   'Company-paid Basic Life insurance = 1x base pay plus target commission, up to a $2,000,000 maximum. AD&D/personal accident offered separately (not confirmed company-paid bundled).',
   false, true, 7.0, 3000000, 'Employees may purchase up to 7x base pay plus target commission, up to a $3,000,000 maximum.',
   NULL, NULL,
   'https://www.coxenterprises.com/our-people/benefits-wellness/additional-insurance', 'medium', 'seed')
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
