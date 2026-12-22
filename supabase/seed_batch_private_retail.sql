-- Batch: private retail (Walmart, Target, Costco, The Home Depot, Lowe's)
-- Fetched 2026-07-15. Only rows with a directly-fetched primary source are
-- included — see supabase/employer_benefit_sources.md "Batch: private retail"
-- for details and supabase/employer_benefit_research/<slug>/source.md for
-- the raw fetched content.
--
-- NOT included (no citable primary source found, only unverifiable
-- secondary/aggregator claims or dead links):
--   - Target: no benefits page or PDF found with an actual dollar amount or
--     formula for basic life insurance.
--   - Costco: search snippets claimed part-time tiers ($15k/$25k/$40k by
--     years of service) from a "2021 Costco Employee Benefits Update"
--     document on Scribd, but directly fetching that Scribd URL did not
--     surface the actual table content — could not verify firsthand, so
--     omitted rather than fabricated.
--   - Lowe's: the only current PDF link found (myloweslife.com 2010 full-time
--     benefits guide) 404s. Secondary-source claims of "$500,000 hourly /
--     $250,000 salaried" caps could not be traced to a fetchable primary
--     source, so omitted.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Walmart', 'walmart', 'private',
   'Prudential', 'salary_multiple',
   NULL, 50000, 1.0,
   'Company-paid Basic Life = annualized pay (incl. overtime/bonuses over the trailing 26 pay periods), rounded to the nearest $1,000, capped at $50,000. Fully employer-paid, no employee cost. Full-time hourly associates covered starting the 1st of the month their 89th day of continuous employment falls in; salaried associates covered from hire date. No AD&D mentioned on this page.',
   false,
   true, 'Optional/supplemental life is employee-elected (not automatic): up to $200,000 for hourly associates, up to $1,000,000 for salaried/driver associates. Terminal-illness accelerated-benefit provision (up to 50% while living, capped $250,000) appears tied to the optional coverage, not the basic benefit.',
   'https://one.walmart.com/content/uswire/en_us/me/health/extra-insurance/life-insurance.html', 'high', 'seed'),

  ('The Home Depot', 'the home depot', 'private',
   NULL, 'tiered_by_classification',
   20000, 50000, NULL,
   'Basic Life is a FLAT amount by classification, not a salary multiple: Full-time Hourly $20,000, Part-time Hourly $20,000, Salaried $50,000. Unlike Walmart, this is NOT fully employer-paid — small bi-weekly employee premium applies ($0.94 full-time hourly, $1.85 part-time hourly, $2.35 salaried, per pay period). AD&D exists as a separate benefit but amount not detailed on this page. Note: a separate Home Depot CANADA benefits page states a different formula (1x annual earnings, $1M max) — that is NOT this (US) plan and was not used here.',
   false,
   true, 'Supplemental life (employee-elected): increments of $5,000 up to the lesser of 10x pay or $1,000,000. Spouse coverage: increments of $5,000 up to $250,000. Child coverage: increments of $5,000 up to $25,000.',
   'https://secure.livethehealthyorangelife.com/lifeinsurance', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
