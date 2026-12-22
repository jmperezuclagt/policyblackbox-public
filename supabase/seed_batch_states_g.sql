-- Batch: states G — Arkansas, Mississippi, Kansas, Iowa, New Mexico, Nebraska,
-- West Virginia, Idaho, Hawaii, Maine, New Hampshire, Rhode Island, Montana,
-- Delaware, South Dakota, North Dakota, Vermont, Wyoming, Alaska.
--
-- Verified: Mississippi, Kansas, Iowa, Nebraska, West Virginia, Idaho, Maine,
-- New Hampshire, Rhode Island, Montana, Delaware, South Dakota, Alaska, Wyoming.
-- Skipped (no reliable .gov-sourced dollar figure found after a couple tries):
-- Arkansas, New Mexico, Hawaii, North Dakota, Vermont.
-- See supabase/employer_benefit_sources.md ("Batch: states G") for the full log
-- and supabase/employer_benefit_research/<state>/source.md for fetched content.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('State of Mississippi', 'state of mississippi', 'government_state',
   NULL, 'salary_multiple',
   30000, 100000, 2.0,
   'Term life = 2x annual wage rounded up to next highest $1,000, capped at $100,000, minimum $30,000 (Mississippi Code 25-15-9).',
   false,
   NULL, 'Carrier not confirmed from fetched excerpt (health plan is BCBS Mississippi; life carrier not independently verified).',
   'https://www.dfa.ms.gov/sites/default/files/Insurance%20Home/Publications/State%20and%20School%20Employees''%20Life%20and%20Health%20Insurance%20Plan%20Documents/Plan%20document%202025.pdf', 'medium', 'seed'),

  ('State of Kansas', 'state of kansas', 'government_state',
   NULL, 'salary_multiple',
   NULL, NULL, 1.5,
   'Basic Group Life Insurance = 150% of annual compensation, state-paid, effective first day of employment (KPERS-administered).',
   false,
   true, 'AD&D is separate, not bundled (employment-connected accidental death benefit via KPERS: $50,000 + 50% of final average salary paid monthly to survivors). Supplemental (employee-elected): KPERS Optional Group Life, TEA Life Insurance.',
   'https://www.k-state.edu/hr/benefits/insurance-programs/life/', 'medium', 'seed'),

  ('State of Iowa', 'state of iowa', 'government_state',
   'The Standard Insurance Company', 'flat',
   20000, 50000, NULL,
   'Basic Life $20,000 for most employees; $50,000 for SPOC (State Police Officers Council)-covered employees. State pays 100% of premium.',
   true,
   true, 'Supplemental (employee-elected, payroll deduction): $5,000-$100,000 (up to $1,000,000 for SPOC employees).',
   'https://das.iowa.gov/state-employees/human-resources/employee-benefits-programs/life-insurance', 'high', 'seed'),

  ('State of Nebraska', 'state of nebraska', 'government_state',
   'The Hartford', 'flat',
   20000, 20000, NULL,
   'Basic Life $20,000, fully state-paid for full-time permanent employees; part-time (20+ hrs/wk) get same coverage for a small monthly charge.',
   true,
   true, 'AD&D principal sum $7,500 bundled with basic. Supplemental (employee-elected, employee-paid): 0.5x-5x annual salary, plus optional dependent life.',
   'https://das.nebraska.gov/personnel/wellness/benefits/life-ins.html', 'high', 'seed'),

  ('State of West Virginia', 'state of west virginia', 'government_state',
   'MetLife', 'flat',
   10000, 10000, NULL,
   'Basic term life (decreasing) $10,000, at no cost to active PEIA members, automatic/state-paid.',
   false,
   true, 'AD&D bundling not directly confirmed via fetch. Supplemental (employee-elected): optional life insurance purchasable pre-tax through MetLife.',
   'https://peia.wv.gov/benefits/supplemental-benefits/metlife', 'high', 'seed'),

  ('State of Idaho', 'state of idaho', 'government_state',
   'Principal', 'salary_multiple',
   NULL, NULL, 1.0,
   '1x annual salary rounded up to next highest $1,000, plus $10,000 automatic spousal coverage and $5,000 dependent-child coverage. Automatic, state-paid. Some agencies/schools do not participate.',
   false,
   true, 'Supplemental (Voluntary Term Life, employee-elected/paid): 1x/2x/3x annual salary up to $500,000, with spouse/child options.',
   'https://ogi.idaho.gov/life-insurance-plans/', 'high', 'seed'),

  ('State of Maine', 'state of maine', 'government_state',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic coverage = annual gross salary rounded up to next highest $1,000. Administered via MainePERS, automatic for participating employees, adjusts annually each April 1.',
   true,
   true, 'AD&D (dismemberment) automatically included at no extra cost. Supplemental (employee-elected, participant-paid): Supplemental One (2x basic), Two (3x basic), Three (4x basic). Dependent life also available, capped at 50% of employee coverage.',
   'https://www.maine.gov/bhr/state-hr-professionals/rules-policies/policy-practices-manual/Group-Life-Insurance', 'high', 'seed'),

  ('State of New Hampshire', 'state of new hampshire', 'government_state',
   NULL, 'flat',
   50000, 50000, NULL,
   'Eligible employees automatically enrolled in Basic Group Term Life for $50,000, paid in full by the State.',
   false,
   NULL, 'Carrier and AD&D bundling not confirmed (source fetch blocked by HTTP 403; figure from search snippet of das.nh.gov domain only).',
   'https://www.das.nh.gov/riskmanagement/active/life-insurance/index.aspx', 'medium', 'seed'),

  ('State of Rhode Island', 'state of rhode island', 'government_state',
   'The Hartford', 'salary_multiple',
   NULL, 150000, 1.0,
   '100% of base annual salary (excluding overtime), rounded up to next $1,000, capped at $150,000. Automatic enrollment at hire unless waived; EMPLOYEE-PAID (not state-paid).',
   true,
   true, 'AD&D included with basic at no extra charge (25%-100% of salary depending on claim type, $150,000 max). Supplemental (employee-elected, EOI required after hire): 1x tier (100% salary/$150k max), 2x tier (200% salary/$300k max). Age-reduction from 65, down to 25% at 80+.',
   'https://employeebenefits.ri.gov/benefit-programs/active-employees/supplemental-benefits/life-insurance', 'high', 'seed'),

  ('State of Montana', 'state of montana', 'government_state',
   'Blue Cross Blue Shield of Montana', 'flat',
   14000, 14000, NULL,
   'Basic Life $14,000, part of the medical benefit for all active employees, employer-paid, automatic.',
   false,
   true, 'AD&D NOT bundled — separate optional plan ($25,000-$1,000,000). Supplemental (employee-elected): Supplemental Employee Life up to $1M (EOI required), Supplemental Spouse Life up to $500,000, Dependent Life (two tiers).',
   'https://doa.mt.gov/hcbd/life-accident', 'high', 'seed'),

  ('State of Delaware', 'state of delaware', 'government_state',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Statutory (Del. Code Title 18 Sec. 3205(a)): basic group life = annual regular salary rounded up to next higher EVEN thousand dollars, subject to maxima set by the State Employee Benefits Committee.',
   false,
   true, 'Carrier for basic tier not confirmed (Securian Financial administers the SEPARATE voluntary Group Universal Life supplemental plan, 1-6x salary up to $350,000; spouse $10k/$20k; child $10k/$20k — do not conflate with the statutory basic tier).',
   'https://delcode.delaware.gov/title18/c032/index.html', 'high', 'seed'),

  ('State of South Dakota', 'state of south dakota', 'government_state',
   NULL, 'flat',
   25000, 25000, NULL,
   'Each benefited employee receives $25,000 of Basic Life Insurance. State pays basic life AND AD&D premium (bundled implied) — no cost to employee.',
   true,
   NULL, 'Carrier not confirmed. Source fetch blocked by page structure — figure from search snippet of bhr.sd.gov domain only.',
   'https://bhr.sd.gov/benefits/flexible-benefits/life-insurance/', 'medium', 'seed'),

  ('State of Alaska', 'state of alaska', 'government_state',
   NULL, 'tiered_by_classification',
   2000, 10000, NULL,
   'Basic Life by bargaining unit: $2,000 (MEBA, MMP, IBU, PSEA, participating political subdivisions); $10,000 (ACOA, APEA/Supervisory, AVTECTA, CEA, ASEA, TEAME, LTC, partially exempt/exempt employees). Automatic, employer-paid.',
   true,
   true, 'AD&D bundled automatically: up to $5,000 loss of life, $2,500 specific dismemberments. Supplemental (employee-elected): Select Life (salary-based, $60k-$100k depending on unit) or Supplemental Life ($10,000-$800,000 increments), optional dependent coverage.',
   'https://drb.alaska.gov/employee/lifedisability.html', 'high', 'seed'),

  ('State of Wyoming', 'state of wyoming', 'government_state',
   'Standard Insurance Company', 'flat',
   50000, 50000, NULL,
   'Basic life death benefit $50,000 through age 59, declining afterward. State contributes toward Health, Dental, and Basic Life premium.',
   false,
   true, 'AD&D bundling not confirmed. Supplemental (employee-elected): Voluntary Life via Standard. $50,000 figure from search snippet of ai.wyo.gov domain, not directly visible in fetched page excerpt.',
   'https://ai.wyo.gov/divisions/human-resources/group-insurance/active-employees/basic-core-benefits', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
