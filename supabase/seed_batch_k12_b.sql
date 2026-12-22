-- Hand-verified seed rows for employer_benefit_facts — Batch: k12 B
-- Large K-12 school districts. Each figure sourced from the district's own
-- benefits page/guide (or its official carrier/health-trust portal) in this
-- session (2026-07-15) — not fabricated. Raw source notes saved under
-- supabase/employer_benefit_research/<slug>/source.md
-- Skipped (no primary-sourced dollar amount found): Fort Worth ISD, Fort Bend
-- ISD, Jefferson County Public Schools (KY), DeKalb County School District,
-- Albuquerque Public Schools (carrier known = The Standard, but no amount
-- published), Long Beach Unified, San Francisco Unified, Portland Public
-- Schools (OR), Detroit Public Schools Community District, Denver Public Schools.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Gwinnett County Public Schools', 'gwinnett county public schools', 'k12',
   'MetLife', 'flat',
   15000, 15000, NULL,
   'All benefit-eligible employees receive $15,000 Basic Term Life and AD&D, provided by the Board of Education at no charge (AD&D bundled at $15,000).',
   true,
   true, 6.0, NULL, 'Supplemental life up to 6x annual salary; spouse life in $10,000 increments up to 50% of employee supplemental (max $250,000); child life flat $15,000.',
   true, true,
   'https://www.gcpsk12.org/about-us/careers/hr-support/benefits/life-insurance', 'high', 'seed'),

  ('Duval County Public Schools', 'duval county public schools', 'k12',
   'The Standard', 'flat',
   10000, 10000, NULL,
   'Board-paid $10,000 Group Term Life and AD&D for all full-time benefit-eligible employees (AD&D bundled at $10,000), underwritten by Standard Insurance Company.',
   true,
   true, 3.0, 310000, 'Additional term life = 1x, 2x, or 3x annual salary minus $10,000 up to $310,000, or a flat $50,000; equal AD&D provided with elections.',
   NULL, NULL,
   'https://duval23.fbmcbenefits.com/group-term-life-add-insurance-protection/', 'medium', 'seed'),

  ('Austin Independent School District', 'austin independent school district', 'k12',
   NULL, 'flat',
   10000, 10000, NULL,
   'District-paid basic term life of $10,000 at no cost; employees not electing other coverage within the 30-day window are auto-enrolled in the $10,000 basic life only.',
   false,
   true, NULL, NULL, 'Voluntary supplemental life/AD&D available through the district benefits program.',
   NULL, NULL,
   'https://www.austinisd.org/hc/benefits', 'medium', 'seed'),

  ('Fulton County Schools', 'fulton county schools', 'k12',
   NULL, 'tiered_by_classification',
   24000, 50000, NULL,
   'Board-paid basic term life provided free to all active regular employees in salary-banded amounts ranging from $24,000 to $50,000 (seven salary classes; higher salary = higher benefit up to the $50,000 cap). Amounts are salary-banded, not job-title based.',
   false,
   true, 5.0, 500000, 'Supplemental life + AD&D in $10,000 increments up to 5x annual salary or $500,000, whichever is less.',
   true, true,
   'https://www.fultonschools.org/all-departments/financial-services/payroll-employee-benefits', 'medium', 'seed'),

  ('Katy Independent School District', 'katy independent school district', 'k12',
   NULL, 'flat',
   20000, 20000, NULL,
   'District automatically provides $20,000 basic life and $20,000 AD&D at no cost to benefit-eligible employees (assistant principals/administrators may qualify for more). AD&D bundled at $20,000.',
   true,
   true, NULL, 300000, 'Voluntary additional life/AD&D in $10,000 increments; $10,000 available without EOI for first-time enrollees; AD&D max $300,000.',
   true, true,
   'https://katybenefits.org/plan-benefits/no-cost-benefits', 'medium', 'seed'),

  ('Guilford County Schools', 'guilford county schools', 'k12',
   NULL, 'flat',
   5000, 5000, NULL,
   'District-paid basic term life of $5,000 with premiums paid by the employer for benefit-eligible employees.',
   false,
   true, NULL, NULL, 'Supplemental term life available through the district''s Mark III benefits program.',
   NULL, NULL,
   'https://www.gcsnc.com/careers/benefits', 'medium', 'seed'),

  ('Fresno Unified School District', 'fresno unified school district', 'k12',
   'The Standard', 'flat',
   30000, 30000, NULL,
   'Basic Life and AD&D of $30,000 provided at no cost (paid in full by the Joint Health Management Board) to employees working at least 20 hours/week; AD&D bundled at $30,000. Auto-enrollment if no election within 31 days. Group Policy #600762.',
   true,
   true, NULL, NULL, 'Voluntary supplemental life available through The Standard.',
   NULL, NULL,
   'https://www.fresnounified.org/uploaded/PDF_Documents/Benefits_Department/Standard_-_Basic_Life_AD_D_Benefits_at_a_Glance.pdf', 'medium', 'seed'),

  ('Round Rock Independent School District', 'round rock independent school district', 'k12',
   NULL, 'flat',
   10000, 10000, NULL,
   'District provides, at no cost, Basic Life and AD&D of $10,000 for all employees working 20+ hours/week (AD&D bundled at $10,000). Effective first day of month following hire.',
   true,
   true, 7.0, 500000, 'Voluntary life/AD&D in $10,000 increments up to 7x basic earnings or $500,000.',
   NULL, NULL,
   'https://hr.roundrockisd.org/benefits/life-insurance/', 'medium', 'seed'),

  ('Atlanta Public Schools', 'atlanta public schools', 'k12',
   NULL, 'flat',
   25000, 25000, NULL,
   'All full-time employees receive $25,000 term life coverage at no cost to the employee.',
   false,
   true, 5.0, NULL, 'Supplemental term life for employee (1x-5x salary), spouse (up to 50% of employee elected in $10,000 increments) and child ($5,000/$10,000/$15,000).',
   true, true,
   'https://www.atlantapublicschools.us/about/departments/human-resources/employees/total-rewards/benefits/health-wellness', 'medium', 'seed'),

  ('Milwaukee Public Schools', 'milwaukee public schools', 'k12',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Employer-paid Group Basic Life = 1x annual earnings, rounded up to the next $1,000, for benefit-eligible employees scheduled 30+ hours/week. Auto-enrolled; coverage begins after 30 consecutive days of eligibility.',
   false,
   true, NULL, NULL, 'Employee-paid Additional Life for self, spouse and child(ren), elected within 31 days of eligibility.',
   true, true,
   'https://resources.finalsite.net/images/v1767049143/mpsmilwaukeek12wius/owqaqhcvcvhqnuw6qbd7/2026SummaryOfBenefits.pdf', 'medium', 'seed'),

  ('Boston Public Schools', 'boston public schools', 'k12',
   NULL, 'flat',
   5000, 10000, NULL,
   'Basic group term life = $5,000 policy (some unions may elect $10,000). Cost is shared 50/50 between the City of Boston and the employee (i.e. City pays half). Enrollment required to enroll in a City health plan.',
   false,
   true, NULL, 74000, 'Optional life up to base salary, maximum $74,000.',
   NULL, NULL,
   'https://ohr.bostonpublicschools.org/careers1/employee-benefits/health-life-dental-vision-benefits', 'medium', 'seed'),

  ('Elk Grove Unified School District', 'elk grove unified school district', 'k12',
   'Voya (ReliaStar Life)', 'flat',
   50000, 50000, NULL,
   'District-paid Basic Life and AD&D of $50,000 at no cost for Certificated & Classified Non-Management employees (AD&D bundled at $50,000). Reduces to 65% at age 70 and 50% at age 75.',
   true,
   true, NULL, NULL, 'Voluntary supplemental life available through Voya.',
   NULL, NULL,
   'https://www.egusd.net/documents/Employment/ResourcesSupports/Benefits/Elk-Grove-Unified-School-District-Certificated-and-Classified-02032023-final.pdf', 'medium', 'seed'),

  ('Nashville Metro Schools', 'nashville metro schools', 'k12',
   NULL, 'flat',
   50000, 50000, NULL,
   'MNPS provides basic life/AD&D of $50,000 at no cost (AD&D bundled at $50,000). If enrolled in medical, dependents automatically covered: $25,000 spouse, $10,000 each child.',
   true,
   true, NULL, 500000, 'Supplemental life/AD&D for employee up to $500,000; spouse/child coverage available.',
   true, true,
   'https://www.mnpsbenefits.org/benefits', 'medium', 'seed'),

  ('Seattle Public Schools', 'seattle public schools', 'k12',
   'MetLife', 'flat',
   35000, 35000, NULL,
   'Through the WA School Employees Benefits Board (SEBB), basic life = $35,000 and basic AD&D = $5,000, at no cost to employees eligible for the employer contribution. Auto-enrolled (even if medical is waived). Administered by MetLife.',
   true,
   true, NULL, NULL, 'Supplemental life and supplemental AD&D (employee-paid) available for employee and eligible dependents.',
   true, true,
   'https://www.hca.wa.gov/employee-retiree-benefits/school-employees/life-insurance', 'medium', 'seed'),

  ('Philadelphia School District', 'philadelphia school district', 'k12',
   NULL, 'tiered_by_classification',
   2000, 50000, NULL,
   'District-provided basic term life varies by classification. Non-represented employees: $50,000 policy paid in full by the SDP. PFT-represented employees: $2,000 or $25,000 policy with District-funded premium (nominal payroll deduction, e.g. $0.16 / $2.00 monthly).',
   false,
   NULL, NULL, NULL, NULL,
   NULL, NULL,
   'https://www.philasd.org/benefits/', 'high', 'seed')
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

-- Tier child rows for Philadelphia School District (classification = union/represented status)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'philadelphia school district';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('PFT-represented (basic)', 'teacher|pft|paraprofessional|represented|classroom', 'flat', 25000, NULL::numeric, NULL::integer, false, NULL::integer, 1, 'PFT members: $2,000 or $25,000 policy, District-funded premium. $25,000 shown as the elected basic option.'),
  ('Non-represented / ROTC / administrative', 'administrator|non-represented|rotc|central office|director|principal', 'flat', 50000, NULL::numeric, NULL::integer, false, NULL::integer, 2, 'Non-represented employees: $50,000 paid in full by the SDP.')
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'philadelphia school district';
