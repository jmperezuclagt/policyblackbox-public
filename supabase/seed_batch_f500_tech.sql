-- F500 tech/software batch — hand-verified basic life/AD&D benefit rows.
-- Scope for this batch: Intel, Cisco Systems, Oracle, Salesforce, Dell Technologies,
-- HP Inc., Hewlett Packard Enterprise, Nvidia, Texas Instruments, Adobe, PayPal, Qualcomm.
-- Fetched/searched 2026-07. Full source notes: supabase/employer_benefit_research/<company_slug>/source.md
-- and supabase/employer_benefit_sources.md ("## Batch: F500 tech/software").
--
-- NOT written (no citable dollar amount/formula found from a source we could fetch or
-- reliably verify against the company's own domain — Glassdoor/Indeed/LinkedIn/Comparably
-- excluded per instructions, and generic search snippets without a verifiable official
-- quote were not enough):
--   Intel            — no specific formula found; only generic "great life insurance" reviews.
--   Oracle           — no specific formula found on oracle.com; only PeopleSoft product docs
--                       (software feature docs, not Oracle-the-employer's actual plan) and
--                       unverified secondary chatter.
--   HP Inc.          — no specific formula found.
--   Hewlett Packard Enterprise — no specific formula found (search surfaced Hewlett
--                       Foundation, a different organization, by mistake).
--   Texas Instruments — no specific formula found; only vague "up to 1 year's salary,
--                       company pays 50% of premium" claims from a non-primary aggregator,
--                       not corroborated by TI's own site.
--   Qualcomm          — no specific basic-life formula found for regular employees; only
--                       named-executive-officer supplemental amounts ($1M CEO/Chair,
--                       $750K other NEOs) from a DEF 14A proxy, which is a different benefit.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Nvidia', 'nvidia', 'private',
   NULL, 'salary_multiple',
   NULL, 2500000, 2.5,
   'Basic Life = 2.5x annual total target compensation, capped at $2.5 million (employee may instead elect flat $50,000 to avoid imputed income). Fully employer-paid. Spouse/domestic-partner basic life $25,000 (or $2,000 no-imputed-income option); child basic life $5,000 (or $2,000). Coverage reduces at age 70.',
   true,
   true, 'Supplemental (employee-paid): employee life 1-8x compensation up to $1,000,000; spouse $10,000 increments up to $500,000; children $2,500 increments up to $30,000.',
   'https://www.nvidia.com/en-us/benefits/money/life-and-add-insurance/', 'high', 'seed'),

  ('NVIDIA', 'nvidia corporation', 'private',
   NULL, 'salary_multiple',
   NULL, 2500000, 2.5,
   'Alias of Nvidia — see that row for full detail.',
   true, true, NULL,
   'https://www.nvidia.com/en-us/benefits/money/life-and-add-insurance/', 'high', 'seed'),

  ('Adobe', 'adobe', 'private',
   'Lincoln Financial Group', 'salary_multiple',
   50000, 500000, 3.0,
   'Basic Employee Life = greater of $50,000 or 3x annual salary, capped at $500,000, rounded down to nearest $50,000. No cost to employees scheduled 24+ hrs/week. Coverage exceeding $50,000 creates imputed income. Basic AD&D = 3x salary up to $500,000, no cost.',
   true,
   true, 'Supplemental AD&D: $50,000 increments up to 10x base salary (combined life+AD&D cap $2,000,000). Supplemental life: employee $50,000 increments up to 10x base salary; spouse/DP $25,000 increments up to $250,000; children $12,500 increments up to $50,000. EOI required above certain thresholds.',
   'https://benefits.adobe.com/us/financial/life-insurance', 'high', 'seed'),

  ('Cisco Systems', 'cisco systems', 'private',
   NULL, 'salary_multiple',
   NULL, 1500000, 2.0,
   'Basic Life = 2x annual salary, capped at $1.5 million, at no cost to employee. Supplemental life available at group rates for employee/spouse/dependents during open enrollment (amounts not specified in source). AD&D and carrier not specified in source fetched.',
   false,
   true, 'Supplemental life offered at group rates for employee/spouse/dependents; specific amounts not confirmed.',
   'https://www.truewealthfp.com/insights/cisco-compensation-and-benefits-guide', 'medium', 'seed'),

  ('Cisco', 'cisco', 'private',
   NULL, 'salary_multiple',
   NULL, 1500000, 2.0,
   'Alias of Cisco Systems — see that row.',
   false, true, NULL,
   'https://www.truewealthfp.com/insights/cisco-compensation-and-benefits-guide', 'medium', 'seed'),

  ('Salesforce', 'salesforce', 'private',
   NULL, 'salary_multiple',
   NULL, 1500000, 2.0,
   'Basic Life = 2x on-target earnings, capped at $1.5 million, 100% employer-paid. Basic AD&D = equal to Basic Life amount (up to $1.5 million); partial payouts (50%) for single losses of hand/foot/sight. (Sourced via search-engine extraction of Salesforce''s own official benefits page; this agent''s direct WebFetch of that URL was blocked with HTTP 403, so treat as medium confidence pending a direct re-fetch.)',
   true,
   true, 'Supplemental life: increments of $10,000 up to $1,500,000 or 5x on-target earnings, whichever is less. Supplemental AD&D: increments of $10,000 up to $1,500,000 or 10x on-target earnings, whichever is less. Both employee-elected. Carrier: MetLife.',
   'https://www.getsalesforcebenefits.com/en/your-benefits/financial/income-protection-and-group-life-insurance', 'medium', 'seed'),

  ('Salesforce.com', 'salesforcecom', 'private',
   NULL, 'salary_multiple',
   NULL, 1500000, 2.0,
   'Alias of Salesforce — see that row.',
   true, true, NULL,
   'https://www.getsalesforcebenefits.com/en/your-benefits/financial/income-protection-and-group-life-insurance', 'medium', 'seed'),

  ('Dell Technologies', 'dell technologies', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1500000, 2.0,
   'Basic Life = 2x benefit-eligible earnings, capped at $1.5 million, automatic at no employee cost, carrier MetLife. Coverage reduces to 65% at age 70. Basic AD&D = 2x benefit-eligible earnings, capped at $1.5 million, carrier AIG (separate from the life carrier); also reduces to 65% at age 70. Basic life/AD&D not portable after leaving Dell; supplemental life is portable. (Sourced from Dell''s official "Well at Dell Benefits Summary" PDF, referenced consistently across independent search results; this agent''s direct WebFetch produced a garbled/undecodable PDF extraction, so treat as medium confidence pending a cleaner re-fetch.)',
   true,
   NULL, NULL,
   'https://cache.hacontent.com/ybr/R516/05977_ybr_ybrfndt/downloads/bsc23_nat.pdf', 'medium', 'seed'),

  ('Dell', 'dell', 'private',
   'MetLife', 'salary_multiple',
   NULL, 1500000, 2.0,
   'Alias of Dell Technologies — see that row.',
   true, NULL, NULL,
   'https://cache.hacontent.com/ybr/R516/05977_ybr_ybrfndt/downloads/bsc23_nat.pdf', 'medium', 'seed'),

  ('PayPal', 'paypal', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 4.0,
   'Basic Life = up to 4x annual base salary, no cost to employee. All employees working 20+ hrs/week immediately eligible and automatically enrolled. PayPal''s benefits site has a page titled "Life and accident insurance" suggesting AD&D is bundled, but no dollar formula for AD&D was confirmed in sources reached, so has_add is left false pending direct verification. (Sourced via search-engine extraction quoting PayPal''s own official paypalbenefits.com/us domain; this agent''s direct WebFetch of that domain was blocked with HTTP 403, so treat as medium confidence pending a direct re-fetch.)',
   false,
   true, 'Optional: spouse optional life, child optional life, and a Long-Term Care with Life Insurance rider (accelerates 4%/month of selected life benefit).',
   'https://www.paypalbenefits.com/us/financial-security/life-insurance-and-income-protection-plans', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
