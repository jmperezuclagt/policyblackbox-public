-- Batch: large nonprofit hospital / health systems (sector='private')
-- Basic Life / AD&D employer-paid amounts, sourced from each system's own
-- benefits guide / SPD / official plan certificate. Retrieved 2026-07-15.
-- Kaiser Permanente skipped (already present). Providence, Sutter, UPMC,
-- Johns Hopkins, NewYork-Presbyterian skipped (no published dollar amount).

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Mayo Clinic', 'mayo clinic', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 3.0,
   'Employer-paid life insurance pays a benefit equal to three times your annual salary (up to the plan''s maximum salary). Employer-paid AD&D bundled at the same amount. Source: Mayo Clinic Benefit Highlights, Allied Health Staff (MC1090-107).',
   true, true, 6.0, NULL,
   'Voluntary Group Universal Life up to 6x annual salary; Family Term Life for spouse and children ($10,000 per child).',
   true, true,
   'https://mcforms.mayo.edu/mc1000-mc1099/mc1090-107.pdf', 'high', 'seed'),

  ('Cleveland Clinic', 'cleveland clinic', 'private',
   NULL, 'salary_multiple',
   NULL, 500000, 1.0,
   'Group Term Life 1.0x base annual pay, max $500,000, employer-paid (free). Employer-paid AD&D bundled at 1.0x base annual pay, max $500,000.',
   true, true, 10.0, NULL,
   'Supplemental life purchasable with pre-tax dollars up to 10x annual salary.',
   NULL, NULL,
   'https://my.clevelandclinic.org/departments/graduate-medical-education/benefits/benefits-highlights', 'high', 'seed'),

  ('CommonSpirit Health', 'commonspirit health', 'private',
   'Prudential', 'salary_multiple',
   15000, 750000, 1.0,
   'Standard "1x BAE" plan: Basic Employee Term Life = 1 times annual Earnings, rounded up to next $1,000, maximum $750,000, employer-paid (carrier Prudential). Note: legacy/subsidiary entities vary — some use a flat $15,000 plan or an Executive plan. flat_amount_low reflects the $15,000 flat-plan floor; flat_amount_high is the 1x-BAE cap.',
   true, true, NULL, 750000,
   'Optional Employee Term Life in $10,000 multiples up to $750,000 minus basic amount (Prudential).',
   true, true,
   'https://www.chibenefitplans.net/content/dam/chibenefitplansnet/2022/CommonSpirit_Health_Life_Certificate-Sisters_of_Charity-Nazareth.pdf', 'high', 'seed'),

  ('Trinity Health', 'trinity health', 'private',
   'The Hartford', 'salary_multiple',
   NULL, 1500000, 1.0,
   'Employer-provided basic life / Accidental Loss of Life and Severe Injury (AD&D) at one times annual base salary. Basic life maximum $1.5 million. Carrier: The Hartford.',
   true, true, 8.0, 1500000,
   'Supplemental life 1 to 8x annual base salary, maximum $1.5 million; supplemental AD&D 1 to 8x.',
   true, true,
   'https://www.trinity-health.org/sites/default/files/my-benefits/Health-and-Wellbeing/Benefits-Guides/2025/Benefit-Guide-2025-Trinity-Health-IHA-Medical-Group.pdf', 'high', 'seed'),

  ('Advocate Health', 'advocate health', 'private',
   NULL, 'salary_multiple',
   30000, 1500000, 1.0,
   'Basic Life Insurance provided at no cost: 1x base salary, minimum benefit $30,000, maximum benefit $1.5 million (harmonized Illinois/Wisconsin plans, Advocate Aurora Health). AD&D not confirmed as employer-provided in this source.',
   false, true, 7.0, 1500000,
   'Optional Life Insurance 1x to 7x base salary, maximum $1.5 million.',
   NULL, NULL,
   'https://careers.aah.org/benefits/', 'high', 'seed'),

  ('Northwell Health', 'northwell health', 'private',
   NULL, 'salary_multiple',
   NULL, 500000, 1.5,
   'Employee Basic Life = 1.5 times basic yearly earnings, maximum $500,000, paid in full by the Health System. Carrier name redacted in SPD.',
   false, true, 5.0, 1500000,
   'Supplemental Life/AD&D one to five times basic annual earnings; combined basic + supplemental max $1,500,000.',
   true, true,
   'https://www.northwell.edu/sites/northwell.edu/files/2024-08/non-union-SPD-life-insurance-plan.pdf', 'high', 'seed'),

  ('Intermountain Health', 'intermountain health', 'private',
   'Lincoln Financial', 'salary_multiple',
   25000, NULL, 1.0,
   'Automatically provides basic life and AD&D equal to one times annual base salary (minimum $25,000) in the Peaks Region, at no cost. Company-paid, offered through Lincoln Financial.',
   true, true, NULL, 500000,
   'Supplemental Life and AD&D available; guaranteed issue up to $500,000 when first eligible.',
   true, true,
   'https://intermountainhealthcare.org/-/media/files/careers/peaks-region-benefits/enrollment/2023benefitsguide.pdf', 'high', 'seed'),

  ('Banner Health', 'banner health', 'private',
   'Securian Financial', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic Life and AD&D (employer-paid) equal to your annual compensation (up to plan limits). Carrier: Securian Financial. Age reductions begin at 65.',
   true, true, 10.0, 2000000,
   'Voluntary Life and AD&D up to 10x annual earnings; combined maximum $2,000,000 including basic. EOI over lesser of 5x or $1M.',
   true, true,
   'https://bannerbenefits.mybenefitport.com/life-insurance/', 'high', 'seed'),

  ('Cedars-Sinai', 'cedars sinai', 'private',
   'Voya', 'salary_multiple',
   50000, 400000, 1.5,
   'Basic Life = 1.5x annual base pay, $50,000 minimum up to $400,000 maximum, employer-paid. Basic AD&D = 1.5x annual base pay, same min/max, employer-paid. Life carrier Voya Life; AD&D carrier Reliance Standard.',
   true, true, 7.0, NULL,
   'Supplemental employee life 1x to 7x annual base pay; supplemental AD&D 1x to 7x. Spouse/DP and child life available.',
   true, true,
   'https://www.cedars-sinai.edu/content/dam/cedars-sinai/education/documents/residency/radiation-oncology-medical-physics/employee-benefits-reference-guide.pdf', 'high', 'seed'),

  ('Baylor Scott & White Health', 'baylor scott & white health', 'private',
   'New York Life', 'salary_multiple',
   NULL, NULL, 1.0,
   'Basic life and AD&D provided at no cost, administered by New York Life. Basic employee life = one times annual base salary. No medical underwriting; coverage from first day of active employment.',
   true, true, NULL, NULL,
   'Supplemental life and AD&D available for purchase.',
   NULL, NULL,
   'https://www.bswhealth.com/benefits/financial/life-and-add', 'high', 'seed'),

  ('Mass General Brigham', 'mass general brigham', 'private',
   'MetLife', 'salary_multiple',
   NULL, 500000, 1.0,
   'Company-paid Basic Life through MetLife, coverage equal to annual salary up to a maximum of $500,000. Company-paid AD&D through MetLife equal to annual salary up to $500,000.',
   true, true, NULL, NULL,
   'Supplemental life & AD&D available in increments of $25,000 (MetLife).',
   NULL, NULL,
   'https://www.massgeneralbrigham.org/content/dam/mgb-global/en/medical-education-and-training/graduate-medical-education/documents/benefits-overview-cir.pdf', 'high', 'seed'),

  ('Memorial Sloan Kettering', 'memorial sloan kettering', 'private',
   NULL, 'salary_multiple',
   50000, 2000000, 1.5,
   'Basic Life Insurance paid for by MSK: employee elects either $50,000 (flat) OR 1.5 times salary, not to exceed $2,000,000. flat_amount_low reflects the $50,000 flat option; flat_amount_high is the 1.5x cap. Source: Clinical Trainees 2024 Benefits Summary.',
   false, true, 10.0, 1500000,
   'Voluntary life in multiples of 1x to 10x salary, not to exceed $1,500,000. Spouse/DP tiers $50,000-$250,000.',
   true, NULL,
   'https://www.mskcc.org/sites/default/files/node/271636/documents/clinical-trainees-2024-benefits-summary.pdf', 'medium', 'seed'),

  ('Ascension', 'ascension', 'private',
   NULL, 'tiered_by_classification',
   20000, 1000000, NULL,
   'Employer-paid basic term life, no cost. Amount by classification: part-time/full-time benefits-eligible associates = 1x annual base pay (rounded up to next $1,000); Manager/Director/Physician/Advanced Practice provider = 2x annual base pay. Minimum benefit $20,000 regardless of pay; maximum $1,000,000. Basic AD&D is not employer-provided (only voluntary AD&D offered).',
   false, true, 9.0, 5000000,
   'Supplemental term life up to 9x annual base pay (max $5,000,000); spouse up to $250,000 (min $25,000); child $5,000/$10,000/$20,000. Voluntary AD&D up to 10x.',
   true, true,
   'https://about.ascension.org/-/media/project/ascension/about/standalone-page-items/benefits/ascension-2026-benefits-overview-guide.pdf', 'high', 'seed')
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

-- Tier child rows for Ascension (tiered_by_classification)
DELETE FROM public.employer_benefit_tiers t USING public.employer_benefit_facts f
  WHERE t.fact_id = f.id AND f.employer_name_norm = 'ascension';
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
SELECT f.id, v.* FROM public.employer_benefit_facts f
CROSS JOIN (VALUES
  ('Associate (staff)', 'nurse|technician|associate|assistant|coordinator|clerk|therapist|aide|specialist|hourly|staff', 'salary_multiple', NULL::integer, 1.0::numeric, 1000000::integer, false, NULL::integer, 1, 'Basic life 1x annual base pay, rounded up to next $1,000; min $20,000, max $1,000,000; no employer AD&D.'::text),
  ('Leadership / Provider', 'manager|director|physician|advanced practice|nurse practitioner|physician assistant|chief|vp|executive', 'salary_multiple', NULL::integer, 2.0::numeric, 1000000::integer, false, NULL::integer, 2, 'Basic life 2x annual base pay, rounded up to next $1,000; max $1,000,000; no employer AD&D.'::text)
) AS v(classification_label, match_hint, formula_type, flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
WHERE f.employer_name_norm = 'ascension';
