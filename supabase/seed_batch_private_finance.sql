-- Batch: private finance (JPMorgan Chase, Bank of America, Wells Fargo, Goldman Sachs, Citigroup)
-- Fetched 2026-07-15 from each company's own published benefits documents/pages.
-- Not from Glassdoor/Indeed/LinkedIn/Comparably.
-- Full source excerpts: supabase/employer_benefit_research/<company_slug>/source.md
-- Fetch log: supabase/employer_benefit_sources.md
--
-- JPMorgan Chase: NO row written. Their official benefits PDF
-- (jpmorganchase.com/content/dam/jpm/corporate/hr/2021_benefits.pdf) confirms basic life
-- insurance is automatic/no-cost but gives no dollar amount, multiple, cap, or carrier.
-- The full plan document (Summary Plan Description) requires employee login and was not
-- accessible. Do not fabricate a number for JPMorgan Chase.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Bank of America', 'bank of america', 'private',
   'MetLife', 'salary_multiple',
   50000, 2000000, 1.0,
   'Core "Associate life insurance" (company-paid, automatic, no cost): Annual base pay or Annual Benefits Base Rate (ABBR) x 1, or the option of a flat $50,000 instead if base pay/ABBR exceeds $50,000 (to avoid imputed income tax), up to a maximum of $2,000,000. Separate core Business Travel Accident Insurance: base pay x5, max $3,000,000 (employee); $150,000 spouse/partner, $50,000 per child.',
   false, true, 'Supplemental Associate life insurance is EMPLOYEE-ELECTED, post-tax, may require statement of health: eligible compensation x 1-8, up to a max of $3,000,000. Supplemental AD&D also employee-elected: eligible compensation x1-8, max $3,000,000. Dependent life insurance available: $10,000-$150,000 spouse/partner, $5,000-$25,000 per child.',
   'https://www.bankofamerica.com/content/documents/employees/life_and_disability_insurance.pdf', 'high', 'seed'),

  ('Wells Fargo', 'wells fargo', 'private',
   NULL, 'salary_multiple',
   10000, 50000, 1.0,
   'Basic Term Life (automatic, no cost to employee): coverage equal to 1x covered pay, minimum plan benefit $10,000, maximum plan benefit $50,000. Basic Critical Illness Insurance (separate, automatic): up to $5,000 per covered condition, $25,000 lifetime max.',
   false, true, 'AD&D and Optional Term Life (including Spouse/Partner and Dependent Term Life) are available as employee-elected options; the 2025 benefits summary document does not state their specific multiple/cap. A third-party site (not Wells Fargo itself) claimed "8x salary, up to 10x" for optional life — this was NOT corroborated by the official Wells Fargo PDF and is not used here.',
   'https://www.wellsfargojobs.com/media/ztvni35n/wells-fargo-2025-benefits-summary-for-regular-and-fixed-term-employees.pdf', 'high', 'seed'),

  ('Goldman Sachs', 'goldman sachs', 'private',
   NULL, 'salary_multiple',
   NULL, 200000, 1.5,
   'Basic Life Insurance (automatic, no cost): employee coverage of 1.5x Total Compensation (a five-year moving average of annual salary, commissions, and discretionary year-end cash bonus, excluding overtime), maximum coverage $200,000. Premium cost for coverage in excess of $50,000 is taxable to the employee (imputed income).',
   false, true, 'Optional (supplemental) life coverage: 1 to 8x Total Compensation, employee-elected (max cap value was cut off in source extraction, not confirmed). Personal Accident Insurance (AD&D) is a SEPARATE VOLUNTARY benefit, not bundled with Basic Life: coverage in multiples of $10,000 up to $1,000,000, with amounts above $500,000 limited to 10x Total Compensation; paid via after-tax employee contributions.',
   'https://www.goldmansachs.com/careers/discover/benefits-summary-US.pdf', 'high', 'seed'),

  ('Citigroup', 'citigroup', 'private',
   'MetLife', 'salary_multiple',
   NULL, 200000, 1.0,
   'Basic Life insurance (company-paid, automatic if benefits-eligible pay < $200,000): equal to benefits eligible pay, rounded UP to the nearest $1,000, maximum $200,000. Employees with pay >= $200,000 are NOT eligible for company-paid Basic Life. Basic AD&D: identical formula, same $200,000 cap, also via MetLife.',
   true, true, 'Supplemental Life Insurance (Group Universal Life, employee-elected): 1 to 10x benefits eligible pay, not to exceed $500,000, up to a plan maximum of $5,000,000. Supplemental AD&D: same 1-10x pay / $500,000 cap / $5,000,000 max structure. Both via MetLife.',
   'https://www.citibenefits.com/Income-Protection/Life-Accident-Insurance', 'high', 'seed'),

  ('Citi', 'citi', 'private',
   'MetLife', 'salary_multiple',
   NULL, 200000, 1.0,
   'Alias of Citigroup — see that row for full formula and supplemental details.',
   true, true, 'See Citigroup row.',
   'https://www.citibenefits.com/Income-Protection/Life-Accident-Insurance', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
