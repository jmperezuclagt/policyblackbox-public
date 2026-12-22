-- Attach the underwriting carrier (from DOL Form 5500 Schedule A / employer_carriers)
-- to the master table. This lets us say WHO underwrites an employer's group life
-- even when the benefit AMOUNT isn't publicly disclosed -- raising confidence on
-- the long tail. Carrier is also queryable directly from employer_carriers for
-- all ~63k filers at lookup time, not just the rows pre-joined here.
ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS carrier_name text;

UPDATE public.employer_benefit_master m SET carrier_name = s.carrier
FROM (
  SELECT DISTINCT ON (nm) nm, carrier_name carrier FROM (
    SELECT regexp_replace(lower(regexp_replace(employer_name,'\y(inc|llc|corp|corporation|company|co|lp|llp|na|the|and consolidated subsidiaries|holding|holdings|group)\y','','gi')),'[^a-z0-9]','','g') nm,
           carrier_name, persons_covered
    FROM public.employer_carriers WHERE covers_life AND carrier_name IS NOT NULL AND carrier_name <> ''
  ) z ORDER BY nm, persons_covered DESC NULLS LAST
) s
WHERE regexp_replace(m.employer_name_norm,'[^a-z0-9]','','g') = s.nm AND m.carrier_name IS NULL;

-- Lookup carrier for ANY employer name straight from the 5500 filings.
CREATE OR REPLACE FUNCTION public.carrier_for_employer(q text)
RETURNS TABLE(employer_name text, carrier_name text, persons_covered integer, state text)
LANGUAGE sql STABLE AS $$
  WITH n AS (SELECT lower(regexp_replace(q,'[^a-zA-Z0-9 ]','','g')) x)
  SELECT c.employer_name, c.carrier_name, c.persons_covered, c.state
  FROM public.employer_carriers c, n
  WHERE c.covers_life AND c.carrier_name IS NOT NULL
    AND lower(regexp_replace(c.employer_name,'[^a-zA-Z0-9 ]','','g')) LIKE n.x || '%'
  ORDER BY c.persons_covered DESC NULLS LAST
  LIMIT 1;
$$;
