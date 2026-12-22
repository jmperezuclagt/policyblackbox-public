-- Concurrency-safe backfill helpers so multiple workers can run in parallel
-- without processing the same rows (PostgREST `limit` alone returns the same
-- first N rows to every caller).

-- Aliases: ATOMIC claim. FOR UPDATE SKIP LOCKED hands each concurrent caller a
-- disjoint set, and we mark aliases_generated=true in the same statement so a
-- row is never handed out twice.
CREATE OR REPLACE FUNCTION public.claim_alias_batch(p_batch int)
RETURNS TABLE(employer_name_norm text, employer_name text, sector text)
LANGUAGE sql AS $$
  UPDATE public.employer_benefit_master m SET aliases_generated = true
  WHERE m.id IN (
    SELECT id FROM public.employer_benefit_master
    WHERE aliases_generated = false
    ORDER BY employee_count DESC NULLS LAST
    LIMIT p_batch
    FOR UPDATE SKIP LOCKED
  )
  RETURNING m.employer_name_norm, m.employer_name, m.sector;
$$;

-- Embeddings: id-shard. Worker k of K passes p_shard=k, p_shards=K and only sees
-- rows where id % K = k, so K workers cover disjoint slices.
CREATE OR REPLACE FUNCTION public.embed_todo(p_batch int, p_shard int DEFAULT 0, p_shards int DEFAULT 1)
RETURNS TABLE(id bigint, employer_name text)
LANGUAGE sql STABLE AS $$
  SELECT id, employer_name FROM public.employer_benefit_master
  WHERE name_embedding IS NULL AND (id % p_shards) = p_shard
  ORDER BY id LIMIT p_batch;
$$;
