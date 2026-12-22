-- Confidence tier taxonomy for employer_benefit_master.
--
-- WHY: "resolved_source" tells you which pipeline produced a row, but not
-- how much to trust the number. This makes that explicit and rankable, so
-- the app (or an internal query) can filter/label by reliability instead of
-- treating every non-null resolved_life the same way.
--
-- Tiers, best to worst (confidence_rank 1-9). Three are reserved and NOT
-- populated by this migration -- model_high/model_medium/model_low/model_none
-- require a model whose predictions are actually persisted per-row, and
-- user_provided requires a new upload intake path. Neither exists yet.
-- Today's real distribution is only: verified_document, verified_secondary,
-- formula, no_data.
--
--   1  verified_document   resolved_source = 'web_v1' (fetched primary
--                          document, human-verified)
--   2  verified_secondary  resolved_source = 'web_v2' (secondary/reported
--                          source, incl. merged v3 Google cross-check rows)
--   3  model_high          RESERVED -- no model has met a "high confidence"
--                          bar yet (the propensity classifier built this
--                          session predicts coverage existence at 0.98+
--                          AUC, not a dollar amount -- doesn't qualify)
--   4  formula              resolved_source = 'formula' (DOL-confirmed real
--                          coverage; amount is a BLS-derived estimate, not
--                          verified against any document)
--   5  model_medium        RESERVED
--   6  model_low           RESERVED -- amount-regression models tested this
--                          session (basic life, AD&D) showed R^2 ~ 0 to
--                          negative; if ever surfaced, MUST carry this tier,
--                          never a higher one
--   7  model_none          RESERVED -- model exists but shows no skill
--                          beyond baseline (documented, not hidden)
--   8  no_data             resolved_source IS NULL -- nothing at all
--   9  user_provided       RESERVED -- future: household user uploads their
--                          own paystub/benefits summary when no public or
--                          modeled data exists

ALTER TABLE public.employer_benefit_master
  ADD COLUMN IF NOT EXISTS confidence_tier text,
  ADD COLUMN IF NOT EXISTS confidence_rank smallint;

ALTER TABLE public.employer_benefit_master
  DROP CONSTRAINT IF EXISTS employer_benefit_master_confidence_tier_check;

ALTER TABLE public.employer_benefit_master
  ADD CONSTRAINT employer_benefit_master_confidence_tier_check
  CHECK (confidence_tier IS NULL OR confidence_tier IN (
    'verified_document', 'verified_secondary', 'model_high', 'formula',
    'model_medium', 'model_low', 'model_none', 'no_data', 'user_provided'
  ));

UPDATE public.employer_benefit_master
SET confidence_tier = CASE resolved_source
      WHEN 'web_v1' THEN 'verified_document'
      WHEN 'web_v2' THEN 'verified_secondary'
      WHEN 'formula' THEN 'formula'
      ELSE 'no_data'
    END,
    confidence_rank = CASE resolved_source
      WHEN 'web_v1' THEN 1
      WHEN 'web_v2' THEN 2
      WHEN 'formula' THEN 4
      ELSE 8
    END;

CREATE INDEX IF NOT EXISTS employer_benefit_master_confidence_tier_idx
  ON public.employer_benefit_master (confidence_tier);

ANALYZE public.employer_benefit_master;
