DROP FUNCTION IF EXISTS public.resolve_employer_benefit(text,integer);
CREATE OR REPLACE FUNCTION public.resolve_employer_benefit(q text, p_employees integer DEFAULT NULL)
RETURNS TABLE(
  employer_name text, matched boolean, resolved_life text, source text,
  carrier_name text, source_url text, confidence text, basis text
) LANGUAGE plpgsql STABLE AS $$
DECLARE r public.employer_benefit_master; est public.benefit_estimator; car record; nq text;
BEGIN
  nq := lower(regexp_replace(q,'[^a-zA-Z0-9 ]','','g'));
  nq := COALESCE((SELECT canonical_norm FROM public.employer_benefit_aliases WHERE alias_norm = nq), nq);
  SELECT * INTO r FROM public.employer_benefit_master m
    WHERE m.employer_name_norm = nq OR m.employer_name_norm % nq
    ORDER BY (m.employer_name_norm = nq) DESC, similarity(m.employer_name_norm, nq) DESC LIMIT 1;

  IF FOUND AND r.resolved_life IS NOT NULL AND r.resolved_source IN ('v1_web','v2_levels') THEN
    RETURN QUERY SELECT r.employer_name, true, r.resolved_life, r.resolved_source, r.carrier_name,
      COALESCE(r.v2_source_url, r.v1_source_url), 'high',
      'Verified from '||r.resolved_source||COALESCE(' ('||r.carrier_name||' underwrites)','');
    RETURN;
  END IF;

  SELECT * INTO car FROM public.carrier_for_employer(q);
  SELECT * INTO est FROM public.estimate_benefit(COALESCE(r.sector,'private'), p_employees);
  RETURN QUERY SELECT
    COALESCE(r.employer_name, car.employer_name, q), false,
    CASE WHEN est.formula_type='salary_multiple'
         THEN est.salary_multiple||'x salary'||COALESCE(' (cap $'||est.cap||')','')||' (estimated)'
         ELSE '$'||est.flat_amount||' (estimated)' END,
    'estimate', COALESCE(r.carrier_name, car.carrier_name), 'https://www.bls.gov/ncs/ebs/', 'low',
    est.basis||COALESCE('; underwriter per DOL Schedule A: '||COALESCE(r.carrier_name,car.carrier_name),'');
END;
$$;
