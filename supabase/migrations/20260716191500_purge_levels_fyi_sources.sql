-- Purge levels.fyi as a citation from employer benefit facts.
--
-- levels.fyi is a compensation-data aggregator, not an authoritative source for
-- an employer's group life carrier or benefit terms. These rows are generic
-- "1x base salary, cap $50k" industry-baseline assumptions whose ONLY provenance
-- was a levels.fyi/companies/<x>/benefits page — which then surfaced in the app
-- as a low-quality "source" link next to an unconfirmed carrier (e.g. AT&T).
--
-- We null the source_url (rather than delete the fact) so the baseline estimate
-- still resolves, but with no levels.fyi citation. Confidence is dropped to 'low'
-- since the citation was the only thing propping up 'medium'. The real carrier,
-- when known, still comes from the DOL Form 5500 spine (employer_carriers).
--
-- Scope verified before writing: 174 rows match; carrier_name is null on all but
-- one (doordash -> Guardian). No other table or column carries a levels.fyi
-- reference (employer_carriers is DOL filings; the supplemental_notes "levels"
-- hits were the English word, e.g. "4 coverage levels", not the domain).

BEGIN;

-- Snapshot the affected keys for auditability (drop this table after review).
CREATE TABLE IF NOT EXISTS public._levels_fyi_purge_audit AS
SELECT id, employer_name_norm, carrier_name, source_url, confidence, now() AS purged_at
FROM public.employer_benefit_facts
WHERE source_url ILIKE '%levels.fyi%';

UPDATE public.employer_benefit_facts
SET source_url = NULL,
    confidence = 'low'
WHERE source_url ILIKE '%levels.fyi%';

-- Zero-mention sweep: strip the "levels.fyi:" attribution prefix (and any bare
-- mention) out of tier_notes too, so nothing in the table references the domain.
-- tier_notes is internal (never user-visible), so we keep the benefit description
-- and only drop the source token. ~98 rows.
UPDATE public.employer_benefit_facts
SET tier_notes = NULLIF(trim(regexp_replace(tier_notes, 'levels\.fyi:?\s*', '', 'gi')), '')
WHERE tier_notes ILIKE '%levels.fyi%';

-- Sanity check: 0 rows should reference levels.fyi in source_url OR tier_notes.
DO $$
DECLARE remaining int;
BEGIN
  SELECT count(*) INTO remaining
  FROM public.employer_benefit_facts
  WHERE source_url ILIKE '%levels.fyi%' OR tier_notes ILIKE '%levels.fyi%';
  IF remaining <> 0 THEN
    RAISE EXCEPTION 'levels.fyi purge incomplete: % rows still reference it', remaining;
  END IF;
END $$;

COMMIT;
