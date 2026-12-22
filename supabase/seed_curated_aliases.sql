-- Curated SEMANTIC aliases — the ones pattern generation can't derive from the
-- string (a campus/brand/nickname that shares no reliable pattern with the plan
-- sponsor's canonical name). Reverse-engineered as "what would a real person
-- type to find this employer" and rolled up to the entity that actually files
-- the benefit plan.
--
-- SAFETY: each alias maps to exactly ONE canonical, and the canonical must
-- already exist as an employer_name_norm. Uses DO UPDATE because these are
-- authoritative curations. Re-runnable.
--
-- University SYSTEMS: campuses share a systemwide life/AD&D plan, so every
-- campus nickname rolls up to the system canonical (mirrors the existing
-- 'cal state la' -> 'california state university' precedent).

INSERT INTO public.employer_benefit_aliases (alias_norm, canonical_norm, note) VALUES
  -- University of California (systemwide plan)
  ('ucla',                'university of california', 'UC Los Angeles campus — UC systemwide plan'),
  ('uc los angeles',      'university of california', 'UCLA'),
  ('ucsd',                'university of california', 'UC San Diego campus'),
  ('uc san diego',        'university of california', 'UC San Diego'),
  ('uci',                 'university of california', 'UC Irvine campus'),
  ('uc irvine',           'university of california', 'UC Irvine'),
  ('ucb',                 'university of california', 'UC Berkeley campus'),
  ('uc berkeley',         'university of california', 'UC Berkeley'),
  ('ucsf',                'university of california', 'UC San Francisco campus'),
  ('uc san francisco',    'university of california', 'UC San Francisco'),
  ('ucsb',                'university of california', 'UC Santa Barbara campus'),
  ('uc santa barbara',    'university of california', 'UC Santa Barbara'),
  ('ucd',                 'university of california', 'UC Davis campus'),
  ('uc davis',            'university of california', 'UC Davis'),
  ('ucr',                 'university of california', 'UC Riverside campus'),
  ('uc riverside',        'university of california', 'UC Riverside'),
  ('ucsc',                'university of california', 'UC Santa Cruz campus'),
  ('uc santa cruz',       'university of california', 'UC Santa Cruz'),
  ('uc merced',           'university of california', 'UC Merced campus'),
  ('uc system',           'university of california', 'UC system'),
  ('university of california system', 'university of california', 'UC system'),
  -- Sports franchises file under a business entity that shares no letters with
  -- the team name — the exact case trigram can't bridge. Only the UNAMBIGUOUS
  -- team names are aliased; bare "gsw" is intentionally NOT mapped (it also fits
  -- Golden State Water, so the picker should show both and let the user choose).
  ('golden state warriors', 'gsw sports',             'Golden State Warriors file as GSW Sports LLC'),
  ('gs warriors',           'gsw sports',             'Golden State Warriors'),
  -- Common brand/parent rollups seen in early testing
  ('googles',             'google',                   'possessive typo'),
  ('the walt disney company', 'disney',               'legal name -> Disney'),
  ('walt disney',         'disney',                   'Walt Disney -> Disney'),
  ('disney world',        'disney',                   'Walt Disney World'),
  ('disneyland',          'disney',                   'Disneyland is a Disney property'),
  -- JPMorgan Chase — the pattern pre-pass had hijacked "jpm" for Jackson Paper
  -- Manufacturing (caught by evals/run_search_eval.py). NOTE: bare "chase" is a
  -- real employer_name_norm, so it cannot be an alias (invariant #3).
  ('jpm',                 'jpmorgan chase',           'JPMorgan Chase ticker/short form'),
  ('jpmorgan',            'jpmorgan chase',           'JPMorgan Chase'),
  ('jp morgan',           'jpmorgan chase',           'JPMorgan Chase'),
  ('jp morgan chase',     'jpmorgan chase',           'JPMorgan Chase'),
  -- Common misspellings surfaced by the search eval
  ('univeristy of texas', 'university of texas system', 'misspelling — UT systemwide plan'),
  -- Archdiocese of Los Angeles (IRS BMF ingest 2026-07-18). The archdiocese's
  -- school/parish employees roll up to the Education & Welfare Corporation as
  -- the closest employer entity in the DB; bare "archdiocese of los angeles"
  -- is NOT itself a norm (only the E&W and Funeral corps are), so aliasable.
  ('catholic archdiocese of los angeles', 'archdiocese of los angeles education welfare corporation', 'Archdiocese of LA'),
  ('catholic archdiocese of la',          'archdiocese of los angeles education welfare corporation', 'Archdiocese of LA'),
  ('la archdiocese',                      'archdiocese of los angeles education welfare corporation', 'Archdiocese of LA'),
  ('archdiocese of la',                   'archdiocese of los angeles education welfare corporation', 'Archdiocese of LA'),
  -- Don Bosco Technical Institute, Rosemead CA (IRS BMF ingest)
  ('bosco tech',       'don bosco technical institute', 'common short form'),
  ('don bosco tech',   'don bosco technical institute', 'common short form'),
  ('don bosco',        'don bosco technical institute', 'best-known Don Bosco employer in DB')
ON CONFLICT (alias_norm) DO UPDATE
  SET canonical_norm = EXCLUDED.canonical_norm, note = EXCLUDED.note;

-- PURGE: the pattern pre-pass's mechanical first-letter "acronyms" of <= 3
-- chars are mostly wrong (eel->Estes Express, nys->Nucor Yamato, jpm->Jackson
-- Paper, gsw->Golden State Water...). An exact alias match REWRITES the query,
-- so each wrong one hijacks a short search outright. Delete the whole class —
-- a missing alias degrades to trigram; the LLM generator re-derives the real
-- tickers (dal, itw, bah...) with actual knowledge. Curated rows above survive
-- (they're re-upserted by this same file).
DELETE FROM public.employer_benefit_aliases
 WHERE note = 'auto acronym/suffix alias' AND length(alias_norm) <= 3;
