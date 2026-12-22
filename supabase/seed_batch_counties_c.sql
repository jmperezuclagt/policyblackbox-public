-- Hand-verified seed rows for employer_benefit_facts — Batch: counties C
-- sector = government_city_county. Each figure fetched from the county's own
-- .gov page / benefits guide / plan certificate (or a search-engine-indexed
-- quote of that same official source where direct fetch was 403/404-blocked)
-- in this session (2026-07-15). Not fabricated. Raw source text per employer:
-- supabase/employer_benefit_research/<slug>/source.md
--
-- Landed (18): Pima, Milwaukee, Shelby (TN), Louisville Metro (Jefferson KY),
--   San Mateo, Ventura, San Joaquin, DeKalb (GA), Gwinnett, Prince William,
--   Anne Arundel, Pinellas, El Paso (TX), Hidalgo (TX), Snohomish, Pierce,
--   Multnomah, Jackson County (MO).
-- Skipped (7): Duval County/Jacksonville (amount varies by bargaining unit,
--   no published figure), Kern (only Superior Court amounts public, not the
--   County), Baltimore County (2026 guide fetch blocked, no figure obtained),
--   Marion County/Indianapolis (portal blocked, no figure), Lee County FL
--   (carrier=The Standard confirmed but no amount published), Bergen County NJ
--   (no county-specific figure; NJ SHBP/PERS group life not confirmed for the
--   county), Fairfield County CT (no county government exists — abolished 1960).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Pima County', 'pima county', 'government_city_county',
   'Securian Financial (Minnesota Life)', 'flat',
   50000, 50000, NULL,
   'Pima County provides $50,000 of Basic Life Insurance and Accidental Death & Dismemberment (AD&D) at no cost to eligible employees (per the FY2024/25 Benefits & Wellness Guide). Life insurance is administered through Securian.',
   true,
   true, 8.0, 500000, 'Supplemental (Voluntary) Life EMPLOYEE-ELECTED up to 8x salary, not to exceed $500,000; Voluntary AD&D up to 8x salary, not to exceed $1,000,000. Spouse Life: elect $10,000/$25,000/$50,000/$100,000. Child(ren) Life: $10,000/$15,000/$20,000. Premiums age-based.',
   true, true,
   'https://content.civicplus.com/api/assets/51ddf02e-0b06-4416-bcb9-7e88298f0f36', 'high', 'seed'),

  ('Milwaukee County', 'milwaukee county', 'government_city_county',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Milwaukee County Basic Life = up to 1x annual salary (on record as of end of the previous calendar year), rounded up to the next $1,000. Figure from the County HR employee-benefits summary; the plan certificate PDF was fetch-blocked (403), so AD&D bundling could not be independently confirmed here.',
   false,
   true, NULL, NULL, 'Voluntary/supplemental and dependent life referenced but amounts not confirmed in the fetched summary.',
   NULL, NULL,
   'https://countyconnect.milwaukeecountywi.gov/files/county/human-resources/Benefits/2020BenefitsBookletFINALFORWEB120619002.pdf', 'medium', 'seed'),

  ('Shelby County (Tennessee)', 'shelby county tennessee', 'government_city_county',
   NULL, 'salary_multiple',
   NULL, 350000, 2.0,
   'Shelby County Government Basic Life = two times annual salary to a maximum of $350,000, for active full-time employees working 20+ hrs/week (cost shared between employee and employer per the County Life Insurance page). AD&D coverage exists per the same page; specific AD&D amount not stated.',
   true,
   true, NULL, 400000, 'Voluntary (Additional) Life EMPLOYEE-ELECTED $10,000-$400,000. Dependent Life: spouse $20,000-$100,000, children $10,000-$15,000.',
   true, true,
   'https://www.shelbycountytn.gov/2069/Life-Insurance', 'high', 'seed'),

  ('Louisville Metro Government', 'louisville metro government', 'government_city_county',
   NULL, 'salary_multiple',
   NULL, 50000, 1.0,
   'Louisville/Jefferson County Metro Government (consolidated city-county) Basic Life = 1x annual salary rounded up, not to exceed $50,000, County-paid. AD&D provided at the same rate as life. Figure from louisvilleky.gov HR summary-of-benefits (direct page fetch returned 403).',
   true,
   true, NULL, NULL, 'Employee and dependent (spouse/children) supplemental life available for purchase.',
   true, true,
   'https://louisvilleky.gov/government/human-resources/summary-benefits-coverage', 'medium', 'seed'),

  ('San Mateo County', 'san mateo county', 'government_city_county',
   'Standard Insurance Company', 'tiered_by_classification',
   9000, 50000, NULL,
   'County of San Mateo Basic Life & AD&D = $9,000 to $50,000 based on the terms of the employee''s MOU/Resolution (bargaining unit), County-paid. Spouse/domestic partner and each dependent child receive $2,000 Basic Life, County-paid. Per-MOU dollar amounts are not individually published on the fetched page, so no child tier rows are emitted.',
   true,
   true, NULL, 750000, 'Supplemental (Additional) Life EMPLOYEE-ELECTED up to $750,000 (employee), spouse/DP up to $250,000, child $10,000. Age-based post-tax rates.',
   true, true,
   'https://www.smcgov.org/hr/life-insurance', 'high', 'seed'),

  ('Ventura County', 'ventura county', 'government_city_county',
   'MetLife', 'flat',
   50000, 50000, NULL,
   'Ventura County: employees in the covered groups (Managers and listed represented groups) scheduled for and working at least 40 hours per pay period are automatically covered by a $50,000 group term life insurance / AD&D policy (2025 Benefit Plans Handbook, p.55). MetLife group policy #154209. Flexible-Benefits-only participants may instead have a small ($1,000) departmental death benefit; $50,000 is the standard County Basic Life.',
   true,
   true, 3.0, 1000000, 'Optional Life EMPLOYEE-ELECTED through MetLife: $10,000 or 1x/2x/3x base annual earnings (guaranteed issue up to $500,000 within first 90 days; up to $1,000,000 with underwriting). Optional Dependent Life: spouse $5,000/$10,000, each child $2,000/$5,000.',
   true, true,
   'https://vcportal.ventura.org/CEO/benefits/docs/py2025/2025_Benefit_Plans_Handbook-02.24.25.pdf', 'high', 'seed'),

  ('San Joaquin County', 'san joaquin county', 'government_city_county',
   'Voya', 'tiered_by_classification',
   1000, 10000, NULL,
   'San Joaquin County: County-paid Basic Life Insurance amount is graded by years of service — 1 year: $1,000; 3-5 years: $3,000; 5-10 years: $5,000; 10+ years: $10,000 (2025-2026 Open Enrollment Employee Guide, p.26). Automatic enrollment. Confidential units receive additional life per their unit. Basic AD&D not stated for the base benefit (AD&D applies to the optional Voya coverage), so has_add=false. Optional term life administered through Voya.',
   false,
   true, NULL, 200000, 'Optional Term Life (Voya) EMPLOYEE-ELECTED in $25,000 increments up to $200,000; guaranteed up to $100,000 if enrolled within first 30 days, EOI otherwise.',
   NULL, NULL,
   'https://www.sjgov.org/docs/default-source/human-resources-documents/benefits/links/2025-2026-open-enrollment-employee-guide-cv-final.pdf', 'high', 'seed'),

  ('DeKalb County', 'dekalb county', 'government_city_county',
   NULL, 'salary_multiple',
   25000, 250000, 2.25,
   'DeKalb County (Georgia) covers the full cost of Basic Term Life and AD&D. Basic Term Life = 2.25 times basic annual earnings, rounded to the next higher $1,000, subject to a maximum of $250,000 ($125,000 for part-time employees working 20-39 hrs/week). AD&D is provided equal to the Basic Term Life amount (2025/2026 OE Guide, p.20). flat_amount_low reflects the practical PT floor context; primary formula is the 2.25x multiple.',
   true,
   true, 4.0, 1000000, 'Supplemental Life & AD&D EMPLOYEE-ELECTED: 1x-4x basic annual earnings up to $1,000,000 ($500,000 part-time). Dependent Term Life: flat $5,000. Universal Life with long-term care also offered.',
   NULL, true,
   'https://yourdekalbbenefits.com/wp-content/uploads/2025/05/DeKalb-2025-OE-Guide-Active-FINAL2_050525.pdf', 'high', 'seed'),

  ('Gwinnett County', 'gwinnett county', 'government_city_county',
   NULL, 'salary_multiple',
   NULL, 300000, 3.0,
   'Gwinnett County (Georgia): County pays 100% of the cost for Basic Group Life Insurance and AD&D. Basic Life = three times the employee''s annual base salary, up to a maximum of $300,000, with matching AD&D. Figure from the Gwinnett County Active Employee Benefits Book (gwinnettcounty.com); direct booklet PDF fetch 404''d, so figure is a search-engine-indexed quote of the official County source.',
   true,
   true, NULL, NULL, 'Optional/supplemental life referenced in the County benefits book; amounts not captured here.',
   NULL, NULL,
   'https://www.gwinnettcounty.com/web/gwinnett/departments/hr/benefitsinformation', 'medium', 'seed'),

  ('Prince William County', 'prince william county', 'government_city_county',
   'Securian (Minnesota Life, VRS administrator)', 'salary_multiple',
   NULL, NULL, 2.0,
   'Prince William County (Virginia) provides Basic Group Life Insurance through the Virginia Retirement System (VRS) at no cost to full-time employees. Natural-death benefit = annual salary rounded up to the next $1,000, then doubled (i.e., 2x salary). Accidental death pays an additional equal amount (double for accidental). Figure from pwcva.gov benefits summary / VRS Basic Group Life program.',
   true,
   true, NULL, NULL, 'Optional life EMPLOYEE-ELECTED for employee, spouse, and dependent children (VRS Optional Group Life).',
   true, true,
   'https://www.pwcva.gov/department/human-resources/benefit-programs', 'medium', 'seed'),

  ('Anne Arundel County', 'anne arundel county', 'government_city_county',
   NULL, 'tiered_by_classification',
   10000, 100000, NULL,
   'Anne Arundel County (Maryland): Basic Life policy value ranges from $10,000 to $100,000 based on employment classification, provided by the County at no cost, and includes AD&D coverage (County employee-benefits page). Per-classification dollar breakdown is not published on the fetched page, so no child tier rows are emitted.',
   true,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.aacounty.org/personnel/employment-information/employee-benefits', 'high', 'seed'),

  ('Pinellas County', 'pinellas county', 'government_city_county',
   'Securian Financial (Minnesota Life)', 'salary_multiple',
   NULL, NULL, 1.0,
   'Pinellas County (Florida) provides Basic Group Term Life at no cost to permanent full-time employees (40 hrs/week) in an amount equal to annual salary rounded up to the next $1,000 (pro-rated for 20-39 hr/week employees). An AD&D provision applies to the employer-paid basic coverage. Age-based benefit reductions begin at 65. Carrier: Securian (Minnesota Life).',
   true,
   true, NULL, 250000, 'Supplemental Life EMPLOYEE-ELECTED in $5,000 increments up to $250,000; no EOI at initial eligibility if not exceeding 3x base salary. Age-based rates.',
   NULL, NULL,
   'https://pinellas.gov/life-insurance/', 'high', 'seed'),

  ('El Paso County', 'el paso county', 'government_city_county',
   'The Standard', 'flat',
   40000, 40000, NULL,
   'County of El Paso (Texas) provides $40,000 of Basic Life Insurance plus AD&D at no cost to eligible employees, through The Standard (County Life Insurance page). Spouses enrolled on the medical plan receive $2,000; children $500 (14 days-6 mo) / $1,000 (6 mo-age 26).',
   true,
   true, NULL, NULL, 'Additional/voluntary term life available for purchase; dependent coverage as noted.',
   true, true,
   'https://www.epcounty.com/763/Life-Insurance', 'high', 'seed'),

  ('Hidalgo County', 'hidalgo county', 'government_city_county',
   'MetLife', 'flat',
   30000, 30000, NULL,
   'Hidalgo County (Texas): employer provides Basic Life Insurance and AD&D in the amount of $30,000, through MetLife, at no cost to the employee (Hidalgo County Plan Benefits / MetLife certificate).',
   true,
   true, NULL, 2000000, 'Portable/convertible coverage available up to $2,000,000. Voluntary life referenced in the County benefits guidebook.',
   NULL, NULL,
   'https://www.hidalgocounty.us/DocumentCenter/View/35047/2167621', 'high', 'seed'),

  ('Snohomish County', 'snohomish county', 'government_city_county',
   'The Hartford', 'tiered_by_classification',
   40000, 60000, NULL,
   'Snohomish County (Washington): Basic Life / AD&D varies by classification (County Life Insurance page). Most employees (AFSCME, non-represented, WSNA, law-enforcement support, Sheriff commissioned, etc.): $60,000 Basic Life + $40,000 AD&D. Corrections Sergeants & Lieutenants: $40,000 Basic Life + $20,000 AD&D. Regular employees 35+ hrs/week covered automatically; 20-34 hrs pay reduced premium. Carrier: The Hartford.',
   true,
   true, NULL, NULL, 'Supplemental Life & AD&D EMPLOYEE-ELECTED for self and eligible dependents (employees working 20+ hrs/week).',
   true, true,
   'https://snohomishcountywa.gov/976/Life-Insurance', 'high', 'seed'),

  ('Pierce County', 'pierce county', 'government_city_county',
   'USAble Life', 'flat',
   25000, 25000, NULL,
   'Pierce County (Washington) provides all regular full-time employees a $25,000 Basic Life and AD&D policy at no cost, through USAble Life (Life & Disability Insurance page / Full-Time Life Benefit Summary). Regular part-time employees may enroll at a pro-rated cost. Direct benefit-summary PDF fetch was 403-blocked; figure from the County''s indexed benefit summary.',
   true,
   true, NULL, NULL, 'Supplemental life and AD&D available for purchase for employees and dependents.',
   NULL, NULL,
   'https://www.piercecountywa.gov/1155/Life-Disability-Insurance', 'medium', 'seed'),

  ('Multnomah County', 'multnomah county', 'government_city_county',
   'The Standard', 'tiered_by_classification',
   30000, 250000, NULL,
   'Multnomah County (Oregon): all benefit-eligible employees receive County-paid Basic Life through The Standard; amount varies by bargaining unit. Local 88 / JCSS / ONA / IUOE / IUPAT: $30,000 (no AD&D). Non-Represented, Dentists, Elected Officials & Staff, Pharmacists, Physicians, Prosecuting Attorneys, IBEW: 1x annual salary up to $250,000 (no AD&D). FOPPO: $30,000 + $100,000 AD&D. MCCDA: $50,000 + $50,000 AD&D. DSA (deputy sheriffs): 1x annual salary up to $250,000 + $100,000 AD&D.',
   true,
   true, NULL, NULL, 'Supplemental Life EMPLOYEE-ELECTED through The Standard (medical questionnaire may apply). Imputed income applies over $50,000.',
   NULL, NULL,
   'https://multco.us/info/basic-life-insurance', 'high', 'seed'),

  ('Jackson County (Missouri)', 'jackson county missouri', 'government_city_county',
   NULL, 'salary_multiple',
   25000, 250000, 1.0,
   'Jackson County (Missouri) provides Basic Term Life at 1x Basic Annual Earnings (maximum $250,000, not less than $25,000), with AD&D provided equal to the Basic Term Life benefit (County benefits summary, jacksoncountygov.com). Coverage over $50,000 is a taxable benefit.',
   true,
   true, NULL, NULL, 'Voluntary life EMPLOYEE-ELECTED via payroll deduction, choice of coverage amounts.',
   NULL, NULL,
   'https://www.jacksoncountygov.com/DocumentCenter/View/3244/Benefits', 'high', 'seed')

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

-- ---------------------------------------------------------------------------
-- Tier child rows for tiered_by_classification employers with concrete
-- per-class amounts (Snohomish, Multnomah, San Joaquin). San Mateo and
-- Anne Arundel are tiered but publish no per-class dollar breakdown, so no
-- child rows are emitted for them.
-- ---------------------------------------------------------------------------

DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'snohomish county';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Corrections Sergeants & Lieutenants', 'corrections sergeant|corrections lieutenant|corrections sgt', 'flat', 40000, NULL::numeric, NULL::integer, true, 20000::integer, 1, '$40,000 Basic Life + $20,000 AD&D'),
  ('All other employees', 'afscme|non-represented|wsna|deputy|sheriff|nurse|corrections officer', 'flat', 60000, NULL::numeric, NULL::integer, true, 40000::integer, 2, '$60,000 Basic Life + $40,000 AD&D (default for most units)')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'snohomish county';

DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'multnomah county';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Local 88 / JCSS / ONA / IUOE / IUPAT', 'local 88|ona|iuoe|iupat|nurse|operating engineer|painter', 'flat', 30000, NULL::numeric, NULL::integer, false, NULL::integer, 1, '$30,000 Basic Life, no AD&D'),
  ('FOPPO (probation/parole)', 'foppo|probation|parole', 'flat', 30000, NULL::numeric, NULL::integer, true, 100000::integer, 2, '$30,000 Basic Life + $100,000 AD&D'),
  ('MCCDA', 'mccda|community justice|corrections', 'flat', 50000, NULL::numeric, NULL::integer, true, 50000::integer, 3, '$50,000 Basic Life + $50,000 AD&D'),
  ('Non-Represented / professional / IBEW', 'non-represented|manager|director|dentist|pharmacist|physician|attorney|prosecuting|ibew|electrician|elected', 'salary_multiple', NULL::integer, 1.0, 250000::integer, false, NULL::integer, 4, '1x annual salary up to $250,000, no AD&D'),
  ('DSA (deputy sheriffs)', 'deputy sheriff|dsa|deputy|sheriff', 'salary_multiple', NULL::integer, 1.0, 250000::integer, true, 100000::integer, 5, '1x annual salary up to $250,000 + $100,000 AD&D')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'multnomah county';

DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'san joaquin county';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('1 year of service', NULL::text, 'flat', 1000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'County-paid basic life graded by years of service (not job title)'),
  ('3-5 years of service', NULL::text, 'flat', 3000, NULL::numeric, NULL::integer, false, NULL::integer, 2, NULL::text),
  ('5-10 years of service', NULL::text, 'flat', 5000, NULL::numeric, NULL::integer, false, NULL::integer, 3, NULL::text),
  ('10+ years of service', NULL::text, 'flat', 10000, NULL::numeric, NULL::integer, false, NULL::integer, 4, NULL::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'san joaquin county';
