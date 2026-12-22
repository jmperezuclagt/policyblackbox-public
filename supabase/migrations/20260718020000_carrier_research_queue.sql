-- Usage-driven carrier research queue.
--
-- WHY: 389k of our 503k employers (IRS BMF nonprofits, USAspending contractors)
-- have NO carrier field in their source data at all
-- (IRS BMF is a tax-exemption registry, not a benefits filing). Manually
-- researching all of them is infeasible; most would come back genuinely
-- undisclosed. Instead: only research employers real users actually pick,
-- ranked by how often they're picked — the same agent-based verified-research
-- process used for the 2026-07-18 backfill (SCRAPE_HANDOFF.md), just queued
-- and run in batches instead of live in the request path.
--
-- The RPC that resolves an employer stays STABLE/read-only (fast path
-- untouched); queueing happens via this separate VOLATILE function, called
-- fire-and-forget from the client on selection — never blocks the UI.

CREATE TABLE IF NOT EXISTS public.carrier_research_queue (
  employer_name_norm text PRIMARY KEY REFERENCES public.employer_benefit_master(employer_name_norm),
  request_count       int NOT NULL DEFAULT 1,
  first_requested_at  timestamptz NOT NULL DEFAULT now(),
  last_requested_at   timestamptz NOT NULL DEFAULT now(),
  resolved            boolean NOT NULL DEFAULT false,
  resolved_at         timestamptz
);

CREATE INDEX IF NOT EXISTS carrier_research_queue_priority_idx
  ON public.carrier_research_queue (request_count DESC) WHERE NOT resolved;

CREATE OR REPLACE FUNCTION public.queue_carrier_research(p_employer_name_norm text)
 RETURNS void
 LANGUAGE sql
 VOLATILE
 SECURITY DEFINER
 SET search_path = public
AS $function$
  INSERT INTO public.carrier_research_queue (employer_name_norm)
  VALUES (p_employer_name_norm)
  ON CONFLICT (employer_name_norm) DO UPDATE
    SET request_count = carrier_research_queue.request_count + 1,
        last_requested_at = now()
  WHERE NOT carrier_research_queue.resolved;
$function$;

GRANT EXECUTE ON FUNCTION public.queue_carrier_research(text) TO anon, authenticated;
