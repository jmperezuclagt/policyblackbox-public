-- Hand-verified seed rows for employer_benefit_facts, sector='private' (healthcare payers/providers).
-- Each row fetched from its primary source in this session (2026-07) — not fabricated, not
-- Glassdoor/Indeed/LinkedIn/Comparably. Full source list + fetch dates: supabase/employer_benefit_sources.md
--
-- Companies researched this batch: UnitedHealth Group, Kaiser Permanente, CVS Health,
-- Elevance Health (Anthem), HCA Healthcare.
--
-- NO ROW seeded for UnitedHealth Group: official "Overview of U.S. Benefits" brochure (Jan 2025)
-- confirms Basic Life + AD&D are automatic/company-paid but discloses no dollar amount, multiple,
-- cap, or carrier — varies by legal employer/business unit/location/job classification.
-- See supabase/employer_benefit_research/unitedhealth_group/source.md
--
-- NO ROW seeded for Elevance Health (Anthem): no employer-owned source found with any dollar
-- amount/formula for their own employee benefit (only found Anthem's B2B benefits-guide product
-- marketed to Anthem's insurance customers, and Glassdoor-tier aggregators, which are excluded).
-- See supabase/employer_benefit_research/elevance_health/source.md

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Kaiser Permanente', 'kaiser permanente', 'private',
   NULL, 'salary_multiple',
   NULL, 50000, 2.0,
   'Employee Life Insurance = 2x annual salary, capped at $50,000, at no cost to the employee. AD&D for self up to $350,000 separately. Optional (employee-elected) Life up to $1,000,000. Dependent Life: spouse/domestic partner up to $100,000, children up to $10,000. Source is specifically for Salaried and Non-Union Non-Exempt Employees, Southern California Region — other regions/employee classes not yet confirmed.',
   true,
   true, 'Optional Life up to $1,000,000 (employee-elected). Dependent life for spouse/partner up to $100,000 and children up to $10,000, cost depends on options chosen.',
   'https://pharmacyresidency.kaiserpermanente.org/wp-content/uploads/2024/07/Your-Total-Rewards-_-Salaried-and-Non-Union-Non-Exempt-Employees-_-Southern-California.pdf', 'high', 'seed'),

  ('CVS Health', 'cvs health', 'private',
   'The Hartford', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life + AD&D bundled: 1x Annual Benefits Base Rate (ABBR = annual salary plus averaged annual performance bonuses/commissions over prior 2 years), at no cost, for full-time colleagues (30+ hrs/week). AD&D capped at $2,000,000. Underwritten by The Hartford (policy #681758).',
   true,
   true, 'Supplemental Life (employee-elected): up to 8x ABBR, max $3,000,000 (Guaranteed Issue up to 3x ABBR / $750,000, no EOI). Spouse/partner: $25,000 increments up to $250,000 (GI up to $50,000). Child(ren): $10,000 / $15,000 / $20,000. Supplemental AD&D: up to 8x ABBR, max $3,000,000, family coverage available.',
   'https://assets.ctfassets.net/7fji7rqeal55/4sRjKJizbVxkKMRaCf0wBC/0fb98e8ff78942b99eaa758a670798c2/Your_Total_Rewards_FT.pdf', 'high', 'seed'),

  ('HCA Healthcare', 'hca healthcare', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Term Life = 1x base pay, provided by the employee''s facility at no cost. AD&D amount/formula and carrier not disclosed in the official brochure. Dependent life available for spouse/partner and/or children if enrolled in employee life insurance.',
   false,
   true, 'Supplemental Term Life (employee-elected): up to 8x base pay, price depends on age/salary; no Evidence of Insurability required at initial enrollment.',
   'https://connect.talemetry.com/system/production/assets/258989/original/HCA_2021_RecruitingBrochure_FINAL.pdf', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
