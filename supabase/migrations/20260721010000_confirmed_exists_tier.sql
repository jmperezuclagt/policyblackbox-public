-- Adds a fourth real tier between "no_data" and the carrier/amount tiers:
-- confirmed_exists = a fetched primary document (careers page, handbook,
-- benefits page) explicitly confirms this employer offers group life
-- insurance, but the document states neither a carrier nor a dollar
-- amount/formula. Distinct from no_data (nothing found at all, purely a
-- propensity-model guess) and from formula/verified_secondary (carrier or
-- amount actually known) -- this is ground-truth existence confirmation
-- with no further detail, matching the "Tier 3: company" level in the
-- company/carrier/amount tier framework this project uses.
ALTER TABLE public.employer_benefit_master
  DROP CONSTRAINT employer_benefit_master_confidence_tier_check;

ALTER TABLE public.employer_benefit_master
  ADD CONSTRAINT employer_benefit_master_confidence_tier_check
  CHECK ((confidence_tier IS NULL) OR (confidence_tier = ANY (ARRAY[
    'verified_document', 'verified_secondary', 'confirmed_exists',
    'model_high', 'formula', 'model_medium', 'model_low', 'model_none',
    'no_data', 'user_provided'
  ])));
