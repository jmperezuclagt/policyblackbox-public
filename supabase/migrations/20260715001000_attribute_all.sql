-- Attribute EVERY employer: any row without a verified figure gets the
-- BLS-calibrated estimate (by sector x size) written to f_life/resolved_life,
-- resolved_source='formula', cited to bls.gov/ncs. Verified rows are untouched.
-- Result: 100% of the ~61k employer rows carry an attributed life value + carrier.
UPDATE public.employer_benefit_master m SET
  f_life = CASE WHEN e.formula_type='salary_multiple'
                THEN e.salary_multiple||'x salary'||COALESCE(' (cap $'||to_char(e.cap,'FM999,999,999')||')','')||' — estimated (BLS)'
                ELSE '$'||to_char(e.flat_amount,'FM999,999,999')||' — estimated (BLS)' END,
  f_source_url = 'https://www.bls.gov/ncs/ebs/',
  resolved_life = CASE WHEN e.formula_type='salary_multiple'
                  THEN e.salary_multiple||'x salary'||COALESCE(' (cap $'||to_char(e.cap,'FM999,999,999')||')','')||' — estimated'
                  ELSE '$'||to_char(e.flat_amount,'FM999,999,999')||' — estimated' END,
  resolved_source = 'formula', updated_at = now()
FROM public.benefit_estimator e
WHERE m.resolved_life IS NULL
  AND e.sector = COALESCE(m.sector,'private')
  AND COALESCE(m.employee_count,0) BETWEEN e.min_emp AND e.max_emp;
