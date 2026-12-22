-- Employer benefit facts — batch sp500_c9 (private / gov contractors)
-- Landed: Leidos (high), SAIC (medium), Booz Allen Hamilton (medium)
-- Skipped: CACI International, DXC Technology, TransUnion (no primary-source dollar figures)

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Leidos Holdings', 'leidos holdings', 'private',
   'Prudential', 'salary_multiple',
   50000, 1000000, 1.0,
   'Company-paid Basic Term Life = greater of $50,000 or 1x annual compensation (excl. bonus/OT), rounded up to next $1,000, max $1,000,000. Carrier: Prudential. Basic AD&D = 1x annual compensation up to $250,000, carrier New York Life Group Benefit Solutions; Leidos pays full cost. Dependent life $2,000 each.',
   true, true, 10, 1000000, 'Supplemental AD&D available in increments of 1x-10x annual base salary up to $1,000,000.',
   NULL, true,
   'https://benefits.leidos.com/life-add/basic', 'high', 'seed'),

  ('Science Applications International Corporation (SAIC)', 'science applications international corporation saic', 'private',
   'Aetna', 'salary_multiple',
   NULL, 1000000, 1.5,
   'Company-paid Basic Life = 1.5x base annual pay up to $1,000,000 (no EOI). Basic AD&D = 1.5x base annual pay up to $1,000,000. Carrier: Aetna. Benefit reductions begin at age 70. Source: official saic.com benefit PDFs (Basic Life and AD&D 101).',
   true, true, 10, 1000000, 'Optional Life and Optional AD&D available (1x-10x base annual pay, up to $1,000,000).',
   NULL, NULL,
   'https://www.saic.com/sites/default/files/2019-01/basic-life-and-add-101.pdf', 'medium', 'seed'),

  ('Booz Allen Hamilton', 'booz allen hamilton', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Company-paid Group Term Life = 1x annual base salary (boozallen.com Total Rewards Slick Sheet). Employees may purchase additional coverage. Cap not confirmed from primary text; basic employer-paid AD&D not confirmed.',
   false, true, NULL, NULL, 'Employees may purchase additional (supplemental) life coverage.',
   NULL, NULL,
   'https://www.boozallen.com/content/dam/home/docs/emp/total-rewards-slick-sheet.pdf', 'medium', 'seed')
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
