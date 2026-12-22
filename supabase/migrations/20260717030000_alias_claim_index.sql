-- Speed up the resumable alias generator.
--
-- claim_alias_batch filters `aliases_generated = false` and ORDERs BY
-- employee_count DESC. The plain headcount index gives the order but not the
-- filter, so as generation progresses (highest-headcount employers get done
-- first) the planner walks past thousands of already-generated index entries to
-- find the next unclaimed batch — intermittently hitting the statement timeout
-- and making the generator return spurious processed:0/remaining:0. This
-- composite index serves both the claim's filter+order and the remaining
-- count(*) WHERE aliases_generated = false directly.

CREATE INDEX IF NOT EXISTS employer_benefit_master_alias_claim_idx
  ON public.employer_benefit_master (aliases_generated, employee_count DESC NULLS LAST);
