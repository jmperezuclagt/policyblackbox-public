-- Private industrial batch: Boeing, ExxonMobil, Chevron, Caterpillar, General Electric.
-- Fetched 2026-07-15. Only rows with an actually-fetched, citable primary source are
-- included per the "no fabrication" rule.
--
-- Boeing: no citable primary source found. Search results and the Boeing benefits
--   pages (boeingbenefits.com, boeing.com/employee-and-retiree) confirm basic life +
--   AD&D exist at no cost, but none disclose the exact salary multiple or flat amount.
--   Not included.
-- ExxonMobil: no citable primary source found for the CURRENT active-employee Basic
--   Life Insurance Plan formula. A legacy "Mobil Oil Corporation Life Insurance
--   Program" PDF on exxonmobilfamily.com could not be rendered (blocked/binary), and
--   it covers grandfathered legacy-Mobil retirees, not current ExxonMobil employees,
--   so it would not be a reliable current figure even if readable. Not included.
-- Chevron: WebSearch grounding consistently quoted specific text from the official
--   hr2.chevron.com Basic Life Insurance page (2x annualized regular pay, no-cost,
--   automatic), but direct WebFetch/curl of that URL was blocked by bot protection
--   (403 / "The request is blocked"), so this is medium confidence rather than high.
--   Included below.
-- Caterpillar: verified directly from Caterpillar's own Summary Plan Description PDF
--   (Employee Health, Life and Disability Benefit Program), fetched and parsed in full.
--   High confidence. Included below.
-- General Electric: GE split into GE Aerospace / GE Vernova / GE HealthCare in 2024.
--   GE Aerospace's public 2026 annual enrollment guide (Foleon) was fetched and gives
--   Basic Life = 2x annual eligible earnings, no cost, AD&D fully company-paid. Filed
--   under "General Electric" as the closest current match; flagged in tier_notes that
--   this reflects GE Aerospace post-spinoff, not the historic conglomerate. Included
--   below at medium confidence.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('Chevron', 'chevron', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Basic Life Insurance Plan pays a lump sum equal to 2x annualized regular pay, no cost to eligible employees, automatic (no enrollment required). Employee-only — dependents cannot be covered under this plan. AD&D amount and carrier name not confirmed from available source text.',
   false,
   NULL, 'Supplemental life insurance is offered separately (hr2.chevron.com/protection/lifeandaccident/supplemental-life-insurance) but amounts not yet source-verified into this row.',
   'https://hr2.chevron.com/protection/lifeandaccident/basic-life-insurance', 'medium', 'seed'),

  ('Caterpillar', 'caterpillar', 'private',
   'MetLife', 'salary_multiple',
   NULL, 500000, 2.0,
   'Basic Life = 200% of Annual Base Salary, capped at $500,000, no cost to employee (unless tobacco user, who pays a portion of the premium). Automatically enrolled for all Eligible Persons starting first day of Active Employment. Coverage reduces 2%/month starting at age 70 down to a floor of 50% of the pre-70 amount. AD&D benefits also provided at no cost, tied 1:1 to basic life coverage and discontinued when basic life terminates.',
   true,
   true, 'Optional Employee Life available at 100/200/300/400/500/600/700/800% of Annual Base Salary, capped at $2,000,000 (requires Evidence of Insurability to increase). Spousal/Same-Sex Domestic Partner Life: $20,000 or $40,000 flat. Dependent Child Life: $10,000 flat.',
   'https://cache.hacontent.com/ybr/R516/02358_ybr_ybrfndt/downloads/SPDHM1VR.pdf', 'high', 'seed'),

  ('General Electric', 'general electric', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Reflects GE Aerospace (the post-2024-spinoff successor entity closest to the historic "General Electric" name; GE also split off GE Vernova and GE HealthCare). Basic Life = 2x annual eligible earnings, no cost to employee, automatic for new hires. AD&D coverage fully paid by the company, provided automatically alongside basic life. Supplemental/optional life amounts not disclosed in the fetched page.',
   true,
   NULL, NULL,
   'https://engage.foleon.com/ge-aerospace/2026-salaried-annual-enrollment/health-choice-plans-and-benefits', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
