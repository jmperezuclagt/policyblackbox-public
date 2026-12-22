-- Batch: S&P 500 private (transport / retail / networking / storage / semis / data)
-- Hand-verified rows fetched 2026-07-15. Raw source pages saved under
-- supabase/employer_benefit_research/<slug>/source.md.
--
-- LANDED (5, all primary-sourced, high confidence):
--   Nordstrom, Seagate Technology, Motorola Solutions, Zebra Technologies, Teradyne
--
-- SKIPPED (no primary source stating an exact company-paid Basic Life amount/formula):
--   Ryder System        - only Glassdoor/BuiltIn/retirement-blog figures.
--   Avis Budget Group   - own careers page confirms "company-paid Basic Life/AD&D" but no amount.
--   Macy's Inc          - own benefit guides show only OPTIONAL (up to 8x) life + optional AD&D; no company-paid basic amount.
--   Kohl's Corporation  - "no cost to full-time associates" but no cited amount.
--   Burlington Stores   - benefits page lists life insurance, no amount.
--   Akamai Technologies - official brochure says "company-paid life insurance" with no dollar/multiple.
--   F5 Inc              - careers page confirms life insurance, no amount.
--   NetApp              - careers page confirms life insurance, no amount/formula.
--   Pure Storage        - official benefits PDF blocked (served HTML/403 to fetch).
--   Seagate = landed.   Western Digital - only crowdsourced /Glassdoor (2x) figures, no primary.
--   Garmin              - own careers page didn't expose amounts; 1x figure only third-party.
--   Trimble Inc         - only Glassdoor/BuiltIn (2x) figures, no primary.
--   Skyworks Solutions  - no usable data; only aggregator noise.
--   Qorvo               - confirms Life+AD&D, no amount.
--   Gartner Inc         - confirms Life+AD&D, no amount/multiple.
--   Verisk Analytics    - "up to 3 years salary" only from third-party, no primary.
--   Equifax             - SPD confirms company-paid Basic Life & AD&D but states no dollar amount/multiple in the document text.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Nordstrom', 'nordstrom', 'private',
   NULL, 'flat',
   35000, 35000, NULL,
   'All eligible employees automatically enrolled in company-paid Basic Life Insurance of $35,000. Nordstrom''s full-time SPD separately lists a company-provided AD&D plan, but the fetched benefits overview states a dollar amount only for Basic Life; no AD&D amount or carrier disclosed.',
   false,
   true, NULL, NULL,
   'Supplemental Life available for purchase (self, and dependents per SPD). A separate company-provided AD&D plan exists; amount not stated in fetched source.',
   NULL, NULL,
   'https://careers.nordstrom.com/pdfs/Ben_Overview_07-14_Full_Time_ES-US.pdf', 'high', 'seed'),

  ('Seagate Technology', 'seagate technology', 'private',
   'Securian Financial', 'salary_multiple',
   NULL, 1000000, 2.0,
   'Basic Life = 2x annual salary up to $1,000,000, employer-paid (Securian Financial, policy #70413). Basic AD&D = 1x annual salary up to $1,000,000, employer-paid (policy #70414). Coverage above $50,000 is taxable imputed income; employee may elect to cap Basic Life at $50,000.',
   true,
   true, 10, 1000000,
   'Supplemental employee life up to 10x salary or $1,000,000 (whichever less), medical review. Spouse/DP: $25,000-$500,000 tiers, proof of good health. Child: $10,000 per child to age 26. Supplemental AD&D up to 10x salary, max $1,000,000.',
   true, true,
   'https://benefits.seagate.com/financial/life-and-accident-insurance', 'high', 'seed'),

  ('Motorola Solutions', 'motorola solutions', 'private',
   'Securian', 'salary_multiple',
   NULL, 1500000, 1.0,
   'Basic Life = 1x eligible compensation up to $1,500,000, rounded up to next $100, employer-paid and automatic. Basic AD&D = 1x eligible compensation up to $1,500,000, employer-paid and automatic. Carrier: Securian.',
   true,
   true, 10, 3000000,
   'Supplemental employee life up to lesser of 10x compensation or $3,000,000. Spouse/DP up to lesser of elected employee amount or $200,000. Child life up to $25,000. Supplemental AD&D up to lesser of 10x compensation or $3,000,000.',
   true, true,
   'https://benefits.motorolasolutions.com/Money/OE2018-01-Life-ADD-Insurance', 'high', 'seed'),

  ('Zebra Technologies', 'zebra technologies', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.5,
   'Company-paid Basic Life Insurance = 1.5x annual salary (per Zebra Total Rewards US page). Fetched official page states no Basic AD&D amount, no salary cap, and no carrier, so has_add set false (AD&D not primary-sourced).',
   false,
   true, NULL, NULL,
   'Employees may elect additional life insurance for self, spouse/partner and/or children (amounts not stated on fetched page).',
   true, true,
   'https://www.zebra.com/us/en/about-zebra/careers/benefits.html', 'high', 'seed'),

  ('Teradyne', 'teradyne', 'private',
   'Lincoln Financial', 'salary_multiple',
   NULL, 1000000, 1.5,
   'Employee Basic Term Life AND AD&D bundled: 1.5x annual earnings, rounded up to next $1,000, not to exceed $1,000,000, employer-paid. Carrier: Lincoln Financial Group (issued by Liberty Life Assurance Company of Boston, a Lincoln Financial company).',
   true,
   true, 5, 1000000,
   'Optional employee Term Life and AD&D: 1x-5x annual earnings, max $1,000,000. Optional spouse life/AD&D: $10,000/$25,000/$50,000/$100,000. Optional child life/AD&D: $5,000/$10,000/$15,000 for children under 26.',
   true, true,
   'https://teradyne.cn/wp-content/uploads/2020/03/2020.1-Life-Insurance-Benefit-Summary.pdf', 'high', 'seed')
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
