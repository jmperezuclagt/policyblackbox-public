-- resolve_employer_candidates v2: short-query fast path + prefix index.
--
-- Baseline eval (evals/run_search_eval.py, 2026-07-18): p50 367ms but p95
-- 3.4s — entirely short queries ("ge", "st") where the '%q%' contains-scan and
-- the % trigram operator explode (2-char trigram similarity is noise anyway,
-- and both also returned zero rows since every row's similarity was under the
-- 0.3 limit while the contains-scan timed out inside the OR).
--
-- Changes:
--  1. text_pattern_ops btree index so `LIKE 'q%'` prefix matching is indexed
--     under a non-C collation (the plain norm index can't serve LIKE here).
--  2. plpgsql rewrite with a length gate: queries of <= 3 normalized chars use
--     ONLY exact + prefix (indexed, instant); >= 4 chars add contains + trigram
--     as before. Same signature, same return shape, same scoring weights, so
--     the client and resolve_employer_benefit are untouched.
--
-- Alias rewrite through employer_benefit_aliases stays first in both paths.
--
-- NULL-safety note: rows ingested without benefits data (IRS BMF) have
-- resolved_source NULL. A bare `resolved_source = 'web_v1'` is NULL there,
-- which NULLed the whole score sum and floated those rows to the top
-- (DESC = NULLS FIRST) in random short-name order. Hence IS NOT DISTINCT FROM.

CREATE INDEX IF NOT EXISTS employer_benefit_master_norm_pattern_idx
  ON public.employer_benefit_master (employer_name_norm text_pattern_ops);

CREATE OR REPLACE FUNCTION public.resolve_employer_candidates(q text, p_state text DEFAULT NULL::text, p_limit integer DEFAULT 8)
 RETURNS TABLE(employer_name text, employer_name_norm text, state text, carrier_name text, verified boolean, score real)
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
  r  text;  -- raw normalized query
  n  text;  -- alias-rewritten query
  st text;
BEGIN
  r  := regexp_replace(lower(q), '[^a-z0-9 ]', '', 'g');
  n  := COALESCE((SELECT a.canonical_norm FROM public.employer_benefit_aliases a WHERE a.alias_norm = r), r);
  st := nullif(upper(trim(coalesce(p_state, ''))), '');

  IF length(r) <= 3 THEN
    -- Short-query fast path: exact + prefix only. Trigram/contains on 2-3
    -- chars is both slow (huge candidate set) and useless (noise), so skip it.
    RETURN QUERY
    SELECT m.employer_name, m.employer_name_norm, m.state, m.carrier_name,
           (m.resolved_source IS NOT DISTINCT FROM 'web_v1') AS verified,
           ((m.employer_name_norm = n)::int*1000
            + (m.employer_name_norm LIKE r||'%')::int*400
            + (m.resolved_source IS NOT DISTINCT FROM 'web_v1')::int*180
            + (m.carrier_name IS NOT NULL)::int*20
            + log(10, greatest(coalesce(m.employee_count,0),1))*25
            + (st IS NOT NULL AND m.state = st)::int*25)::real AS score
    FROM public.employer_benefit_master m
    WHERE m.employer_name_norm = n OR m.employer_name_norm LIKE r||'%'
    ORDER BY score DESC, length(m.employer_name_norm) ASC
    LIMIT p_limit;
    RETURN;
  END IF;

  RETURN QUERY
  SELECT m.employer_name, m.employer_name_norm, m.state, m.carrier_name,
         (m.resolved_source IS NOT DISTINCT FROM 'web_v1') AS verified,
         ((m.employer_name_norm = n)::int*1000
          + (m.employer_name_norm LIKE r||'%')::int*400
          + (m.employer_name_norm LIKE '%'||r||'%')::int*150
          + similarity(m.employer_name_norm, n)*100
          + (m.resolved_source IS NOT DISTINCT FROM 'web_v1')::int*180
          + (m.carrier_name IS NOT NULL)::int*20
          + log(10, greatest(coalesce(m.employee_count,0),1))*25
          + (st IS NOT NULL AND m.state = st)::int*25)::real AS score
  FROM public.employer_benefit_master m
  WHERE m.employer_name_norm = n
     OR m.employer_name_norm LIKE r||'%'
     OR m.employer_name_norm LIKE '%'||r||'%'
     OR m.employer_name_norm % n
  ORDER BY score DESC, length(m.employer_name_norm) ASC
  LIMIT p_limit;
END;
$function$;
