-- Hand-verified seed rows for employer_benefit_facts — private universities batch D.
-- Each fetched from its primary .edu source in this session (2026-07) — not fabricated.
-- Full page content saved under supabase/employer_benefit_research/<university_slug>/source.md
INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Lehigh University', 'lehigh university', 'university',
   'Reliance Standard', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = one times the employee''s budgeted salary at the beginning of the plan year, employer-paid, automatic. Coverage over $50,000 is taxable imputed income. AD&D not described on this page (has_add recorded false pending confirmation).',
   false, true, 5.0, 1500000, 'Supplemental Life EMPLOYEE-ELECTED in increments of 1x-4x budgeted salary; combined max 5x salary up to $1,500,000. EOI may be required.',
   NULL, NULL,
   'https://hr.lehigh.edu/basic-and-supplemental-life-insurance', 'high', 'seed'),

  ('Villanova University', 'villanova university', 'university',
   'Lincoln Financial', 'salary_multiple',
   50000, 250000, 1.0,
   'Basic Life = the greater of $50,000 or 1x salary, up to a maximum of $250,000, no cost to full-time faculty/staff, automatic. Employee may instead elect a flat $50,000 to avoid imputed-income tax. Reduces 50% at age 70. Basic AD&D bundled: beneficiary receives an additional accidental-death benefit equal to the Basic Life amount, at no cost.',
   true, true, NULL, 1250000, 'Supplemental Life EMPLOYEE-ELECTED in $10,000 increments up to $1,250,000 (EOI over $300,000 for new hires). Dependent life: spouse $25,000/$50,000; children $10,000 ($500 under 6 months).',
   true, true,
   'https://www.villanova.edu/university/human-resources/benefits/life-insurance.html', 'high', 'seed'),

  ('Southern Methodist University', 'southern methodist university', 'university',
   'Standard Insurance Company (The Standard)', 'salary_multiple',
   10000, 750000, 1.5,
   'Basic Group Life = 1-1/2 times annual base salary (rounded up to next $1,000), max $750,000, employer-paid, automatic for regular full-time and part-time faculty/staff. Age-based reductions begin at 65. Postdoctoral Fellows receive a flat $10,000 (reflected as flat_amount_low). Policy #750966. AD&D bundling referenced in a separate Life/AD&D guide but not quantified here (has_add recorded false pending confirmation).',
   false, true, NULL, NULL, 'Supplemental Life EMPLOYEE-ELECTED via separate SMU HR page.',
   NULL, NULL,
   'https://www.smu.edu/BusinessFinance/HR/BenefitsAndWellness/HealthAndOtherBenefits/Employee-Basic-Group-Life-Insurance', 'high', 'seed'),

  ('Baylor University', 'baylor university', 'university',
   'Aflac', 'salary_multiple',
   50000, 100000, 1.0,
   'Basic Term Life (Baylor-paid) = 1x salary with a minimum of $50,000 and a maximum of $100,000 (2026), automatic for regular full-time faculty/staff. Dependent coverage: spouse $2,000, each eligible child $2,000. AD&D not described on this page (has_add recorded false pending confirmation).',
   false, true, NULL, NULL, 'Voluntary Supplemental life offered via separate Insurance Offerings page.',
   true, true,
   'https://hr.web.baylor.edu/benefits-advantages/insurance-offerings/employer-provided-insurances', 'high', 'seed'),

  ('Syracuse University', 'syracuse university', 'university',
   'MetLife', 'tiered_by_classification',
   10000, 50000, NULL,
   'University-paid Basic Term Life flat by classification: Staff $10,000; Faculty $50,000, no cost, automatic for all benefits-eligible employees. At age 65 reduces to $6,500 (staff) / $32,500 (faculty) while active; $3,000 upon retirement. AD&D handled on a separate page, not quantified here (has_add recorded false pending confirmation).',
   false, true, 10.0, 2000000, 'Supplemental Life EMPLOYEE-ELECTED in increments of 1x-10x annual salary, max $2,000,000. Statement of Health required over $250,000.',
   NULL, NULL,
   'https://hr.syr.edu/benefits/life-and-disability/life-insurance/', 'high', 'seed'),

  ('American University', 'american university', 'university',
   'The Hartford', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life = one times annual salary, AU pays entire cost, automatic enrollment. Basic AD&D bundled: beneficiary receives an additional amount if death is due to a covered accident. Coverage over $50,000 subject to imputed-income tax.',
   true, true, 5.0, 1500000, 'Optional Life EMPLOYEE-ELECTED 1x-5x base salary (max $1.5M); spouse/DP $10K-$100K; children $1K-$10K; optional AD&D 1x-10x (max $500K).',
   true, true,
   'https://www.american.edu/hr/benefits/health/life.cfm', 'high', 'seed'),

  ('George Washington University', 'george washington university', 'university',
   NULL, 'salary_multiple',
   NULL, 500000, 1.0,
   'Basic Term Life = annual benefit salary up to $500,000, university-paid, automatic. Basic AD&D bundled equal to annual benefit salary up to $500,000, also university-paid. Additional death benefit: one month''s benefits salary plus accrued unused vacation. Coverage over $50,000 is imputed income. Eligible: full-time faculty/staff and part-time working 14+ hrs/week. Carrier not disclosed on page.',
   true, true, NULL, NULL, 'Optional Life and AD&D offered via separate GW HR page.',
   NULL, NULL,
   'https://hr.gwu.edu/basic-life-and-add', 'high', 'seed'),

  ('Drexel University', 'drexel university', 'university',
   'Lincoln Financial Group', 'salary_multiple',
   NULL, 500000, 2.0,
   'Basic Life & AD&D = twice annual salary, maximum $500,000, employer-paid for full-time faculty/professional staff. Employee may cap at $50,000 to avoid imputed income. AD&D bundled at the same structure as Basic Life.',
   true, true, 4.0, 2500000, 'Supplemental Life EMPLOYEE-ELECTED 1x-4x annual salary up to $2,500,000; spouse up to $150,000; child $5,000/$10,000. Supplemental AD&D also available.',
   true, true,
   'https://drexel.edu/hr/benefits/insurance', 'high', 'seed'),

  ('Santa Clara University', 'santa clara university', 'university',
   'Sun Life', 'flat',
   70000, 70000, NULL,
   'Basic Life and AD&D = flat $70,000, employer-paid, for eligible employees. Group #942423. Bundled AD&D at $70,000; additional $100,000 for accidental death while traveling on SCU business.',
   true, true, NULL, 500000, 'Voluntary/Supplemental Life EMPLOYEE-ELECTED, employee max $500,000 (GI $10,000 at OE); spouse/RDP max $100,000; children max $10,000.',
   true, true,
   'https://www.scu.edu/hr/benefits/financial-planning-benefits/life-insurance/', 'high', 'seed'),

  ('DePaul University', 'depaul university', 'university',
   'The Hartford', 'salary_multiple',
   NULL, 300000, 1.5,
   'Basic Life = one-and-a-half times annual base or contract salary, up to $300,000, university-paid, automatic first of month coinciding with/following hire. Policy #715187. Basic AD&D is a separate voluntary purchase (not automatic), so has_add recorded false for the basic benefit.',
   false, true, 5.0, 500000, 'Supplemental Life EMPLOYEE-ELECTED up to 5x salary, max $500,000 (EOI at 4x-5x). Supplemental AD&D up to 5x salary. Dependent optional life for spouse/SDA/children.',
   true, true,
   'https://offices.depaul.edu/human-resources/benefits/life-disability/Pages/default.aspx', 'high', 'seed'),

  ('University of Denver', 'university of denver', 'university',
   'New York Life', 'salary_multiple',
   NULL, 100000, 1.0,
   'Basic Life = 1x current salary up to $100,000, employer-paid, effective date of hire. Basic AD&D bundled = 1x current salary up to $100,000, employer-paid, in addition to company-paid life. Benefits reduce at age 65.',
   true, true, NULL, NULL, 'Voluntary Life and Voluntary AD&D EMPLOYEE-ELECTED, dependent coverage available.',
   true, true,
   'https://www.du.edu/human-resources/content/life-and-add-insurance', 'high', 'seed'),

  ('University of Tulsa', 'university of tulsa', 'university',
   NULL, 'salary_multiple',
   NULL, NULL, 1.5,
   'Company-sponsored (employer-paid) life insurance = 1.5x annual base salary for benefit-eligible employees, automatic. AD&D and carrier not disclosed on this page (has_add recorded false pending confirmation).',
   false, true, NULL, NULL, 'Supplemental life EMPLOYEE-ELECTED for self, spouse, and eligible dependents.',
   true, true,
   'https://utulsa.edu/about/working-at-tu/employee-benefits/', 'high', 'seed'),

  ('Texas Christian University', 'texas christian university', 'university',
   'Unum', 'salary_multiple',
   25000, NULL, 1.0,
   'Basic Term Life = $25,000 or 1x annual salary, whichever is greater, premiums paid 100% by TCU. Eligible: employees working at least 75% of full time. Unum policy #909236 (Flex Life/AD&D). Basic AD&D bundling not separately confirmed on the fetched page (has_add recorded false pending confirmation). Direct WebFetch to the HR basic-life page 301-redirected; figure confirmed via search grounding of hr.tcu.edu.',
   false, true, NULL, NULL, 'Supplemental life EMPLOYEE-ELECTED for self, spouse, and dependents.',
   true, true,
   'https://hr.tcu.edu/employee-services/faculty-staff/benefits/basic-life-insurance/', 'medium', 'seed')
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

-- Tier child rows for Syracuse University (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'syracuse university';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Staff', 'staff|administrator|clerical|technician|service', 'flat', 10000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'University-paid $10,000; reduces to $6,500 at age 65, $3,000 at retirement.'),
  ('Faculty', 'faculty|professor|lecturer|instructor', 'flat', 50000, NULL::numeric, NULL::integer, false, NULL::integer, 2, 'University-paid $50,000; reduces to $32,500 at age 65, $3,000 at retirement.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'syracuse university';
