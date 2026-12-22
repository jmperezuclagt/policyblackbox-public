-- Employer -> group life insurance carrier mappings, sourced from DOL Form 5500
-- Schedule A filings (plan years 2023-2025). One row per employer EIN, plan
-- number, carrier, and plan year.
CREATE TABLE IF NOT EXISTS public.employer_carriers (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ein text NOT NULL,
  employer_name text NOT NULL,
  plan_name text,
  plan_number text,
  city text,
  state text,
  zip text,
  business_code text,
  carrier_name text NOT NULL,
  carrier_ein text,
  carrier_naic_code text,
  contract_num text,
  covers_life boolean NOT NULL DEFAULT true,
  covers_health boolean NOT NULL DEFAULT false,
  persons_covered integer,
  total_premiums numeric,
  plan_year integer,
  date_received date,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (ein, plan_number, carrier_naic_code, contract_num, plan_year)
);

CREATE INDEX IF NOT EXISTS employer_carriers_ein_idx ON public.employer_carriers (ein);
CREATE INDEX IF NOT EXISTS employer_carriers_employer_name_idx
  ON public.employer_carriers USING gin (to_tsvector('english', employer_name));
CREATE INDEX IF NOT EXISTS employer_carriers_carrier_name_idx ON public.employer_carriers (carrier_name);
CREATE INDEX IF NOT EXISTS employer_carriers_state_idx ON public.employer_carriers (state);

ALTER TABLE public.employer_carriers ENABLE ROW LEVEL SECURITY;

-- Public reference data: readable by everyone, writable only via service role
DROP POLICY IF EXISTS "Employer carrier data is publicly readable" ON public.employer_carriers;
CREATE POLICY "Employer carrier data is publicly readable"
  ON public.employer_carriers FOR SELECT
  USING (true);
