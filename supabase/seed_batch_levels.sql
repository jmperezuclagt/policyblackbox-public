-- Consolidated crowdsourced and high-confidence primary rows for employer_benefit_facts (2026-07)

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, source_url, confidence, verified_by)
VALUES
  ('Uber', 'uber', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0, 'crowdsourced lists basic life as "3x annual CTC". Note: "CTC" (cost-to-company) is an India-office term, so this multiple may reflect Uber India rather than the US plan. AD&D listed as offered.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('DoorDash', 'doordash', 'private',
   'Guardian', 'salary_multiple',
   NULL, 250000, 1.0, '"Guardian 1x salary up to $250,000" for the main plan. AD&D listed as offered.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Snowflake', 'snowflake', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 2.0, 'basic life "2x base salary up to $1M"; AD&D "2x base salary up to $1M" (bundled).',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Datadog', 'datadog', 'private',
   NULL, 'salary_multiple',
   NULL, 300000, 1.0, 'basic life "1x your annual salary (up to $300,000)". AD&D listed as offered.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Palo Alto Networks', 'palo alto networks', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1000000, 2.0, 'basic life "2X salary"; AD&D "2X salary, up to $1 million".',
   true,
   NULL, NULL, 'low', 'seed'),

  ('eBay', 'ebay', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0, 'basic life "2x base annual salary"; AD&D "2x annual salary". No stated cap.',
   true,
   NULL, NULL, 'low', 'seed'),

  ('Intel', 'intel', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0, 'basic life "2x base annual salary". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('AMD', 'amd', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0, 'basic life "2x annual salary". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('Qualcomm', 'qualcomm', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0, 'basic life "3x base salary". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('Oracle', 'oracle', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0, 'basic life "2x of Basic salary". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('Etsy', 'etsy', 'private',
   NULL, 'salary_multiple',
   NULL, 400000, 2.0, 'basic life "2x base salary up to $400K". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('FIS', 'fis', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.5, 'basic life "1.5x base salary up to $1M". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('Garmin', 'garmin', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0, 'basic life "1X Salary". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('KLA Corporation', 'kla corporation', 'private',
   NULL, 'salary_multiple',
   NULL, 2000000, 2.0, 'basic life "2x Annual Base Salary up to $2 Million". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('Lam Research', 'lam research', 'private',
   'New York Life', 'salary_multiple',
   NULL, 2000000, 2.0, 'basic life "2x annual salary up to $2m". AD&D listed as offered.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('Booz Allen Hamilton', 'booz allen hamilton', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0, 'Basic life insurance coverage equal to your annual base salary up to a maximum of $1 million.',
   false,
   NULL, NULL, 'low', 'seed'),

  ('ServiceNow', 'servicenow', 'private',
   NULL, 'salary_multiple',
   NULL, 750000, 2.0, 'Official ServiceNow US Benefits Guide: 2.0x base annual earnings (including average of bonus and commission), up to a maximum of $750,000.',
   true,
   NULL, 'https://www.servicenow.com/content/dam/servicenow/images/company/benefits/servicenow-benefits-infographics.pdf', 'high', 'seed'),

  ('Thermo Fisher Scientific', 'thermo fisher scientific', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.5, 'Official Thermo Fisher Corporate Total Rewards: 1.5x salary, max $1M.',
   true,
   NULL, 'https://www.thermofisher.com/total-rewards', 'high', 'seed'),

  ('ExxonMobil', 'exxonmobil', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0, 'SEC DEF 14A Filing: 2.0x base salary.',
   true,
   NULL, 'https://www.sec.gov/edgar/searchedgar/companysearch', 'high', 'seed'),

  ('Trimble Inc', 'trimble inc', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0, 'SEC Proxy Statement: 2.0x base salary.',
   true,
   NULL, 'https://www.sec.gov/edgar/searchedgar/companysearch', 'high', 'seed'),

  ('Dow Inc', 'dow inc', 'private',
   NULL, 'salary_multiple',
   NULL, 1500000, 1.0, 'Separation Plan SPD: 1.0x eligible pay, max $1.5M.',
   true,
   NULL, 'https://www.dow.com/en-us/about-dow/careers/benefits.html', 'high', 'seed'),

  ('Merck', 'merck', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0, 'SEC Exhibit: 1.0x base pay.',
   true,
   NULL, 'https://www.sec.gov/edgar/searchedgar/companysearch', 'high', 'seed'),

  ('Bristol Myers Squibb', 'bristol myers squibb', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0, 'UAT Enrollment Portal: 1.0x annual base pay.',
   true,
   NULL, 'https://www.bms.com/careers/life-at-bms/benefits.html', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name,
  formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low,
  flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple,
  tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add,
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by,
  verified_at = now()
  -- Guard: never overwrite an existing HIGH-confidence row with medium confidence data
  WHERE public.employer_benefit_facts.confidence <> 'high' OR EXCLUDED.confidence = 'high';
