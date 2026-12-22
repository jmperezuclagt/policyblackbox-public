-- Batch: S&P 500 cohort C1 (private) — semiconductor & software/SaaS/security
-- Researched 2026-07-15. Primary sources only (employer-owned benefit sites/PDFs).
-- Raw fetched/quoted content saved to supabase/employer_benefit_research/<slug>/source.md.
--
-- LANDED (10): ON Semiconductor, NXP Semiconductors, Lam Research, Marvell
--   Technology, Synopsys, Autodesk, Intuit, ServiceNow, Palo Alto Networks, Workday.
--
-- SKIPPED (12) — no employer-owned page stated an exact dollar amount/formula:
--   Berkshire Hathaway (holding co; benefits set per operating subsidiary, no unified figure),
--   Applied Materials (only a non-US India Total Rewards PDF disclosed 2x; no US figure found),
--   KLA Corporation (no amount on any official page),
--   Analog Devices (official guide says "at no cost" but discloses no amount),
--   Broadcom (no official amount found),
--   Cadence Design Systems (only vague secondary "~2 years salary"; no official figure),
--   Fortinet, CrowdStrike, Zscaler, Snowflake, Datadog (life confirmed company-paid but
--     no official page discloses the amount/multiple).
--
-- high  = employer's own page/PDF fetched directly and states the figure.
-- medium = direct fetch was CDN-blocked/SPA; figure taken from a search-engine-indexed
--          quote of that SAME official page/PDF.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('ON Semiconductor', 'on semiconductor', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'onsemi purchases term life insurance equal to 2x annual base salary for U.S. employees, employer-paid; AD&D bundled. No stated cap in the USA benefits summary.',
   true,
   true, 5.0, 500000, 'Supplemental life (employee-paid): 1x-5x annual base salary, up to $500,000.',
   NULL, NULL,
   'https://www.onsemi.com/site/pdf/Benefits_Summary_USA.pdf', 'medium', 'seed'),

  ('NXP Semiconductors', 'nxp semiconductors', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.0,
   'Basic Life and AD&D: 2x eligible compensation up to $1,000,000 maximum, at no cost. Alternative election: flat $50,000 basic coverage (avoids imputed income). Employer pays full cost.',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.nxp.com/docs/en/brochure/SUMMARYPLANDESCRIPTION.pdf', 'medium', 'seed'),

  ('Lam Research', 'lam research', 'private',
   'New York Life', 'salary_multiple',
   NULL, 2000000, 2.0,
   'Company-paid Basic Life and AD&D: 2x annual salary, up to $2,000,000. Employee may elect a $50,000 cap to avoid imputed income on coverage over $50,000.',
   true,
   true, 6.0, 2000000, 'Supplemental employee life: 1x-6x salary (new hires up to 3x without EOI), combined cap $2,000,000. Spouse: $5,000 increments up to lesser of $500,000 or 100% of employee coverage. Child: up to $30,000 to age 26.',
   true, true,
   'https://www.lambenefits.com/financial/life-and-add-insurance', 'high', 'seed'),

  ('Marvell Technology', 'marvell technology', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.5,
   'Company-paid Basic Life and AD&D: 2.5x annual salary (rounded up to next $1,000) or $1,000,000, whichever is less. Alternative election: flat $50,000 (not taxable).',
   true,
   true, 5.0, 1000000, 'Supplemental employee life: $10,000 increments up to lesser of 5x salary or $1,000,000 (Guarantee Issue $500,000). Spouse: $5,000 increments up to $250,000 (GI $30,000). Child: flat $10,000.',
   true, true,
   'https://www.marvellbenefits.com/us/financial/life-and-ad-d-insurance.html', 'high', 'seed'),

  ('Synopsys', 'synopsys', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.0,
   'Company-paid Basic Life: 2x annual earnings up to $1,000,000 (or elect $50,000 basic option). Company-paid Basic AD&D is a flat $50,000 (differs from Basic Life). Source: Synopsys 2025 US Benefits Guide.',
   true,
   true, 8.0, 1500000, 'Supplemental employee life: $10,000 increments up to $1,500,000 (not to exceed 8x earnings). Supplemental AD&D up to $950,000. Spouse life up to $250,000. Child life $1,000-$20,000.',
   true, true,
   'https://benefits.synopsys.com/sites/synopsys/files/documents/Synopsys%202025%20Benefits%20Guide.pdf', 'high', 'seed'),

  ('Autodesk', 'autodesk', 'private',
   'Lincoln Financial Group', 'salary_multiple',
   50000, NULL, 1.0,
   'Company-paid Basic Life and AD&D: 1x annual salary, minimum $50,000, no cost to employee; combined basic+supplemental cap $2,000,000. $10,000 child AD&D provided at no cost.',
   true,
   true, 7.0, 2000000, 'Supplemental employee life: up to 7x salary, max $2,000,000 (EOI over 5x). Spouse/partner: $10,000-$350,000. Child life: $10,000 or $20,000.',
   true, true,
   'https://benefits.autodesk.com/financial/life-and-add-insurance', 'high', 'seed'),

  ('Intuit', 'intuit', 'private',
   NULL, 'salary_multiple',
   50000, NULL, 2.0,
   'Company-paid basic life insurance: 2x base earnings, minimum $50,000. AD&D provided. Employer-paid.',
   true,
   true, 8.0, 4000000, 'Optional employee life up to 8x annual earnings, max $4,000,000 combined with basic. Spouse and child coverage available.',
   true, true,
   'https://www.intuitbenefits.com/financial-well-being/life-and-accident-insurance', 'medium', 'seed'),

  ('ServiceNow', 'servicenow', 'private',
   NULL, 'salary_multiple',
   NULL, 750000, 2.0,
   'Company-paid basic life insurance: 2x base annual earnings (including average of bonus and commission), up to $750,000. AD&D bundled.',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.servicenow.com/content/dam/servicenow/images/company/benefits/servicenow-benefits-infographics.pdf', 'medium', 'seed'),

  ('Palo Alto Networks', 'palo alto networks', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1000000, 2.0,
   'Company-paid Basic Life and AD&D through MetLife: 2x target annual earnings up to $1,000,000, at no cost. Coverage over $50,000 is imputed income.',
   true,
   true, NULL, NULL, 'Voluntary Life available for employee, spouse and children through MetLife (employee-paid, post-tax).',
   true, true,
   'https://benefits.paloaltonetworks.com/', 'medium', 'seed'),

  ('Workday', 'workday', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.0,
   'Company-paid Basic Life and AD&D: 2x annual salary, up to $1,000,000, provided automatically at no cost to the employee.',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://workdaybenefits.com/us/financial/income-protection/life-and-add-insurance', 'medium', 'seed')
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
