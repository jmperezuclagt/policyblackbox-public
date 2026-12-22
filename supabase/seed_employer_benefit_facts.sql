-- Hand-verified seed rows for employer_benefit_facts. Each one fetched from
-- its primary source in this session (2026-07) — not fabricated, not
-- Glassdoor/Indeed/LinkedIn (those block automated fetching outright, and
-- are crowdsourced/unreliable even when reachable — the sustainable path to
-- real coverage is the llm_cache write-back in estimate-benefits, which
-- grows this table from real per-employer research as users hit it).
-- Full source list + fetch dates: supabase/employer_benefit_sources.md
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('California State University', 'california state university', 'university',
   'The Standard Life Insurance Company', 'tiered_by_classification',
   25000, 250000, NULL,
   'Basic term life by employee classification: Executive (M98) $250,000; Management (M80) $100,000; Confidential (C99) $50,000; Faculty (R03) $50,000; Teaching Associates (R11) $50,000 life / $0 AD&D; Academic Professionals (R04) $25,000; Public Safety (R08) $50,000; CSUEU (R02/R05/R07/R09) $50,000; Physicians (R01) $25,000. AD&D matches life amount except Teaching Associates.',
   true, NULL, NULL, NULL, 'Source page covered Basic + AD&D only — supplemental/spouse/child not yet confirmed for CSU.', NULL, NULL,
   'https://www.calstatela.edu/hrm/benefits-add-and-life-insurance', 'high', 'seed'),

  ('CSU', 'csu', 'university',
   'The Standard Life Insurance Company', 'tiered_by_classification',
   25000, 250000, NULL,
   'Same plan as California State University (alias) — see that row for the full classification table.',
   true, NULL, NULL, NULL, NULL, NULL, NULL,
   'https://www.calstatela.edu/hrm/benefits-add-and-life-insurance', 'high', 'seed'),

  ('University of California', 'university of california', 'university',
   'Prudential', 'salary_multiple',
   5000, 50000, 1.0,
   'Full-benefits employees: Basic Life = 1x annual salary, capped at $50,000, no cost to employee. Mid-level/Core-benefits employees: flat $5,000 Core Life instead.',
   true, true, 4.0, 1000000, 'Supplemental Life is EMPLOYEE-ELECTED (never assume enrolled) — 4 coverage levels from $20,000 up to 4x annual salary, capped at $1,000,000.',
   NULL, NULL,
   'https://ucnet.universityofcalifornia.edu/benefits/health-welfare/life/', 'high', 'seed'),

  ('UC', 'uc', 'university',
   'Prudential', 'salary_multiple',
   5000, 50000, 1.0,
   'Same plan as University of California (alias) — see that row.',
   true, true, 4.0, 1000000, 'Supplemental Life is EMPLOYEE-ELECTED — see University of California row.',
   NULL, NULL,
   'https://ucnet.universityofcalifornia.edu/benefits/health-welfare/life/', 'high', 'seed'),

  ('U.S. Federal Government', 'us federal government', 'government_federal',
   'MetLife (via OFEGLI)', 'salary_multiple',
   NULL, NULL, 1.0,
   'FEGLI Basic = annual basic pay rounded UP to the next $1,000, PLUS $2,000 flat. E.g. $48,108 salary -> round to $49,000 -> +$2,000 = $51,000 coverage. Automatic for eligible federal employees unless waived. Formula has a flat +$2,000 offset this schema does not model directly — always apply it on top of the rounded salary.',
   true, NULL, NULL, NULL, 'FEGLI Option A/B/C supplemental tiers exist and are employee-elected — amounts not yet source-verified into this row.', NULL, NULL,
   'https://www.opm.gov/healthcare-insurance/fastfacts/fegli/', 'high', 'seed'),

  ('Federal Government', 'federal government', 'government_federal',
   'MetLife (via OFEGLI)', 'salary_multiple',
   NULL, NULL, 1.0,
   'Alias of U.S. Federal Government — FEGLI Basic = salary rounded up to next $1,000, + $2,000 flat.',
   true, NULL, NULL, NULL, NULL, NULL, NULL,
   'https://www.opm.gov/healthcare-insurance/fastfacts/fegli/', 'high', 'seed'),

  ('State of California', 'state of california', 'government_state',
   'MetLife', 'flat',
   25000, 50000, NULL,
   'Basic Group Term Life is a state-paid benefit for EXCLUDED employees only (managerial, supervisory, confidential, and other specified exempt classifications) -- $25,000 for supervisory/confidential/specified-exempt, $50,000 retained for management (E58/E78) roles. Represented (union/bargaining-unit) employees'' life benefits vary by their specific MOU instead of this plan -- check union membership. Coverage reduces 50% at age 70.',
   false, NULL, NULL, NULL, 'Supplemental life is offered separately via CalPERS/union MOUs, not yet source-verified into this row.', NULL, NULL,
   'https://benefits.calhr.ca.gov/state-employees/insurance/basic-group-term-life-insurance/', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name,
  formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low,
  flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple,
  tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add,
  supplemental_available = EXCLUDED.supplemental_available,
  supplemental_max_multiple = EXCLUDED.supplemental_max_multiple,
  supplemental_max_flat = EXCLUDED.supplemental_max_flat,
  supplemental_notes = EXCLUDED.supplemental_notes,
  spouse_life_available = EXCLUDED.spouse_life_available,
  child_life_available = EXCLUDED.child_life_available,
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by,
  verified_at = now();
