-- Batch: states F (Louisiana, Kentucky, Oregon, Oklahoma, Connecticut, Utah, Nevada)
-- Hand-verified from primary .gov sources fetched in this session (2026-07-15).
-- Full source list + fetch dates: supabase/employer_benefit_sources.md
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('State of Louisiana', 'state of louisiana', 'government_state',
   'Prudential', 'flat',
   5000, 5000, NULL,
   'Basic Life = flat $5,000 for full-time employees/eligible retirees (state pays 50% of premium). Enhanced Basic Life ($15,000) and Basic Plus Supplemental (up to $50,000, ~1.5x annual earnings) are EMPLOYEE-ELECTED options. Dependent life also available at employee cost.',
   true,
   true, 'Enhanced Basic ($15,000) and Basic Plus Supplemental (up to $50,000 based on salary) are employee-elected, never automatic.',
   'https://info.groupbenefits.org/life-insurance/', 'high', 'seed'),

  ('State of Kentucky', 'state of kentucky', 'government_state',
   'MetLife', 'flat',
   20000, 20000, NULL,
   'Commonwealth of Kentucky provides $20,000 basic life insurance at no cost to eligible employees, including AD&D. Applies only to employees whose participating employer enrolls in the Commonwealth life insurance program.',
   true,
   true, 'Additional life insurance for employee and dependents is employee-elected via KHRIS ESS or MetLife enrollment form.',
   'https://extranet.personnel.ky.gov/Pages/LifeInsurance.aspx', 'high', 'seed'),

  ('State of Oregon', 'state of oregon', 'government_state',
   'Standard Insurance Company', 'flat',
   10000, 10000, NULL,
   'Basic Employee Life Insurance = flat $10,000, part of PEBB core benefits (employee + employer share premium). Applies to full-time and part-time PEBB-eligible employees (state agencies, 7 public universities, local governments, semi-independent state agencies).',
   false,
   true, 'AD&D is NOT bundled -- it is a fully separate, employee-elected, fully self-paid Optional AD&D benefit ($50,000 multiples up to $500,000). Optional Employee Life (up to $600,000 combined w/ basic), Spouse/Domestic Partner Optional Life (up to $400,000), and flat $5,000 Dependent Life are also all employee-elected and fully employee-paid -- "the employer provides no benefit amount toward the cost of optional benefits."',
   'https://www.oregon.gov/oha/PEBB/Documents/SPD-summary-plan-description.pdf', 'high', 'seed'),

  ('State of Oklahoma', 'state of oklahoma', 'government_state',
   NULL, 'flat',
   20000, 20000, NULL,
   'HealthChoice Life Insurance Plan (administered by Employees Group Insurance Division/EGID) Basic Life = flat $20,000. Underlying carrier not disclosed on pages reviewed (self-administered HealthChoice program). AD&D inclusion corroborated via the official Life Insurance Handbook but not directly read in full -- treat as reasonably confident, not certificate-verified.',
   true,
   true, 'Optional supplemental life units and three tiers of flat-premium Dependent Life are available -- employee-elected. Exact supplemental dollar amounts not verified in this session.',
   'https://oklahoma.gov/egid/life-insurance.html', 'medium', 'seed'),

  ('State of Connecticut', 'state of connecticut', 'government_state',
   'Unum Life Insurance Company of America', 'tiered_by_classification',
   50000, 85000, NULL,
   'Applies ONLY to Non-Collective Bargaining Employees earning $45,500+/year, working 17.5+ hrs/week (Policy No. 938614 011, eff. 7/1/2023). Basic Coverage is tiered by salary band: $50,000 at $45,500-$46,499 salary, +$1,000 coverage per +$1,000 salary band, capped at $85,000 for salary $80,500+. Both employee AND employer contribute premiums (not fully employer-paid). Bargaining/union employees have a SEPARATE plan document not yet fetched -- do not apply this row to represented employees. No AD&D referenced anywhere in this Group Life Certificate.',
   false,
   true, 'Additional (supplemental) coverage of $5,000-$50,000 in $1,000 increments is EMPLOYEE-ELECTED and fully employee-paid, subject to Evidence of Insurability above guarantee-issue amounts.',
   'https://carecompass.ct.gov/wp-content/uploads/2023/11/Non-Bargaining-Employees-Extended-Basic-Group-Life_8.14.2023-1.pdf', 'medium', 'seed'),

  ('State of Utah', 'state of utah', 'government_state',
   NULL, 'flat',
   50000, 50000, NULL,
   'Basic Life = flat $50,000, employer-provided/no-cost to benefit-eligible employees (increased from $25,000 effective 7/1/2025). Administered via PEHP (Public Employees'' Health and Benefits Program); underlying carrier not disclosed on pages reviewed.',
   false,
   true, 'AD&D is a SEPARATE supplemental/voluntary benefit, not bundled with Basic Life. Additional life coverage available at employee''s expense (employee-elected) -- specific structure not confirmed in this session.',
   'https://dhrm.utah.gov/wp-content/uploads/Benefits-at-a-Glance.pdf', 'high', 'seed'),

  ('State of Nevada', 'state of nevada', 'government_state',
   'UnitedHealthcare', 'flat',
   25000, 25000, NULL,
   'PEBP Basic Life = flat $25,000 for active full-time state employees, employer-paid in full (retirees receive $12,500). Applies to full-time state employees, PEBP-board-approved non-state agencies, and NSHE professional full-time employees under annual contract (80+ hrs/month).',
   false,
   true, 'Voluntary (supplemental) life insurance is available through a separate administrator, The Standard -- employee-elected. Amounts/election process not fully detailed in source reviewed. Reinstated retirees are ineligible for both basic and voluntary life.',
   'https://www.pebp.nv.gov/plans/basic-life-insurance-the-member-assistance-program-travel-assistance/', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name,
  formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low,
  flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple,
  tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add,
  supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes,
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by,
  verified_at = now();
