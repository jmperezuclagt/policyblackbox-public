-- Seed batch from crowdsourced scraped benefits (100 companies)
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, source_url, confidence, verified_by)
VALUES
  ('Netflix', 'netflix', 'private', NULL, 'flat', 1500000, 1500000, NULL, 'Life: A taxable $1.5 million USD ', false, NULL, NULL, 'low', 'seed'),

  ('Google', 'google', 'private', NULL, 'salary_multiple', NULL, 2500000, 3.0, 'Life: Basic coverage at 3 times your annual base salary including commissions, to a maximum of $2,500,000. Survivor Income Benefit which provides spouses/partners with 50% of, your income up to 10 years (maximum $12,500 per month) and children up to $1,000 per month. | AD&D: Coverage for personal accidents with a lump sum of up to 3 times your annual salary, to a maximum of $2,500,000.', true, NULL, NULL, 'low', 'seed'),

  ('Amazon', 'amazon', 'private', NULL, 'salary_multiple', NULL, 500000, 2.0, 'Life: 2x base salary up to $500k payment max', false, NULL, NULL, 'low', 'seed'),

  ('Microsoft', 'microsoft', 'private', NULL, 'salary_multiple', NULL, NULL, 3.0, 'Life: 3x an employees annual salary', false, NULL, NULL, 'low', 'seed'),

  ('Ebay', 'ebay', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x base annual salary | AD&D: 2x annual salary', true, NULL, NULL, 'low', 'seed'),

  ('Uber', 'uber', 'private', NULL, 'salary_multiple', NULL, NULL, 3.0, 'Life: 3x annual CTC', false, NULL, NULL, 'low', 'seed'),

  ('Oracle', 'oracle', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x of Basic salary', false, NULL, NULL, 'low', 'seed'),

  ('Intel', 'intel', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: Free, 2x salary | AD&D: Free, 2x salary', true, NULL, NULL, 'low', 'seed'),

  ('Pinterest', 'pinterest', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2x salary up to a maximum of $1,000,000. | AD&D: 2x salary up to a maximum of $1,000,000.', true, NULL, NULL, 'low', 'seed'),

  ('Sony', 'sony', 'private', NULL, 'salary_multiple', NULL, 1500000, 1.0, 'Life: 1x base salary up to $1,500,000 | AD&D: 1x base salary up to $1,500,000', true, NULL, NULL, 'low', 'seed'),

  ('Sap', 'sap', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life:  | AD&D: Your yearly compensation with bonus', true, NULL, NULL, 'low', 'seed'),

  ('Vmware', 'vmware', 'private', NULL, 'salary_multiple', NULL, 2000000, 2.0, 'Life: 2 times base salary with $2,000,000 maximum coverage.', false, NULL, NULL, 'low', 'seed'),

  ('Dropbox', 'dropbox', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2x base salary up to $1M', false, NULL, NULL, 'low', 'seed'),

  ('Tesla', 'tesla', 'private', NULL, 'flat', 1000000, 1000000, NULL, 'Life: Maximum of $1,000,000 | AD&D: Maximum Benefit – $1,000,000', true, NULL, NULL, 'low', 'seed'),

  ('Qualcomm', 'qualcomm', 'private', NULL, 'salary_multiple', NULL, NULL, 3.0, 'Life: 3x base', false, NULL, NULL, 'low', 'seed'),

  ('Ibm', 'ibm', 'private', NULL, 'flat', 500000, 1000000, NULL, 'Life:  One times your annual eligible pay, up to a maximum of $1 million. The IBM GLI plan includes a feature that allows terminally ill employees to have access to twenty-five percent (25%) to eighty percent (80%) of their benefits (up to $500,000).', false, NULL, NULL, 'low', 'seed'),

  ('Twilio', 'twilio', 'private', NULL, 'salary_multiple', NULL, 500000, 2.0, 'Life: 2x annual salary up to $500,000 | AD&D: 2x annual salary up to $500,000', true, NULL, NULL, 'low', 'seed'),

  ('Squarespace', 'squarespace', 'private', NULL, 'salary_multiple', NULL, 700000, 3.0, 'Life: 3x annual salary up to $700,000 | AD&D: 3x annual salary up to $700,000', true, NULL, NULL, 'low', 'seed'),

  ('Toyota Research Institute', 'toyota-research-institute', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: Up to 2X annual salary or $1M | AD&D: Up to 2X annual salary or $1M', true, NULL, NULL, 'low', 'seed'),

  ('Intuit', 'intuit', 'private', NULL, 'salary_multiple', NULL, 50000, 2.0, 'Life: 2 x salary, with a minimum coverage of $50,000.', false, NULL, NULL, 'low', 'seed'),

  ('Activision', 'activision', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2 times your base salary up to $1,000,000. | AD&D: 2 times your base salary up to $1,000,000.', true, NULL, NULL, 'low', 'seed'),

  ('Citadel', 'citadel', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life:  | AD&D: 1.5x total annual earnings up to a maximum amount of $500,000 each for basic life and for AD&D. In addition, spouses or domestic partners are covered for $10,000 and each child for $5,000.', true, NULL, NULL, 'low', 'seed'),

  ('Credit Karma', 'credit-karma', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1x base salary  | AD&D: 1x base salary ', true, NULL, NULL, 'low', 'seed'),

  ('Bloomberg', 'bloomberg', 'private', NULL, 'salary_multiple', NULL, 200000, 2.0, 'Life: 2x base salary up to $200,000 | AD&D: Up to $1,000,000', true, NULL, NULL, 'low', 'seed'),

  ('Atlassian', 'atlassian', 'private', NULL, 'salary_multiple', NULL, NULL, 3.0, 'Life: 3x base salary', false, NULL, NULL, 'low', 'seed'),

  ('Indeed', 'indeed', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2x annual salary up to $1m | AD&D: 2x annual salary up to $1m', true, NULL, NULL, 'low', 'seed'),

  ('Accenture', 'accenture', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life: Basic level of coverage; you can purchase more coverage for yourself and your family.', false, NULL, NULL, 'low', 'seed'),

  ('Snap', 'snap', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: Basic Life insurance 100% company paid is 2x Base Salary. AD&D 100% company paid is 2x Base Salary. Both have max $1M. There are supplemental Life insurance employee can get for Employee, Spouse and Child.', false, NULL, NULL, 'low', 'seed'),

  ('Nutanix', 'nutanix', 'private', NULL, 'salary_multiple', NULL, 1000000, 3.0, 'Life: 3x base salary up to $1M', false, NULL, NULL, 'low', 'seed'),

  ('Spotify', 'spotify', 'private', NULL, 'salary_multiple', NULL, 500000, 3.0, 'Life: 3x Salary up to $500,000 | AD&D: Unum Basic Life 3x Salary', true, NULL, NULL, 'low', 'seed'),

  ('Honeywell', 'honeywell', 'private', NULL, 'salary_multiple', NULL, NULL, 1.5, 'Life: Basic: 1.5 times your annual base pay. You also have the option to purchase additional Group Universal Life (GUL) Insurance through Minnesota Life.', false, NULL, NULL, 'low', 'seed'),

  ('Siemens', 'siemens', 'private', NULL, 'salary_multiple', NULL, 1000000, 1.0, 'Life: 1x salary up to $1,000,000', false, NULL, NULL, 'low', 'seed'),

  ('Goldman Sachs', 'goldman-sachs', 'private', NULL, 'salary_multiple', NULL, 200000, 1.5, 'Life: 1.5x base salary up to $200,000 | AD&D: Up to 10x total compensation', true, NULL, NULL, 'low', 'seed'),

  ('Reddit', 'reddit', 'private', NULL, 'flat', 250000, 250000, NULL, 'Life: Up to the lesser of an employee’s annual salary or $250,000. | AD&D: Up to the lesser of an employee’s annual salary or $250,000.', true, NULL, NULL, 'low', 'seed'),

  ('Electronic Arts', 'electronic-arts', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2x base salary up to $1M | AD&D: 2x base salary up to $1m.', true, NULL, NULL, 'low', 'seed'),

  ('Lendingclub', 'lendingclub', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1x annual salary | AD&D: 1x annual salary', true, NULL, NULL, 'low', 'seed'),

  ('T Mobile', 't-mobile', 'private', NULL, 'salary_multiple', NULL, 1000000, 1.5, 'Life:  1.5x annual salary up to $1m | AD&D:  1.5x annual salary up to $1m', true, NULL, NULL, 'low', 'seed'),

  ('Cruise', 'cruise', 'private', NULL, 'salary_multiple', NULL, 600000, 2.0, 'Life: 2x salary to a maximum of $600,000 | AD&D:  2x salary to a maximum of $600,000', true, NULL, NULL, 'low', 'seed'),

  ('Booz Allen Hamilton', 'booz-allen-hamilton', 'private', NULL, 'flat', 1000000, 1000000, NULL, 'Life: Basic life insurance coverage equal to your annual base salary up to a maximum of $1 million; you may purchase additional coverage. | AD&D: 2 x annual base salary up to $750,000; you may purchase additional coverage.', true, NULL, NULL, 'low', 'seed'),

  ('Zillow', 'zillow', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x base salary', false, NULL, NULL, 'low', 'seed'),

  ('Danaher', 'danaher', 'private', NULL, 'salary_multiple', NULL, NULL, 1.5, 'Life: 1.5 x base salary, up to 2M', false, NULL, NULL, 'low', 'seed'),

  ('Blizzard Entertainment', 'blizzard-entertainment', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: Basic Life Insurance at 2x your annual salary up to a maximum of $1,000,000 plus you may buy supplemental Term Life Insurance on an after-tax basis up to 5X your annual salary st a maximum of $1,000,000', false, NULL, NULL, 'low', 'seed'),

  ('Marqeta', 'marqeta', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life:  | AD&D: 2x of Salary Company Sponsored', true, NULL, NULL, 'low', 'seed'),

  ('Usaa', 'usaa', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2X base salary', false, NULL, NULL, 'low', 'seed'),

  ('Flipkart', 'flipkart', 'private', NULL, 'salary_multiple', NULL, NULL, 5.0, 'Life: 5 times of Annual CTC', false, NULL, NULL, 'low', 'seed'),

  ('Coupa Software', 'coupa-software', 'private', NULL, 'salary_multiple', NULL, NULL, 5.0, 'Life: Upto 5x', false, NULL, NULL, 'low', 'seed'),

  ('Bank Of America Merrill Lynch', 'bank-of-america-merrill-lynch', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1 x salary', false, NULL, NULL, 'low', 'seed'),

  ('Comcast', 'comcast', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life: Fully paid for by Comcast', false, NULL, NULL, 'low', 'seed'),

  ('Target', 'target', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life:  | AD&D: $50,000', true, NULL, NULL, 'low', 'seed'),

  ('Adp', 'adp', 'private', NULL, 'salary_multiple', NULL, 1000000, 1.5, 'Life: 1.5X base salary up to $1 million of coverage | AD&D: 1.5X base salary up to $1 million of coverage', true, NULL, NULL, 'low', 'seed'),

  ('Foursquare', 'foursquare', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1 yrs salary', false, NULL, NULL, 'low', 'seed'),

  ('Palo Alto Networks', 'palo-alto-networks', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2X salary | AD&D: 2X salary, up to $1 million', true, NULL, NULL, 'low', 'seed'),

  ('Viasat', 'viasat', 'private', NULL, 'salary_multiple', NULL, 750000, 3.0, 'Life: 3x annual salary up to $750,000 | AD&D: 3x annual salary up to $750,000', true, NULL, NULL, 'low', 'seed'),

  ('Rubrik', 'rubrik', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2x annual earnings, up to a maximum of $1,000,000. | AD&D: 2x annual earnings, up to a maximum of $1,000,000.', true, NULL, NULL, 'low', 'seed'),

  ('Arista Networks', 'arista-networks', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x Salary', false, NULL, NULL, 'low', 'seed'),

  ('Zoom', 'zoom', 'private', NULL, 'flat', 200000, 200000, NULL, 'Life: Up to $200,000 | AD&D: Up to $200,000', true, NULL, NULL, 'low', 'seed'),

  ('Etsy', 'etsy', 'private', NULL, 'salary_multiple', NULL, 400000, 2.0, 'Life: 2x base salary up to $400K | AD&D: 2x base salary up to $400K', true, NULL, NULL, 'low', 'seed'),

  ('Pluralsight', 'pluralsight', 'private', NULL, 'salary_multiple', NULL, 50000, 2.0, 'Life: A $50,000 term / 2x salary life insurance policy for full-time employees.', false, NULL, NULL, 'low', 'seed'),

  ('Stripe', 'stripe', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2 x base annual earnings to a maximum of $1,000,000. Plus option for voluntary life insurance.', false, NULL, NULL, 'low', 'seed'),

  ('Nokia', 'nokia', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2 x Base salary | AD&D: 2 x Base salary', true, NULL, NULL, 'low', 'seed'),

  ('T Rowe Price', 't-rowe-price', 'private', NULL, 'salary_multiple', NULL, 1500000, 3.0, 'Life: 3x base salary up to $1,500,000 | AD&D: 3x base salary up to $1,500,000', true, NULL, NULL, 'low', 'seed'),

  ('Citi', 'citi', 'private', NULL, 'flat', 200000, 200000, NULL, 'Life: up to $200,000 | AD&D: up to $200,000', true, NULL, NULL, 'low', 'seed'),

  ('Coinbase', 'coinbase', 'private', NULL, 'salary_multiple', NULL, 500000, 2.0, 'Life: Guardian: 2 x salary up to $500,000; Anthem Blue Cross: flat up to $25,000', false, NULL, NULL, 'low', 'seed'),

  ('Sandia National Labs', 'sandia-national-labs', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life: Previous 12 months total compensation.', false, NULL, NULL, 'low', 'seed'),

  ('Ancestry', 'ancestry', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life: https://www.ancestrybenefits.com/financial/life-and-accident-insurance | AD&D: https://www.ancestrybenefits.com/financial/life-and-accident-insurance', true, NULL, NULL, 'low', 'seed'),

  ('Tanium', 'tanium', 'private', NULL, 'salary_multiple', NULL, 500000, 2.0, 'Life: Cigna - 2x annual salary up to a maximum of $500,000 | AD&D: Cigna - 2x annual salary up to a maximum of $500,000', true, NULL, NULL, 'low', 'seed'),

  ('Epam Systems', 'epam-systems', 'private', NULL, 'salary_multiple', NULL, 500000, 1.0, 'Life: EPAM Systems provides all benefit eligible employees with 1x annual salary (a minimum of $100,000) up to a $500,000 maximum of Basic Term Life and Accidental Death and Dismemberment (AD&D) coverage. These benefits are provided to you at no cost and enrollment is automatic.', false, NULL, NULL, 'low', 'seed'),

  ('Datadog', 'datadog', 'private', NULL, 'salary_multiple', NULL, 300000, 1.0, 'Life: 1x your annual salary (up to $300,000)', false, NULL, NULL, 'low', 'seed'),

  ('The New York Times Company', 'the-new-york-times-company', 'private', NULL, 'salary_multiple', NULL, 1000000, 1.0, 'Life: 1x annual salary with a maximum of $1 million | AD&D: up to 5 times of annual salary', true, NULL, NULL, 'low', 'seed'),

  ('Disney', 'disney', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x base pay | AD&D: 2x base pay', true, NULL, NULL, 'low', 'seed'),

  ('Affirm', 'affirm', 'private', NULL, 'salary_multiple', NULL, 650000, 2.0, 'Life: 2x annual salary up to $650,000 | AD&D: 2x annual salary up to $650,000', true, NULL, NULL, 'low', 'seed'),

  ('Cloudflare', 'cloudflare', 'private', NULL, 'salary_multiple', NULL, 250000, 1.0, 'Life: 1x salary up to $250,000 | AD&D: 1x salary up to $250,000', true, NULL, NULL, 'low', 'seed'),

  ('Chewy', 'chewy', 'private', NULL, 'salary_multiple', NULL, 200000, 1.0, 'Life: 1x base salary up to $200K | AD&D: 1x base salary up to $200K', true, NULL, NULL, 'low', 'seed'),

  ('Cox Automotive', 'cox-automotive', 'private', NULL, 'salary_multiple', NULL, 2000000, 1.0, 'Life: 1X base pay up to $2m', false, NULL, NULL, 'low', 'seed'),

  ('Compass', 'compass', 'private', NULL, 'salary_multiple', NULL, 350000, 1.0, 'Life: 1x base salary up to $350,000', false, NULL, NULL, 'low', 'seed'),

  ('Chan Zuckerberg Initiative', 'chan-zuckerberg-initiative', 'private', NULL, 'salary_multiple', NULL, 500000, 2.0, 'Life: 2x annual salary up to $500,000', false, NULL, NULL, 'low', 'seed'),

  ('Magic Leap', 'magic-leap', 'private', NULL, 'salary_multiple', NULL, 600000, 2.0, 'Life: 2x annual salary up to $600,000 | AD&D: 2x annual salary up to $600,000', true, NULL, NULL, 'low', 'seed'),

  ('Nextdoor', 'nextdoor', 'private', NULL, 'salary_multiple', NULL, 600000, 2.0, 'Life: 2x salary up to $600,000 | AD&D: 2x salary up to $600,000', true, NULL, NULL, 'low', 'seed'),

  ('Factset', 'factset', 'private', NULL, 'flat', 700000, 700000, NULL, 'Life: 200% of basic earnings, to a maximum of $700,000. | AD&D: 200% of basic earnings, to a maximum of $700,000.', true, NULL, NULL, 'low', 'seed'),

  ('Keysight', 'keysight', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1x annual base salary | AD&D: $50,000', true, NULL, NULL, 'low', 'seed'),

  ('Synopsys', 'synopsys', 'private', NULL, 'flat', 1000000, 1000000, NULL, 'Life: Two times your annual earnings, up to $1,000,000. | AD&D: $50,000', true, NULL, NULL, 'low', 'seed'),

  ('Mathworks', 'mathworks', 'private', NULL, 'flat', 150000, 150000, NULL, 'Life: Annual salary with a maximum of $150,000.', false, NULL, NULL, 'low', 'seed'),

  ('Avalara', 'avalara', 'private', NULL, 'salary_multiple', NULL, 500000, 1.0, 'Life: 1x annual salary up to $500,000 | AD&D: 1x annual salary up to $500,000', true, NULL, NULL, 'low', 'seed'),

  ('American Airlines', 'american-airlines', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1x yearly pay for free, 2x/3x yearly pay for couple of dollars', false, NULL, NULL, 'low', 'seed'),

  ('Trinet', 'trinet', 'private', NULL, 'flat', 100000, 100000, NULL, 'Life: $100,000 | AD&D: $100,000', true, NULL, NULL, 'low', 'seed'),

  ('Doordash', 'doordash', 'private', NULL, 'salary_multiple', NULL, 250000, 1.0, 'Life: Guardian 1x salary up to $250,000, Anthem Blue Cross flat $25,000.', false, NULL, NULL, 'low', 'seed'),

  ('Amd', 'amd', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x annual salary | AD&D: $50,000', true, NULL, NULL, 'low', 'seed'),

  ('Thumbtack', 'thumbtack', 'private', NULL, 'salary_multiple', NULL, 600000, 2.0, 'Life: 2x annual salary, up to a maximum of $600,000 | AD&D: 2x annual salary, up to a maximum of $600,000', true, NULL, NULL, 'low', 'seed'),

  ('Databricks', 'databricks', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life:  | AD&D: 1.5 times annual earnings to a maximum of $750,000', true, NULL, NULL, 'low', 'seed'),

  ('Instacart', 'instacart', 'private', NULL, 'salary_multiple', NULL, 750000, 2.0, 'Life: Unum, 2 x Salary, up to $750k | AD&D: Unum, 2 x Salary, up to $750k', true, NULL, NULL, 'low', 'seed'),

  ('Marvell', 'marvell', 'private', NULL, 'salary_multiple', NULL, 50000, 5.0, 'Life: 2,5 times your annual salary (taxable of above $50k) OR flat Basic Life Insurance benefit of $50,000. | AD&D: 2,5 times your annual salary.', true, NULL, NULL, 'low', 'seed'),

  ('Massmutual', 'massmutual', 'private', NULL, 'salary_multiple', NULL, 200000, 1.0, 'Life: 1x base pay, up to $200k', false, NULL, NULL, 'low', 'seed'),

  ('Discover', 'discover', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life:  | AD&D: One times your Health and Welfare Eligible Earnings (HWEE) up to $500,000 at no cost.', true, NULL, NULL, 'low', 'seed'),

  ('Kla', 'kla', 'private', NULL, 'salary_multiple', NULL, 2000000, 2.0, 'Life: 2x Annual Base Salary up to $2 Million | AD&D: 2x Annual Base Salary up to $2 Million', true, NULL, NULL, 'low', 'seed'),

  ('Snowflake', 'snowflake', 'private', NULL, 'salary_multiple', NULL, 1000000, 2.0, 'Life: 2x base salary up to $1M | AD&D: 2x base salary up to $1M', true, NULL, NULL, 'low', 'seed'),

  ('Ncr', 'ncr', 'private', NULL, 'salary_multiple', NULL, 1200000, 1.0, 'Life: 1x annual base salary or $50,000, up to $1,200,000. | AD&D: 1x annual base salary or $50,000, up to $1,200,000.', true, NULL, NULL, 'low', 'seed'),

  ('Elastic', 'elastic', 'private', NULL, 'salary_multiple', NULL, 500000, 2.0, 'Life: 2x base salary up to $500,000 | AD&D: 2x base salary up to $500,000', true, NULL, NULL, 'low', 'seed'),

  ('Ericsson', 'ericsson', 'private', NULL, 'salary_multiple', NULL, NULL, 2.0, 'Life: 2x Base Salary', false, NULL, NULL, 'low', 'seed'),

  ('Smartsheet', 'smartsheet', 'private', NULL, 'salary_multiple', NULL, NULL, 1.0, 'Life: 1x annual salary | AD&D: 1x annual salary', true, NULL, NULL, 'low', 'seed'),

  ('Betterment', 'betterment', 'private', NULL, 'flat', NULL, NULL, NULL, 'Life: Cigna', false, NULL, NULL, 'low', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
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
  WHERE public.employer_benefit_facts.confidence <> 'high' OR EXCLUDED.confidence = 'high';
