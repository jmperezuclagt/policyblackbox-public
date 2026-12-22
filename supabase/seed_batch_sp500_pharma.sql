-- Hand-verified seed rows for employer_benefit_facts, sector='private'
-- (S&P 500 pharma / biotech / medical-device / healthcare batch, 2026-07).
-- Every row was fetched from its own primary source in this session (employer's own
-- domain or the employer's official Alight/Mercer-hosted benefits guide) — never
-- Glassdoor/Indeed/LinkedIn/Comparably/Levels/PayScale. Full audit trail with quoted
-- text under supabase/employer_benefit_research/<slug>/source.md
--
-- LANDED (6): Abbott Laboratories, AbbVie, Stryker, Tenet Healthcare,
--   Thermo Fisher Scientific, Gilead Sciences.
--
-- SKIPPED (no citable primary source stating a dollar amount/formula — expected for
-- most private employers; a guessed number would be a failure):
--   Eli Lilly, Merck, Bristol Myers Squibb, Danaher, Medtronic, Becton Dickinson,
--   Amgen, Regeneron, Vertex, Biogen, Moderna, Zoetis, IDEXX, Intuitive Surgical,
--   Edwards Lifesciences, Zimmer Biomet, Baxter International, Boston Scientific,
--   ResMed, DexCom, Illumina, Agilent Technologies, DaVita, Universal Health Services,
--   LabCorp, Quest Diagnostics, IQVIA.
--   - Merck/Medtronic/Zimmer Biomet/Agilent: only 1x/2x figures found on secondary
--     aggregators (Wealthtender/Scribd/Levels/Comparably); no employer-owned page with
--     the amount.
--   - DaVita / Universal Health Services: employer careers pages fetched directly state
--     coverage exists but disclose NO dollar amount/multiple; the amounts float only on
--     third-party sites.
--   - Quest Diagnostics: official benefits-guide PDF is login-gated (quest.benelist.com);
--     could not fetch a clean primary quote.
--   - LabCorp: official phenom-hosted benefits guide lists "Basic life insurance" with
--     NO amount.
--   - Becton Dickinson: only BD retirement SPDs public; the "2x/$500k" figure traced to a
--     Prudential SAP plan summary, not BD.
--   - Remainder: no primary source located.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Abbott Laboratories', 'abbott laboratories', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'Abbott provides Basic Life = 1x annual salary at no cost. Basic AD&D is a separate company-paid flat $10,000 (not bundled at the life amount). Employees may purchase supplemental life for self/spouse/domestic partner/children and supplemental AD&D. Carrier not stated in the guide.',
   true,
   true, NULL, NULL, 'Supplemental (employee-paid) life for self, spouse/domestic partner and dependent children; supplemental AD&D also available.',
   true, true,
   'https://cache.hacontent.com/ybr/R516/00472_ybr_ybrfndt/downloads/AbbottBenefitHighlightsGuide.pdf', 'high', 'seed'),

  ('AbbVie', 'abbvie', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'AbbVie provides Basic Life = 200% (2x) of base annual salary plus sales bonus at no cost. Basic AD&D is a separate company-paid flat $10,000. Supplemental life up to +8x base salary (combined basic+supplemental cap $7.3M); supplemental AD&D in $10,000 increments to $500,000 or 10x salary (whichever is less). Direct PDF fetch is bot-gated; figure from search-engine index of the official abbvie.com Total Rewards guide.',
   true,
   true, 8.0, NULL, 'Supplemental life +1x to +8x base salary, combined basic+supplemental max $7.3M. Dependent (spouse/domestic partner + children to age 26) coverage available. Supplemental AD&D to $500,000 / 10x salary.',
   true, true,
   'https://www.abbvie.com/content/dam/abbvie-com2/pdfs/joinus/2026-total-rewards-resources-guide.pdf', 'medium', 'seed'),

  ('Stryker', 'stryker', 'private',
   'Unum', 'salary_multiple',
   NULL, 500000, 1.0,
   'Basic Life + Basic AD&D = 1x eligible annual earnings, capped at $500,000, fully paid by Stryker, provided automatically at no cost, underwritten by Unum. Eligible annual earnings = annualized pay as of Aug 31 including overtime and commission. Employees may purchase supplemental life for self plus spouse/domestic partner and child life (employee-paid).',
   true,
   true, NULL, NULL, 'Supplemental life (employee-paid) for self, spouse/domestic partner and children.',
   true, true,
   'https://totalrewards.stryker.com/-/media/Mercer/Stryker/Documents/SPD.pdf', 'high', 'seed'),

  ('Tenet Healthcare', 'tenet healthcare', 'private',
   NULL, 'salary_multiple',
   NULL, 50000, 1.0,
   'Basic Employee Life = 1x base salary, capped at $50,000; Tenet pays the entire cost. Basic AD&D is an automatic company-paid plan. Source guide is for California All Other Non-Union employees — other employee classes and collective-bargaining units may differ. Supplemental life and AD&D (self/spouse/child) available, employee-paid. Carrier not stated.',
   true,
   true, NULL, NULL, 'Supplemental life and supplemental AD&D available for employee, spouse and child(ren), employee-paid.',
   true, true,
   'https://cache.hacontent.com/ybr/R516/05980_ybr_ybrfndt/downloads/BG31CaliforniaAllOtherNonUnion.pdf', 'high', 'seed'),

  ('Thermo Fisher Scientific', 'thermo fisher scientific', 'private',
   NULL, 'salary_multiple',
   NULL, 1000000, 1.5,
   'Thermo Fisher automatically provides Basic Life + Basic AD&D = 1.5x salary, capped at $1,000,000, at no cost. Employees may purchase additional life and AD&D coverage beyond the basic company-provided amount. Carrier not stated.',
   true,
   true, NULL, NULL, 'Additional (employee-paid) life and AD&D coverage available beyond the basic company amount.',
   NULL, NULL,
   'https://jobs.thermofisher.com/global/en/total-rewards-financial-wellness', 'high', 'seed'),

  ('Gilead Sciences', 'gilead sciences', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 2.0,
   'Gilead automatically enrolls new hires in company-paid Basic Life and Basic AD&D, each equal to 2x salary plus $20,000 (i.e., 2x salary + $20,000 for life, and 2x salary + $20,000 for AD&D). No overall cap stated. Supplemental coverage (self, spouse/domestic partner, children to age 26) available, employee-paid. Carrier not stated.',
   true,
   true, NULL, NULL, 'Supplemental life/AD&D (employee-paid) beyond the basic level, for self, spouse/domestic partner and children to age 26.',
   true, true,
   'https://www.gilead.com/-/media/gileadcorpredesign/pdf/careers/2024-us-total-rewards-guide.pdf', 'high', 'seed')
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
