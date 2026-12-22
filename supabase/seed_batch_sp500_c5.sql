-- S&P 500 batch C5 (private sector) — life-sciences & industrials.
-- Fetched 2026-07-15. Only rows with an actually-fetched, citable PRIMARY source
-- (employer domain / official benefits guide PDF / union benefits page) are included,
-- per the "no fabrication" rule. Low hit rate expected for this cohort.
--
-- LANDED (6):
--   Mettler-Toledo   — mt.com official 2025 Benefits Guide PDF (fetched via curl). High.
--   Bio-Rad Labs     — careers.bio-rad.com/us-benefits employer page. High.
--   Cummins          — officecommitteeunion.org (Cummins Office Committee Union benefits
--                       page describing the Cummins plan). Medium (union site, not employer domain).
--   Fortive          — learn.bswift.com/fortivebenefits official Fortive benefits microsite. High.
--   Johnson Controls — Sun Life "Benefits at a Glance" for JCI (Canadian salaried non-union
--                       Flex Plan), fetched via curl. High. NOTE: this is the Canadian plan.
--   Rockwell Automation — rockwell-qf S3 official 2025 U.S. Benefits Guide PDF (fetched). High.
--
-- SKIPPED (16) — no citable primary source stating an actual amount/formula:
--   Revvity            — only figure found came from a mis-attributed "Revolution Company"
--                        PDF (revolutioncompany.com), NOT Revvity. No real Revvity source.
--   West Pharmaceutical Services — careers.westpharma.com lists "Company Paid Life & AD&D"
--                        with no amount/multiple.
--   Catalent           — careers.catalent.com: benefit listed, no amount.
--   Viatris            — no primary source with a figure.
--   Organon & Co       — no primary source found.
--   Xylem              — no primary source with a figure.
--   Dover Corporation  — no primary source found.
--   Roper Technologies — roperbenefits.info hosts only voluntary/STD subsidiary summaries;
--                        OE newsletter 404'd; no company-paid basic life amount confirmed.
--   AMETEK             — ametek.com benefits PDF lists "Life and AD&D Insurance", no amount.
--   Textron            — Textron Aviation Total Rewards Toolkit PDF: "Coverage amounts
--                        depend on employee type" — no figure disclosed.
--   PACCAR             — only Glassdoor (disallowed crowdsourced source).
--   Otis Worldwide     — no primary source found.
--   Carrier Global     — no primary source found.
--   Trane Technologies — only Glassdoor / careers landing page, no figure.
--   Hubbell            — no primary source with a figure.
--   A. O. Smith        — no primary source with a figure.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, supplemental_max_multiple, supplemental_max_flat, supplemental_notes,
   spouse_life_available, child_life_available,
   source_url, confidence, verified_by)
VALUES
  ('Mettler-Toledo', 'mettler toledo', 'private',
   NULL, 'salary_multiple',
   NULL, NULL, 1.0,
   'METTLER TOLEDO provides basic term life insurance AND Accidental Death & Dismemberment (AD&D) at no cost; each coverage equals 1x total annual compensation at date of hire, updated yearly on January 1. Basic AD&D bundled equal to basic life (1x). Optional life available in 1-4x-of-basic increments up to $1,000,000 (matching AD&D).',
   true,
   true, 4, 1000000, 'Optional Life/AD&D in increments of 1-4x basic life amount, max $1,000,000. New hires may elect up to 3x basic or $500,000 (whichever less) with no EOI. Supplemental Spouse Life in increments of $10,000-$100,000.',
   true, true,
   'https://www.mt.com/dam/MT-NA/pdf/Benefits_Highlights_2025.pdf', 'high', 'seed'),

  ('Bio-Rad Laboratories', 'bio rad laboratories', 'private',
   NULL, 'salary_multiple',
   NULL, 750000, 2.0,
   'Bio-Rad US benefits page lists "Life & Accident - 2x annual Salary to $750,000". Company-paid basic life & accident (AD&D) bundled at 2x annual salary, capped at $750,000. Employees may buy additional coverage. Carrier not named on page.',
   true,
   true, NULL, NULL, 'Employees may purchase additional life coverage; amounts not specified on the page.',
   NULL, NULL,
   'https://careers.bio-rad.com/us-benefits', 'high', 'seed'),

  ('Cummins', 'cummins', 'private',
   'New York Life', 'salary_multiple',
   NULL, NULL, 1.0,
   'Cummins provides 1x annual base pay in basic life insurance through New York Life at no cost, plus 1x annual base pay in AD&D coverage at no cost. Basic AD&D equals basic life (1x). Source: Cummins Office Committee Union benefits page describing the Cummins-provided plan.',
   true,
   true, 8, 2000000, 'Supplemental life up to 8x annual base pay (max $2,000,000); spouse/domestic partner up to $250,000; dependent child $10,000 or $25,000 per child.',
   true, true,
   'https://www.officecommitteeunion.org/benefits/benefits-life-accident-insurance/', 'medium', 'seed'),

  ('Fortive Corporation', 'fortive corporation', 'private',
   'Securian Financial', 'salary_multiple',
   NULL, 2000000, 1.5,
   'Fortive provides company-paid Basic Life Insurance of 1.5x annual pay to a maximum of $2,000,000 at no cost. Optional life up to 8x annual salary ($3,000,000 max combined with basic). Will preparation provided through Securian Life (life carrier inferred as Securian). Basic AD&D amount not separately stated on the source page, so has_add recorded false pending confirmation.',
   false,
   true, 8, 3000000, 'Optional employee life up to 8x annual pay, max $3,000,000 combined with basic. Spouse voluntary $10,000-$250,000; child voluntary $10,000 per child.',
   true, true,
   'https://learn.bswift.com/fortivebenefits/LifeFinancialWellbeing', 'high', 'seed'),

  ('Johnson Controls', 'johnson controls', 'private',
   'Sun Life', 'flat',
   50000, 50000, NULL,
   'Johnson Controls International "Benefits at a Glance" for Active Full-Time Salaried and Non-Union employees on the Flex Plan (Canadian plan): Basic Employee Life = $50,000 flat, employer-paid, tax-free lump sum. No employer-paid basic AD&D (AD&D is offered only as an optional/family election), so has_add=false. Amount is CAD (Canadian plan).',
   false,
   true, 4, 1000000, 'Optional Employee Life 1-4x base annual salary up to $1,000,000 combined (Employee Basic + Optional + Spousal Optional). Optional Spousal Life in $10,000 units up to $1,000,000. Optional Child Life $5,000 units up to $50,000. Optional AD&D 1-4x base salary up to $1,000,000.',
   true, true,
   'https://www.sunnet.sunlife.com/content/dam/sunlife/internal/exportsite/en/gbta_me_tool/102398/pdf/JCI-BAAG-Class-A_PDF7563-E_09-21_v5.pdf', 'high', 'seed'),

  ('Rockwell Automation', 'rockwell automation', 'private',
   'MetLife', 'salary_multiple',
   150000, NULL, 2.0,
   'Rockwell 2025 U.S. Benefits Guide: company-paid Basic Life Insurance (MetLife) = 2x annual benefits pay with a minimum coverage level of $150,000, automatic at no cost. Employees may instead elect a flat $50,000 to avoid IRS imputed income on coverage over $50,000. No company-paid basic AD&D — AD&D is a supplemental buy-up only, so has_add=false. "Annual benefits pay" = base pay (or total comp for sales) as of hire date or Oct 1.',
   false,
   true, 8, 2000000, 'Supplemental Life (MetLife) 1-8x annual benefits pay, max $2,000,000. Supplemental AD&D 1-8x, max $2,000,000. Spouse/DP $10,000-$100,000 ($5,000 increments). Child $5,000 or $10,000 per child.',
   true, true,
   'https://s3-us-east-2.amazonaws.com/rockwell-qf/2024/10/0622.1124-Rockwell-25-Benefits-Guide-U.S.-Employees-15.pdf', 'high', 'seed')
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
