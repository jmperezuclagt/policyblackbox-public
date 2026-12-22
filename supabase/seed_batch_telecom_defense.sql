-- Telecom / Defense / Aerospace batch. Fetched 2026-07-15.
-- Only rows with an actually-fetched, citable PRIMARY source (employer's own
-- benefits portal/SPD or an official union CBA PDF) are included, per the
-- "no fabrication" rule. Many defense/aerospace firms are unionized (IAM/UAW/
-- USW) and their collective bargaining agreements publish exact flat life
-- amounts; those are used here.
--
-- LANDED (5):
--   Verizon                       -- verizonbenefits.com official life page (high)
--   Boeing                        -- IAM District 751/W24 Group Benefits CBA (high; scope = IAM 751 production unit)
--   Huntington Ingalls Industries -- HII Newport News represented (Steelworker) SPD (high)
--   Spirit AeroSystems            -- IAM Wichita CBA "Benefits at a Glance" (high)
--   Textron                       -- Textron Aviation IAM 2024-2029 CBA, Art. 41 (high; scope = Textron Aviation IAM unit)
--
-- SKIPPED (see report): T-Mobile (official PDF binary/unreadable, only secondary
--   sources quote figures), Lumen (PDF was a departing/retiree guide; $50k is
--   only the IRS tax-free imputed-income threshold, not the active-employee
--   basic life formula), Frontier Communications, Cox Communications, RTX/
--   Raytheon, L3Harris, BAE Systems Inc, TransDigm, HEICO, Howmet Aerospace,
--   Teledyne, CACI, Jacobs Solutions, AECOM, Fluor, KBR, Parsons, Amentum
--   (no citable primary source with a dollar amount/formula found).
--   Booz Allen Hamilton and Leidos already present in the DB (seed_batch_sp500_c9)
--   -- skipped as duplicates.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Verizon', 'verizon', 'private',
   'Prudential', 'salary_multiple',
   NULL, NULL, 1.0,
   'Employees working 20+ hrs/week automatically receive free (company-paid) Basic Life and Basic AD&D each equal to annual pay (1x), rounded up to next $1,000. Coverage reduces 10%/yr starting age 66, floored at 50% of pay at age 70. Reflects Verizon''s management/non-represented benefits portal; represented (CWA/IBEW) associates receive ~1x Benefit Bearing Wage per their SPDs.',
   true,
   true, 10.0, 5000000, 'Supplemental life up to 10x annual pay, max $5,000,000 (EOI may apply). New hires may elect up to lesser of 3x salary or $500,000 without EOI. Supplemental AD&D up to same limits. Supplemental spouse/family life offered (dependent maxes not stated on page).',
   true, true,
   'https://www.verizonbenefits.com/financial/life-and-ADD-insurance', 'high', 'seed'),

  ('Boeing', 'boeing', 'private',
   NULL, 'flat',
   50000, 50000, NULL,
   'Per IAM District 751 / W24 Group Benefits Package (Attachment A, tentative agreement effective Jan 1, 2026): Life Insurance Plan benefit is $50,000 (increased from prior $32,000), company-paid, automatic enrollment. Separate Accidental Death & Dismemberment Plan principal sum is $32,000, paid in addition to the life benefit. Scope: this is the IAM 751/W24 Puget Sound production/hourly bargaining unit; Boeing salaried/non-represented amounts are not disclosed in this source.',
   true,
   NULL, NULL, NULL, 'Basic AD&D principal sum is $32,000 (separate plan, in addition to the $50,000 life benefit).',
   NULL, NULL,
   'https://www.iam751.org/2024Proposal/Attachment%20A%20TA%20090724.pdf', 'high', 'seed'),

  ('Huntington Ingalls Industries', 'huntington ingalls industries', 'private',
   NULL, 'flat',
   50000, 50000, NULL,
   'Per HII Newport News Operations Group Benefits Plan (represented/Steelworker SPD): Basic Life Insurance = $50,000, automatic, company pays full cost. Basic AD&D = $50,000, automatic, company pays full cost. Both provided at no cost to employee starting 31st day of continuous employment.',
   true,
   true, 8.0, NULL, 'Supplemental Life: 1x-8x annual earnings, up to $1,000,000 (EOI may apply). Supplemental AD&D: 1x-10x annual earnings. Spouse/domestic partner life: $25,000, $50,000, or 1x-4x annual earnings up to $500,000. Child life available.',
   true, true,
   'https://cache.hacontent.com/ybr/R516/15757_ybr_ybrfndt/downloads/HII_NNSREP_Steelworker_SPD.pdf', 'high', 'seed'),

  ('Spirit AeroSystems', 'spirit aerosystems', 'private',
   NULL, 'flat',
   50000, 50000, NULL,
   'Per Spirit AeroSystems IAM (Wichita) CBA "Benefits at a Glance": Basic Life = $50,000, company-paid. Basic AD&D = $40,000, company-paid (actual payment depends on loss suffered). Company also provides Business Travel Accident = 2x annual base wage.',
   true,
   true, 5.0, NULL, 'Supplemental Life: 1x-5x annual base wage (EOI may apply); spouse coverage at 50% or 100% of your basic life; $10,000 for each child. Supplemental AD&D: 1x-5x annual base wage; spouse 50% of election; children 10% of election.',
   true, true,
   'https://ll839.org/wp-content/uploads/2024/08/CBA-2023.pdf', 'high', 'seed'),

  ('Textron', 'textron', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Per Textron Aviation Inc. / IAM 2024-2029 CBA, Article 41: Basic term life and AD&D for active employees = 100% of annual base pay (1x), rounded to next highest $100, company-provided. Scope: Textron Aviation (Cessna/Beechcraft) IAM bargaining unit; other Textron segments not covered by this source.',
   true,
   true, 9.0, NULL, 'Supplemental Life: options from 1x to 9x annual base pay (age-related premiums, employee-paid). Dependent group term life available for spouse and children per plan provisions.',
   true, true,
   'https://www.ll774.org/site/wp-content/uploads/2024/11/2024-2029-CBA.pdf', 'high', 'seed')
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
