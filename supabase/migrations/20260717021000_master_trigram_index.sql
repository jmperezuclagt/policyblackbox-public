-- Fix employer search timeout.
--
-- resolve_employer_candidates / resolve_employer_benefit match against
-- employer_benefit_master with `employer_name_norm LIKE '%'||q||'%'` (leading
-- wildcard) and the `%` trigram-similarity operator. Master only had a plain
-- btree index on employer_name_norm, which neither of those can use, so every
-- search sequential-scanned the table computing similarity() per row. After the
-- alias/embedding backfills grew the table, that blew the statement timeout and
-- ALL searches (alias + trigram) started returning nothing. This adds the GIN
-- trigram index the query planner needs, matching what employer_benefit_facts
-- already has.

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX IF NOT EXISTS employer_benefit_master_norm_trgm_idx
  ON public.employer_benefit_master USING gin (employer_name_norm gin_trgm_ops);
