-- Batch: federal branches — SGLI (military) research.
-- Hand-verified from primary .gov source fetched in this session (2026-07-15).
-- See supabase/employer_benefit_research/us_military/source.md for full extract.
--
-- Other agencies checked (TSA, CBP) confirmed standard FEGLI applies with no
-- agency-specific formula deviation — no rows added for them; the generic
-- 'U.S. Federal Government' / 'Federal Government' rows in
-- seed_employer_benefit_facts.sql already cover USPS, VA civilian, IRS, SSA,
-- DoD civilian, TSA, and CBP employees.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('U.S. Military', 'us military', 'government_federal',
   'Prudential (via OSGLI)', 'flat',
   500000, 500000, NULL,
   'SGLI (Servicemembers'' Group Life Insurance) — a DIFFERENT program from FEGLI, for uniformed
service members only (Army, Navy, Air Force, Space Force, Marines, Coast Guard, NOAA/USPHS
commissioned corps, service academy cadets, ROTC, qualifying Reserve/National Guard). Automatic
enrollment at the maximum $500,000 (in $50,000 increments) unless the member elects a lower
amount or declines. Premium is 5 cents per $1,000 of coverage (reduced from 6 cents effective
July 1, 2025). TSGLI (Traumatic Injury Protection) is bundled automatically for a flat $1/month,
covering traumatic injury losses (limb loss, hearing/speech loss, etc.) — this is the AD&D-like
component, hence has_add=true.',
   true,
   NULL, NULL,
   'https://www.va.gov/life-insurance/options-eligibility/sgli/', 'high', 'seed')
ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
