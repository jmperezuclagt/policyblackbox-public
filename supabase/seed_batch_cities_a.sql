-- Hand-verified seed rows for employer_benefit_facts — Batch: cities A
-- City of Chicago, Los Angeles County, Cook County (Illinois), City of Houston,
-- City of Phoenix, City of Philadelphia, San Diego County
-- Each fetched from its primary .gov (or plan-administrator) source in this
-- session (2026-07-15) — not fabricated. Full source list + fetch dates:
-- supabase/employer_benefit_sources.md

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_notes, source_url, confidence, verified_by)
VALUES
  ('City of Chicago', 'city of chicago', 'government_city_county',
   'Prudential', 'flat',
   25000, 25000, NULL,
   'Basic Employee Term Life = flat $25,000 for all active full-time employees (35+ hrs/week) and crossing guards. Sworn police officers: $25,000 rising to $75,000 after 1 year continuous employment. Sworn firefighters/paramedics: $75,000 (per WebSearch of Chicago Benefits Office pages, not independently re-verified in the Prudential certificate fetched here — that document covers the general/civilian $25,000 tier). Basic AD&D is a separate covered class (Class 1 civilian, Class 2 likely uniformed) bundled alongside Basic Life.',
   true,
   true, 'Optional Employee Term Life is EMPLOYEE-ELECTED: 5 multiple-of-salary options up to 500% of annual earnings, capped at $1,000,000. Optional Dependents Term Life also available if enrolled in optional employee coverage.',
   'https://www.chicago.gov/dam/city/depts/fin/supp_info/Benefits/Handbooks/Prudential.pdf', 'high', 'seed'),

  ('Los Angeles County', 'los angeles county', 'government_city_county',
   'New York Life', 'tiered_by_classification',
   5000, 13000, NULL,
   'Basic Term Life, County-paid at no cost. General Members of Retirement Plan A, B, C, or D: $5,000. Members of Retirement Plan E: $13,000. AD&D insurance also offered (New York Life) alongside Basic Life per the same Flex Benefits Plan summary; MetLife separately listed as an optional/voluntary life insurance carrier.',
   true,
   true, 'Optional Life Insurance (including Group Variable Universal Life) is EMPLOYEE-ELECTED, paid with after-tax dollars, administered via MetLife. Dependent life also referenced as a paid option.',
   'https://file.lacounty.gov/SDSInter/dhr/1167773_FINAL2025_Flex_Guide.pdf', 'high', 'seed'),

  ('Cook County', 'cook county', 'government_city_county',
   'MetLife', 'salary_multiple',
   NULL, NULL, 1.0,
   'Group Term Basic Life Insurance = 1x salary rounded to the next highest thousand, totally County-paid, automatic enrollment for eligible employees (effective carrier as of 10/01/2020). AD&D bundling not confirmed on the fetched page.',
   false,
   true, 'Supplemental Life Insurance EMPLOYEE-ELECTED: up to 3x annual earnings, not exceeding $500,000. Guaranteed issue (no medical exam) for new hires enrolling within 31 days and during qualifying open enrollment; Statement of Health required otherwise.',
   'https://www.cookcountyil.gov/service/employee-benefits-life-insurance', 'high', 'seed'),

  ('City of Houston', 'city of houston', 'government_city_county',
   'ReliaStar Life Insurance Company (Voya Financial)', 'salary_multiple',
   16000, 300000, 1.0,
   'Basic Life = 1x base salary rounded to nearest $1,000, min $16,000, max $300,000, at no cost, for all full-time employees. Spouse automatically covered for $2,000 and dependent children for $1,000 (with documentation), also at no cost. Carrier changed to ReliaStar (Voya) as of the 2026 plan year open enrollment. AD&D bundling not confirmed on the fetched page.',
   false,
   true, 'Voluntary Life EMPLOYEE-ELECTED: up to 4x base salary rounded to nearest $10,000 increments, combined Basic + Voluntary max $1,000,000. New-hire and Evidence-of-Insurability rules apply.',
   'https://www.houstontx.gov/hr/hrfiles/benefits/oe/guide_open_enrollment.pdf', 'high', 'seed'),

  ('City of Phoenix', 'city of phoenix', 'government_city_county',
   NULL, 'tiered_by_classification',
   25000, NULL, 1.0,
   'Benefit varies by bargaining unit/benefit category (2024-2026 Compensation and Benefits Reference Guides, per category). Category 007 (Supervisory/Professional, ASPTEA-represented): Basic Life = greater of $25,000 or 1x base salary, at no cost; AD&D covered separately at flat $75,000 (payable for death/covered accident in course of job duties). WebSearch of other categories indicates Categories 009/010 = 1.5x base salary (up to $500k) and Categories 005/006 = 1x base salary, but only Category 007 was independently fetched and verified here.',
   true,
   true, 'Additional/Optional Term Life Insurance EMPLOYEE-ELECTED, group rates, available for employee/spouse-domestic partner/children, paid 100% by employee via after-tax payroll deduction.',
   'https://www.phoenix.gov/content/dam/phoenix/hrsite/benefit-category/007.pdf', 'high', 'seed'),

  ('City of Philadelphia', 'city of philadelphia', 'government_city_county',
   'Minnesota Life Insurance Company (Securian)', 'flat',
   25000, 25000, NULL,
   'Basic term life = flat $25,000, automatically enrolled, with a matching AD&D benefit, for Flex-plan employees (Class 7 in the plan document). Other employee classes/bargaining units on the City''s Flex plan may have different classes not confirmed in this fetch.',
   true,
   true, 'Supplemental term life EMPLOYEE-ELECTED: 1-3x salary rounded to next higher $5,000, max $600,000. Supplemental AD&D same structure/max. Dependent term life (Class 7): spouse $5,000, child $2,000. Voluntary AD&D (Class 7): $10,000 increments from $20,000 up to $250,000, employee plan; family plan spouse 60%/child 20% of employee amount.',
   'https://mybenefits.aon.com/getmedia/f87652d4-3c87-4f65-8e93-960f232a3f0d/City-of-Philadelphia-Flex-Employees-Group-Term-Life-and-Accidental-Death-and-Dismemberment-Insurance.pdf', 'high', 'seed'),

  ('San Diego County', 'san diego county', 'government_city_county',
   'MetLife', 'salary_multiple',
   50000, 1000000, 1.0,
   'County automatically provides Basic Life and Basic AD&D "with amounts based on job classification" (per the general life-insurance page). For the Management/RTM classification (confirmed via the SDCERA Management Benefit Summary): Basic Life = 1x annual salary, min $50,000, max $1,000,000, at no cost. AD&D coverage mirrors the life insurance formula (same min/max) per the same summary. Other bargaining units/classifications may differ and were not individually fetched.',
   true,
   true, 'Supplemental Life and/or AD&D EMPLOYEE-ELECTED: 1-6x annual salary. Guaranteed issue up to 3x salary if enrolled at first eligibility as a new hire (no Statement of Health); Statement of Health required for enrollment/increases at Open Enrollment. $2,000 Dependent Life automatically provided at no cost for eligible dependents.',
   'https://www.sandiegocounty.gov/content/dam/sdc/hr/benefit_summaries/SDCERA_Management_Benefit_Summary_(RTM).pdf', 'high', 'seed')

ON CONFLICT (employer_name_norm) DO UPDATE SET
  carrier_name = EXCLUDED.carrier_name, formula_type = EXCLUDED.formula_type,
  flat_amount_low = EXCLUDED.flat_amount_low, flat_amount_high = EXCLUDED.flat_amount_high,
  salary_multiple = EXCLUDED.salary_multiple, tier_notes = EXCLUDED.tier_notes,
  has_add = EXCLUDED.has_add, supplemental_available = EXCLUDED.supplemental_available,
  supplemental_notes = EXCLUDED.supplemental_notes, source_url = EXCLUDED.source_url,
  confidence = EXCLUDED.confidence, verified_by = EXCLUDED.verified_by, verified_at = now();
