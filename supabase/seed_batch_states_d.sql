-- Batch D: New Jersey, Virginia, Washington, Massachusetts, Tennessee, Indiana.
-- Arizona skipped -- benefitoptions.az.gov returned HTTP 403 to every fetch
-- attempt (direct, alternate UA, Googlebot UA, Wayback Machine had only
-- 2020-2021 snapshots, too stale to trust for current dollar amounts).
-- See supabase/employer_benefit_sources.md "Batch: states D" for the full
-- fetch log and supabase/employer_benefit_research/<state>/source.md for the
-- raw extracted text backing each row below.
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('State of New Jersey', 'state of new jersey', 'government_state',
   'Prudential', 'salary_multiple',
   NULL, NULL, 1.5,
   'Basic Member Term Life (PERS Class 1, all active members) = 1.5x Final Compensation, non-contributory (fully state-paid). Employee may cap coverage at $50,000 by written election. Retired/former-member classes (2-10) get different formulas (3/16 of Final Compensation, flat $5,000, etc.) not modeled here. Covers Public Employees'' Retirement System (PERS) members -- NJ''s other pension systems (TPAF for teachers, PFRS for police/fire) have separate schedules not yet verified. No AD&D in this PERS life booklet.',
   false,
   true, 'Optional Member Term Life = additional 1.5x Final Compensation, contributory (employee-paid) -- EMPLOYEE-ELECTED, never automatic.',
   'https://www.nj.gov/treasury/pensions/documents/pdf/life-pers.pdf', 'high', 'seed'),

  ('Commonwealth of Virginia', 'commonwealth of virginia', 'government_state',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'VRS Basic Group Life Insurance = creditable compensation rounded up to the next $1,000, then doubled (e.g. $41,400 -> $42,000 -> $84,000). Accidental death pays an ADDITIONAL amount equal to the natural-death benefit (i.e. doubles again). Covers full-time permanent state employees, public college/university faculty and staff, local school division instructional/management employees, and participating political subdivision employees -- eligibility depends on employment classification and VRS-participating employer, not literally all state employees. Carrier not confirmed on fetched page.',
   true,
   true, 'VRS Optional Group Life Insurance is a separate employee-elected program for additional coverage beyond Basic -- never automatic.',
   'https://www.varetire.org/benefits-and-programs/benefits/life-insurance/basic-group-life-insurance/', 'high', 'seed'),

  ('State of Washington', 'state of washington', 'government_state',
   'MetLife', 'flat',
   35000, 35000, NULL,
   'PEBB Basic Life = flat $35,000, employer-paid, automatic for newly eligible employees. PEBB Basic AD&D is a SEPARATE flat $5,000 benefit, also employer-paid/automatic (not combined into the $35,000 figure).',
   true,
   true, 'Supplemental life is EMPLOYEE-ELECTED, never automatic: employee up to $1,000,000 (guaranteed issue $500,000); spouse/SRDP up to $500,000 (guaranteed issue $100,000); children up to $20,000. Supplemental AD&D also available: employee up to $250,000, spouse/SRDP up to $250,000, children up to $25,000.',
   'https://www.hca.wa.gov/pebb-benefits-admins/pebb-benefits/life-and-accidental-death-and-dismemberment', 'high', 'seed'),

  ('Commonwealth of Massachusetts', 'commonwealth of massachusetts', 'government_state',
   'MetLife', 'flat',
   10000, 10000, NULL,
   'GIC Basic Life Insurance = flat $10,000 for Commonwealth of Massachusetts state employees. Enrollment in Basic Life is a prerequisite for GIC health insurance eligibility. AD&D bundling with the Basic tier is NOT confirmed on the fetched page -- AD&D rates appear only in the Optional (supplemental) tier''s rate table -- so has_add is recorded as false pending clearer confirmation.',
   false,
   true, 'Optional Life Insurance is EMPLOYEE-ELECTED and employee-paid: up to 8x annual salary, capped at $1.5 million. Must be enrolled in Basic Life first.',
   'https://www.mass.gov/info-details/life-insurance-and-accidental-death-dismemberment-add', 'high', 'seed'),

  ('State of Tennessee', 'state of tennessee', 'government_state',
   'Securian Financial', 'salary_multiple',
   50000, 250000, 1.0,
   'Basic Term Life = 1x base annual salary rounded up to the next $1,000, with a $50,000 minimum and $250,000 maximum; reduced at age milestones (and again at 65+ for the AD&D portion). Fully state-paid (100% of premiums), automatic for eligible employees. Restricted to STATE GOVERNMENT AND HIGHER EDUCATION employees only -- not local education/government employees or retirees.',
   true,
   true, 'Voluntary AD&D (extra accident protection) and Voluntary Term Life (increased coverage for employee/spouse/children) are both EMPLOYEE-ELECTED and employee-paid, never automatic. $5,000+ guaranteed issue available during first 30 days of employment.',
   'https://www.tn.gov/partnersforhealth/other-benefits/life.html', 'high', 'seed'),

  ('State of Indiana', 'state of indiana', 'government_state',
   'Minnesota Life Insurance Company (Securian)', 'salary_multiple',
   NULL, NULL, 1.5,
   'Basic term life and AD&D = 1.5x annual salary, with a matching AD&D benefit included. Only PARTIALLY state-paid -- employees also pay a bi-weekly premium of $0.098 per $1,000 of salary for this "basic" tier per the same plan summary, so unlike some other states'' basic tiers this is not fully employer-paid.',
   true,
   true, 'Supplemental term life (employee-elected, employee-paid): $10,000 increments up to $750,000 max ($200,000 max at 65+). Voluntary AD&D: $10,000 increments up to $500,000. Spouse term life: up to $20,000. Child term life: up to $20,000. All employee-elected, never automatic.',
   'https://www.in.gov/spd/benefits/files/2026-Life-Plan-Summary.pdf', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
