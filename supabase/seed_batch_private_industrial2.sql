-- Batch: private auto/pharma/tech (Ford, General Motors, Johnson & Johnson, Pfizer, IBM)
-- Hand-verified from primary sources fetched in this session (2026-07-15).
-- Johnson & Johnson: NO row written — no dollar amount or formula for J&J's basic life benefit
-- was found in any citable source (careers.jnj.com benefits page covers categories only, no
-- amounts; Glassdoor/Indeed/LinkedIn/Comparably excluded per instructions). Not fabricated.
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Ford Motor Company', 'ford motor company', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0,
   'Company-paid Basic Life Insurance AND AD&D are each 3x base annual pay automatically, no employee cost. Basic life coverage over $50,000 is subject to IRS imputed income. Optional (employee-paid) supplemental life available up to an additional 7x base annual pay. Dependent life: up to $200,000 spouse/domestic partner, $40,000 child. Source is Ford''s executive (LL4) new-hire summary; general policy language suggests this applies broadly to salaried employees, not confirmed for hourly/UAW-represented Ford manufacturing workers.',
   true,
   true, 'Optional employee-paid life up to additional 7x base annual pay; supplemental employee-paid AD&D up to 10x base annual pay or $1,000,000, whichever is less.',
   'https://corporate.ford.com/content/dam/corporate/us/en-us/documents/careers/2026-New-Hire-Benefit-Summary-LL4.pdf', 'medium', 'seed'),

  ('General Motors', 'general motors', 'private',
   NULL, 'tiered_by_classification',
   32500, 90000, NULL,
   'UAW-represented HOURLY employees only (2019 UAW-GM National Agreement, Exhibit B) -- Basic Life is a flat-dollar schedule by base hourly rate, from $32,500 (under $14.30/hr) to $90,000 (at/above $38.80/hr), employer-paid at no cost while active. Extra Accident Insurance (AD&D) equals the same dollar amount as Basic Life at each tier (so combined Basic Life + Extra Accident ranges $48,750-$135,000); 3x Extra Accident payable for occupation-related accidental death. "In-Progression" employees (hired on/after Oct 16, 2007) instead get a flat $45,000 Basic Life + $22,500 Extra Accident regardless of hourly rate. No public source found for GM salaried/white-collar employee basic life terms -- this row covers hourly/UAW population only.',
   true,
   true, 'Optional (employee-paid) Life Insurance schedules from $10,000 up to $450,000 (effective March 2020). Dependent Life (employee-paid) Schedule I ($5,000 spouse/$2,000 child) up to Schedule XV ($150,000 spouse/$50,000 child). Separate voluntary Personal Accident Insurance up to $500,000.',
   'https://uaw.org/wp-content/uploads/2023/11/2019-Life-and-Disability-Benefit-Program-Exhibit-B.pdf', 'medium', 'seed'),

  ('Pfizer', 'pfizer', 'private',
   'Prudential', 'salary_multiple',
   NULL, 2000000, 1.0,
   'Basic Life Insurance = 1x annual pay (base pay + bonuses/premium pay/shift differential/overtime), capped at $2 million, paid fully by Pfizer at no cost to employee. Coverage over $50,000 is subject to IRS imputed income; employee may elect to cap Basic Life at a flat $50,000 during new-hire enrollment or Annual Enrollment to avoid this. Business Travel Accident (BTA) insurance separately provides employer-paid coverage up to 6x annual pay, capped at $2.5 million, for business-travel deaths/injuries.',
   true,
   true, 'Supplemental (employee-paid) Life Insurance from 1x to 8x annual pay, capped at $4 million. AD&D (employee-paid, separate from life) from 1x to 8x annual pay, capped at $2 million. Dependent life available for spouse/domestic partner (up to lesser of $250,000 or employee basic life, if 1x pay option chosen) and child (up to $20,000).',
   'https://mypfizerbenefits.com/documents/2021%20Life%20and%20Disability.pdf', 'high', 'seed'),

  ('IBM', 'ibm', 'private',
   'Prudential', 'salary_multiple',
   30000, 3000000, NULL,
   'IMPORTANT: IBM''s Group Universal Life (GUL) plan is 100% EMPLOYEE-PAID -- no employer-funded free "basic life" amount was found in this source. Employees may enroll for a face amount in 0.25x increments of annual base salary, from a minimum of $30,000 up to a maximum of 8x base salary or $3,000,000, whichever is less, entirely at their own cost. Guaranteed-issue (no medical evidence required) if enrolled within 90 days of hire: lesser of 2x base annual salary or $750,000. Source document is a 2015-copyright Prudential summary; could not confirm whether IBM has since added or separately offers an employer-paid basic life benefit.',
   false,
   true, 'Optional AD&D (100% employee-paid) matches whatever GUL face amount is elected, with seat belt/air bag benefits (+10%, up to $10,000 each). Spouse GUL: $30,000-$200,000 in $10,000 increments, guaranteed issue up to $50,000. Child Term Life: flat $10,000, employee-paid.',
   'https://gi.prudential.com/groupinsurance/tools/enrollment/2016_Final_PS_IBM_16000.pdf', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name,
  formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low,
  flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple,
  tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add,
  supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes,
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by,
  verified_at = now();
