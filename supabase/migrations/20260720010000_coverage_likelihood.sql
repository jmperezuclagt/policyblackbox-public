-- Coverage-likelihood score: a DIFFERENT question from confidence_tier.
-- confidence_tier grades trust in a dollar AMOUNT. This grades the
-- propensity model's estimate of whether an employer likely has group
-- life coverage AT ALL (existence, not value) -- the one model this
-- session actually validated (0.98+ cross-validated ROC-AUC on held-out
-- DOL-confirmed positives vs. a sampled negative pool, using employer
-- size + industry/region + real revenue features from BMF/PPP/EDGAR/
-- USAspending). Populated only for confidence_tier='no_data' rows --
-- every other tier already has a real, non-modeled answer to this
-- question (formula/verified rows are known DOL filers).
--
-- coverage_likelihood_score: raw predicted probability [0,1].
-- coverage_likelihood_tier: 'high' (>=0.7) / 'medium' (0.4-0.7) / 'low' (<0.4),
-- for cheap filtering without repeating the threshold logic everywhere.

ALTER TABLE public.employer_benefit_master
  ADD COLUMN IF NOT EXISTS coverage_likelihood_score numeric,
  ADD COLUMN IF NOT EXISTS coverage_likelihood_tier text;

ALTER TABLE public.employer_benefit_master
  DROP CONSTRAINT IF EXISTS employer_benefit_master_coverage_likelihood_tier_check;

ALTER TABLE public.employer_benefit_master
  ADD CONSTRAINT employer_benefit_master_coverage_likelihood_tier_check
  CHECK (coverage_likelihood_tier IS NULL OR coverage_likelihood_tier IN ('high', 'medium', 'low'));

CREATE INDEX IF NOT EXISTS employer_benefit_master_coverage_likelihood_idx
  ON public.employer_benefit_master (coverage_likelihood_tier);
