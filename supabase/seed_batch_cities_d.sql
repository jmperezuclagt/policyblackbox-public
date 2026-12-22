-- Hand-verified seed rows for employer_benefit_facts — Batch: cities D
-- Sector: government_city_county
-- Each fetched from its primary .gov / official benefits-page / plan source in
-- this session (2026-07-15) — not fabricated. Raw source text per employer:
-- supabase/employer_benefit_research/<slug>/source.md
-- Landed: City of Madison (WI), City of Durham (NC), City of Winston-Salem (NC),
--         City of Scottsdale (AZ), City of Chesapeake (VA), City of Reno (NV).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('City of Madison', 'city of madison', 'government_city_county',
   'The Hartford', 'salary_multiple',
   10000, 200000, 1.0,
   'Basic group term life = employee''s highest annual salary of record rounded to the next highest thousand, minimum $10,000, maximum $200,000. Wisconsin public-employer group life program (ETF/Hartford). Plan includes Basic Accidental Death & Dismemberment alongside Basic Life.',
   true,
   true, 2.0, 400000, 'Supplemental EMPLOYEE-ELECTED as a multiple of highest annual salary: 50% (max $100,000), 100% (max $200,000), or 200% (max $400,000). Supplemental AD&D also available. Enroll within 30 days of hire.',
   NULL, true,
   'https://www.cityofmadison.com/human-resources/benefits/life-insurance', 'high', 'seed'),

  ('City of Durham', 'city of durham', 'government_city_county',
   'OneAmerica (American United Life Insurance Company)', 'salary_multiple',
   NULL, 250000, NULL,
   'City of Durham buys Basic Term Life on employees'' lives at no cost; Basic Life benefit is "up to a maximum of $250,000" and Basic AD&D "up to a maximum of $250,000" (bundled at the same amount). Benefits reduce to 65% at age 70 and 50% at age 75. The salary multiple that produces the benefit before the $250,000 cap is not stated on the fetched 2021-2022 Employee Benefits Guide — only the maximum is documented, so salary_multiple is left NULL.',
   true,
   true, 5.0, 500000, 'Voluntary Life & AD&D EMPLOYEE-ELECTED: max $500,000 not to exceed 5x annual salary.',
   NULL, NULL,
   'https://www.durhamnc.gov/DocumentCenter/View/37824/Employee-Benefits-Guide-2021--2022-PDF', 'high', 'seed'),

  ('City of Winston-Salem', 'city of winston salem', 'government_city_county',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic life insurance = one times the employee''s annual salary, provided automatically by the City. No salary cap stated on the fetched Insurance page. Carrier and AD&D bundling not specified on that page.',
   false,
   true, 3.0, NULL, 'Optional supplemental EMPLOYEE-ELECTED: 1x, 2x, or 3x annual salary, paid via payroll deduction. Dependent life ($1.35/pay period): spouse $10,000, dependent children (age 25 and under) $5,000 per child.',
   true, true,
   'https://www.cityofws.org/707/Insurance', 'high', 'seed'),

  ('City of Scottsdale', 'city of scottsdale', 'government_city_county',
   NULL, 'salary_multiple',
   15000, 500000, 1.0,
   'Basic life = one times annual salary, rounded to nearest $1,000, minimum $15,000, maximum $500,000; City pays 100% of premium. Certain age reductions apply. Separately, City-paid $200,000 business-travel life. Carrier for Basic Life not named on the fetched page (supplemental is via New York Life). AD&D on the basic plan is not mentioned on the fetched page.',
   false,
   true, 5.0, 300000, 'Supplemental EMPLOYEE-ELECTED via New York Life: employee max $300,000 (in $10,000 units), cannot exceed 5x annual salary; spouse/partner max $150,000 (ends at age 70); children max $10,000 (in $2,000 units; $500 max under 6 months).',
   true, true,
   'https://www.scottsdaleaz.gov/human-resources/benefits-services-programs/life-insurance', 'high', 'seed'),

  ('City of Chesapeake', 'city of chesapeake', 'government_city_county',
   'Securian Financial (Minnesota Life)', 'salary_multiple',
   NULL, NULL, 2.0,
   'City of Chesapeake participates in the Virginia Retirement System (VRS). VRS Basic Group Life = creditable compensation rounded up to the next highest thousand, then doubled (= 2x annual salary) for natural death, employer/VRS-paid. Accidental death pays an additional equal amount (effectively 4x salary total for accidental death). Administered by Securian Financial.',
   true,
   true, NULL, NULL, 'Optional life EMPLOYEE-ELECTED through Securian/Minnesota Life for employee, spouse, and dependent children; cost varies by coverage and age.',
   true, true,
   'https://www.varetire.org/benefits-and-programs/benefits/life-insurance/basic-group-life-insurance/', 'high', 'seed'),

  ('City of Reno', 'city of reno', 'government_city_county',
   NULL, 'tiered_by_classification',
   NULL, NULL, NULL,
   'City-paid basic life insurance varies by classification: general employees = 1x annual base salary; Director-level = 2x annual base salary. AD&D insurance included; fully City-paid. Figure quoted from the official City of Reno HR benefits page (direct automated fetch returned HTTP 403).',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.reno.gov/government/departments/human-resources/benefits', 'medium', 'seed')

ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_max_multiple = EXCLUDED.supplemental_max_multiple,
  supplemental_max_flat = EXCLUDED.supplemental_max_flat,
  supplemental_notes = EXCLUDED.supplemental_notes,
  spouse_life_available = EXCLUDED.spouse_life_available,
  child_life_available = EXCLUDED.child_life_available,
  source_url = EXCLUDED.source_url, confidence = EXCLUDED.confidence,
  verified_by = EXCLUDED.verified_by, verified_at = now();

-- Tier child rows for City of Reno (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'city of reno';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('General Employees', 'general|analyst|technician|officer|clerk|coordinator|specialist|worker', 'salary_multiple', NULL::integer, 1.0::numeric, NULL::integer, true, NULL::integer, 1, 'City-paid basic life = 1x annual base salary, AD&D included.'::text),
  ('Director-level', 'director|chief|executive|department head', 'salary_multiple', NULL::integer, 2.0::numeric, NULL::integer, true, NULL::integer, 2, 'City-paid basic life = 2x annual base salary, AD&D included.'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'city of reno';
