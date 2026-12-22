-- search_employer_carriers previously returned only carrier name + persons
-- covered. employer_carriers.total_premiums (from the same DOL Schedule A
-- filings) was sitting unused -- a real, filed premium-per-covered-life
-- figure that can sanity-check paystub-derived coverage estimates against
-- the actual employer's plan, instead of trusting the paystub math alone.
--
-- Coverage is thin (7,138 of 168,864 covers_life rows have total_premiums,
-- ~4%) -- premium_per_life is NULL whenever a filing didn't report premium,
-- so this only ever adds a signal, never removes one; callers must treat
-- NULL as "no benchmark available", not "zero".
DROP FUNCTION IF EXISTS public.search_employer_carriers(text);

CREATE OR REPLACE FUNCTION public.search_employer_carriers(q text)
RETURNS TABLE(
  employer_name text,
  carrier_name text,
  filings bigint,
  persons_covered integer,
  latest_year integer,
  city text,
  state text,
  total_premiums numeric,
  premium_per_life numeric
)
LANGUAGE sql STABLE AS $$
  SELECT
    employer_name,
    carrier_name,
    count(*) AS filings,
    max(persons_covered) AS persons_covered,
    max(plan_year) AS latest_year,
    min(city) AS city,
    min(state) AS state,
    sum(total_premiums) AS total_premiums,
    round(sum(total_premiums) / NULLIF(max(persons_covered), 0), 2) AS premium_per_life
  FROM employer_carriers
  WHERE covers_life = true AND employer_name ILIKE '%' || q || '%'
  GROUP BY employer_name, carrier_name
  ORDER BY max(persons_covered) DESC NULLS LAST
  LIMIT 12
$$;
