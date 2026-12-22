-- seed_batch_sp500_c2.sql
-- Employer basic life / AD&D facts — S&P 500 batch C2 (private sector).
-- Primary sources only. Raw audit trail in supabase/employer_benefit_research/<slug>/source.md
-- Rows landed: 5 (eBay, News Corp, Fidelity National Information Services, S&P Global, Fox Corporation).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('eBay', 'ebay', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'All employees covered for 2x annual salary for basic life insurance and AD&D (company-paid, no stated cap). Optional life/AD&D available for employee and family.',
   true, true, NULL, NULL, 'Optional employee/family life and AD&D programs offered.',
   true, true,
   'https://sjobs.brassring.com/img/images_13746_195/html/benefits7.html', 'high', 'seed'),

  ('News Corp', 'news corp', 'private',
   NULL, 'salary_multiple',
   NULL, 1500000, 1.0,
   'Basic Life = 1x eligible pay (base + bonus), max $1.5M; Basic AD&D = 1x eligible pay, max $1.5M. Supplemental life 1x-5x eligible pay ($3M combined max); spouse $10k increments to $100k; child $10k. Basic life over $50k is imputed taxable income.',
   true, true, 5.0, NULL, 'Supplemental life 1x-5x eligible pay, $3M combined max; supplemental AD&D 1x-10x up to $1M.',
   true, true,
   'https://mynewscorpbenefits.com/news-corp/basic-and-supplemental-life-insurances/', 'high', 'seed'),

  ('Fidelity National Information Services', 'fidelity national information services', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1000000, 1.5,
   'Basic employee life = 1.5x benefits salary, up to $1M; Basic employee AD&D = 1.5x benefits salary, up to $1M (MetLife). Basic dependent life $5,000 spouse / $2,000 per child. Supplemental employee life 1x-10x up to $1.5M; supplemental spouse to $250k; supplemental child $5k/$10k. Benefits salary = base salary (+ averaged commissions).',
   true, true, 10.0, 1500000, 'Supplemental employee life 1x-10x benefits salary up to $1.5M; supplemental spouse to $250k; supplemental child $5k or $10k.',
   true, true,
   'https://cdn.phenompeople.com/CareerConnectResources/FIGLUS/documents/2023BenefitsSummary_Final-1670596318084.pdf', 'high', 'seed'),

  ('S&P Global', 'sp global', 'private',
   NULL, 'salary_multiple',
   NULL, 100000, 1.0,
   'Company-paid basic life = 1x annual salary up to $100,000 max, at no cost. AD&D is a separate program (not bundled). Supplemental life 1x-8x annual earnings, rounded to next $500, up to $2.5M. Direct PDF fetch 403; figure from indexed quote of official S&P Global benefits guide.',
   false, true, 8.0, 2500000, 'Supplemental life 1x-8x annual earnings up to $2,500,000. Separate voluntary Employee AD&D program.',
   NULL, NULL,
   'https://www.spglobal.com/content/dam/spglobal/corporate/en/documents/organization/careers/SPGl-US-2019-Benefits-at-a-Glance.pdf', 'medium', 'seed'),

  ('Fox Corporation', 'fox corporation', 'private',
   NULL, 'salary_multiple',
   NULL, 2000000, 2.0,
   'Basic Life Insurance is company-paid and equal to 2x annual base salary up to a maximum benefit of $2M. AD&D (Personal Accident Insurance/PAI) offered as an elective coverage option (not auto-bundled). Voluntary Benefits include additional life insurance.',
   false, true, NULL, NULL, 'Voluntary Benefits allow purchase of additional life insurance; AD&D/PAI available as elective coverage.',
   NULL, NULL,
   'https://www.foxcareers.com/Content/docs/2026_Benefits_Summary.pdf', 'high', 'seed')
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
