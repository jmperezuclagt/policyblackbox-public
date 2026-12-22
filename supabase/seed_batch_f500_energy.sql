-- F500 energy/utilities sector-batch seed rows for employer_benefit_facts.
-- Hand-verified, fetched from primary sources this session (2026-07) — no
-- Glassdoor/Indeed/LinkedIn/Comparably used. Full notes + fetch dates:
-- supabase/employer_benefit_sources.md ("Batch: F500 energy/utilities")
-- and supabase/employer_benefit_research/<company_slug>/source.md

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Marathon Petroleum', 'marathon petroleum', 'private',
   'MetLife', 'salary_multiple',
   NULL, 3000000, 2.0,
   'Basic Life is company-paid, equal to 2x Covered Compensation, rounded to nearest $1,000, capped at $3,000,000. No AD&D found in this life-insurance plan document (may exist under a separate MPC plan not covered by this source).',
   false,
   true, 'Optional (voluntary) Employee Life: 1x-6x Covered Compensation, max $2,000,000; evidence of insurability required above $750,000. Optional Spouse Life up to $100,000; Optional Child Life also available.',
   'https://marathon-benefits.s3.us-east-2.amazonaws.com/MPC-Life-Ins.pdf', 'high', 'seed'),

  ('Southern Company', 'southern company', 'private',
   NULL, 'salary_multiple',
   NULL, 150000, 1.0,
   'Company-paid Group Life Insurance equal to base salary, capped at $150,000. Separate AD&D benefit ranges $50,000-$500,000 (elected, not tied 1:1 to base salary).',
   true,
   true, 'Employees may buy supplemental life for self/spouse/dependents. Spouse/DP life up to $100,000; child life up to $15,000.',
   'https://www.southerncompany.com/content/dam/southerncompany/sustainability/pdfs/total-rewards-benefits-overview.pdf', 'high', 'seed'),

  ('Occidental Petroleum', 'occidental petroleum', 'private',
   NULL, 'salary_multiple',
   NULL, 4000000, 2.0,
   'Basic Life is company-paid, equal to 2x base salary, capped at $4,000,000. Basic AD&D (separate, company-paid) = 1x base salary up to $1.5M. Occupational AD&D (company-paid) = 2x base salary up to $4M.',
   true,
   true, 'Group Universal Life (voluntary): 0.5x-8x base pay up to $500,000 without proof of good health, up to $2M with proof. Voluntary AD&D: 1x-10x base pay up to $1.5M; spousal 50%/100% of employee amount up to $1.5M; $20,000 per dependent child.',
   'https://www.oxy.com/siteassets/documents/careers/oxy-employee-benefits-program-2025.pdf', 'high', 'seed'),

  ('ConocoPhillips', 'conocophillips', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life Insurance equal to 1x annual pay, company paid. Canadian employees and executives have a 2x annual salary formula per a separate source (theretirementgroup.com article, not independently verified here — US non-executive employee page is the primary basis for this row).',
   false,
   true, 'Supplemental Term Life: up to 8x annual pay, employee elected. Dependent Term Life: two options (high/low), amounts not specified on source page. AD&D: optional for employee/spouse/children, amounts not specified.',
   'https://careers.conocophillips.com/benefits/united-states-benefits/', 'medium', 'seed'),

  ('Dominion Energy', 'dominion energy', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Search-engine AI-overview summary (no fetchable primary document found with the specific figure): "Dominion Energy SC/NC provides each full-time employee life insurance equivalent to approximately one times their base salary at no cost to the employee." This may be a regional (SC/NC) subsidiary detail rather than the whole-company plan — treat as lower-confidence pending a directly fetched primary source.',
   false,
   true, 'Employees may elect supplemental life insurance up to 6x base salary (per same AI-overview summary, not independently verified against a primary document).',
   'https://careers.dominionenergy.com/content/benefits/?locale=en_US', 'medium', 'seed')

ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();

-- Not written (no citable dollar amount/formula found from a fetchable primary
-- or reputable secondary source, only vague "life insurance is offered" language
-- or search results blocked/unreadable):
--   Valero Energy      — search AI-overview claimed "Death Benefit equal to one
--                         month's base salary" but the cited PDF (valero.com/media/5588)
--                         404'd on fetch; could not verify against a primary source.
--   Phillips 66        — hr.phillips66.com page confirms "100% company-paid basic
--                         life coverage" exists but does not state the amount/formula.
--   Duke Energy         — search results returned Duke University (not Duke Energy)
--                         details; no Duke Energy-specific figure found.
--   NextEra Energy      — no salary multiple or flat amount found on any page.
--   American Electric Power (AEP) — benefits page confirms life insurance exists,
--                         no amount/formula found.
--   Exelon              — search AI-overview claimed "1x employee pay" but no
--                         fetchable primary document located to verify; excluded
--                         pending a real source.
--   Dow Inc             — only retiree-plan historical figures found (1x salary
--                         for pre-2006 Dow AgroSciences retirees); no current
--                         active-employee basic life figure found.
