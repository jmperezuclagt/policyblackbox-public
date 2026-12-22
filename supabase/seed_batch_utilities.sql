-- Investor-owned (private) electric/gas utilities sector-batch seed rows for
-- employer_benefit_facts. Hand-verified this session (2026-07) from PRIMARY
-- sources only (employer domains / official ERISA SPD PDFs) — no Glassdoor,
-- Indeed, LinkedIn, Comparably, or blogs used. Per-row raw source text saved to
-- supabase/employer_benefit_research/<slug>/source.md.
--
-- MEDIUM hit rate as expected: most IOUs publish only "we offer life insurance"
-- with no dollar figure. Only employers with a citable amount/formula are landed.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Public Service Enterprise Group', 'public service enterprise group', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid Basic Life Insurance = 1x annual base pay, at no cost to the employee. Employees may buy an additional 1x annual base pay through Basic Life. AD&D is employee-elected (self and spouse), not a company-paid basic AD&D bundled at the life amount.',
   false,
   true, 1.0, NULL, 'Optional additional 1x annual base pay via Basic Life; Supplemental Life for self, spouse and/or children; elective AD&D for self and spouse.',
   true, true,
   'https://corporate.pseg.com/careers/benefits/personalandfamilybenefits', 'high', 'seed'),

  ('Ameren', 'ameren', 'private',
   'Prudential', 'salary_multiple',
   NULL, NULL, 1.0,
   'Per the Ameren Life Insurance Plan & AD&D Plan ERISA SPD (AmerenIP / Ameren Illinois collective-bargaining employees): company-paid Basic Life = 1x Annual Base Pay, and Basic AD&D equals the same amount (also company-paid). Supplemental life & AD&D and dependent (spouse/child) coverage available. Non-union Ameren classes may differ.',
   true,
   true, NULL, NULL, 'Supplemental life and AD&D for self plus dependent (spouse/child) life coverage available under the same plan.',
   true, true,
   'https://ibew702.org/wp-content/uploads/2023/01/Life-and-ADD_AmerenIP_2017.pdf', 'high', 'seed'),

  ('CenterPoint Energy', 'centerpoint energy', 'private',
   'Cigna (Life Insurance Company of North America)', 'salary_multiple',
   NULL, 50000, 1.0,
   'Company-paid Basic Life Insurance = 1x annual base salary, capped at $50,000. Voluntary AD&D (1x-10x base pay up to $3M) is employee-elected, so basic company-paid AD&D not bundled 1:1 -> has_add=false. Source: 2022 IBEW New-Employee Benefit Choices guide.',
   false,
   true, 7.0, 3000000, 'Supplemental term life 1x-7x annual base pay up to $3,000,000; supplemental spouse life in $25,000 multiples up to $300,000; supplemental child life $5,000/$10,000/$15,000; voluntary AD&D 1x-10x base pay up to $3,000,000.',
   true, true,
   'https://www.centerpointenergy.com/en-us/Documents/HRDocs/2022-New-Hire-Guide-IBEW.pdf', 'high', 'seed'),

  ('FirstEnergy', 'firstenergy', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid Basic Life Insurance = 1x annual base pay, at no cost to employees. AD&D and dependent life offered but not stated as company-paid basic AD&D bundled at the life amount -> has_add=false. Supplemental life available via after-tax payroll deduction.',
   false,
   true, NULL, NULL, 'Supplemental life coverage purchasable via after-tax payroll deductions; dependent life insurance, AD&D insurance, and business travel accident insurance also offered.',
   true, true,
   'https://www.firstenergycorp.com/careers/why_firstenergy/total_rewards/health_wellness.html', 'high', 'seed')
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
