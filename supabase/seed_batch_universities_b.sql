-- Hand-verified seed rows for employer_benefit_facts — Batch: universities B.
-- Fetched 2026-07-15. Full source list + fetch dates:
-- supabase/employer_benefit_sources.md ("## Batch: universities B").
-- Coverage: University of Michigan, University of Illinois, University of
-- North Carolina (system), University of Virginia, Rutgers University,
-- Arizona State University, University of Georgia (USG system), Michigan
-- State University.
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('University of Michigan', 'university of michigan', 'university',
   NULL, 'flat',
   30000, 30000, NULL,
   'University Group Term Life Insurance Plan: flat $30,000 university-paid coverage, automatic enrollment for employees hired after 1/1/2001. Carrier and AD&D bundling not confirmed from the fetched content.',
   false,
   true, 'Optional Life Insurance page exists (employee-elected supplemental) but specific formula not yet fetched.',
   'https://hr.umich.edu/benefits-wellness/financial/life-insurance-plans', 'medium', 'seed'),

  ('University of Illinois', 'university of illinois', 'university',
   'MetLife', 'salary_multiple',
   NULL, NULL, 1.0,
   'State Basic Term Life Insurance (SEGIP): 1x annual salary, automatic for SEGIP-eligible employees, no premium cost. $50,000 is the tax-exempt imputed-income threshold, not a coverage cap. AD&D bundling not confirmed.',
   false,
   true, 'Employee-elected optional coverage 1x-8x salary, combined max $3,000,000 with basic. Guaranteed issue up to 4x salary within 30 days of eligibility. Spouse and child coverage also available.',
   'https://www.hr.uillinois.edu/benefits/lifedisability/life', 'high', 'seed'),

  ('University of North Carolina', 'university of north carolina', 'university',
   'Securian Financial', 'flat',
   10000, 10000, NULL,
   'UNC System employees are automatically enrolled in $10,000 of "UNC Core AD&D" at no cost -- this automatic benefit is AD&D ONLY, there is no automatic employer-paid basic LIFE amount. UNC employees are excluded from the state NCFlex Group Term Life plan; all life insurance coverage (1x-3x salary guaranteed up to $500,000, up to 10x/$1,500,000 with EOI) is entirely employee-elected.',
   true,
   true, 'Voluntary Group Term Life is employee-elected: 1x-3x salary guaranteed issue up to $500,000 for new hires within 30 days, up to 10x/$1,500,000 with Evidence of Insurability. Spouse life $10k or $25k increments up to $500k; child life flat $10k. Standalone voluntary AD&D also available.',
   'https://hr.unc.edu/benefits/plans/group/', 'high', 'seed'),

  ('University of Virginia', 'university of virginia', 'university',
   NULL, 'tiered_by_classification',
   NULL, NULL, NULL,
   'Basic life/AD&D is tiered by state retirement plan. VRS members (Carrier: Securian): 2x annual salary rounded to next $1,000, AD&D bundled (4x salary for accidental death, 2x for loss of limb/eyesight). ORP/MCRP members (Carrier: The Standard): 1x annual salary with AD&D bundled; benefits reduce after age 65. Medical Center employees: 1x earnings rounded up to next $1,000, min $25,000, max $500,000.',
   true,
   true, 'VRS members: up to $400,000 supplemental via Securian without medical review in first 45 days. ORP/MCRP members: up to 3x salary without EOI as new hires via The Standard; spouse/dependent coverage available at age-rated rates.',
   'https://hr.virginia.edu/benefits/life-insurance', 'high', 'seed'),

  ('Rutgers University', 'rutgers university', 'university',
   'Prudential', 'tiered_by_classification',
   NULL, NULL, NULL,
   'Basic life is tiered by NJ state retirement plan. PERS members: active non-contributory 1.5x last 12 months base salary at no cost (contributory option same amount, employee pays 0.0050 of base salary); retired (10+ yrs PERS credit) 3/16 x last salary. ABP members (typically faculty): active 3.5x 10- or 12-month base salary (subject to IRS comp limits), no premium; retired (age 60+, 10+ yrs service) reduces to 0.5x annual base salary. PFRS plan exists but not yet fetched. AD&D bundling not confirmed for either plan.',
   false,
   NULL, NULL,
   'https://uhr.rutgers.edu/benefits/life-and-insurance-programs/life-insurance/public-employees-retirement-system-pers-life', 'medium', 'seed'),

  ('Arizona State University', 'arizona state university', 'university',
   'ASU Life / ADOA', 'salary_multiple',
   5000, 400000, 1.0,
   '1x annual base earnings rounded up to next $1,000; first $15,000 underwritten by Arizona Department of Administration (ADOA) Life, remainder by ASU Life. Minimum $5,000, maximum $400,000 combined. Coverage reduces at ages 70 and 75.',
   true,
   true, 'Employee Supplemental Life and AD&D program offers additional voluntary coverage beyond the basic benefit (employee-elected).',
   'https://cfo.asu.edu/basic-life-insurance-and-ad-d', 'high', 'seed'),

  ('University of Georgia', 'university of georgia', 'university',
   'MetLife', 'flat',
   25000, 25000, NULL,
   'University System of Georgia (USG) system-wide benefit applying to UGA: flat $25,000 Basic Life with matching AD&D, no cost to employee.',
   true,
   true, 'Employee Supplemental Life 1x-8x salary capped at $2,500,000 with matching AD&D. Spouse Life in $10,000 increments up to $500,000. Child Life in $5,000 increments, max $15,000/child. Standalone voluntary AD&D in $10,000 increments up to $500,000. All post-tax payroll deduction.',
   'https://benefits.usg.edu/money-and-financial-protection/life-insurance', 'high', 'seed'),

  ('Michigan State University', 'michigan state university', 'university',
   'Prudential', 'salary_multiple',
   NULL, 50000, 1.0,
   'Basic Employer-Paid Life Insurance: 1x annual base earnings, capped at $50,000, employer-paid.',
   false,
   true, 'Optional Employee-Paid Life Insurance available for employee, spouse/other eligible individual, and dependents; multiple term levels. EOI required above $500,000 for employees at new hire, above $25,000 for spouses. Voluntary AD&D is a separate optional plan (not bundled with Basic).',
   'https://hr.msu.edu/benefits/life-insurance/index.html', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
