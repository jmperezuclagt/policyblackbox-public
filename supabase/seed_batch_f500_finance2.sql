-- Batch: F500 finance/payments (batch 2).
-- Scope requested: Visa, Mastercard, American Express, Morgan Stanley,
-- U.S. Bancorp, PNC Financial, Truist Financial, Capital One, Charles
-- Schwab, BlackRock, Prudential Financial, MetLife.
--
-- Honest result: only two of the twelve yielded a citable primary source
-- with an actual dollar amount/formula. The rest are large financial
-- institutions that either don't publish exact basic-life coverage figures
-- on public pages, or gate them behind employee-only benefits portals
-- (pncthrive.com, schwabjobs employee login, etc). No fabricated rows are
-- included — see supabase/employer_benefit_sources.md for what was checked
-- and why each remaining company was skipped.
--
-- Full source detail: supabase/employer_benefit_research/<company_slug>/source.md
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('U.S. Bancorp', 'us bancorp', 'private',
   NULL, 'salary_multiple',
   NULL, 300000, 1.0,
   'Basic Employee Term Life Insurance = 1x annual pay, capped at $300,000, full-time employees only, no enrollment required, entirely company-paid, portable on termination. Source document dated 2017 (©2017 U.S. Bank Public 194662 10/17) — the most recent public new-hire benefits PDF located; caps/plan year may have since changed. AD&D was not mentioned in this document as a separate/bundled benefit, so has_add is set false pending a source that confirms it.',
   false,
   true, 8.0, 4000000, 'Optional Employee Term Life: employee-paid, up to 8x pay ($4,000,000 max). Guaranteed issue at initial enrollment up to lesser of 3x pay or $750,000; +1x pay per subsequent annual enrollment without evidence of insurability.',
   true, true,
   'https://cache.hacontent.com/ybr/R515/00567_ybr_ybrfndt/downloads/Learnabtnewhirebenefits.pdf', 'high', 'seed'),

  ('U.S. Bank', 'us bank', 'private',
   NULL, 'salary_multiple',
   NULL, 300000, 1.0,
   'Alias of U.S. Bancorp — same plan, same source. See that row for full detail.',
   false,
   true, 8.0, 4000000, 'Optional Employee Term Life: employee-paid, up to 8x pay ($4,000,000 max).',
   true, true,
   'https://cache.hacontent.com/ybr/R515/00567_ybr_ybrfndt/downloads/Learnabtnewhirebenefits.pdf', 'high', 'seed'),

  ('Truist Financial', 'truist financial', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'Basic Term Life Insurance = 1x Benefits Annual Rate (BAR), capped at $1,000,000, no cost to employees. AD&D available 1x-10x BAR, max $1,000,000 (family AD&D: spouse+children 50%/15% per child; spouse only 60% of employee elected amount; children only 20% per child capped $50,000).',
   true,
   true, 8.0, 4000000, 'Supplemental Term Life: 1x-8x BAR, employee-paid. Combined basic+supplemental cannot exceed $4,000,000. Evidence of Insurability required above $750,000 elected.',
   true, true,
   'https://benefits.truist.com/benefits/life-insurance', 'high', 'seed'),

  ('Truist', 'truist', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.0,
   'Alias of Truist Financial — same plan, same source. See that row for full detail.',
   true,
   true, 8.0, 4000000, 'Supplemental Term Life: 1x-8x BAR, employee-paid, combined cap $4,000,000.',
   true, true,
   'https://benefits.truist.com/benefits/life-insurance', 'high', 'seed')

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
  source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();

-- Not seeded — no citable primary source with an actual dollar amount/formula found:
--
-- Visa: careers/CRS pages describe benefits categorically ("BenefitSource"
--   portal referenced but not publicly fetchable); no figure found.
-- Mastercard: careers.mastercard.com "Life at Mastercard" page confirms life
--   insurance exists but gives no amount/formula. (A WebSearch AI summary
--   claimed "4X annual salary" but could not be traced to any specific
--   Mastercard-owned page or PDF on re-fetch — not used, unverifiable.)
-- American Express: no official amex.com/careers page or PDF found stating
--   a basic life coverage amount or formula.
-- Morgan Stanley: perks-benefits page timed out on fetch; no other citable
--   primary source with a dollar figure found via search.
-- PNC Financial: careers.pnc.com/employee-benefits confirms "life insurance
--   and disability coverage" exists but explicitly defers amount/carrier
--   detail to the employee-only pncthrive.com portal, which is not public.
-- Capital One: capitalonecareers.com/benefits confirms "standard life and
--   loss protection at no cost" but discloses no amount, multiple, or carrier.
-- Charles Schwab: schwabjobs.com/summary-of-benefits confirms "Life and
--   AD&D insurance" as a category only; no amount or carrier disclosed.
-- BlackRock: careers.blackrock.com/benefits and related pages describe
--   benefit categories only; no life insurance dollar figure found.
-- Prudential Financial: only found Prudential-administered plan documents
--   for OTHER employers (SAP, University of California, Leidos, etc) where
--   Prudential is the carrier, not the employer of the covered employees.
--   No source found disclosing Prudential Financial's OWN employee basic
--   life benefit — despite being a life insurer itself, it does not appear
--   to publish this detail for its own workforce anywhere public.
-- MetLife: sustainabilityreport.metlife.com "US Employee Programs and
--   Benefits" PDF was fetched but is a non-text (embedded font/image) PDF;
--   no extractable life insurance dollar figure for MetLife's own employees
--   was found. Same irony as Prudential — MetLife sells this exact product
--   but does not appear to publish its own employee benefit amount publicly.
