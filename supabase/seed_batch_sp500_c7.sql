-- seed_batch_sp500_c7.sql
-- Sector: private (S&P 500 materials / packaging / rail / airlines / logistics)
-- Basic Life / AD&D employer-provided amounts, primary-sourced only.
-- Low hit rate batch: 7 of 22 targets landed; rest skipped (no primary $ figure).
-- See supabase/employer_benefit_research/<slug>/source.md for the audit trail.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Alaska Air Group', 'alaska air group', 'private',
   NULL, 'flat',
   100000, 100000, NULL,
   'Alaska Airlines company-paid Basic Life = $100,000 for regular full-time flight attendants; Basic AD&D bundled at the same $100,000 Principal Sum. Optional employee life up to $750,000. Per Employee Benefits Handbook for Flight Attendants (AFA 2024-2027 CBA).',
   true, true, NULL, NULL, 'Optional employee life in $25,000 increments up to $750,000.', true, true,
   'https://contract2022.afaalaska.org/wp-content/uploads/2025/01/AFA_Alaska_TA2_v.2025.01.23.FINAL_.pdf', 'high', 'seed'),

  ('JetBlue Airways', 'jetblue airways', 'private',
   'The Hartford', 'tiered_by_classification',
   100000, 150000, NULL,
   'JetBlue-paid Basic Life & AD&D (The Hartford): Pilots $150,000; Technicians/Inspectors/Dispatchers $100,000; all other Crewmembers 1x annual salary (rounded to next $1,000). Basic AD&D equals Basic Life. Supplemental 1x-6x salary, combined Basic+Supp cap $1,500,000.',
   true, true, 6, 1500000, 'Supplemental Life 1x-6x annual salary (combined Basic + Supplemental cap $1,500,000); spouse/DP $25,000-$250,000; child $10,000 each.',
   true, true,
   'https://jetblue-libib.s3.us-east-2.amazonaws.com/JetBlue_Benefits-Guide_2023_LINKED-1.pdf', 'high', 'seed'),

  ('Newmont Corporation', 'newmont corporation', 'private',
   'MetLife', 'salary_multiple',
   NULL, NULL, 2.0,
   'Newmont automatically provides company-paid Basic Life at 2x annual base salary and Basic AD&D at 2x base salary (MetLife) for U.S. employees, plus company-paid spouse/DP coverage of $10,000. Per 2024 U.S. Total Rewards summary.',
   true, true, NULL, NULL, 'Employees may buy additional life and AD&D.', true, NULL,
   'https://s24.q4cdn.com/382246808/files/doc_downloads/2024/04/2024-newmont-total-rewards-summary-us.pdf', 'high', 'seed'),

  ('C.H. Robinson', 'ch robinson', 'private',
   NULL, 'salary_multiple',
   NULL, 800000, 1.0,
   'C.H. Robinson provides company-paid Basic Life of 1x annual compensation (salary and bonus) up to a $800,000 cap, at no cost. Supplemental up to 8x annual compensation. Per 2021 U.S. Benefits Summary.',
   false, true, 8, NULL, 'Supplemental up to 8x annual compensation (up to 3x without approval); spouse and dependent life available.',
   true, true,
   'https://www.chrobinson.com/en-us/en-us/-/media/chrobinson/documents/2021-benefits-summary-usa.pdf', 'high', 'seed'),

  ('Crown Holdings', 'crown holdings', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Crown provides company-paid Basic Life and AD&D equal to annual base salary (1x), at no cost. Employees may purchase additional life for self and spouse. Per Crown US careers benefits page.',
   true, true, NULL, NULL, 'Additional employee and spouse life available for purchase.', true, NULL,
   'https://us-jobs.crowncork.com/benefits', 'high', 'seed'),

  ('CSX Corporation', 'csx corporation', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.0,
   'CSX management/non-agreement employees: company-paid Basic Life = 2x base annual salary, $1,000,000 maximum. Supplemental up to 6x ($1M max). Union (agreement) employees are covered under a separate railroad multi-employer plan and are NOT represented by this row. Per CSX 2026 Benefits Summary (Management).',
   false, true, 6, 1000000, 'Supplemental up to 6x base annual salary, $1,000,000 maximum.', NULL, NULL,
   'https://www.csx.com/index.cfm/library/files/working-at-CSX/benefits/2026-benefits-summary/', 'medium', 'seed'),

  ('Corning Incorporated', 'corning incorporated', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Corning provides 100% company-paid automatic Basic Life; standard level is 2x annual base pay (employee may opt down to 1x for a credit). Optional Group Universal Life up to 8x base pay ($3M max). Per Corning Total Rewards / benefits page.',
   false, true, 8, 3000000, 'Optional Group Universal Life up to 8x base pay ($20,000 min; $3,000,000 max); spouse/dependent child coverage available.',
   true, true,
   'https://www.corning.com/worldwide/en/careers/work-at-corning/benefits-compensation.html', 'medium', 'seed')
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

-- Tier child rows for JetBlue Airways (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'jetblue airways';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('All other Crewmembers', 'flight attendant|inflight|customer|reservation|agent|ramp|ground', 'salary_multiple', NULL::integer, 1.0::numeric, NULL::integer, true, NULL::integer, 1, 'Basic Life 1x annual salary, rounded up to next $1,000; Basic AD&D equal amount.'::text),
  ('Technicians, Inspectors, Dispatchers', 'technician|inspector|dispatcher|mechanic|maintenance', 'flat', 100000, NULL::numeric, NULL::integer, true, NULL::integer, 2, 'Basic Life $100,000; Basic AD&D $100,000.'::text),
  ('Pilots', 'pilot|captain|first officer|aviator', 'flat', 150000, NULL::numeric, NULL::integer, true, NULL::integer, 3, 'Basic Life $150,000; Basic AD&D $150,000.'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'jetblue airways';
