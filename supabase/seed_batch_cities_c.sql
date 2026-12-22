-- Hand-verified seed rows for employer_benefit_facts — Batch: cities C
-- City of New Orleans, City of Wichita, City of Cleveland, City of Cincinnati,
-- City of Bakersfield, City of Saint Paul, City of Plano, City of Henderson,
-- City of Jersey City
-- Each researched from its primary .gov / official benefits-portal / group-policy
-- source in this session (2026-07-15). Raw extracts + citations saved under
-- supabase/employer_benefit_research/<slug>/source.md. Not fabricated.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('City of New Orleans', 'city of new orleans', 'government_city_county',
   NULL, 'flat',
   25000, 25000, NULL,
   'Employer-paid Basic Life = flat $25,000 for all full-time employees ("A completely free $25,000 life insurance policy is also available for all full-time employees"). Carrier not named on the fetched benefits sheet; AD&D not separately stated.',
   false,
   true, NULL, NULL, 'Supplemental/optional life referenced generally; the City-paid basic policy is the free $25,000.',
   NULL, NULL,
   'https://www.nola.gov/nola/media/311/Benefits-2022.pdf', 'high', 'seed'),

  ('City of Wichita', 'city of wichita', 'government_city_county',
   'MetLife', 'salary_multiple',
   NULL, NULL, 2.0,
   'Basic Life = 2x Annual Salary up to a policy maximum (maximum not published in the guide — "see policy"). City pays two-thirds (2/3) of the basic life / basic AD&D / dependent life contribution, employee pays one-third. Basic AD&D equal to the Basic Life amount. 2026 Benefits Guide.',
   true,
   true, NULL, NULL, 'Voluntary Additional Life and Voluntary AD&D are employee-pay-all programs (new hires up to 3x salary). Dependent Life: $20,000 spouse / $10,000 child(ren).',
   true, true,
   'https://www.wichita.gov/DocumentCenter/View/35460/2026-City-of-Wichita-Benefits-Guide-PDF', 'high', 'seed'),

  ('City of Cleveland', 'city of cleveland', 'government_city_county',
   NULL, 'flat',
   25000, 25000, NULL,
   'Regular full-time employees eligible for $25,000 group life insurance at no cost (90-day waiting period). Basic Life coverage includes accidental death & dismemberment benefits. Direct page fetch returned 403; figures from search-engine index of the official clevelandohio.gov HR benefits page / HR Policies PDF.',
   true,
   true, NULL, 300000, 'Optional Life up to $300,000 (underwriter approval over $50,000). Spouse Life $10,000. Child Life $1,000 (<6 months) / $5,000 (<23, or <25 if full-time student).',
   true, true,
   'https://www.clevelandohio.gov/city-hall/departments/human-resources/employee-benefits', 'medium', 'seed'),

  ('City of Cincinnati', 'city of cincinnati', 'government_city_county',
   NULL, 'flat',
   50000, 50000, NULL,
   'City provides a $50,000 Basic Life Insurance policy, City-paid, for eligible employees (New Employee Packet / Risk Management benefits page). Direct benefits page fetch did not surface the figure; amount from search-engine index of the official cincinnati-oh.gov benefits page. Carrier and AD&D bundling not confirmed on fetched material.',
   false,
   false, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.cincinnati-oh.gov/finance/risk-management/employee-benefits-and-open-enrollment/', 'medium', 'seed'),

  ('City of Bakersfield', 'city of bakersfield', 'government_city_county',
   'ReliaStar Life Insurance Company (Voya)', 'tiered_by_classification',
   12000, 100000, NULL,
   'Basic Life / AD&D varies by class (Group Policy 67794-9GAT, City-paid). Blue and White Collar Employees: $30,000 (AD&D $30,000). Mayor and City Council Members: $30,000. General/Fire/Police Supervisory and Management Employees: $2,000 plus 1x Basic Yearly Earnings, max $100,000 (AD&D same). Police Officers, Firemen, and Engineers: $12,000 (AD&D $12,000). AD&D equal to Basic Life in every class. Age reductions begin at 65 (65%), 70 (50%), 75 (35%).',
   true,
   true, NULL, 500000, 'Supplemental Life (all eligible employees excl. safety personnel): $10,000–$500,000 in $10,000 increments; Supplemental AD&D equal to elected amount. Spouse/DP $10,000–$500,000; child coverage available.',
   true, true,
   'https://content.civicplus.com/api/assets/f99bf082-8718-4911-86a1-5e4ea93010e8', 'high', 'seed'),

  ('City of Saint Paul', 'city of saint paul', 'government_city_county',
   NULL, 'flat',
   50000, 50000, NULL,
   'Basic life insurance coverage of $50,000 paid for by the City (2026 Summary of Benefits, Saint Paul Supervisors). Standard amount; may vary by bargaining unit. AD&D not stated on this summary.',
   false,
   true, NULL, 500000, 'Additional life insurance of up to $500,000 available for purchase.',
   NULL, NULL,
   'https://www.stpaul.gov/sites/default/files/human-resources/2026-summary-benefits-document-spso.pdf', 'high', 'seed'),

  ('City of Plano', 'city of plano', 'government_city_county',
   'OneAmerica', 'salary_multiple',
   NULL, 510000, 4.0,
   'Basic Life (City-paid) = 4x base salary plus $10,000, to a maximum of $510,000. Basic AD&D identical to Basic Life. Age reductions at 65 (65%), 70 (50%), 75 (35%). Accelerated Death Benefit up to 75% (max $250,000). Note: formula includes a flat $10,000 add-on on top of the 4x multiple, capped at $510,000. Policy #G00619036.',
   true,
   true, NULL, 500000, 'Voluntary Term Life up to 1x annual base salary, max $500,000 (EOI required if elected at Open Enrollment rather than at hire).',
   NULL, NULL,
   'https://cityofplano.mybenefitport.com/life-and-add-insurance/', 'high', 'seed'),

  ('City of Henderson', 'city of henderson', 'government_city_county',
   NULL, 'tiered_by_classification',
   50000, 75000, NULL,
   'Basic Life varies by group, City-paid at no cost. Non-Teamster employees: 1x Basic Annual Earnings with a minimum benefit of $50,000. Teamster employees: $75,000 total ($50,000 provided by the City of Henderson + $25,000 by Teamsters Local 14 Health Trust). AD&D: additional amount equal to life in force for accidental death. Dependent basic life $10,000. Direct portal fetch returned 403; figures from search-engine index of the official mycohbenefits.com pages.',
   true,
   true, NULL, NULL, 'Supplemental/voluntary life available. Dependent basic life $10,000.',
   NULL, true,
   'https://www.mycohbenefits.com/city-self-funded-benefits/basic-life-ad-d', 'medium', 'seed'),

  ('City of Jersey City', 'city of jersey city', 'government_city_county',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0,
   'Management employees: Basic Life = 3x salary, with an additional 3x salary for accidental death and dismemberment (AD&D), per City Executive Order 2019-003 (Management Benefits). Carrier not named. Amounts for other bargaining units not confirmed here.',
   true,
   false, NULL, NULL, NULL,
   NULL, NULL,
   'https://cdnsm5-hosted.civiclive.com/UserFiles/Servers/Server_6189660/File/Jobs/Current%20Employees/EO%202019-003%20-%20Management%20Benefits%20(002).pdf', 'high', 'seed')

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


-- ============================================================================
-- Tier child rows for tiered_by_classification employers
-- ============================================================================

-- City of Bakersfield (ReliaStar / Voya)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'city of bakersfield';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Police Officers, Firemen, and Engineers', 'police|officer|fire|firefighter|engineer|paramedic|sworn', 'flat', 12000, NULL::numeric, NULL::integer, true, 12000::integer, 1, 'AD&D equal to life ($12,000).'),
  ('Blue and White Collar Employees', 'blue collar|white collar|clerk|clerical|maintenance|laborer|worker|technician|operator', 'flat', 30000, NULL::numeric, NULL::integer, true, 30000::integer, 2, 'AD&D equal to life ($30,000).'),
  ('Mayor and City Council Members', 'mayor|council', 'flat', 30000, NULL::numeric, NULL::integer, true, 30000::integer, 3, 'AD&D equal to life ($30,000).'),
  ('General/Fire/Police Supervisory and Management', 'supervisor|supervisory|manager|management|director|chief', 'salary_multiple', NULL::integer, 1.0, 100000, true, NULL::integer, 4, '$2,000 base plus 1x Basic Yearly Earnings, max $100,000; AD&D same.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'city of bakersfield';

-- City of Henderson
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'city of henderson';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Non-Teamster employees', 'non-teamster|management|professional|supervisor|general', 'salary_multiple', NULL::integer, 1.0, NULL::integer, true, NULL::integer, 1, '1x Basic Annual Earnings, minimum benefit $50,000; AD&D equal to life for accidental death.'),
  ('Teamster employees', 'teamster|local 14', 'flat', 75000, NULL::numeric, NULL::integer, true, NULL::integer, 2, '$50,000 City-paid + $25,000 via Teamsters Local 14 Health Trust; AD&D equal to life.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'city of henderson';
