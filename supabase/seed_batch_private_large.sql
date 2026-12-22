-- Batch: private_large (Fortune-private, Big 4, mutuals, large partnerships)
-- Primary-sourced rows only. Most targets skipped (no published figure).
-- Landed: Meijer, Nationwide Mutual.
-- Sources saved under supabase/employer_benefit_research/<slug>/source.md

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Meijer', 'meijer', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'All team members automatically receive employer-paid basic life insurance of at least one times annual salary; AD&D bundled with life. Supplemental term life and AD&D available for self, spouse, and dependents. Carrier not stated in guide. Source: 2024 Meijer Benefit Plan Comparison Guide.',
   true, true, NULL, NULL, 'Supplemental term life and AD&D available for employee, spouse, and dependents (employee-paid).', true, true,
   'https://cache.hacontent.com/ybr/R516/03356_ybr_ybrfndt/downloads/2024MeijerBenefitsComparisonGuide.pdf', 'high', 'seed'),

  ('Nationwide Mutual', 'nationwide mutual', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Associates automatically enrolled in Company-Paid Group Life Insurance equal to 1.0x annual compensation, plus Company-Paid Group Accident (AD&D) also equal to 1.0x annual compensation, plus a Consolatory Life benefit of two weeks of pay at no cost. Additional Group Life and Group Accident coverage available to purchase. Carrier not stated (self-insured mutual). Source: Nationwide careers Job Benefits page.',
   true, true, NULL, NULL, 'Additional (supplemental) Group Life and Group Accident coverage available for purchase.', NULL, NULL,
   'https://www.nationwide.com/personal/about-us/careers/job-benefits/', 'high', 'seed')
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
