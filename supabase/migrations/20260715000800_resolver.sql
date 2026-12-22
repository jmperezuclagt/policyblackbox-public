-- The unified resolver: ONE function that answers "what basic life / AD&D does
-- this employer provide?" for ANY employer name, by waterfalling through every
-- source we have, best-first, and always returning a labeled answer + confidence
-- instead of a blank. This is the robust front door for the whole database.
--
-- Waterfall (highest confidence first):
--   1. VERIFIED figure  — employer_benefit_master resolved_life (levels/web/SPD),
--      via alias + exact + trigram match. confidence high/medium.
--   2. CARRIER known    — even with no amount, DOL Schedule A names the underwriter.
--   3. ESTIMATE         — BLS x-size/sector formula, sharpened by the employer's
--      own premium-per-covered-life when we have a Schedule A filing. confidence low.
-- Every branch also returns the carrier when known and a human basis string.

-- premium-per-covered-life per employer (coverage-generosity signal from Sch A)
ALTER TABLE public.employer_benefit_master ADD COLUMN IF NOT EXISTS premium_per_life numeric;
UPDATE public.employer_benefit_master m SET premium_per_life = s.ppl
FROM (
  SELECT regexp_replace(lower(regexp_replace(employer_name,'\y(inc|llc|corp|corporation|company|co|lp|llp|na|the|and consolidated subsidiaries|holding|holdings|group)\y','','gi')),'[^a-z0-9]','','g') nm,
         max(total_premiums/NULLIF(persons_covered,0)) ppl
  FROM public.employer_carriers
  WHERE covers_life AND persons_covered BETWEEN 50 AND 2000000 AND total_premiums > 0
  GROUP BY 1
) s
WHERE regexp_replace(m.employer_name_norm,'[^a-z0-9]','','g') = s.nm AND s.ppl BETWEEN 1 AND 5000;

CREATE OR REPLACE FUNCTION public.resolve_employer_benefit(q text, p_employees integer DEFAULT NULL)
RETURNS TABLE(
  employer_name text, matched boolean, resolved_life text, source text,
  carrier_name text, confidence text, basis text
) LANGUAGE plpgsql STABLE AS $$
DECLARE r public.employer_benefit_master; est public.benefit_estimator; car record; nq text;
BEGIN
  nq := lower(regexp_replace(q,'[^a-zA-Z0-9 ]','','g'));
  -- resolve alias, then best master match (exact norm, then trigram)
  nq := COALESCE((SELECT canonical_norm FROM public.employer_benefit_aliases WHERE alias_norm = nq), nq);
  SELECT * INTO r FROM public.employer_benefit_master m
    WHERE m.employer_name_norm = nq OR m.employer_name_norm % nq
    ORDER BY (m.employer_name_norm = nq) DESC, similarity(m.employer_name_norm, nq) DESC LIMIT 1;

  IF FOUND AND r.resolved_life IS NOT NULL THEN
    RETURN QUERY SELECT r.employer_name, true, r.resolved_life, r.resolved_source, r.carrier_name,
      CASE r.resolved_source WHEN 'v2_levels' THEN 'high' WHEN 'v1_web' THEN 'high' ELSE 'medium' END,
      'Verified from '||COALESCE(r.resolved_source,'source')||COALESCE(' ('||r.carrier_name||' underwrites)','');
    RETURN;
  END IF;

  -- no verified amount: get carrier from Schedule A + a sized estimate
  SELECT * INTO car FROM public.carrier_for_employer(q);
  SELECT * INTO est FROM public.estimate_benefit(COALESCE(r.sector,'private'), p_employees);
  RETURN QUERY SELECT
    COALESCE(r.employer_name, car.employer_name, q),
    false,
    CASE WHEN est.formula_type='salary_multiple'
         THEN est.salary_multiple||'x salary'||COALESCE(' (cap $'||est.cap||')','')||' (estimated)'
         ELSE '$'||est.flat_amount||' (estimated)' END,
    'estimate',
    car.carrier_name,
    'low',
    est.basis
    ||COALESCE('; underwriter per DOL Schedule A: '||car.carrier_name,'')
    ||COALESCE('; this employer''s premium ~$'||round(r.premium_per_life)||'/life/yr','');
END;
$$;
