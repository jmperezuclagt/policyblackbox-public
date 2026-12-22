-- Hand-verified seed rows for employer_benefit_facts — Batch: S&P 500 consumer/food/beverage/tobacco (C4)
-- Sector: private. Low hit rate expected; only primary-sourced rows written.
-- Fetched 2026-07-15. Not fabricated, not Glassdoor/Indeed/LinkedIn/Comparably.
-- Raw source text for each landed row: supabase/employer_benefit_research/<slug>/source.md
--
-- LANDED (3): Clorox, Kimberly-Clark, Brown-Forman.
-- SKIPPED (19): VF Corporation, PVH Corp, Tapestry Inc, Estee Lauder Companies,
--   Church & Dwight, Hershey Company, Mondelez International, Kellanova, Conagra Brands,
--   Hormel Foods, McCormick & Company, Molson Coors Beverage Company, Constellation Brands,
--   Monster Beverage Corporation, Keurig Dr Pepper, Altria Group, Philip Morris International,
--   Charles River Laboratories, Waters Corporation.
--   Reason for all skips: no citable primary source (employer domain / .gov / official
--   benefits guide/SPD/PDF) disclosing an actual basic-life dollar amount or formula. Only
--   crowdsourced/secondary aggregators (Glassdoor/Indeed/PayScale/theretirementgroup/JobzMall)
--   or benefit-category confirmations without amounts were available. Not used.
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Clorox', 'clorox', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'The Clorox Company provides basic life insurance and basic AD&D at 1x base pay, up to $1,000,000, at no cost to the employee (AD&D bundled at the same amount). Source: official 2023 Clorox Benefits Overview PDF on thecloroxcompany.com.',
   true,
   true, 7, 2000000,
   'Employees may purchase supplemental life and AD&D up to 7x annual pay, up to $2,000,000. Spouse/domestic partner up to 4x base pay or $250,000; child life $25,000 per child (from Clorox official Benefits Overview guides). Business Travel Accident insurance provided while traveling on company business.',
   true, true,
   'https://www.thecloroxcompany.com/wp-content/uploads/2022/12/2023-Clorox-Benefits-Overview-1.pdf', 'high', 'seed'),

  ('Kimberly-Clark', 'kimberly clark', 'private',
   NULL, 'salary_multiple',
   NULL, 2000000, 2.0,
   'K-C provides basic employee life insurance at 2x annual base pay, $2,000,000 maximum, company-paid. Basic AD&D is NOT automatically bundled — AD&D is an optional employee-purchased coverage; K-C separately provides Business Travel Accident (BTA) insurance at 5x base pay. Source: Kimberly-Clark official "US Benefits Resources — Part Time Overview 2024" one-pager PDF (K-C asset host, references mykcbenefits.com).',
   false,
   true, NULL, NULL,
   'Employees may purchase Supplemental life for Employee, Spouse/Domestic Partner, and Child, and optional AD&D. Company-provided Business Travel Accident insurance at 5x annual base pay.',
   true, true,
   'https://assets.ctfassets.net/ad8qm0w7pnr8/3THkyzJbYU0y4reI8peTRf/5421aa075d6893f2aae290931d2388c9/USBenefitsResources_OnePager_PartTime_2024_Final.pdf', 'high', 'seed'),

  ('Brown-Forman', 'brown forman', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Company-paid group term life insurance equal to 2x target cash compensation, available to nearly all U.S. salaried employees. No stated dollar cap. Travel accident insurance provided separately; no automatic basic AD&D bundled with the life benefit is stated (has_add=false). Source: Brown-Forman Corporation DEF 14A proxy statement, SEC EDGAR.',
   false,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.sec.gov/Archives/edgar/data/14693/000119312515231899/d929951ddef14a.htm', 'high', 'seed')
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
