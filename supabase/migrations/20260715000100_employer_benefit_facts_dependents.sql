-- Widen employer_benefit_facts beyond Basic Life/AD&D: supplemental
-- (employee-elected) life, and dependent (spouse/child) coverage — the plan
-- usually OFFERS these as options even though (per estimate-benefits' own
-- rule) an election can never be assumed just from knowing the plan exists.
ALTER TABLE public.employer_benefit_facts
  ADD COLUMN IF NOT EXISTS supplemental_available boolean,
  ADD COLUMN IF NOT EXISTS supplemental_max_multiple numeric,     -- e.g. 4.0 (elect up to 4x salary)
  ADD COLUMN IF NOT EXISTS supplemental_max_flat integer,         -- e.g. 1000000 ($1M cap), when the plan caps in dollars not multiples
  ADD COLUMN IF NOT EXISTS supplemental_notes text,
  ADD COLUMN IF NOT EXISTS spouse_life_available boolean,
  ADD COLUMN IF NOT EXISTS spouse_life_amount_low integer,
  ADD COLUMN IF NOT EXISTS spouse_life_amount_high integer,
  ADD COLUMN IF NOT EXISTS spouse_life_employer_paid boolean,     -- auto/free vs employee must elect+pay
  ADD COLUMN IF NOT EXISTS child_life_available boolean,
  ADD COLUMN IF NOT EXISTS child_life_amount_low integer,
  ADD COLUMN IF NOT EXISTS child_life_amount_high integer,
  ADD COLUMN IF NOT EXISTS child_life_employer_paid boolean,
  ADD COLUMN IF NOT EXISTS dependent_notes text;

-- search_employer_benefit_facts already does SELECT f.* — new columns ride
-- along automatically, no function change needed.
