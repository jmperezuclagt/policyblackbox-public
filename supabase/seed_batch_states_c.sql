-- Batch: states C (Florida, Illinois, Pennsylvania, Ohio, Michigan).
-- Georgia and North Carolina researched but SKIPPED — no verified automatic
-- no-cost "basic" life benefit found for current employees (both states'
-- current offerings are fully voluntary/employee-elected; Georgia's only
-- automatic plan, GTLI, is closed to new members since 2008-2009 legislation).
-- See supabase/employer_benefit_research/{georgia,north_carolina}/source.md
-- and supabase/employer_benefit_sources.md for details.
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('State of Florida', 'state of florida', 'government_state',
   'Securian', 'flat',
   25000, 25000, NULL,
   'Basic life insurance benefit is a flat $25,000. Full-time employees automatically enrolled, state-paid. Part-time employees may elect and pay a prorated premium based on FTE.',
   true,
   NULL, 'Supplemental/voluntary life insurance options exist via MyBenefits but amounts not yet source-verified into this row.',
   'https://www.mybenefits.myflorida.com/myhealth/publications_and_resources/faqs/state_group_life_insurance_-_securian_faq/what_is_the_basic_life_insurance_benefit', 'high', 'seed'),

  ('State of Illinois', 'state of illinois', 'government_state',
   'MetLife', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life Insurance = 1x annual salary for active State Employees Group Insurance Program (SEGIP) members, no cap identified. Retirees/annuitants under 60 keep 1x last active salary; age 60+ reduces to flat $5,000. Provided at no cost. Carrier transitioned from Minnesota Life/Securian to MetLife effective 7/1/2021.',
   true,
   NULL, 'Supplemental/optional life insurance tiers exist under SEGIP but amounts not yet source-verified into this row.',
   'https://cms.illinois.gov/benefits/stateemployee.html', 'medium', 'seed'),

  ('Commonwealth of Pennsylvania', 'commonwealth of pennsylvania', 'government_state',
   'MetLife', 'salary_multiple',
   NULL, 40000, 1.0,
   'Basic Group Life Insurance = 1x basic annual salary rounded to the nearest $1,000, capped at $40,000. All permanent employees automatically enrolled at no cost after a 90-day waiting period. Separate insurance certificates exist per bargaining unit (AFSCME/OPEIU/PDA, APSCUF, Nonrepresented, POA/SEIU, SCUPA) but the core formula is common commonwealth-wide.',
   false,
   NULL, 'AD&D offered as a separate benefit line, not bundled into basic term life. Voluntary supplemental life also available but amounts not yet source-verified into this row.',
   'https://www.passhe.edu/hr/benefits/insurance/bglip.html', 'medium', 'seed'),

  ('State of Ohio', 'state of ohio', 'government_state',
   'Securian Financial (Minnesota Life)', 'salary_multiple',
   NULL, NULL, 1.0,
   'Exempt State of Ohio employees: basic life insurance = 1x annualized rate of pay, rounded up to the next $1,000. No cost, no evidence of insurability required, effective the first of the month following hire/promotion. Applies to EXEMPT employees specifically — union/bargaining-unit employees'' life insurance is set by their CBAs instead, not this plan.',
   true,
   NULL, 'AD&D here is an on-duty accidental death/dismemberment rider (additional 1x pay if death occurs performing normal state job duties), not a full 24/7 AD&D multiplier — flagged has_add true but treat as duty-only. Voluntary supplemental life also available but amounts not yet source-verified.',
   'https://das.ohio.gov/lifeinsurance', 'medium', 'seed'),

  ('State of Michigan', 'state of michigan', 'government_state',
   NULL, 'salary_multiple',
   10000, 200000, 2.0,
   'Michigan Civil Service Commission (MiCSC) "Traditional 2x" group life plan: 2x basic annual salary rounded up to next $1,000, minimum $10,000, maximum $200,000. A reduced 1x option is also available (max $50,000) — multiple coverage tiers exist, so it is not fully confirmed whether the 2x tier is automatic/default or elected among tiers. Duty-death benefit adds $100,000 ($150,000 for MSEA-represented employees) if death is accidental and arises out of/in the course of employment. Carrier not confirmed from available sources.',
   true,
   NULL, 'Reduced 1x tier (max $50,000) exists as an alternative — not modeled as "supplemental" here since it is a lower tier, not additional coverage on top of basic.',
   'https://www.michigan.gov/mdcs/employeebenefits/insurance-info/life/group-life-insurance', 'medium', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
