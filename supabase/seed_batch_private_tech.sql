-- Batch: private tech (Amazon, Meta, Alphabet/Google, Apple, Microsoft)
-- Hand-verified rows fetched in this session (2026-07-15). Sources logged in
-- supabase/employer_benefit_sources.md under "## Batch: private tech" and
-- raw fetched content saved to supabase/employer_benefit_research/<company>/source.md.
--
-- Apple: NO row seeded. Only source found was a secondary financial-advisor
-- blog giving an imprecise "2 to 3x salary" range with no exact multiple,
-- cap, or carrier, and Apple's own careers/benefits page had no dollar
-- amounts on the fetched section. Not seeding a fabricated/estimated number.
--
-- Meta and Google: no employer-owned page disclosed exact dollar
-- amounts/formulas despite direct fetches of their official careers/benefits
-- pages. Rows below are seeded at 'medium' confidence, citing the most
-- directly-fetched third-party financial-advisory source (not
-- Glassdoor/Indeed/LinkedIn/Comparably, which are excluded from this
-- database's sourcing standard).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Amazon', 'amazon', 'private',
   NULL, 'salary_multiple',
   NULL, 300000, 2.0,
   'Basic Life and AD&D bundled together: 2x annual base salary, capped at $300,000, employer-paid at no cost to employee.',
   true,
   true, 'Supplemental self: 1x-11x base annual earnings up to $2,200,000 (employee-paid, elected). Supplemental spouse: $25,000 or 0.5x-5x salary up to $250,000. Supplemental child: up to $20,000. Supplemental AD&D: 1x-11x earnings up to $2,200,000.',
   'https://www.amazon.jobs/cs/landing_pages/benefitsoverview-us', 'high', 'seed'),

  ('Microsoft', 'microsoft', 'private',
   'Prudential', 'salary_multiple',
   NULL, NULL, 3.0,
   'Basic Life = 3x annual base pay, employer-paid. Value above $50,000 is taxable imputed income (W-2). AD&D is a SEPARATE optional/employee-paid benefit, not bundled with Basic Life: 1x-10x base pay up to $1,500,000 max, reduces starting age 70.',
   false,
   true, 'Employee-elected supplemental life: 1x-10x annual base pay, capped at $4,000,000. Spouse/domestic partner: $5,000-$750,000 (not exceeding 50% of employee coverage). Dependent children under 26: $5,000/$10,000/$15,000 per child. EOI required above certain thresholds (e.g. $750,000 for new hires).',
   'https://usbenefits.microsoft.com/us/en/life-insurance.html', 'high', 'seed'),

  ('Meta', 'meta', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0,
   'Basic Life = 3x annual salary, employer-paid at no cost to employee. No dollar cap, carrier name, or AD&D details confirmed in any fetched source.',
   false,
   true, 'Voluntary/supplemental life insurance available beyond the base benefit (exact multiples/caps not confirmed from a citable source).',
   'https://www.brooklynfi.com/meta', 'medium', 'seed'),

  ('Facebook', 'facebook', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0,
   'Alias of Meta — see that row. Basic Life = 3x annual salary, employer-paid.',
   false,
   true, 'Voluntary/supplemental life insurance available beyond the base benefit (exact multiples/caps not confirmed from a citable source).',
   'https://www.brooklynfi.com/meta', 'medium', 'seed'),

  ('Google', 'google', 'private',
   NULL, 'salary_multiple',
   NULL, 2500000, 3.0,
   'Basic Life = 3x annual base salary including commissions, capped at $2,500,000, paid as lump sum. AD&D uses the same 3x-salary formula, also capped at $2,500,000, and covers non-fatal accidents too. Carrier name not confirmed from any fetched source.',
   true,
   NULL, NULL,
   'https://www.consiliowealth.com/insights/google-life-insurance-death-benefits', 'medium', 'seed'),

  ('Alphabet', 'alphabet', 'private',
   NULL, 'salary_multiple',
   NULL, 2500000, 3.0,
   'Alias of Google — see that row. Basic Life = 3x annual base salary including commissions, capped at $2,500,000.',
   true,
   NULL, NULL,
   'https://www.consiliowealth.com/insights/google-life-insurance-death-benefits', 'medium', 'seed')

ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();

-- Apple: no row — see note above and supabase/employer_benefit_research/apple/source.md
