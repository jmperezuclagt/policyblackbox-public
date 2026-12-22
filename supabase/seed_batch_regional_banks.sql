-- Batch: regional banks & large credit unions (sector = 'private')
-- Fetched 2026-07-15 directly from each employer's OWN published benefits guide PDF.
-- Not from Glassdoor/Indeed/LinkedIn/Comparably/PayScale.
-- Full source excerpts: supabase/employer_benefit_research/<slug>/source.md
--
-- LOW hit rate as expected. Only 3 of 25 targets publish an actual dollar
-- amount/formula on a primary source. SKIPPED (no citable primary figure — most
-- only state "company-paid basic life" with no amount, or the only numbers came
-- from Glassdoor/Indeed/PayScale which are barred): Citizens Financial Group
-- (Total Rewards PDF confirms "company-paid basic life insurance" but no amount),
-- TD Bank (US amount not published in Summary of Benefit Programs PDF), BMO Harris,
-- Valley National Bank, Webster Bank, Wintrust Financial, Cadence Bank, Pinnacle
-- Financial Partners, East West Bank, Western Alliance Bancorporation, First Horizon
-- (2020 benefits PDF now 404s), Navy Federal Credit Union, PenFed Credit Union
-- (specific formula exists but only via Glassdoor/Indeed; official NFP guide is
-- image-only, no fetchable amount), SchoolsFirst FCU, BECU, Golden 1, America First,
-- Alliant, Randolph-Brooks FCU, Suncoast, Mountain America, VyStar.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('First Citizens Bank', 'first citizens bank', 'private',
   'The Hartford', 'salary_multiple',
   NULL, 1000000, 1.0,
   'Basic Life and AD&D (company-paid, all eligible associates): coverage equal to one times annual earnings, up to a maximum of $1,000,000. AD&D bundled at the same amount. Carrier: The Hartford.',
   true, true, NULL, NULL,
   'Supplemental Life and AD&D available for purchase for yourself and eligible dependents (spouse and children). Specific supplemental multiple/cap not stated in the Benefits at a Glance summary.',
   true, true,
   'https://assets.jibecdn.com/prod/firstcitizens/0.0.98/assets/2025_Benefits_at_a_Glance.pdf', 'high', 'seed'),

  ('State Employees'' Credit Union', 'state employees credit union', 'private',
   'MetLife', 'salary_multiple',
   50000, NULL, 1.0,
   'North Carolina State Employees'' Credit Union (SECU, ncsecu.org). Employer-paid basic life + AD&D (required core benefit) through MetLife: 1x base salary with a minimum coverage amount of $50,000 (subject to an age-reduction schedule). AD&D bundled at the same amount.',
   true, true, 3.0, 300000,
   'Supplemental employee life (employee-paid): up to 3x base salary or $300,000, whichever is less. Spouse life up to $50,000; child life $10,000. Age-reduction schedules apply to supplemental and spouse life.',
   true, true,
   'https://www.ncsecu.org/pdfs/about-us/careers/BenefitsSummary.pdf', 'high', 'seed'),

  ('Old National Bank', 'old national bank', 'private',
   'Unum', 'tiered_by_classification',
   15000, NULL, 2.0,
   'Basic life + AD&D through Unum. Full-time team members: 2x annual salary (buy-down option to 1x salary or a flat $15,000). Part-time Level 1 team members: flat $15,000 basic life. Supplemental Life also available for eligible dependents.',
   true, true, NULL, NULL,
   'Supplemental Life available for eligible dependents (spouse/child). Specific supplemental multiple/cap not stated in the New Hire Benefits Guide.',
   true, true,
   'https://www.oldnational.com/globalassets/onb-site/onb-documents/onb-about-us/onb-team-member-handbook/2025-benefits-guide.pdf', 'high', 'seed')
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

-- Tier child rows for Old National Bank (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'old national bank';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Part-time Level 1', 'part time|part-time|pt level 1|level 1', 'flat', 15000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'Part-time Level 1 team members receive a flat $15,000 basic life; AD&D not stated for this class.'),
  ('Full-time', 'full time|full-time|salaried|manager|associate|teller|banker', 'salary_multiple', NULL, 2.0::numeric, NULL::integer, true, NULL::integer, 2, 'Full-time: 2x annual salary basic life + AD&D through Unum. Buy-down option to 1x salary or flat $15,000.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'old national bank';
