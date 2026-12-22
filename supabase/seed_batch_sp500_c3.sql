-- Batch: sp500_c3 (private sector) — employer basic life / AD&D facts
-- Primary-sourced rows only. Sector = 'private'.
-- Landed: Ulta Beauty, Jack Henry, Bath & Body Works.
-- Skipped (no citable primary source stating a dollar amount): see report.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Ulta Beauty', 'ulta beauty', 'private',
   'Unum', 'tiered_by_classification',
   20000, 1000000, NULL,
   'Company-paid Basic Life via Unum (no enrollment required). Hourly Associates: $20,000 flat. Salaried Associates: 1x salary up to $400,000. Officers: 1.5x salary up to $1,000,000. AD&D is a separate voluntary purchase, not bundled with basic.',
   false, true, 4, 1000000, 'Supplemental Life in $10,000 increments; hourly max 4x up to $500,000, salaried/officers max 4x up to $1,000,000. Spouse 100% of associate amount; child $10,000. Voluntary AD&D and whole life also offered.',
   true, true,
   'https://learn.bswift.com/ulta/life-insurance', 'high', 'seed'),

  ('Jack Henry', 'jack henry', 'private',
   'MetLife', 'salary_multiple',
   NULL, 200000, 2.0,
   'Automatically covered (company-paid) for two times annual base salary up to a maximum of $200,000 in combined Basic Life and AD&D insurance through MetLife. AD&D bundled at the same amount.',
   true, true, 3, 300000, 'Supplemental Life and AD&D available up to three times salary or $300,000. Child life available at $10,000 or $20,000.',
   NULL, true,
   'https://tbcdn.talentbrew.com/company/42859/cms/benefits/JH-CC-INT-BenefitsCampaign-2026-BenefitsSummary.pdf', 'high', 'seed'),

  ('Bath & Body Works', 'bath body works', 'private',
   'Lincoln Financial Group', 'tiered_by_classification',
   10000, 2000000, NULL,
   'Company-paid Basic Term Life via Lincoln Financial (LFG). Full-time benefits-eligible associates: 1x annual base salary (max $2,000,000). Part-time benefits-eligible associates: $10,000 flat. Vice Presidents and above: 2x annual base salary. (Legacy: full-timers enrolled on 12/31/2005 keep 2x their 12/31/2005 salary until 1x current salary catches up.) Basic AD&D not stated as bundled.',
   false, true, 6, 3000000, 'Optional Life through LFG: full-time associates may buy 1x to 6x base salary up to $3,000,000 (combined Basic + Optional max 7x salary). Spouse and child life available.',
   true, true,
   'https://mybbwbenefits.com/wp-content/uploads/2024/10/BBW_2025-Benefits-Guide_US-Benefits-Eligible_final.pdf', 'high', 'seed')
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

-- ===== Tier child rows for tiered_by_classification employers =====

DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'ulta beauty';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Hourly Associate', 'hourly|associate|cashier|stylist|beauty advisor|guest', 'flat', 20000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'Company-paid $20,000 flat via Unum.'::text),
  ('Salaried', 'salaried|manager|director|analyst|specialist', 'salary_multiple', NULL, 1.0, 400000, false, NULL, 2, '1x salary up to $400,000.'),
  ('Officer', 'officer|vice president|vp|svp|evp|executive|chief', 'salary_multiple', NULL, 1.5, 1000000, false, NULL, 3, '1.5x salary up to $1,000,000.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'ulta beauty';

DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'bath body works';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Part-time benefits-eligible', 'part-time|part time|seasonal', 'flat', 10000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'Company-paid $10,000 flat basic term life via Lincoln Financial.'::text),
  ('Full-time associate', 'associate|sales|full-time|manager|supervisor', 'salary_multiple', NULL, 1.0, 2000000, false, NULL, 2, '1x annual base salary, max $2,000,000.'),
  ('Vice President and above', 'vice president|vp|svp|evp|officer|executive|chief|president', 'salary_multiple', NULL, 2.0, 2000000, false, NULL, 3, '2x annual base salary.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'bath body works';
