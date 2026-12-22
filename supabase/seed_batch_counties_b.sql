-- Hand-verified seed rows for employer_benefit_facts — Batch: counties B
-- US counties, sector = 'government_city_county'. Each figure fetched from the
-- county's own .gov benefits page, official benefits-guide PDF, or union/plan
-- document in this session (2026-07-15) — not fabricated. Raw source text per
-- employer: supabase/employer_benefit_research/<slug>/source.md
-- Skipped (no citable primary dollar amount): Clark County NV, Tarrant County,
-- Wayne County MI, Suffolk County NY, Nassau County NY, Middlesex County MA,
-- Palm Beach County, Franklin County OH, Allegheny County, Hennepin County,
-- Mecklenburg County, Wake County, Fresno County, Bernalillo County,
-- Riverside County, San Bernardino County.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Harris County', 'harris county', 'government_city_county',
   'BlueCross BlueShield of Texas (Dearborn Life Insurance Company)', 'flat',
   30000, 30000, NULL,
   'Basic Life = flat $30,000 and Basic AD&D = flat $30,000, County-paid, automatic enrollment for benefit-eligible employees. Retirees $15,000. Dependent life provided at no cost: spouse $5,000 (+$5,000 AD&D), children to age 26 $2,000 (+$2,000 AD&D).',
   true,
   true, 3.0, 1000000, 'Optional/Voluntary Life & AD&D EMPLOYEE-ELECTED: 1x salary (max $150,000), 2x (max $300,000), or 3x (max $1,000,000), EOI required. Spouse up to $50,000; children $5,000-$20,000. Pre-tax coverage over $50,000 is taxable.',
   true, true,
   'https://benefitsathctx.com/financial/life-insurance/', 'high', 'seed'),

  ('Maricopa County', 'maricopa county', 'government_city_county',
   'Securian', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = 1x base salary and Basic AD&D = 1x base salary, no added cost, automatic default for newly benefit-eligible employees (Life group #70334, AD&D group #70335). Coverage over $50,000 is imputed taxable income.',
   true,
   true, NULL, NULL, 'Additional Life and Additional AD&D and Dependent Life EMPLOYEE-ELECTED through Securian.',
   true, NULL,
   'https://www.maricopa.gov/6659/Life-Insurance', 'high', 'seed'),

  ('Miami-Dade County', 'miami dade county', 'government_city_county',
   'Minnesota Life Insurance Company', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = annual adjusted base salary (1x), County-paid, automatic for all benefit-eligible employees. Group AD&D = annual adjusted base salary if accidental death. Coverage over $50,000 may be taxable.',
   true,
   true, 8.0, 2000000, 'Optional employee life EMPLOYEE-ELECTED: 1x-8x annual adjusted base salary up to $2,000,000; new hires may elect 1x-3x (max $500,000) without EOI. Spouse/domestic partner $10,000; each child $10,000.',
   true, true,
   'https://www.miamidade.gov/global/humanresources/benefits/life-insurance-and-beneficiaries.page', 'high', 'seed'),

  ('Dallas County', 'dallas county', 'government_city_county',
   'The Standard', 'salary_multiple',
   20000, 50000, NULL,
   'Basic Term Life based on annual salary (as of prior December 31 or hire date), County-paid, floor $20,000 and cap $50,000. Basic AD&D equals the basic life amount. Coverage reduces at age 70. Salary multiple not stated explicitly on the page (amount = annual salary within the $20,000-$50,000 band).',
   true,
   true, 2.0, NULL, 'Optional Term Life & AD&D EMPLOYEE-ELECTED for employee and spouse at 1/2x, 1x, or 2x annual salary, subject to medical underwriting.',
   true, NULL,
   'https://www.dallascounty.org/departments/hr/employee-benefits/life-insurance.php', 'high', 'seed'),

  ('King County', 'king county', 'government_city_county',
   NULL, 'tiered_by_classification',
   25000, 200000, 1.0,
   'Basic Life & Basic AD&D, County-paid, automatic. Regular employees, full-time Transit ATU 587, and Deputy Sheriff benefit groups: basic life = base annual salary to a maximum of $200,000, with basic AD&D at the same amount. Part-time Transit ATU 587 employees: basic life $25,000 and basic AD&D $25,000. Additional life/AD&D electable for self, spouse/domestic partner, children.',
   true,
   true, NULL, NULL, 'Additional (supplemental) life and AD&D EMPLOYEE-ELECTED for employee and eligible dependents.',
   true, true,
   'https://kingcounty.gov/legacy/audience/employees/benefits/your-benefits/life-disability-insurance.aspx', 'high', 'seed'),

  ('Broward County', 'broward county', 'government_city_county',
   'The Standard', 'flat',
   50000, 50000, NULL,
   'County-paid Basic Term Life = $50,000 and Basic AD&D = $50,000 for all benefit-eligible employees from first day in a benefit-eligible position.',
   true,
   true, NULL, 300000, 'Optional Term Life & AD&D EMPLOYEE-ELECTED up to $300,000 ($25,000 increments; up to $150,000 at hire without EOI). Spouse/domestic partner and child life available if employee elects at least $25,000 optional.',
   true, true,
   'https://www.broward.org/Benefits/Pages/LifeInsurance.aspx', 'high', 'seed'),

  ('Santa Clara County', 'santa clara county', 'government_city_county',
   NULL, 'flat',
   25000, 25000, NULL,
   'Basic Life = $25,000 for employees in most bargaining units; County pays 100% of the cost for full-time coded employees (part-time employees prorated). Amount confirmed from the County Employee Services Agency Life Insurance page (search-indexed; direct fetch returned 403).',
   true,
   true, NULL, NULL, 'Supplemental life EMPLOYEE-ELECTED, amounts based on bi-weekly salary, employee pays full premium.',
   NULL, NULL,
   'https://employeeservices.sccgov.org/employee-benefits/life-and-financial-benefits/life-insurance', 'medium', 'seed'),

  ('Bexar County', 'bexar county', 'government_city_county',
   'United of Omaha Life Insurance Company (Mutual of Omaha)', 'salary_multiple',
   NULL, 200000, 1.0,
   'Basic (County-provided): Employee life = 1x base salary up to $200,000; Employee AD&D = 1x base salary up to $200,000 (2025 Benefits Guide, Group #G000CB28).',
   true,
   true, NULL, NULL, 'Supplemental Term Life and AD&D EMPLOYEE-ELECTED for employee, spouse and dependent children through United of Omaha.',
   true, true,
   'https://www.bexar.org/DocumentCenter/View/43650/2025-Employee-Benefit-Guide', 'high', 'seed'),

  ('Alameda County', 'alameda county', 'government_city_county',
   'New York Life Insurance', 'flat',
   25000, 25000, NULL,
   'Basic Life up to $25,000, County-provided, automatic for eligible employees in active service. Exact amount varies by employment classification per the applicable MOU or Salary Ordinance ($25,000 is the standard/top amount).',
   false,
   true, NULL, NULL, 'Supplemental Life Insurance EMPLOYEE-ELECTED; separate Accidental Death & Dismemberment option available.',
   NULL, NULL,
   'https://hrs.alamedacountyca.gov/basic-life-insurance/', 'high', 'seed'),

  ('Sacramento County', 'sacramento county', 'government_city_county',
   'ReliaStar Life Insurance Company (Voya)', 'flat',
   15000, 15000, NULL,
   'Basic Group Term Life = $15,000 to all eligible employees at no cost, includes AD&D. Confirmed via County Personnel Services / Voya (ReliaStar) EYB Life document (search-indexed; direct fetch 403).',
   true,
   true, NULL, 600000, 'Supplemental voluntary life EMPLOYEE-ELECTED; coverage over $600,000 requires medical approval.',
   NULL, NULL,
   'https://personnel.saccounty.gov/Benefits/Documents/Voya_COS_EYB_Life_Final.pdf', 'medium', 'seed'),

  ('Fulton County', 'fulton county', 'government_city_county',
   'MetLife', 'flat',
   50000, 50000, NULL,
   'Basic Term Life and AD&D = $50,000 (employer provides). Mandatory enrollment; County pays 75% of cost, employee pays 25%. Reduces to $10,000 at retirement.',
   true,
   true, NULL, 300000, 'Supplemental term life EMPLOYEE-ELECTED in $25,000 increments up to $300,000. Dependent term life $10,000 for spouse and children.',
   true, true,
   'https://www.fultoncountyga.gov/-/media/For-Employees-Documents/2023-Open-Enrollment/Metlife---Life-Insurance-Benefits-Summary-2023.ashx', 'high', 'seed'),

  ('Travis County', 'travis county', 'government_city_county',
   NULL, 'flat',
   50000, 50000, NULL,
   'Basic Life = $50,000 and Basic AD&D = $50,000, paid by the County, automatic enrollment. Coverage begins first of the month after 28 calendar days of employment.',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.traviscountytx.gov/human-resources/jobs/benefits', 'high', 'seed'),

  ('Fairfax County', 'fairfax county', 'government_city_county',
   'The Standard', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = 1x annual salary, County-paid (administered by The Standard). Face value reduces to 65% at age 65/retirement and 30% at age 70. Basic AD&D not confirmed on the fetched page.',
   false,
   true, 4.0, NULL, 'Optional Life EMPLOYEE-ELECTED up to 4x annual salary, employee-paid.',
   NULL, NULL,
   'https://www.fairfaxcounty.gov/hr/life-insurance', 'high', 'seed'),

  ('Contra Costa County', 'contra costa county', 'government_city_county',
   'VOYA/ReliaStar Life Insurance Company', 'flat',
   10000, 10000, NULL,
   '$10,000 County-paid Term Life for employees (permanent status 20/40 or greater, enrolled in health/dental), per bargaining unit / MOU / Management Resolution. Management classes may receive different amounts by resolution. Basic AD&D not confirmed on the fetched page.',
   false,
   true, NULL, 500000, 'Voluntary supplemental life EMPLOYEE-ELECTED $20,000-$500,000 through VOYA/ReliaStar.',
   NULL, NULL,
   'https://www.contracosta.ca.gov/1355/Life-Insurance-Programs', 'high', 'seed'),

  ('Oakland County', 'oakland county', 'government_city_county',
   'Unum', 'salary_multiple',
   NULL, 400000, 1.0,
   'Standard basic life = 1x annual benefit salary at no cost (administered through Unum). Employees may select one of four levels of group term life up to a maximum of $400,000. Amount decreases beginning at age 70. Confirmed from County HR FMLA/Disability/Life page (search-indexed; direct fetch 403).',
   true,
   true, NULL, 400000, 'Optional group term life EMPLOYEE-ELECTED, four levels, up to $400,000 maximum.',
   NULL, NULL,
   'https://www.oakgov.com/government/human-resources/benefits/disability', 'medium', 'seed'),

  ('Hillsborough County', 'hillsborough county', 'government_city_county',
   NULL, 'flat',
   20000, 20000, NULL,
   'Basic Life Insurance = $20,000 provided to employees (Benefits at a Glance). Carrier and AD&D detail not specified on the page.',
   false,
   true, NULL, NULL, 'Additional life insurance EMPLOYEE-ELECTED for employees and dependents.',
   NULL, NULL,
   'https://hcfl.gov/about-hillsborough/jobs-and-benefits/benefits/benefits-at-a-glance', 'high', 'seed'),

  ('Cuyahoga County', 'cuyahoga county', 'government_city_county',
   'Medical Mutual Life', 'flat',
   30000, 30000, NULL,
   'Basic Life & AD&D, County-paid = $30,000 (effective 2024) per eligible full-time employee, unless other benefits apply through a union contract. Dependent life: spouse $1,000, each eligible dependent to age 26 $500.',
   true,
   true, NULL, 500000, 'Supplemental life EMPLOYEE-ELECTED in $10,000 increments up to $500,000 (guaranteed issue $500,000 under age 65, $20,000 ages 65-69).',
   true, true,
   'https://cuyahogacounty.gov/employee-benefits/life-and-accidental-insurance', 'high', 'seed'),

  ('Salt Lake County', 'salt lake county', 'government_city_county',
   'The Standard', 'flat',
   50000, 50000, NULL,
   'Basic Life = $50,000 (up to age 70) at no cost, automatic enrollment. Additional $50,000 Line of Duty benefit and $10,000 Accidental Death benefit provided at no extra cost.',
   true,
   true, NULL, NULL, 'Supplemental life EMPLOYEE-ELECTED in addition to the $50,000 basic coverage.',
   NULL, NULL,
   'https://www.saltlakecounty.gov/human-resources/benefits/enroll-in-benefits/life-insurance--disability/', 'high', 'seed'),

  ('Montgomery County', 'montgomery county', 'government_city_county',
   'MetLife', 'salary_multiple',
   NULL, 200000, 1.0,
   'Montgomery County, Maryland. Basic Term Life = 1x basic annual earnings up to $200,000, County-paid (MetLife, effective 1/1/2019); reduces to 65% of pre-65 face value at age 65. AD&D: work-related 8x basic annual earnings up to $600,000; non-work-related 4x up to $300,000. Business Travel Accident $100,000 (common carrier) / $50,000 (other).',
   true,
   true, 8.0, 1000000, 'Optional term life EMPLOYEE-ELECTED in amounts of 1x-8x basic annual earnings up to $1,000,000.',
   NULL, NULL,
   'https://www.montgomerycountymd.gov/office-human-resources/health-insurance/employee-health/employee-life-insurance', 'high', 'seed'),

  ('New York City (Kings County)', 'new york city kings county', 'government_city_county',
   NULL, 'salary_multiple',
   15000, 50000, 1.0,
   'City of New York (covers Kings County/Brooklyn and all boroughs). Management Benefits Fund basic life, City-paid. Active members under 65: 1x annual salary, minimum $15,000 and maximum $50,000. Ages 65-69: 66 2/3% of salary (min $10,000/max $34,000). Age 70+: 50% of salary (min $7,500/max $25,000). Retirees $5,000. AD&D bundled with basic life. Confirmed from NYC OLR Management Benefits Fund page (search-indexed; direct fetch 403). Note: covers management/non-union employees; unionized employees'' life benefits are set by their welfare funds.',
   true,
   true, NULL, NULL, 'Optional/supplemental life and AD&D available via the Management Benefits Fund and union welfare funds.',
   NULL, NULL,
   'https://www.nyc.gov/site/olr/mbf/mbf-basic-life-and-add-insurance.page', 'medium', 'seed'),

  ('Orange County', 'orange county', 'government_city_county',
   'The Hartford', 'tiered_by_classification',
   50000, 100000, NULL,
   'Orange County, California. Life/AD&D varies by bargaining unit. OCEA-represented County, Court, Fire Authority and Law Library members: $50,000 effective 1/1/2026 (doubled from $25,000). Orange County Managers Association: $100,000 basic life at no cost. Orange County Attorneys Association: $100,000 basic life at no cost. Administered by The Hartford.',
   true,
   true, NULL, NULL, 'Voluntary additional life insurance available for employee and dependents.',
   NULL, NULL,
   'https://hrs.oc.gov/employee.benefits', 'high', 'seed')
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

-- ── Tier child rows for tiered_by_classification employers ──────────────────

-- King County (WA)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'king county';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Part-time Transit ATU 587', 'part-time transit|part time transit|atu 587 part', 'flat', 25000, NULL::numeric, NULL::integer, true, 25000::integer, 1, 'Part-time Transit ATU 587: basic life $25,000, basic AD&D $25,000.'),
  ('Regular / full-time Transit ATU 587 / Deputy Sheriff', 'deputy sheriff|transit|atu 587|regular|full-time', 'salary_multiple', NULL::integer, 1.0, 200000, true, NULL::integer, 2, 'Base annual salary to a maximum of $200,000; basic AD&D at the same amount.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'king county';

-- Orange County (CA)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'orange county';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('OCEA-represented (County/Court/Fire/Law Library)', 'ocea|clerk|technician|assistant|specialist|analyst|worker|deputy clerk', 'flat', 50000, NULL::numeric, NULL::integer, true, 50000::integer, 1, 'OCEA-represented members: Life/AD&D $50,000 effective 1/1/2026 (was $25,000).'),
  ('Manager', 'manager|management|director|administrator|chief', 'flat', 100000, NULL::numeric, NULL::integer, true, 100000::integer, 2, 'Orange County Managers Association: $100,000 basic life/AD&D at no cost.'),
  ('Attorney', 'attorney|counsel|deputy district attorney|public defender|lawyer', 'flat', 100000, NULL::numeric, NULL::integer, true, 100000::integer, 3, 'Orange County Attorneys Association: $100,000 basic life/AD&D at no cost.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'orange county';
