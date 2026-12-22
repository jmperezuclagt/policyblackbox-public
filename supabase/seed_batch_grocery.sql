-- Batch: private grocery / supermarket chains (regional, largely unionized).
-- Fetched 2026-07-15. Only rows with a directly-fetched primary source stating an
-- actual dollar amount are included. Raw fetched content saved under
-- supabase/employer_benefit_research/<slug>/source.md.
--
-- LANDED (2 rows, both tiered_by_classification via UFCW Local 1262 fund):
--   - ShopRite (Wakefern)  -> UFCW Local 1262 Health & Welfare Fund
--   - Stop & Shop (NJ)     -> UFCW Local 1262 Health & Welfare Fund
--
-- SKIPPED — no citable PRIMARY source stating a dollar amount/formula:
--   - Wegmans: careers benefits page confirms life insurance exists but publishes
--     no amount; remaining hits were Glassdoor/PayScale (aggregators, disallowed).
--   - Hy-Vee: self-insured life plan confirmed, no published amount.
--   - WinCo Foods: employee-owned, no published basic-life amount found.
--   - Aldi: only a Glassdoor employee-reported "$50,000" figure — no primary
--     Aldi document stating it, so omitted rather than guessed.
--   - Trader Joe's: no benefits page/PDF with a basic-life dollar amount.
--   - Giant Eagle: careers page confirms company-paid life, no amount published.
--   - Ahold Delhaize / Food Lion: no US basic-life amount on a primary page.
--   - Save Mart / Raley's: SoCal/NorCal UFCW funds behind 403; no fetchable amount.
--   - Sprouts Farmers Market: bewell.sprouts.com is SSO-gated; "$50k hourly" only
--     from theretirementgroup/Glassdoor secondary sources — omitted.
--   - Ingles Markets: inglesbenefits.com did not resolve (DNS); carrier is The
--     Hartford but no amount obtainable from a primary source.
--   - Weis Markets: FT Benefits-at-a-Glance confirms employer-paid Basic Life &
--     AD&D (self-insured) but states NO dollar amount — nothing to land.
--   - SpartanNash, Southeastern Grocers (Winn-Dixie), Schnucks, Price Chopper,
--     Grocery Outlet, Smart & Final: no primary source with an amount found.
--   - BJ's Wholesale Club: only aggregator claim of "up to 1x salary" — no primary.
--   - Vons / Stater Bros: Southern California UFCW Joint Benefit Funds
--     (scufcwfunds.com) return HTTP 403 to automated fetch and their "death
--     benefit" is a service-based burial benefit rather than a flat basic-life
--     figure; UFCW 1167/1428 pages published no dollar amount. Omitted.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('ShopRite', 'shoprite', 'private',
   NULL, 'tiered_by_classification',
   7500, 30000, NULL,
   'Union benefit (UFCW Local 1262 Health & Welfare Fund, New Jersey ShopRite/Wakefern workers). Employer-paid Basic Life is a FLAT amount by employment class, with AD&D bundled at the same amount: Full-Time members $30,000 life + $30,000 AD&D; Part-Time members $7,500 life + $7,500 AD&D. At age 70 the life amounts reduce 50% ($15,000 full-time / $3,750 part-time). Source is the Local 1262 fund FAQ; the amount page does not name the employer, but Local 1262 maintains a dedicated ShopRite members page confirming representation.',
   true,
   NULL, NULL, NULL, NULL, NULL, NULL,
   'https://ufcw1262.org/health-welfare/frequently-asked-questions-about-benefits-eligibility/', 'medium', 'seed'),

  ('Stop & Shop', 'stop shop', 'private',
   NULL, 'tiered_by_classification',
   7500, 30000, NULL,
   'Union benefit (UFCW Local 1262 Health & Welfare Fund) for Stop & Shop workers in New Jersey. Employer-paid Basic Life is a FLAT amount by employment class, AD&D bundled at the same amount: Full-Time members $30,000 life + $30,000 AD&D; Part-Time members $7,500 life + $7,500 AD&D. At age 70 the life amounts reduce 50% ($15,000 full-time / $3,750 part-time). SCOPE: reflects the Local 1262 (NJ) figure only; Stop & Shop workers in New England are covered by the separate UFCW New England Health Fund, which published no dollar amount.',
   true,
   NULL, NULL, NULL, NULL, NULL, NULL,
   'https://ufcw1262.org/health-welfare/frequently-asked-questions-about-benefits-eligibility/', 'medium', 'seed')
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

-- Tier child rows (cheapest-first). Life = AD&D at each tier, so add_amount left NULL.
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'shoprite';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Part-Time', 'part-time|part time|part|pt|cashier|bagger|courtesy|clerk|associate', 'flat', 7500, NULL::numeric, NULL::integer, true, NULL::integer, 1, 'Reduces 50% to $3,750 at age 70.'::text),
  ('Full-Time', 'full-time|full time|full|ft|manager|department|meat|produce|deli', 'flat', 30000, NULL::numeric, NULL::integer, true, NULL::integer, 2, 'Reduces 50% to $15,000 at age 70.'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'shoprite';

DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'stop shop';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Part-Time', 'part-time|part time|part|pt|cashier|bagger|courtesy|clerk|associate', 'flat', 7500, NULL::numeric, NULL::integer, true, NULL::integer, 1, 'Reduces 50% to $3,750 at age 70.'::text),
  ('Full-Time', 'full-time|full time|full|ft|manager|department|meat|produce|deli', 'flat', 30000, NULL::numeric, NULL::integer, true, NULL::integer, 2, 'Reduces 50% to $15,000 at age 70.'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'stop shop';
