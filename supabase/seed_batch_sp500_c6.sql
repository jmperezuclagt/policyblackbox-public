-- Batch: sp500_c6 (private-sector materials / chemicals / building products)
-- Primary-sourced Basic Life / AD&D amounts only. Skips are expected & correct.
-- Landed: Ecolab, Eastman Chemical, Martin Marietta Materials, Mohawk Industries,
--         LyondellBasell Industries, The Mosaic Company.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Ecolab', 'ecolab', 'private',
   NULL, 'salary_multiple',
   NULL, 2000000, 1.0,
   'Company-paid Basic Life. Hired on/after Jan 1, 2019: 1x annual pay (rounded up to next $1,000), $2M max. Hired before Jan 1, 2019: 2x annual pay, $2M max. Imputed income on coverage over $50,000. Optional employee life also available. Source: Ecolab 2023 Benefits Guide (official).',
   false,
   true, NULL, NULL, 'Optional/supplemental employee life coverage available.',
   NULL, NULL,
   'https://www.ecolab.com/-/media/Ecolab/Ecolab-Home/Documents/DocumentLibrary/New-Hires/2023-Benefits-Guide-pdf.pdf', 'medium', 'seed'),

  ('Eastman Chemical Company', 'eastman chemical company', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid Basic Life at no cost: 1x Insurance Annual Salary Rate (IASR), rounded to nearest $100. Company-paid OAD (accidental death) = 2x IASR. Optional life 1-7x IASR; election max lesser of $3,000,000 combined (basic + optional) or 8x IASR. Source: Eastman official benefits site.',
   true,
   true, 7, 3000000, 'Optional life 1-7x IASR; combined (basic+optional) max lesser of $3M or 8x IASR.',
   NULL, NULL,
   'https://myeastmanbenefits.com/life-insurance', 'medium', 'seed'),

  ('Martin Marietta Materials', 'martin marietta materials', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.5,
   'Company-paid life insurance for all U.S. salaried employees: up to 1.5x base salary at no cost. Company also pays an additional amount equal to one year of base salary upon death of an active salaried employee. Employees may elect supplemental coverage at group rates. Source: Martin Marietta 2024 Proxy Statement, p.85.',
   false,
   true, NULL, NULL, 'Supplemental life available at group rates via open enrollment.',
   NULL, NULL,
   'https://mcdn.martinmarietta.com/Investors/Proxy/2024/files/basic-html/page85.html', 'high', 'seed'),

  ('Mohawk Industries', 'mohawk industries', 'private',
   'MetLife', 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid Basic Term Life: 1x basic annual earnings, at no cost. Basic AD&D equal to Basic Life amount, at no cost. Plus $5,000 burial benefit assistance. Effective first of month after 60 days at 30+ hrs/week. Supplemental: hourly up to lesser of 5x salary or $250,000; sales/salaried/non-exempt admin up to lesser of 5x salary or $500,000. Source: My Mohawk Benefits (official).',
   true,
   true, 5, 500000, 'Supplemental term life: hourly max lesser of 5x salary or $250,000; salaried/sales max lesser of 5x salary or $500,000. Spouse and child coverage available.',
   true, true,
   'https://mymohawkbenefits.com/index.php/life-retirement-2024/life-insurance', 'high', 'seed'),

  ('LyondellBasell Industries', 'lyondellbasell industries', 'private',
   NULL, 'salary_multiple',
   NULL, 2500000, 1.5,
   'Company-paid Basic Life & AD&D: 1.5x base pay, up to $2.5 million (AD&D bundled at same amount). Benefits may vary for employees under a collective bargaining agreement. Source: LyondellBasell official careers/benefits page.',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.lyondellbasell.com/en/careers/benefits/', 'high', 'seed'),

  ('The Mosaic Company', 'the mosaic company', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'Company-paid, automatic Basic Life: 1x annual base salary / annualized wages, max lesser of 1x or $1,000,000. Company-paid Employee AD&D same as life but max $200,000. Supplemental life for self and family available via payroll deduction. Source: Mosaic official benefits site (Life & Accident Insurance).',
   true,
   true, NULL, NULL, 'Supplemental life for employee and family available via payroll deduction.',
   true, true,
   'https://benefits.mosaicco.com/Financial/Life-Accident-Insurance', 'medium', 'seed')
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
