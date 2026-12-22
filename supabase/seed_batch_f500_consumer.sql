-- Hand-verified seed rows for employer_benefit_facts — Batch: F500 consumer/food
-- (McDonald's, Starbucks, Coca-Cola, PepsiCo, Procter & Gamble, Nike, Kroger,
--  General Mills, Kraft Heinz, Colgate-Palmolive, Tyson Foods, Archer-Daniels-Midland)
-- Fetched 2026-07-15. Not fabricated, not Glassdoor/Indeed/LinkedIn/Comparably.
-- Full source list + fetch notes: supabase/employer_benefit_sources.md
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('McDonald''s', 'mcdonald''s', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Corporate/division/region office staff: basic life = 2x base salary, no cost to employee. AD&D also 2x base salary. Figure sourced from two independent secondary aggregators quoting the same corporate policy language; McDonald''s own corporate.mcdonalds.com benefits page confirms life insurance exists but does not itself disclose the multiple — treat as medium confidence.',
   true,
   true, 'Employees can purchase additional term or universal life; basic dependent life for spouse/domestic partner and children also provided at no cost. Business travel accident coverage separately 2x base salary ($100k-$200k depending on role).',
   'https://www.whatishumanresource.com/mcdonalds-benefits-for-staff', 'medium', 'seed'),

  ('Starbucks', 'starbucks', 'private',
   NULL, 'tiered_by_classification',
   10000, NULL, 1.0,
   'Retail hourly partners: flat $10,000 basic life, automatic, no cost. Retail management, shift managers, and non-retail partners: 1x annual base pay, automatic, no cost. No enrollment required for basic coverage.',
   true,
   true, 'Supplemental life and AD&D available for partner, spouse/domestic partner, and children as elected coverage; amounts not disclosed on the fetched page.',
   'https://www.starbucksbenefits.com/en-us/home/health-benefits/life-insurance/', 'high', 'seed'),

  -- Coca-Cola: NO ROW SEEDED. No citable dollar amount or formula found for The Coca-Cola
  -- Company's own basic life plan. cocacola.mybenefits.life (the official employee benefits
  -- portal) confirms life/AD&D insurance exists as a category but requires authentication to
  -- view amounts. A regional bottler entity, Coca-Cola Bottling Company United (a separate
  -- legal employer, not The Coca-Cola Company), has a published SPD with a 24x-monthly-earnings
  -- formula, but that does not represent The Coca-Cola Company parent employer and was not used.

  ('PepsiCo', 'pepsico', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'Company-provided basic life insurance = 1x eligible pay, capped at $1,000,000, automatic and no cost to employee. Source document is PepsiCo/Frito-Lay''s official Alight-hosted Benefits Summary for U.S. hourly commissioned employees of Frito-Lay (a PepsiCo division) — formula not independently confirmed to apply identically to all PepsiCo corporate/salaried employees.',
   true,
   true, 'Optional (employee-paid) Life Insurance 1x-10x eligible pay up to $5,000,000; spouse life $10,000 increments up to $250,000; child life $5,000 increments up to $25,000/child. Optional AD&D up to 15x eligible pay up to $1,000,000; spouse $50,000-$250,000; children $5,000-$25,000.',
   'https://cache.hacontent.com/ybr/R516/01698_ybr_ybrfndt/downloads/BS2017FlnaHrlyCom.pdf', 'high', 'seed'),

  ('Procter & Gamble', 'procter & gamble', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid term life insurance = 1x annual base pay for regular full-time employees; company must enroll due to tax implications. AD&D (company-paid) also 1x annual base pay. Separate company-paid Travel Insurance = 3x annual base salary for death while on company business. Source: official 2024 New Hire/Localizer Benefits Overview addendum PDF via P&G''s own careers CDN.',
   true,
   true, 'Optional (employee-paid) Life Insurance 1x-8x annual base pay. Optional AD&D up to 8x annual base pay, max $4,000,000. Child life flat $5,000/child. Spouse/domestic partner life $10,000/$25,000/$50,000 tiers.',
   'https://cdn.phenompeople.com/CareerConnectResources/PGBPGNGLOBAL/documents/2024-New-Hire-Localizer-Benefits-Handout-1717506594961.pdf', 'high', 'seed'),

  ('Nike', 'nike', 'private',
   NULL, 'salary_multiple',
   NULL, 500000, 0.5,
   'Basic life insurance death benefit = 0.5x annual salary, capped at $500,000, company-paid. Combined basic + supplemental maximum = 6x salary up to $4,000,000. Figure from a secondary financial-planning-firm source citing Nike''s benefits summary, not independently confirmed on an official nike.com/careers.nike.com page — medium confidence.',
   false,
   true, 'Supplemental (employee-elected) life insurance up to an additional 5.5x salary, capped at $3.5 million combined with basic. Nike provides a benefit credit toward up to 1.5x salary of supplemental life.',
   'https://www.humaninvesting.com/450-journal/2019/11/12/is-the-nike-life-insurance-benefit-a-good-deal-uncovering-the-hidden-costs', 'medium', 'seed'),

  -- Kroger: NO ROW SEEDED. WebSearch results only surfaced Glassdoor-derived figures
  -- ("up to a month's salary") which are disallowed, and unrelated SPD PDFs (retirement
  -- plan documents, and one PDF that on inspection was actually Becton Dickinson's
  -- benefits catalog mislabeled in search results, not Kroger's) that did not contain
  -- Kroger's actual basic life insurance formula. No citable primary source found.

  ('General Mills', 'general mills', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-provided basic life insurance = 1x annual pay, no cost to employee. From official "Your Guide to General Mills 2025 Benefits" New Hire Salaried PDF. Scope: salaried new-hire guide — not confirmed for hourly/manufacturing employees.',
   false,
   true, 'Employee may purchase additional insurance: employee, spouse, child(ren), and/or AD&D coverage — specific multiples/caps not disclosed on the fetched page.',
   'https://cache.hacontent.com/ybr/R515/00186_ybr_ybrfndt/downloads/GMI_InteractivePDF_NH_Salaried.pdf', 'high', 'seed'),

  ('Kraft Heinz', 'kraft heinz', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid basic life insurance = 1x base salary. Figure corroborated across multiple secondary sources (PayScale-aggregated employee reports, JobzMall) but no official Kraft Heinz or Aon-administered primary document was fetchable/citable — medium confidence.',
   false,
   true, 'Additional employee-paid life insurance and domestic partner/dependent life insurance available at low cost; MetLife supplemental offered.',
   'https://www.jobzmall.com/kraft-heinz/faqs/what-kind-of-benefits-do-kraft-heinz-employees-receive', 'medium', 'seed')

  -- Colgate-Palmolive: NO ROW SEEDED. No citable Colgate-Palmolive Company source found
  -- with a specific dollar amount or formula. The only specific figure found ("2x basic
  -- annual earnings up to $300,000") was from colgate.edu (Colgate University), an
  -- unrelated educational institution, not Colgate-Palmolive Company — explicitly not used.

  -- Tyson Foods: NO ROW SEEDED. Official tysonfoods.com/careers/benefits page confirms Basic
  -- Life and Basic AD&D are provided automatically at no cost to benefit-eligible team members,
  -- that Basic AD&D equals the Basic Life benefit amount, and that spouse coverage is up to 60%
  -- and dependent children coverage up to 20% of the team member benefit — but the page does NOT
  -- disclose the underlying dollar amount or formula (flat vs. salary multiple) for Basic Life
  -- itself. Voluntary (employee-paid) term life and voluntary AD&D also offered, amount undisclosed.

  -- Archer-Daniels-Midland (ADM): NO ROW SEEDED. adm.com/en-us/culture-and-careers/total-rewards/
  -- and all search results confirm life/disability insurance is offered as a benefit category
  -- but no citable page or PDF disclosed a dollar amount or formula.
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
