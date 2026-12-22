-- resolve_employer_candidates v3: exact/prefix short-circuit for ALL query
-- lengths, not just <=3.
--
-- PRODUCTION INCIDENT 2026-07-18: after bulk-ingesting IRS BMF (all 50
-- states), Form 5500 base filings, and USAspending (master 61k -> 503k rows,
-- 8x growth), v2's >3-char path started timing out on EVERY query, including
-- exact matches like "microsoft" — because the query always evaluates the
-- full OR (exact, prefix, contains, trigram) and sorts the combined result,
-- so an expensive trigram/contains scan runs even when a cheap indexed exact
-- match exists. At 61k rows that was tolerable; at 503k it wasn't.
--
-- Fix: cheaply COUNT exact/prefix hits first (indexed, fast). If that already
-- meets p_limit, return ONLY that cheap query — the common case (a real,
-- correctly-spelled employer name or the start of one) never touches the
-- trigram/contains scan. Only queries with fewer than p_limit exact/prefix
-- hits fall through to the full v2-style query (misspellings, mid-string
-- fragments) — a rarer path where the cost is worth it.
--
-- (First attempt used CREATE TEMP TABLE for this same idea but STABLE
-- functions can't do DDL/writes — "CREATE TABLE AS is not allowed in a
-- non-volatile function". A plain SELECT INTO count avoids that entirely.)

CREATE OR REPLACE FUNCTION public.resolve_employer_candidates(q text, p_state text DEFAULT NULL::text, p_limit integer DEFAULT 8)
 RETURNS TABLE(employer_name text, employer_name_norm text, state text, carrier_name text, verified boolean, score real)
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
  r  text;
  n  text;
  st text;
  fast_hits int;
BEGIN
  r  := regexp_replace(lower(q), '[^a-z0-9 ]', '', 'g');
  n  := COALESCE((SELECT a.canonical_norm FROM public.employer_benefit_aliases a WHERE a.alias_norm = r), r);
  st := nullif(upper(trim(coalesce(p_state, ''))), '');

  IF length(r) <= 3 THEN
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

  -- Cheap probe: how many exact/prefix hits exist (indexed = and LIKE 'r%',
  -- no trigram/contains involved). Capped at p_limit so it never over-counts.
  SELECT count(*) INTO fast_hits FROM (
    SELECT 1 FROM public.employer_benefit_master m
    WHERE m.employer_name_norm = n OR m.employer_name_norm LIKE r||'%'
    LIMIT p_limit
  ) probe;

  IF fast_hits >= p_limit THEN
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

  -- Slow path: fewer than p_limit exact/prefix hits, so it's worth paying
  -- for contains+trigram to fill out the list. Same unified scoring query as
  -- v2 (single WHERE/OR, single ORDER BY) — no duplicate-handling needed
  -- since exact/prefix rows are naturally included in this same result set.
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
