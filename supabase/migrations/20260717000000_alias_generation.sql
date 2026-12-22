-- Infrastructure for LLM-generated employer aliases (no hardcoded rules).
--
-- The generator (functions/generate-employer-aliases) asks an LLM, per employer,
-- "what would a real person type to find THIS employer?" and feeds the answers
-- through insert_safe_aliases, which enforces the safety invariant in SQL so a
-- bad suggestion can never land:
--   * the alias is NOT itself an existing employer_name_norm (no hijacking)
--   * the canonical exists as EXACTLY ONE employer_name_norm (no ambiguity)
--   * on-conflict-do-nothing (first writer wins; never clobber a curated alias)

-- Progress marker so the pass is resumable and each employer is done once.
ALTER TABLE public.employer_benefit_master
  ADD COLUMN IF NOT EXISTS aliases_generated boolean NOT NULL DEFAULT false;

CREATE INDEX IF NOT EXISTS employer_master_aliases_todo_idx
  ON public.employer_benefit_master (employee_count DESC)
  WHERE aliases_generated = false;

-- Bulk, safety-filtered alias insert. `pairs` = [{"alias":"...","canonical":"..."}].
-- Returns how many actually landed.
CREATE OR REPLACE FUNCTION public.insert_safe_aliases(pairs jsonb)
RETURNS integer LANGUAGE plpgsql AS $$
DECLARE inserted integer;
BEGIN
  WITH cand AS (
    SELECT lower(regexp_replace(p->>'alias', '[^a-zA-Z0-9 ]', '', 'g')) AS alias_norm,
           lower(regexp_replace(p->>'canonical', '[^a-zA-Z0-9 ]', '', 'g')) AS canonical_norm
    FROM jsonb_array_elements(pairs) p
  ),
  ok AS (
    SELECT DISTINCT c.alias_norm, c.canonical_norm
    FROM cand c
    WHERE length(c.alias_norm) >= 2
      AND c.alias_norm <> c.canonical_norm
      -- alias must not itself be a real employer
      AND NOT EXISTS (SELECT 1 FROM public.employer_benefit_master m WHERE m.employer_name_norm = c.alias_norm)
      -- canonical must resolve to exactly one employer
      AND (SELECT count(*) FROM public.employer_benefit_master m2 WHERE m2.employer_name_norm = c.canonical_norm) = 1
  ),
  ins AS (
    INSERT INTO public.employer_benefit_aliases (alias_norm, canonical_norm, note)
    SELECT alias_norm, canonical_norm, 'llm-generated' FROM ok
    ON CONFLICT (alias_norm) DO NOTHING
    RETURNING 1
  )
  SELECT count(*) INTO inserted FROM ins;
  RETURN inserted;
END;
$$;
