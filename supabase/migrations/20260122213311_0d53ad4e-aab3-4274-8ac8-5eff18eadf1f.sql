-- Add additional columns needed for complete policy data
ALTER TABLE public.policies
ADD COLUMN IF NOT EXISTS accidental_death_benefit numeric,
ADD COLUMN IF NOT EXISTS natural_death_benefit numeric,
ADD COLUMN IF NOT EXISTS weekly_premium numeric,
ADD COLUMN IF NOT EXISTS payer_name text,
ADD COLUMN IF NOT EXISTS primary_beneficiary text,
ADD COLUMN IF NOT EXISTS secondary_beneficiary text,
ADD COLUMN IF NOT EXISTS is_accidental_only boolean DEFAULT false,
ADD COLUMN IF NOT EXISTS status text DEFAULT 'Active',
ADD COLUMN IF NOT EXISTS notes text;