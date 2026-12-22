-- Semantic (vector) employer search as a FALLBACK tier.
--
-- Alias + trigram stay the instant primary (one indexed round-trip). This adds a
-- vector layer for the hard "described but not named / no shared letters" queries
-- that trigram ranks wrong. Embeddings are Supabase's on-platform gte-small
-- (384-dim), so there's no external API key and query embedding happens in the
-- edge runtime (see functions/resolve-employer-semantic).

CREATE EXTENSION IF NOT EXISTS vector;

ALTER TABLE public.employer_benefit_master
  ADD COLUMN IF NOT EXISTS name_embedding vector(384);

-- HNSW cosine index. Safe to create empty; it fills as rows get embedded by the
-- embed-employers backfill function.
CREATE INDEX IF NOT EXISTS employer_master_embedding_idx
  ON public.employer_benefit_master
  USING hnsw (name_embedding vector_cosine_ops);

-- Nearest-neighbour lookup. Returns the SAME shape resolve_employer_candidates
-- does so the client can merge results seamlessly. score = cosine similarity
-- (1 - distance), so higher is better, comparable-ish to the trigram score band.
CREATE OR REPLACE FUNCTION public.match_employer_semantic(
  query_embedding vector(384),
  p_limit int DEFAULT 8,
  p_min_similarity real DEFAULT 0.55
)
RETURNS TABLE(
  employer_name text,
  employer_name_norm text,
  state text,
  carrier_name text,
  verified boolean,
  score real
) LANGUAGE sql STABLE AS $$
  SELECT
    m.employer_name,
    m.employer_name_norm,
    NULL::text AS state,                                  -- master has no state; fallback tier doesn't tiebreak on it
    m.carrier_name,
    (m.resolved_source IN ('v1_web','v2_levels')) AS verified,
    (1 - (m.name_embedding <=> query_embedding))::real AS score
  FROM public.employer_benefit_master m
  WHERE m.name_embedding IS NOT NULL
    AND (1 - (m.name_embedding <=> query_embedding)) >= p_min_similarity
  ORDER BY m.name_embedding <=> query_embedding
  LIMIT p_limit;
$$;

GRANT EXECUTE ON FUNCTION public.match_employer_semantic(vector, int, real) TO anon, authenticated;
