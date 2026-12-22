-- Alias layer for the instant employer lookup.
--
-- WHY: trigram similarity handles spelling variants ("Walmart" ~ "Wal-Mart")
-- but NOT semantic renames where the brand a user types shares no letters with
-- the entity that actually files the benefit plan:
--   "Peacock"      -> NBCUniversal -> Comcast (the plan sponsor)
--   "Cal State LA" -> California State University (systemwide plan)
--   "Google"       -> Alphabet
-- Those must be mapped explicitly. This tiny table does that; the search RPC
-- rewrites the query's normalized form through it BEFORE matching, so the hit
-- is still a single indexed Postgres round-trip (stays "snappy as fuck").
CREATE TABLE IF NOT EXISTS public.employer_benefit_aliases (
  alias_norm text PRIMARY KEY,      -- lowercased, punctuation-stripped user input
  canonical_norm text NOT NULL,     -- must match an employer_benefit_facts.employer_name_norm
  note text
);
ALTER TABLE public.employer_benefit_aliases ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "aliases publicly readable" ON public.employer_benefit_aliases;
CREATE POLICY "aliases publicly readable"
  ON public.employer_benefit_aliases FOR SELECT USING (true);

-- Alias-aware search: exact-norm -> alias-resolved exact -> trigram fuzzy.
CREATE OR REPLACE FUNCTION public.search_employer_benefit_facts(q text)
RETURNS SETOF public.employer_benefit_facts
LANGUAGE sql STABLE AS $$
  WITH norm AS (
    SELECT lower(regexp_replace(q, '[^a-zA-Z0-9 ]', '', 'g')) AS n
  ),
  resolved AS (
    SELECT COALESCE(a.canonical_norm, norm.n) AS n
    FROM norm LEFT JOIN public.employer_benefit_aliases a ON a.alias_norm = norm.n
  )
  SELECT f.* FROM public.employer_benefit_facts f, resolved
  WHERE f.employer_name_norm = resolved.n
     OR f.employer_name_norm % resolved.n
  ORDER BY (f.employer_name_norm = resolved.n) DESC,
           similarity(f.employer_name_norm, resolved.n) DESC
  LIMIT 3;
$$;

-- Seed the aliases that resolve to employers ALREADY in the facts table.
INSERT INTO public.employer_benefit_aliases (alias_norm, canonical_norm, note) VALUES
  ('peacock',          'comcast',                     'Peacock is an NBCUniversal streaming brand; NBCUniversal is a Comcast subsidiary (plan sponsor)'),
  ('nbcuniversal',     'comcast',                     'NBCUniversal is a Comcast subsidiary'),
  ('nbc universal',    'comcast',                     'NBCUniversal is a Comcast subsidiary'),
  ('nbc',              'comcast',                     'NBC is part of NBCUniversal / Comcast'),
  ('cal state la',     'california state university',  'Cal State LA is a California State University campus (systemwide plan)'),
  ('csula',            'california state university',  'Cal State LA campus'),
  ('cal state',        'california state university',  'CSU systemwide plan'),
  ('la county',        'los angeles county',          'common shorthand'),
  ('att',              'att',                          'no-op keeps AT&T canonical after punctuation strip'),
  ('alphabet',         'google',                      'Alphabet is Google''s parent'),
  ('meta platforms',   'meta',                        'Meta Platforms = Meta'),
  ('facebook',         'meta',                         'Facebook rebranded to Meta')
ON CONFLICT (alias_norm) DO UPDATE
  SET canonical_norm = EXCLUDED.canonical_norm, note = EXCLUDED.note;
