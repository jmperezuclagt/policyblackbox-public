-- P0 security hardening from the 2026-12-21 Policy Blackbox audit.
-- Idempotent: safe to re-run. Does not drop data.
--
-- 1. Lock down public staging / queue tables that currently have RLS disabled.
--    The frontend does not query these tables directly (verified in src/).
--    dol_employer_ranked is an internal ranking relation, not a client API.
-- 2. Pin search_path on custom public functions.
-- 3. Keep queue_carrier_research callable by anon/authenticated because
--    EmployerField.tsx invokes it fire-and-forget after typeahead selection,
--    but validate input and keep the table itself closed under RLS.

DO $$
DECLARE
  rel text;
  relkind "char";
BEGIN
  FOREACH rel IN ARRAY ARRAY[
    'dol_employer_ranked',
    'carrier_research_queue',
    'f5500_base_staging',
    'f5500sf_staging',
    'edgar_former_staging',
    'edgar_ticker_staging',
    'ein_naics_staging',
    'ein_ntee_staging',
    'irs_bmf_staging',
    'usaspending_staging'
  ]
  LOOP
    SELECT c.relkind INTO relkind
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = rel;

    IF relkind IS NULL THEN
      CONTINUE;
    END IF;

    -- RLS applies to ordinary tables and partitioned tables. Materialized
    -- views cannot enable RLS; revoke client grants instead.
    IF relkind IN ('r', 'p') THEN
      EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', rel);
    END IF;

    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC, anon, authenticated', rel);
    IF relkind = 'm' THEN
      EXECUTE format('GRANT SELECT ON TABLE public.%I TO service_role', rel);
    ELSE
      EXECUTE format('GRANT ALL ON TABLE public.%I TO service_role', rel);
    END IF;
  END LOOP;
END $$;

-- Pin search_path on every non-extension function in public so a caller
-- cannot hijack unqualified names via a mutable search_path.
DO $$
DECLARE
  fn record;
BEGIN
  FOR fn IN
    SELECT p.oid::regprocedure AS sig, p.prokind
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.prokind IN ('f', 'p')
      AND NOT EXISTS (
        SELECT 1
        FROM pg_depend d
        WHERE d.objid = p.oid
          AND d.deptype = 'e'
      )
  LOOP
    IF fn.prokind = 'p' THEN
      EXECUTE format('ALTER PROCEDURE %s SET search_path = public, pg_temp', fn.sig);
    ELSE
      EXECUTE format('ALTER FUNCTION %s SET search_path = public, pg_temp', fn.sig);
    END IF;
  END LOOP;
END $$;

-- queue_carrier_research is intentionally public: the signed-out and signed-in
-- employer typeahead calls it. Recreate with input checks, a pinned
-- search_path, and no table access for anon/authenticated.
CREATE OR REPLACE FUNCTION public.queue_carrier_research(p_employer_name_norm text)
RETURNS void
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $function$
DECLARE
  norm text;
BEGIN
  norm := lower(trim(coalesce(p_employer_name_norm, '')));
  IF length(norm) < 2 OR length(norm) > 200 THEN
    RETURN;
  END IF;

  -- Only queue employers that already exist in the master list. This keeps
  -- the public RPC from inserting arbitrary keys.
  IF NOT EXISTS (
    SELECT 1
    FROM public.employer_benefit_master m
    WHERE m.employer_name_norm = norm
  ) THEN
    RETURN;
  END IF;

  INSERT INTO public.carrier_research_queue (employer_name_norm)
  VALUES (norm)
  ON CONFLICT (employer_name_norm) DO UPDATE
    SET request_count = public.carrier_research_queue.request_count + 1,
        last_requested_at = now()
    WHERE NOT public.carrier_research_queue.resolved;
END;
$function$;

REVOKE ALL ON FUNCTION public.queue_carrier_research(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.queue_carrier_research(text) TO anon, authenticated, service_role;
