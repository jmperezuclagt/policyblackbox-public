-- Seed largest un-attributed employers from Form 5500 filings (top 2000 by covered lives)
-- Sourced and generated on 2026-07-15.
-- Mapped actual life insurance carrier where possible.

INSERT INTO public.employer_benefit_facts
  (employer_name, employer_name_norm, sector, carrier_name, formula_type,
   flat_amount_low, flat_amount_high, salary_multiple, tier_notes, has_add,
   supplemental_available, source_url, confidence, verified_by)
VALUES
  ('National Education Association of the United States', 'national education association of the united states', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,598,125 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('New Vista Health', 'new vista health', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (9,711,679 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lynn Community Health', 'lynn community health', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (6,263,278 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Taylor Metal Products', 'taylor metal products', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (5,403,464 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ashland Food', 'ashland food', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (5,005,351 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Adp Totalsource', 'adp totalsource', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (2,129,811 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amazon.com', 'amazoncom', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (2,112,206 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Walgreen', 'walgreen', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (1,640,048 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('James Alexander', 'james alexander', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (1,196,003 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cooper Norman', 'cooper norman', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (1,068,335 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jpmorgan Chase Bank, National Association', 'jpmorgan chase bank national association', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (1,036,390 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bluestone Insourcing Solutions', 'bluestone insourcing solutions', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (1,021,219 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sagewell Healthcare Benefits Trust', 'sagewell healthcare benefits trust', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (1,012,436 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Corewell Health', 'corewell health', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (940,540 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ks Engineers, P.c', 'ks engineers pc', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (938,346 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Verizon Communications', 'verizon communications', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (894,146 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cvs Pharmacy', 'cvs pharmacy', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (702,718 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wells Fargo & Company', 'wells fargo  company', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (685,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Boeing', 'the boeing', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (636,083 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Deerfield Agency', 'deerfield agency', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (624,532 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Insperity Holdings', 'insperity holdings', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (604,162 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cooper Tire & Rubber Company', 'cooper tire  rubber company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (594,818 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Chs/community Health Systems', 'chscommunity health systems', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (574,697 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rtx', 'rtx', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (571,866 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Parcel Service of America', 'united parcel service of america', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (546,219 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Pnc Financial Services Group', 'the pnc financial services group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (533,450 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kaiser Foundation Health Plan', 'kaiser foundation health plan', 'private', 'Trustmark', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (532,158 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Goodyear Tire & Rubber Company', 'the goodyear tire  rubber company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (525,465 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Airlines', 'united airlines', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (501,085 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Home Depot USA', 'home depot usa', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (462,797 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Justworks Employment Group', 'justworks employment group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (457,811 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the Seiu Local 2015 Long Term Care Workers Health', 'board of trustees of the seiu local 2015 long term care workers health', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (454,187 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Central Arkansas Development Council', 'central arkansas development council', 'private', 'Unicare Life And Health Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (450,901 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Joint Plan Committee', 'joint plan committee', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (426,636 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Robinson Pharma', 'robinson pharma', 'private', 'Blue Cross Of California', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (412,781 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paychex Business Solutions', 'paychex business solutions', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (407,154 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Compass Group USA', 'compass group usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (399,976 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Unitedhealth Group Incorporated', 'unitedhealth group incorporated', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (399,084 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Kroger', 'the kroger', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (391,330 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Charter Communications', 'charter communications', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (380,288 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fmr', 'fmr', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (375,828 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fca US', 'fca us', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (374,971 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Teamsters Life with Dues Benefit Plan', 'board of trustees teamsters life with dues benefit plan', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (362,708 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Twdc Enterprises 18', 'twdc enterprises 18', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (362,193 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tyson Foods', 'tyson foods', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (358,944 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('H E Butt Grocery Company', 'h e butt grocery company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (348,205 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Universal Services of America', 'universal services of america', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (344,286 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mac Property Management', 'mac property management', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (336,154 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northrop Grumman', 'northrop grumman', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (328,963 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('State Farm Mutual Automobile Insurance Company', 'state farm mutual automobile insurance company', 'private', 'State Farm Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (317,669 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Cigna Group', 'the cigna group', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (314,649 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of 1199seiu Nbf Health and Human Service Employees', 'board of trustees of 1199seiu nbf health and human service employees', 'private', 'Guardian Life Insurance Company Of America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (310,182 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Rural Electric', 'national rural electric', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (308,482 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('General Electric Company, Now Operating As Ge Aerospace', 'general electric company now operating as ge aerospace', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (284,789 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hilton Employer', 'hilton employer', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (281,681 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trinet HR Iii', 'trinet hr iii', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (281,392 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Special Agents Mutual Benefit Association', 'special agents mutual benefit association', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (279,936 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Enterprise Holdings', 'enterprise holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (277,668 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('California School Employees Association', 'california school employees association', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (269,866 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Haley Ward', 'haley ward', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (258,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the Building Service 32bj Health Fund', 'board of trustees of the building service 32bj health fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (257,988 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Johnson and Johnson', 'johnson and johnson', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (257,508 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Edward D. Jones &', 'edward d jones', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (252,225 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dignity Health', 'dignity health', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (242,755 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Publix Super Markets', 'publix super markets', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (231,902 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('New York State United Teachers', 'new york state united teachers', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (226,654 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Progressive', 'the progressive', 'private', 'Metropolitian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (224,215 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ernst & Young U.s. Llp', 'ernst  young us llp', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (222,655 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hca', 'hca', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (221,206 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Unite Here Health', 'trustees of unite here health', 'private', 'Dearborn National Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (219,678 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Governing Committee', 'governing committee', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (216,657 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mass General Brigham Incorporated', 'mass general brigham incorporated', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (213,546 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nestle USA', 'nestle usa', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (213,353 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Providence Health & Services', 'providence health  services', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (209,901 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sodexo', 'sodexo', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (208,293 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Acec Life/health Insurance Trust Benefit Consortium', 'acec lifehealth insurance trust benefit consortium', 'private', 'United Health Care Insurance Co', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (203,311 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Accenture Llp', 'accenture llp', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (201,913 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ath Holding Company', 'ath holding company', 'private', 'Nationwide Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (200,893 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Costco Wholesale', 'costco wholesale', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (200,037 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('General Electric Company, Operating As Ge Aerospace', 'general electric company operating as ge aerospace', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (199,635 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Public Service Enterprise Group Incorporated', 'public service enterprise group incorporated', 'private', 'Securian Life Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (198,063 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Tjx Companies', 'the tjx companies', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (195,417 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sutter Health', 'sutter health', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (192,057 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pwc US Group Llp', 'pwc us group llp', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (190,288 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('T-mobile USA', 'tmobile usa', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (183,395 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trane Technologies Company', 'trane technologies company', 'private', 'Zurich American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (183,342 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Services Automobile Association', 'united services automobile association', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (183,239 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern California Permanente Medical Group', 'southern california permanente medical group', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (182,599 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Dow Chemical Company', 'the dow chemical company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (180,127 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Waste Management', 'waste management', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (179,399 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cbre Services', 'cbre services', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (176,621 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Leidos', 'leidos', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (175,439 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Heard Mcelroy & Vestal, L.l.c', 'heard mcelroy  vestal llc', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (173,047 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oracle America', 'oracle america', 'private', 'Metlife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (172,828 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Universal Health Services', 'universal health services', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (169,206 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kraft Heinz Foods Company', 'kraft heinz foods company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (165,273 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Merck Sharp & Dohme', 'merck sharp  dohme', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (164,818 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nokia of America', 'nokia of america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (164,815 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Centene Management Company', 'centene management company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (163,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('L3harris Technologies', 'l3harris technologies', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (163,148 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Toyota Motor North America', 'toyota motor north america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (163,116 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Procter & Gamble Company', 'the procter  gamble company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (162,968 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Steelworkers Health and Welfare Fund', 'steelworkers health and welfare fund', 'private', 'Hm Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (161,353 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern Company Services', 'southern company services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (158,962 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Morgan Stanley Domestic Holdings', 'morgan stanley domestic holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (156,654 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Albertsons', 'albertsons', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (156,623 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bridgestone Americas', 'bridgestone americas', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (156,308 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aramark Services', 'aramark services', 'private', 'The Paul Revere Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (154,091 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ufcw & Employers Benefit Trust', 'ufcw  employers benefit trust', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (153,445 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Cleveland Clinic Foundation', 'the cleveland clinic foundation', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (148,611 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Institute of Certified Public Accountants Group Insurance Tru', 'american institute of certified public accountants group insurance tru', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (147,108 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Sherwin-williams Company', 'the sherwinwilliams company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (146,801 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Prudential Insurance Company of America', 'the prudential insurance company of america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (146,322 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('O''reilly Automotive', 'oreilly automotive', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (146,228 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Orlando Health', 'orlando health', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (145,669 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Childrens Healthcare of Atlanta', 'childrens healthcare of atlanta', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (143,645 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pactiv Evergreen Services', 'pactiv evergreen services', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (142,274 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cargill, Incorporated', 'cargill incorporated', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (141,275 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ryder System', 'ryder system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (140,866 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Directors, Motion Picture Industry Health', 'board of directors motion picture industry health', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (139,426 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pacific Gas and Electric Company', 'pacific gas and electric company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (139,022 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aldi', 'aldi', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (138,808 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United States Steel', 'united states steel', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (136,058 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jbs USA Food Company Holdings', 'jbs usa food company holdings', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (135,412 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trane U.s', 'trane us', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (135,040 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pseg Power', 'pseg power', 'private', 'Securian Life Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (132,042 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Public Service Electric and Gas Company', 'public service electric and gas company', 'private', 'Securian Life Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (132,042 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees - Afl-cio Mutual Benefit Plan', 'board of trustees  aflcio mutual benefit plan', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (131,968 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Estes Express Lines', 'estes express lines', 'private', 'New York Life Group Benefit Solutions', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (128,281 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Advance Stores Company', 'advance stores company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (127,647 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Permanente Medical Group', 'the permanente medical group', 'private', 'Trustmark', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (127,244 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Exxon Mobil', 'exxon mobil', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (126,735 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seiu Local 503, Opeu', 'seiu local 503 opeu', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (126,194 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The American National Red Cross', 'the american national red cross', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (125,699 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Td Bank, N.a', 'td bank na', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (125,053 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Line Construction Benefit Fund', 'board of trustees of line construction benefit fund', 'private', 'Trustmark Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (125,015 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Westrock Company', 'westrock company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (124,499 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Association of Community Service Agents', 'association of community service agents', 'private', 'Voya Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (124,241 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('7-eleven', '7eleven', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (124,220 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ssm Health Care', 'ssm health care', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (123,486 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nationwide Mutual Insurance Company', 'nationwide mutual insurance company', 'private', 'Nationwide Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (123,107 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Penske Truck Leasing', 'penske truck leasing', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (121,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Primus Group', 'primus group', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (121,446 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Sound Health & Wellness Trust', 'board of trustees sound health  wellness trust', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (121,133 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Operating Engineers Health', 'board of trustees operating engineers health', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (119,615 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Njha Insurance Fund', 'njha insurance fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (118,420 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schlumberger Technology', 'schlumberger technology', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (118,328 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Medical Care', 'national medical care', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (117,807 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sysco', 'sysco', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (117,550 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Carpenters Benefit Plans of St. Louis', 'trustees of carpenters benefit plans of st louis', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (116,680 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Farmers Group', 'farmers group', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (115,329 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dana Limited', 'dana limited', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (114,801 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Constellation Energy Generation', 'constellation energy generation', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (114,671 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cleveland-cliffs Steel', 'clevelandcliffs steel', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (113,528 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('G&a Outsourcing', 'ga outsourcing', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (112,807 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Us Foods', 'us foods', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (112,034 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('M&t Bank', 'mt bank', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (111,988 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Securitas Security Services USA', 'securitas security services usa', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (111,414 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Teamsters Union Local 653 Welfare Fund', 'teamsters union local 653 welfare fund', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (109,798 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Giant Eagle', 'giant eagle', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (108,446 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Texas Health Resources', 'texas health resources', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (107,543 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bjc Health System Dba Bjc Healthcare', 'bjc health system dba bjc healthcare', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (107,225 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Georgia-pacific', 'georgiapacific', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (106,759 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transdev Services', 'transdev services', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (105,915 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Liberty Mutual Group', 'liberty mutual group', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (105,656 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Marathon Petroleum Company', 'marathon petroleum company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (105,243 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Laboratory', 'laboratory', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (103,431 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Geico', 'geico', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (102,502 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Travelers Companies', 'travelers companies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (102,187 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('3m Company', '3m company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (101,846 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thomas Jefferson University', 'thomas jefferson university', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (101,077 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ochsner Clinic Foundation', 'ochsner clinic foundation', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (100,861 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Metlife Group', 'metlife group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (100,627 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Western States Carpenters Health and Welfare Trust', 'western states carpenters health and welfare trust', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (100,010 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Genentech', 'genentech', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (99,428 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Exel', 'exel', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (98,547 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jacobs Engineering Group', 'jacobs engineering group', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (97,700 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Genuine Parts Company', 'genuine parts company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (96,132 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tata America International', 'tata america international', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (95,739 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Intermountain Healthcare', 'intermountain healthcare', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (95,371 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Smithfield Foods', 'smithfield foods', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (95,332 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Berry Global', 'berry global', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (95,278 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Select Medical', 'select medical', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (94,795 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Old Dominion Freight Line', 'old dominion freight line', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (94,536 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jones Lang Lasalle Americas', 'jones lang lasalle americas', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (94,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brf Hospital Holdings', 'brf hospital holdings', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (93,721 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fairview Health Services', 'fairview health services', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (93,500 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bayer', 'bayer', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (93,462 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Biocom', 'biocom', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (93,248 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the Ccpoa Benefit Trust Fund', 'board of trustees of the ccpoa benefit trust fund', 'private', 'New York Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (92,678 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tractor Supply Company', 'tractor supply company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (92,532 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baylor Scott & White Holdings', 'baylor scott  white holdings', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (91,772 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kpmg Llp', 'kpmg llp', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (91,396 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Parker Hannifin', 'parker hannifin', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (91,190 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Honda Motor', 'american honda motor', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (91,105 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Railroad Passenger', 'national railroad passenger', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (90,754 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Becton, Dickinson and Company', 'becton dickinson and company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (90,651 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shell Oil Company', 'shell oil company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (90,518 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('First Student', 'first student', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (89,597 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Coca-cola Company', 'the cocacola company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (89,297 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Norton Healthcare', 'norton healthcare', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (88,926 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hartford Fire Insurance Company', 'hartford fire insurance company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (88,901 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wellstar Health System', 'wellstar health system', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (88,321 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Piedmont Healthcare', 'piedmont healthcare', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (88,074 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('J.b. Hunt Transport', 'jb hunt transport', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (87,209 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stanford Health Care', 'stanford health care', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (86,940 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dte Energy Corporate', 'dte energy corporate', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (86,602 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saia Motor Freight Line', 'saia motor freight line', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (86,487 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of the University of Pennsylvania', 'trustees of the university of pennsylvania', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (86,436 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Marriott International', 'marriott international', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (86,237 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vanderbilt University Medical Center', 'vanderbilt university medical center', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (86,069 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Navy Federal Credit Union', 'navy federal credit union', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (85,472 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northwestern Memorial Healthcare', 'northwestern memorial healthcare', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (85,338 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('3m Employees Benefits Trust Association', '3m employees benefits trust association', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (85,067 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bristol-myers Squibb Company', 'bristolmyers squibb company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (84,880 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sanford', 'sanford', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (84,818 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Joint Board of Trustees, Southwest Carpenters Health and Welfare Trust', 'joint board of trustees southwest carpenters health and welfare trust', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (84,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mms USA Holdings', 'mms usa holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (84,693 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aya Healthcare', 'aya healthcare', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (84,681 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bass Pro Group', 'bass pro group', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (83,714 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hackensack Meridian Health', 'hackensack meridian health', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (83,575 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amedisys Holding', 'amedisys holding', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (82,363 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the Heartland Health and Wellness Fund', 'board of trustees of the heartland health and wellness fund', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (81,970 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Bank of New York Mellon', 'the bank of new york mellon', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (81,861 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of the University of Pa', 'trustees of the university of pa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (81,743 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prisma Health', 'prisma health', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (81,735 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vensure Employer Services', 'vensure employer services', 'private', 'Guardian Life Insurance Company Of America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (80,733 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bmo Financial', 'bmo financial', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (80,476 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Beth Israel Lahey Health', 'beth israel lahey health', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (80,471 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Willis North America', 'willis north america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (80,285 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('U.s. Oncology', 'us oncology', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (80,163 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Allstate Ins', 'allstate ins', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (79,949 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quest Diagnostics Clinical Laboratories', 'quest diagnostics clinical laboratories', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (79,638 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mainehealth Services', 'mainehealth services', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (79,131 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mars, Incorporated', 'mars incorporated', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (79,018 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pilot Travel Centers', 'pilot travel centers', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (78,858 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Envoy Air', 'envoy air', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (78,852 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the United Welfare Fund', 'board of trustees of the united welfare fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (78,477 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Entergy', 'entergy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (78,212 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lifepoint Health', 'lifepoint health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,941 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Columbia University C/o Benefits Department', 'trustees of columbia university co benefits department', 'private', 'New York Life Group Insurance Company Of Ny', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,490 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees In/ky/oh Rgnl Council of Carpenters Welfare Fund', 'board of trustees inkyoh rgnl council of carpenters welfare fund', 'private', 'Anthem', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,306 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Indiana University Health', 'indiana university health', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,302 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quanta Services Management Partnership, L.p', 'quanta services management partnership lp', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,141 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('California Teachers Association', 'california teachers association', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,053 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Nycdcc Welfare Fund', 'board of trustees of nycdcc welfare fund', 'private', 'Amalgamated Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (77,050 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arthur J. Gallagher (illinois)', 'arthur j gallagher illinois', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (76,846 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hyatt', 'hyatt', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (76,800 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Republic Services', 'republic services', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (76,647 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Paper Company', 'international paper company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (76,146 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shell USA', 'shell usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (76,081 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Memorial Hermann Health System', 'memorial hermann health system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (75,974 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bae Systems', 'bae systems', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (75,394 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cedars-sinai Medical Center', 'cedarssinai medical center', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (74,905 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University of Rochester', 'university of rochester', 'private', 'Standard Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (74,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Magna International of America', 'magna international of america', 'private', 'Northwestern Mutual Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (74,540 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Unifirst', 'unifirst', 'private', 'Life Insurance Company Of America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (74,435 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Science Applications International', 'science applications international', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (74,264 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Coca Cola Bottling Company United', 'coca cola bottling company united', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (73,407 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Froedtert Thedacare Health', 'froedtert thedacare health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (72,886 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Washington Teamsters Welfare Trust', 'board of trustees washington teamsters welfare trust', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (72,826 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paramount Global Fka Viacomcbs', 'paramount global fka viacomcbs', 'private', 'Metropolitian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (72,704 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Performance Food Group', 'performance food group', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (72,157 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hdr', 'hdr', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (71,888 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ross Stores', 'ross stores', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (71,782 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('W W Grainger', 'w w grainger', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (71,679 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nextera Energy', 'nextera energy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (71,627 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sap America', 'sap america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (71,574 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Chinese American Service League', 'chinese american service league', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (71,518 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Osf Healthcare System', 'osf healthcare system', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (70,615 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crh Americas', 'crh americas', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (70,469 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Memorial Sloan-kettering Cancer Center', 'memorial sloankettering cancer center', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (70,301 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Mentor Holdings', 'national mentor holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (69,680 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Allegis Group', 'allegis group', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (69,589 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Keycorp', 'keycorp', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (69,151 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Toyota Industries North America', 'toyota industries north america', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (68,456 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Texas Children''s Hospital', 'texas childrens hospital', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (68,051 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Technology & Engineering Solutions of Sandia', 'national technology  engineering solutions of sandia', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (67,973 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stanley Black & Decker', 'stanley black  decker', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (67,526 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Inova Health System Foundation', 'inova health system foundation', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (67,429 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saint-gobain', 'saintgobain', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (67,356 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rescare', 'rescare', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (67,050 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Oilwell Varco', 'national oilwell varco', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,735 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees Midwest Operating Engineers Welfare Fund', 'board of trustees midwest operating engineers welfare fund', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,594 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oasis Outsourcing Holdings', 'oasis outsourcing holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,541 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Savannah River Nuclear Solutions', 'savannah river nuclear solutions', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,401 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The S2 HR Solutions Group 1', 'the s2 hr solutions group 1', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,354 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Charles Schwab', 'the charles schwab', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,347 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pseg Services', 'pseg services', 'private', 'Securian Life Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (66,021 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rural Metro', 'rural metro', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (65,075 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Concentrix Cvg', 'concentrix cvg', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (65,045 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Omnicom Group Health and Welfare Benefits Plan', 'omnicom group health and welfare benefits plan', 'private', 'National Union Fire Ins. Co. Of Pittsburgh Pa', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (64,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cognizant Technology Solutions U.s', 'cognizant technology solutions us', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (64,507 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ricoh USA', 'ricoh usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (64,365 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('New York Life Insurance Company', 'new york life insurance company', 'private', 'New York Life Group Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (64,317 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Allina Health System', 'allina health system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (64,118 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Capgemini America', 'capgemini america', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (64,072 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Delhaize America', 'delhaize america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (63,947 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sequoia One Peo', 'sequoia one peo', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (63,674 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shaw Industries Group', 'shaw industries group', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (63,185 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Electric Power Service', 'american electric power service', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (63,118 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Whirlpool', 'whirlpool', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (63,095 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Grid USA Service Company', 'national grid usa service company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,831 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Chubb Ina Holdings', 'chubb ina holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,764 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baptist Healthcare System', 'baptist healthcare system', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,275 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Clean Harbors Environmental Services', 'clean harbors environmental services', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,267 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Omnicom Benefits', 'omnicom benefits', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,237 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Caliber Holdings', 'caliber holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,074 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Conduent Business', 'conduent business', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (62,033 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ensign Services', 'ensign services', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,991 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('New York City District Council 37, Afscme, Afl-cio', 'new york city district council 37 afscme aflcio', 'private', 'Transamerica Financial Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,867 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ferguson Enterprises', 'ferguson enterprises', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,811 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Clayton Homes', 'clayton homes', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,786 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Xcel Energy', 'xcel energy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,614 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ahs Management Company', 'ahs management company', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,535 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sprouts Farmers Markets Holdings', 'sprouts farmers markets holdings', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,508 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Archer Daniels Midland Company', 'archer daniels midland company', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (61,507 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees I.a.t.s.e. National Health & Welfare Fund', 'board of trustees iatse national health  welfare fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,911 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Deere & Company', 'deere  company', 'private', 'Minnesota Life Insurance Co.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,798 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Methodist Hospital', 'the methodist hospital', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,747 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Novant Health', 'novant health', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,645 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Business Council of New York State', 'the business council of new york state', 'private', 'Equitable Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,592 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Koch Companies', 'koch companies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,570 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northside Hospital', 'northside hospital', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,436 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wake Forest Baptist Medical Center', 'wake forest baptist medical center', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,274 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hartford Healthcare', 'hartford healthcare', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (60,137 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Infosys Limited', 'infosys limited', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,742 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('President & Fellows of Harvard College Harvard Human Resources, Benefi', 'president  fellows of harvard college harvard human resources benefi', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,683 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Elior', 'elior', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,543 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Massachusetts Mutual Life Insurance Company', 'massachusetts mutual life insurance company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,510 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Glaxosmithkline', 'glaxosmithkline', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,377 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('R. R. Donnelley & Sons Company', 'r r donnelley  sons company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,309 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Henry Ford Health System', 'henry ford health system', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,275 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('In-n-out Burgers, a California', 'innout burgers a california', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (59,225 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hilton Resorts', 'hilton resorts', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,602 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Basf', 'basf', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,526 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mcdonalds Licensees Health and Welfare Trust', 'mcdonalds licensees health and welfare trust', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,416 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ttec Services', 'ttec services', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,381 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('St. Joseph Health System', 'st joseph health system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,305 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zimmer Biomet Holdings', 'zimmer biomet holdings', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,289 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prohealth Physicians, P.c', 'prohealth physicians pc', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,212 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Applied Materials', 'applied materials', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (58,096 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('City of Hope National Medical Center', 'city of hope national medical center', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (57,603 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Global Medical Response', 'global medical response', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (57,531 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sentara Healthcare', 'sentara healthcare', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (57,445 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sutter Health Pacific', 'sutter health pacific', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (57,362 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Halliburton Company', 'halliburton company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (57,353 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mgm Resorts International', 'mgm resorts international', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (57,102 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Warner Bros. Discovery', 'warner bros discovery', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,846 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amentum Government Services Parent Holding', 'amentum government services parent holding', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,814 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Elevator Industry Health Benefit Plan Board of Trustees', 'national elevator industry health benefit plan board of trustees', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,743 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Assa Abloy', 'assa abloy', 'private', 'Reliancestandard Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,713 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Coadvantage Resources', 'coadvantage resources', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,698 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Federal Express', 'federal express', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,664 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Heartland Dental', 'heartland dental', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,650 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Daimler Truck North America', 'daimler truck north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (56,604 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nucor', 'nucor', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nucor Yamato Steel Company', 'nucor yamato steel company', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Accentcare', 'accentcare', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,357 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Temple University Health System', 'temple university health system', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,225 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Yum Brands', 'yum brands', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,205 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Principal Life Insurance Company', 'principal life insurance company', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,142 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University Hospitals Health System', 'university hospitals health system', 'private', 'Medmutual Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (55,125 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Love''s Travel Stops & Country Stores', 'loves travel stops  country stores', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,983 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Perdue Farms', 'perdue farms', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,905 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Yale New Haven Health Services', 'yale new haven health services', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,735 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rippling Peo 1', 'rippling peo 1', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,674 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gxo Enterprise', 'gxo enterprise', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,546 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Caesars Enterprise', 'caesars enterprise', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,368 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Robert Bosch', 'robert bosch', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,338 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Express Company and Its Participating Subsidiaries', 'american express company and its participating subsidiaries', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (54,166 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Interpublic Group of Companies', 'the interpublic group of companies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,957 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Essilorluxottica USA', 'essilorluxottica usa', 'private', 'Mcs Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,948 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hcl America', 'hcl america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,894 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mount Sinai Health System', 'mount sinai health system', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,824 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Air Distribution Technologies', 'air distribution technologies', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,807 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Children''s Hospital', 'the childrens hospital', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,750 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mclaren Health Care', 'mclaren health care', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,720 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Greystar Management', 'greystar management', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,632 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Ca Service Employees Health and Welfare Trust', 'board of trustees of ca service employees health and welfare trust', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,563 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Texas Instruments Incorporated', 'texas instruments incorporated', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,501 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Asplundh Tree Expert', 'asplundh tree expert', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,462 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Solvay USA', 'solvay usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,335 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Spectrum Health System', 'spectrum health system', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (53,136 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Grifols Shared Services North America', 'grifols shared services north america', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,985 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Novartis', 'novartis', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,970 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Neca/ibew Family Medical Care Trust Fund', 'board of trustees of necaibew family medical care trust fund', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,874 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pacific Architects and Engineers', 'pacific architects and engineers', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,459 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ohiohealth', 'ohiohealth', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,282 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Iqvia', 'iqvia', 'private', 'Mcs Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,256 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Sag-aftra Health Plan', 'board of trustees sagaftra health plan', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,223 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vca', 'vca', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,184 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mondelez Global', 'mondelez global', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (52,061 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Citizens Financial Group', 'citizens financial group', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,835 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baptist Health South Florida', 'baptist health south florida', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,717 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eli Lilly and Company', 'eli lilly and company', 'private', 'American United Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ppg Industries', 'ppg industries', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Consolidated Communications Holdings', 'consolidated communications holdings', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,682 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Steward Health Care System', 'steward health care system', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,367 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quotient Sciences- Philadelphia', 'quotient sciences philadelphia', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,343 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kindercare Education', 'kindercare education', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,302 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Penney Opco', 'penney opco', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,126 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Laborers Health & Wel Trust Fd for Southern Califor', 'board of trustees laborers health  wel trust fd for southern califor', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,123 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Anheuser-busch Companies', 'anheuserbusch companies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,033 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hy-vee', 'hyvee', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,028 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Reyes Holdings', 'reyes holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (51,019 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wellspan Health', 'wellspan health', 'private', 'Unum - Provident Life And Accident Insurance Copany', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (50,943 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Telecommunications', 'national telecommunications', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (50,602 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Continental Tire the Americas', 'continental tire the americas', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (50,375 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rideout Memorial Hospital', 'rideout memorial hospital', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (50,356 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baker Hughes Holdings', 'baker hughes holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (50,241 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quad/graphics', 'quadgraphics', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,994 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The University of Chicago', 'the university of chicago', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,976 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crown Equipment', 'crown equipment', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Forest River', 'forest river', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sanofi-aventis U.s', 'sanofiaventis us', 'private', 'Triple-S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,563 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sunbelt Rentals', 'sunbelt rentals', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,397 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Mid-america Carpenters Regional Council Health Fu', 'board of trustees of midamerica carpenters regional council health fu', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (49,149 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wawa', 'wawa', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,961 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees Ufcw and Participating Employers New England Health Fund', 'trustees ufcw and participating employers new england health fund', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,952 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Triad National Security', 'triad national security', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,930 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Charles River Laboratories', 'charles river laboratories', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,920 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ulta Salon, Cosmetics & Fragrances', 'ulta salon cosmetics  fragrances', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,822 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('St. Luke''s Health Network', 'st lukes health network', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,537 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Scripps Health', 'scripps health', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Michaels Stores', 'michaels stores', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,459 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Orange County Employees Health & Welfare', 'orange county employees health  welfare', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,443 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Medstar Health', 'medstar health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,438 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Foster Poultry Farms', 'foster poultry farms', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,305 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Automobile Club of So California', 'automobile club of so california', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (48,002 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lyondell Chemical Company', 'lyondell chemical company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,974 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rtg Furniture', 'rtg furniture', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,921 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Abm Industries Incorporated', 'abm industries incorporated', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,787 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Gillette Company', 'the gillette company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,785 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sedgwick Claims Management Services', 'sedgwick claims management services', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,776 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hormel Foods', 'hormel foods', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,638 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Hershey Company', 'the hershey company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,520 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nevada Gold Mines', 'nevada gold mines', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,498 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nyu Langone Hospitals', 'nyu langone hospitals', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,486 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rentokil North America', 'rentokil north america', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,483 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nextep', 'nextep', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,474 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Takeda Pharmaceuticals U.s.a.,inc', 'takeda pharmaceuticals usainc', 'private', 'Mcs Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,460 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nisource', 'nisource', 'private', 'Minnesota Life Insurance Company - Supplemental', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,332 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Graphic Packaging International', 'graphic packaging international', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,322 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Steel Dynamics', 'steel dynamics', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (47,013 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Medline Industries', 'medline industries', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,812 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Union Pacific', 'union pacific', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Worksmart Systems', 'worksmart systems', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,790 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Brotherhood of Electrical Workers', 'international brotherhood of electrical workers', 'private', 'Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,771 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Skf USA', 'skf usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,710 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tenneco Automotive Operating Company', 'tenneco automotive operating company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,705 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Molina Healthcare', 'molina healthcare', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,611 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wpp Group USA', 'wpp group usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,527 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Swbc Professional Employer Services V', 'swbc professional employer services v', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,420 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Teamsters Life Insurance Trust Fund', 'board of trustees of teamsters life insurance trust fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,405 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees New York Hotel Trades Council &', 'board of trustees new york hotel trades council', 'private', 'The Standard Life Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,376 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Geodis Logistics', 'geodis logistics', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,352 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Steris', 'steris', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,348 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Presbyterian Healthcare Services', 'presbyterian healthcare services', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,332 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bloomberg L.p', 'bloomberg lp', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,290 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Harbor Freight Tools USA', 'harbor freight tools usa', 'private', 'Nationwide', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,258 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Proservice Pacific', 'proservice pacific', 'private', 'Usuable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,085 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mclane Company', 'mclane company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,046 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Rentals', 'united rentals', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,033 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ppl Services', 'ppl services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (46,015 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bj''s Wholesale Club', 'bjs wholesale club', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,943 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Learning Care Group', 'learning care group', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,908 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fiserv Solutions', 'fiserv solutions', 'private', 'Life Insurance Of Company Of North America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,887 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cincinnati Childrens Hospital Medical Center', 'cincinnati childrens hospital medical center', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,813 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transcanada USA Services', 'transcanada usa services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,659 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Usic', 'usic', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,503 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Spirit Airlines', 'spirit airlines', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,458 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mohawk Esv', 'mohawk esv', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,441 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Volkswagen Group of America', 'volkswagen group of america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,324 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kimberly-clark', 'kimberlyclark', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,138 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Natural Foods', 'united natural foods', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,097 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Emory Healthcare', 'emory healthcare', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,078 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('St. Lukes Health System', 'st lukes health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,069 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nfi Industries', 'nfi industries', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,064 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Winco Holdings', 'winco holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,055 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Caci International', 'caci international', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (45,030 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Newyork-presbyterian Hospital', 'newyorkpresbyterian hospital', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (44,519 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('State Street', 'state street', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (44,361 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Board of Trustees of Leland Stanford Junior University', 'the board of trustees of leland stanford junior university', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (44,358 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sephora USA', 'sephora usa', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (44,020 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Delhaize America America', 'delhaize america america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,879 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Centracare Health System', 'centracare health system', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,845 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Ilwu-pma Welfare Plan', 'trustees of ilwupma welfare plan', 'private', 'Cigna Life Insurance Co. Of North America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,678 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Emerson Electric Company', 'emerson electric company', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,630 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Princeton University', 'trustees of princeton university', 'private', 'Starr Indemnity & Liability Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,551 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Council of Ymcas of the USA', 'national council of ymcas of the usa', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,323 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Valvoline', 'valvoline', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,301 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Geisinger System Services', 'geisinger system services', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,285 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ahold USA', 'ahold usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,193 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cornerstone Building Brands', 'cornerstone building brands', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,170 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hobby Lobby Stores', 'hobby lobby stores', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,101 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wec Energy Group', 'wec energy group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,081 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Highmark Health', 'highmark health', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,045 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Penn State Health', 'penn state health', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (43,038 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of California Assoc. of Golf and Private Clubs Welfare', 'trustees of california assoc of golf and private clubs welfare', 'private', 'Anthem', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,805 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Regions Financial', 'regions financial', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,763 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Catholic Health Services of Long Island', 'catholic health services of long island', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,758 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Synchrony Financial', 'synchrony financial', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,356 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wegmans Food Markets', 'wegmans food markets', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,316 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seminole Tribe of Florida', 'seminole tribe of florida', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,234 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Visa', 'visa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,194 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Questco Holdings', 'questco holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (42,035 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees Writers'' Guild - Industry Health Fund', 'trustees writers guild  industry health fund', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,953 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Harris Teeter Supermarkets', 'harris teeter supermarkets', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,805 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Extensis Group', 'extensis group', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,785 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Whelan Security Management Company', 'whelan security management company', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,747 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baptist Health System', 'baptist health system', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,733 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Beaumont Health', 'beaumont health', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,718 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paychex', 'paychex', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,717 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees Northern Cali General Teamsters Security Fund', 'board of trustees northern cali general teamsters security fund', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,558 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pentair', 'pentair', 'private', 'National Union Fires Insurance Company Of Pittsburgh, Pa', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,385 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees New York State Nurses Association Benefits Fund', 'board of trustees new york state nurses association benefits fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,186 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Xerox', 'xerox', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,066 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kellogg Brown & Root', 'kellogg brown  root', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,061 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ikea North America', 'ikea north america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,059 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Life Care Centers of America', 'life care centers of america', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,059 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alaska Airlines', 'alaska airlines', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (41,047 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Acadia Healthcare Company', 'acadia healthcare company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,901 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Discover Financial Services', 'discover financial services', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,760 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Huntington Bancshares Incorporated', 'huntington bancshares incorporated', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,640 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Multicare Health System', 'multicare health system', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,637 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Newell Operating Company', 'newell operating company', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,594 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Packaging', 'packaging', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,569 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Burlington Coat Factory Warehouse', 'burlington coat factory warehouse', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,502 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('West Penn Allegheny Health System', 'west penn allegheny health system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,421 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eversource Energy Service Company', 'eversource energy service company', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,420 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University of Maryland Medical System', 'university of maryland medical system', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,414 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aimbridge Hospitality Holdings', 'aimbridge hospitality holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,382 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Penn Entertainment', 'penn entertainment', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,320 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Equitable Financial Life Insurance Company', 'equitable financial life insurance company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,259 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('New Albertsons', 'new albertsons', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,214 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern Glazer''s Wine & Spirits', 'southern glazers wine  spirits', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,121 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mattress Firm', 'mattress firm', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (40,020 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sonoco Products Company', 'sonoco products company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,822 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Timken Company', 'the timken company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,780 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Staples', 'staples', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,747 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baystate Health', 'baystate health', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,576 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Great Lakes Cheese', 'great lakes cheese', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,555 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Laborers District Council of W. Pa Welfare Fund Board of Trustees', 'laborers district council of w pa welfare fund board of trustees', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,537 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Auto Club Insurance Association', 'auto club insurance association', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,532 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University of Miami', 'university of miami', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,475 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lehigh Valley Health Network', 'lehigh valley health network', 'private', 'Life Insurance Of North America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,470 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Main Line Health', 'main line health', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,433 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Frontier Communications Parent', 'frontier communications parent', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,407 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gordon Food Service', 'gordon food service', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,353 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amn Healthcare', 'amn healthcare', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,309 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Reliance', 'reliance', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,273 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Benchling', 'benchling', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,197 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bot North Atlantic States Carpenters Health Benefits Fund', 'bot north atlantic states carpenters health benefits fund', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,157 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schneider Electric Holdings', 'schneider electric holdings', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,005 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Flex N Gate Ventra Greenwich', 'flex n gate ventra greenwich', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (39,003 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Builders & Contractors Supply', 'american builders  contractors supply', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,999 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('T Rowe Price Group', 't rowe price group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,934 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees Ufcw Employers Health and Welfare Plan - Atlanta', 'board of trustees ufcw employers health and welfare plan  atlanta', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,919 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Penske Automotive Group', 'penske automotive group', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,898 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carpenters Health and Welfare Trust Fund for Northern California', 'carpenters health and welfare trust fund for northern california', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,739 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Doosan Bobcat North America', 'doosan bobcat north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,561 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ubs Financial Services', 'ubs financial services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,514 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ufp Industries', 'ufp industries', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,482 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Peoplease', 'peoplease', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,467 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eg Retail (america)', 'eg retail america', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,349 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brightview Landscapes', 'brightview landscapes', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,299 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sonepar Management U.s', 'sonepar management us', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (38,196 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Unifi Aviation', 'unifi aviation', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,933 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Postal Workers Union, Afl-cio', 'american postal workers union aflcio', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,931 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fluor Marine Propulsion', 'fluor marine propulsion', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,862 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Durham School Services', 'durham school services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,834 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lineage Logistics Holdings', 'lineage logistics holdings', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,812 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('R1 Rcm Holdco', 'r1 rcm holdco', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,689 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wsp USA Buildings', 'wsp usa buildings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,660 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Insurance and Benefits Trust of the Porac', 'insurance and benefits trust of the porac', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,507 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Moog', 'moog', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,506 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Johns Hopkins Hospital', 'johns hopkins hospital', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,501 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stride', 'stride', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,442 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Atlantic Health System', 'atlantic health system', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,409 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dick''s Clothing and Sporting Goods', 'dicks clothing and sporting goods', 'private', 'Nationwide', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,333 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kwik Trip', 'kwik trip', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,321 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Trustees of the Employee Benefits Trust', 'the trustees of the employee benefits trust', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,153 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Galway Holdings', 'galway holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (37,125 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Peter Kiewit Sons''', 'peter kiewit sons', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,881 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carilion Clinic', 'carilion clinic', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,859 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Irb Holding', 'irb holding', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,832 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Astrazeneca Pharmaceuticals', 'astrazeneca pharmaceuticals', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,707 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Henry Crown & Company S', 'henry crown  company s', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,694 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Micron Technology', 'micron technology', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,686 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paccar', 'paccar', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,614 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Srs Distribution', 'srs distribution', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,598 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Enterprise Products Company', 'enterprise products company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,547 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bechtel Global', 'bechtel global', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,527 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oshkosh', 'oshkosh', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Consolidated Edison Company of New York', 'consolidated edison company of new york', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,410 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Medical Management International', 'medical management international', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,398 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crst, the Transportation Solution', 'crst the transportation solution', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,355 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Randstad North America', 'randstad north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,329 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Johns Hopkins University Applied Physics Laboratory', 'the johns hopkins university applied physics laboratory', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,318 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Heidelberg Materials US', 'heidelberg materials us', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,315 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Turner Industries Group', 'turner industries group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,266 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Canon U.s.a', 'canon usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,224 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oncor Electric Delivery Company', 'oncor electric delivery company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,126 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zions Bancorporation, N.a', 'zions bancorporation na', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,116 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Altria Client', 'altria client', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,109 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Childrens Hospital of Philadelphia', 'the childrens hospital of philadelphia', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,066 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Froedtert Health', 'froedtert health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,042 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Essentia Health', 'essentia health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (36,030 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Activision Blizzard', 'activision blizzard', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,913 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Boston Medical Center', 'boston medical center', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,907 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Barclays Services', 'barclays services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,883 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cook Group Incorporated', 'cook group incorporated', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,862 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stifel Financial', 'stifel financial', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,705 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Qvc', 'qvc', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,626 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Post Holdings', 'post holdings', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,583 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northwestern Mutual Life Ins.co', 'northwestern mutual life insco', 'private', 'Northwestern Mutual Life Ins. Co.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,510 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Philips North America', 'philips north america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,391 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Surgical Care Affiliates', 'surgical care affiliates', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,364 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Contractors Insurance Trust', 'contractors insurance trust', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,341 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dish Network', 'dish network', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,274 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Auto-owners Insurance Company', 'autoowners insurance company', 'private', 'Auto-Owners Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,228 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cgi Technologies and Solutions', 'cgi technologies and solutions', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,216 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aimbridge Parent', 'aimbridge parent', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,207 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wolters Kluwer United States', 'wolters kluwer united states', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,075 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Memorial Health System', 'memorial health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,051 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eastman Kodak Company', 'eastman kodak company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,036 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Panasonic', 'panasonic', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (35,004 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Airgas', 'airgas', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,845 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Florida Health Sciences Center', 'florida health sciences center', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,750 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Constellation Software USA', 'constellation software usa', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,585 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Advantage Sales and Marketing', 'advantage sales and marketing', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,392 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bd of Trustee-amalgamated National Health Fund', 'bd of trusteeamalgamated national health fund', 'private', 'The Amalgamated Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,245 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Consolidated Nuclear Security', 'consolidated nuclear security', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,148 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Emory University Division of Human Resources', 'emory university division of human resources', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,129 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rite Aid', 'rite aid', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,085 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rush University Medical Center', 'rush university medical center', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (34,008 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ut-battelle', 'utbattelle', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,983 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wakemed', 'wakemed', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,949 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Waste Connections US', 'waste connections us', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,930 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hitachi America', 'hitachi america', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,886 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arconic', 'arconic', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,849 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mba Group Insurance Trust', 'mba group insurance trust', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,778 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mantech International', 'mantech international', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,707 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Midamerican Energy Company', 'midamerican energy company', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,536 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Virgin Atlantic Airways', 'virgin atlantic airways', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,424 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Xpo Cnw', 'xpo cnw', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,351 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Unified Women''s Healthcare', 'unified womens healthcare', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,287 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Denso International America', 'denso international america', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,263 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Andersen', 'andersen', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,249 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Hearst', 'the hearst', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,213 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Haier US Appliance Solutions', 'haier us appliance solutions', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,202 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Burlington Northern Santa Fe', 'burlington northern santa fe', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,186 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Marmon Holdings', 'marmon holdings', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,110 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sharp Healthcare', 'sharp healthcare', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (33,044 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Computer Sciences', 'computer sciences', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,904 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aisin Light Metals', 'aisin light metals', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,850 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Colliers Engineering & Design', 'colliers engineering  design', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,813 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Slalom', 'slalom', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,800 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Panera', 'panera', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,789 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Csl Behring', 'csl behring', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,769 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rpc', 'rpc', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,672 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Genesis Administrative', 'genesis administrative', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,670 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alcon Vision', 'alcon vision', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,665 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rbc USA Holdco', 'rbc usa holdco', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Benefits Plus Trust Fund Welfare Benefit Plan', 'benefits plus trust fund welfare benefit plan', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,579 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Spartannash Company', 'spartannash company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,571 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Umass Memorial Health Care', 'umass memorial health care', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,567 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Providence Group', 'providence group', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,471 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of 1199seiu Greater New York Benefit Fund', 'board of trustees of 1199seiu greater new york benefit fund', 'private', 'Amalgamated Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,445 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Turner', 'the turner', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,441 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('V2x', 'v2x', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,435 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sunoco Gp', 'sunoco gp', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,428 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bbu', 'bbu', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,395 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Barnes & Noble', 'barnes  noble', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,313 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baptist Health', 'baptist health', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,213 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('First-citizens Bank & Trust Company', 'firstcitizens bank  trust company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,181 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Academic Medical Group', 'academic medical group', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,128 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Medical Solutions', 'medical solutions', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,100 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kohler', 'kohler', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (32,078 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cemex', 'cemex', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,990 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Capstone Logistics', 'capstone logistics', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,973 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Blue Cross and Blue Shield of Florida', 'blue cross and blue shield of florida', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,951 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nebraska Bankers Assn Voluntary Employees Beneficiary Association', 'nebraska bankers assn voluntary employees beneficiary association', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,951 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shands Teaching Hospital and Clinics', 'shands teaching hospital and clinics', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,923 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alight Solutions', 'alight solutions', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,870 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Uc Health', 'uc health', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,693 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Manufacturers Investment', 'the manufacturers investment', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,652 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sci Shared Resources', 'sci shared resources', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,635 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Consumers Energy Company and Other Cms Companies', 'consumers energy company and other cms companies', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,608 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Swire Pacific Holdings', 'swire pacific holdings', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,578 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lennar', 'lennar', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,542 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crosscountry Mortgage', 'crosscountry mortgage', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,424 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Raymond James Financial', 'raymond james financial', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,355 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Peraton', 'peraton', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,327 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Radian Group', 'radian group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,317 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Worldwide Flight Services', 'worldwide flight services', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,303 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The University of Vermont Health Network', 'the university of vermont health network', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,293 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Altres Global Business Services', 'altres global business services', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,282 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees', 'board of trustees', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,209 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rollins', 'rollins', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,195 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Relx', 'relx', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,177 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nutrien US', 'nutrien us', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,170 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rochester Regional Health', 'rochester regional health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,139 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Colgate-palmolive Company', 'colgatepalmolive company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,116 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pratt Industries', 'pratt industries', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,108 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kellermeyer Bergensons', 'kellermeyer bergensons', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,099 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Santander Holdings USA', 'santander holdings usa', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,069 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Helpside', 'helpside', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,057 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wipro Limited', 'wipro limited', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (31,009 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Weyerhaeuser Company', 'weyerhaeuser company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,997 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vulcan Materials Company', 'vulcan materials company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,985 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schneider National', 'schneider national', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,849 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sisters of Charity of Leavenworth Health System', 'sisters of charity of leavenworth health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,833 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Auto Sprinkler Welfare Fund Joint Board of Trustees', 'national auto sprinkler welfare fund joint board of trustees', 'private', 'Aetna Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,798 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lippert Components', 'lippert components', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,795 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rivian', 'rivian', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,761 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brown & Root Industrial', 'brown  root industrial', 'private', 'Zurich American Life Inusurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,675 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sonic Automotive', 'sonic automotive', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,609 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hsbc North America Holdings', 'hsbc north america holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,547 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Black & Veatch Holding Company', 'black  veatch holding company', 'private', 'Triple S Salud Inc', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,521 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Duff Capital Investors', 'duff capital investors', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,455 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trader Joe''s Company', 'trader joes company', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,438 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Envision Healthcare Operating', 'envision healthcare operating', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,429 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Voya Services Company', 'voya services company', 'private', 'Reliastar Life Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,350 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quikrete Holdings', 'quikrete holdings', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,341 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Assoc of Firefighters Local 854', 'international assoc of firefighters local 854', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,302 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nuvance Health', 'nuvance health', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,218 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saber Healthcare Group, L.l.c', 'saber healthcare group llc', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,181 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Corteva Agriscience', 'corteva agriscience', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,164 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Carle Foundation', 'the carle foundation', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,161 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sky Chefs', 'sky chefs', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,084 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Altice USA', 'altice usa', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,083 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mckinsey & Company', 'mckinsey  company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,073 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Federal National Mortgage Association', 'federal national mortgage association', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,071 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ou Medicine', 'ou medicine', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (30,008 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Wendy''s Company', 'the wendys company', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,973 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hd Supply', 'hd supply', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,966 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Children''s Hospital Colorado', 'childrens hospital colorado', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,948 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Circle K Stores', 'circle k stores', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,946 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lawrence Livermore National Security', 'lawrence livermore national security', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,926 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Harbisonwalker International', 'harbisonwalker international', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,898 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kellanova', 'kellanova', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,898 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Boyd Group U.s', 'the boyd group us', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,883 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Graybar Electric Company', 'graybar electric company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,845 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Safelite Group', 'safelite group', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,834 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Adobe Incorporated', 'adobe incorporated', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,808 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Osi Restaurant Partners', 'osi restaurant partners', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,756 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Spirit Aerosystems Holdings', 'spirit aerosystems holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,699 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Community Health Network', 'community health network', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,682 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('U-haul Holding Company', 'uhaul holding company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,680 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rock Central', 'rock central', 'private', 'Massachusetts Mutual Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,567 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dpwn Holdings USA', 'dpwn holdings usa', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,546 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ashley Furniture Industries', 'ashley furniture industries', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,538 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('California Steel Industries', 'california steel industries', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,512 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ntt Data Americas', 'ntt data americas', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,510 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Netjets', 'netjets', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,470 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('State Bar of Texas Insurance Trust', 'state bar of texas insurance trust', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,421 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sheetz', 'sheetz', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,409 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Los Angeles City Employees Assn', 'los angeles city employees assn', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,380 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thomson Reuters Holdings', 'thomson reuters holdings', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,368 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Big Lots', 'big lots', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,311 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Montefiore Medical Center', 'montefiore medical center', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,176 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Swedish Health Services', 'swedish health services', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,092 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fj Management', 'fj management', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,022 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('First Source Employee Management', 'first source employee management', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (29,020 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Regeneron Pharmaceuticals', 'regeneron pharmaceuticals', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,996 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rsm US Llp', 'rsm us llp', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,988 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Reynolds American', 'reynolds american', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,979 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dairy Farmers of America', 'dairy farmers of america', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,975 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern California Gas Company', 'southern california gas company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,941 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nissan North America', 'nissan north america', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,849 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Parkview Health System', 'parkview health system', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,843 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Providence Administrative Consulting Services', 'providence administrative consulting services', 'private', 'Anthem', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,836 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Marvin Lumber and Cedar Company', 'marvin lumber and cedar company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,813 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southeastern Freight Lines', 'southeastern freight lines', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,759 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Valero Energy', 'valero energy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,727 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sterling Jewelers', 'sterling jewelers', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,608 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Central Midwest Regional Council of Carpenters Welfare Fun', 'trustees of central midwest regional council of carpenters welfare fun', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,589 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prime Healthcare Services', 'prime healthcare services', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,532 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ingles Markets Incorporated', 'ingles markets incorporated', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,523 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Usg', 'usg', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Merritt Hospitality', 'merritt hospitality', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,445 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Cast Iron Pipe Company', 'american cast iron pipe company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,341 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('C&s Wholesale Grocers', 'cs wholesale grocers', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,264 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Surgical Partners, Intl', 'united surgical partners intl', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,257 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Advanced Technology Services', 'advanced technology services', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,243 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Labor Alliance Managed Trust Fund', 'board of trustees labor alliance managed trust fund', 'private', 'Prudential Group Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,234 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Atrius Health', 'atrius health', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,231 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Volvo Group North America', 'volvo group north america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,171 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Chevron Phillips Chemical Company', 'chevron phillips chemical company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,022 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Heritage Grocers Group', 'heritage grocers group', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (28,020 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Space Exploration Technologies', 'space exploration technologies', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,959 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sunrise Senior Living Management', 'sunrise senior living management', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,958 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Beef Packing Company', 'national beef packing company', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,913 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Parsons', 'parsons', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,891 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Us Lbm Holdings, L.l.c', 'us lbm holdings llc', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,851 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Travel & Leisure', 'travel  leisure', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,834 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern California Edison Company', 'southern california edison company', 'private', 'New York Life Group Benefit Solution', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,827 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Endeavor Health', 'endeavor health', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,809 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Holcim Participations (us)', 'holcim participations us', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,790 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Henkel of America', 'henkel of america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,785 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vf', 'vf', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,765 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Integrity Marketing Group', 'integrity marketing group', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,752 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('California Metals Coalition', 'california metals coalition', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,747 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pds Veba Trust', 'pds veba trust', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,729 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Safran USA', 'safran usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,693 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Epic Systems', 'epic systems', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,619 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trinet HR Ii Holdings', 'trinet hr ii holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,519 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Host International', 'host international', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,467 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Health Care Facilities Staffing', 'health care facilities staffing', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,446 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zf North America', 'zf north america', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,412 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('S.c. Johnson & Son', 'sc johnson  son', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,410 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Employer Flexible HR', 'employer flexible hr', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,312 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Flynn Restaurant Group', 'flynn restaurant group', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,256 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pacific Southwest Container', 'pacific southwest container', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,255 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ss&c Technologies', 'ssc technologies', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,249 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Family Mutual Insurance Company, S.i', 'american family mutual insurance company si', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,211 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Novo Nordisk', 'novo nordisk', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,194 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Black Hills', 'black hills', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,188 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dayton Freight Lines', 'dayton freight lines', 'private', 'Rekistar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,145 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Olin', 'olin', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,089 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Americold Logistics', 'americold logistics', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,058 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('R & L Carriers', 'r  l carriers', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,051 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hubbell Incorporated & Subsidiaries', 'hubbell incorporated  subsidiaries', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,046 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Swissport North America Holdings', 'swissport north america holdings', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,044 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trugreen Limited Partnership', 'trugreen limited partnership', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,036 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Children''s Medical Center of Dallas Clinical Operations', 'childrens medical center of dallas clinical operations', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,032 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ballad Health', 'ballad health', 'private', 'Unum-Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (27,019 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Firstservice Residential', 'firstservice residential', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,977 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Clark Core', 'clark core', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,963 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Taylor Fresh Foods', 'taylor fresh foods', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,956 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fastenal Company & Subsidiaries', 'fastenal company  subsidiaries', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,954 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Renown Health', 'renown health', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,953 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Northern Trust Company', 'the northern trust company', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,935 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hendrick Automotive Group', 'hendrick automotive group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,907 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nebraska Methodist Health Syst', 'nebraska methodist health syst', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,897 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wayfair', 'wayfair', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,886 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Promedica Health System', 'promedica health system', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,882 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Refresco Beverages US', 'refresco beverages us', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,790 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Motors', 'international motors', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,780 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amerigas Propane', 'amerigas propane', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,760 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('C.h. Robinson Worldwide', 'ch robinson worldwide', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,689 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cedars-sinai Marina Hospital', 'cedarssinai marina hospital', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,548 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vs Service Company', 'vs service company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,530 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Land O''lakes', 'land olakes', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,526 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lincare', 'lincare', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,511 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Syneos Health', 'syneos health', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,499 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crb Management Services', 'crb management services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,488 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Health Care Service', 'health care service', 'private', 'Dearborn Nationallife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,408 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('L Brands Service Company', 'l brands service company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,407 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fujifilm Holdings America', 'fujifilm holdings america', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,384 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transamerica', 'transamerica', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,364 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Simpson Manufacturing Company', 'simpson manufacturing company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,363 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ameriteam Services', 'ameriteam services', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,301 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alphastaff', 'alphastaff', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,273 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Berkshire Hathaway Automotive', 'berkshire hathaway automotive', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,128 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Joint Board of Trustees of Ufcw Local 1500 Welfare Fund', 'joint board of trustees of ufcw local 1500 welfare fund', 'private', 'Anthem', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,067 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('St. Jude Children''s Research Hospital', 'st jude childrens research hospital', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,052 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Business Health Trust', 'business health trust', 'private', 'Lifemap Assurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (26,028 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wintrust Financial', 'wintrust financial', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,978 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tforce Holdings USA', 'tforce holdings usa', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,891 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('La-z-boy Incorporated', 'lazboy incorporated', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,778 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('General Atomics', 'general atomics', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,745 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Total System', 'total system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,655 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bright Horizons Childrens Centers', 'bright horizons childrens centers', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,649 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Highgate Hotels', 'highgate hotels', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,628 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Telephone and Data Systems', 'telephone and data systems', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,569 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Select Rehabilitation', 'select rehabilitation', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,565 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Vanguard Group', 'the vanguard group', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,526 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Averitt Express', 'averitt express', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,488 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Group Management Services', 'group management services', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,463 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Corecivic of Tennessee', 'corecivic of tennessee', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,453 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ohio Afscme Care Plan', 'ohio afscme care plan', 'private', 'Medmutual Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,448 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eurofins Nsc US', 'eurofins nsc us', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,447 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hub International Limited', 'hub international limited', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,425 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Curo Health', 'curo health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,357 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Heritage Academies', 'national heritage academies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,271 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trilogy Management Services', 'trilogy management services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,253 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lifebridge Health', 'lifebridge health', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,208 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Norfolk Southern', 'norfolk southern', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,176 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Owens Corning', 'owens corning', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,172 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The University of Chicago Medical Center', 'the university of chicago medical center', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,165 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Directv Entertainment Holdings', 'directv entertainment holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,141 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Resourcing Edge I', 'resourcing edge i', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,074 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sealed Air', 'sealed air', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,066 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Contractors Plan Trust', 'the contractors plan trust', 'private', 'United Healthcare Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (25,036 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mastercard International Incorporated', 'mastercard international incorporated', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,915 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Federation of Teachers, Afl-cio', 'american federation of teachers aflcio', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,902 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Delaware North Companies, Incorporated', 'delaware north companies incorporated', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,902 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Avantor Funding', 'avantor funding', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,879 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Hertz', 'the hertz', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,862 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Boehringer Ingelheim USA', 'boehringer ingelheim usa', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,829 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Simmons Foods', 'simmons foods', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,812 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The University of Phoenix', 'the university of phoenix', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,786 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Children''s Hospital Medical Center of Akron', 'childrens hospital medical center of akron', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,769 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crash Champions Holdings', 'crash champions holdings', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,761 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vistra Operations Company', 'vistra operations company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,730 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Linkedin', 'linkedin', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,605 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University of Minnesota Physicians', 'university of minnesota physicians', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,591 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Deutsche Bank Americas Holding', 'deutsche bank americas holding', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,588 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Employees of Municipal and Other Public Employers of Maine Health Tr', 'employees of municipal and other public employers of maine health tr', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,564 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Phillips 66 Company', 'phillips 66 company', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,564 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lcs Community Employment', 'lcs community employment', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,564 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('El Camino Hospital', 'el camino hospital', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,561 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('East Penn Manufacturing', 'east penn manufacturing', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,553 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oneoncology', 'oneoncology', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,550 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Texas Operators Association', 'texas operators association', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,546 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Navistar', 'navistar', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,534 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bertelsmann', 'bertelsmann', 'private', 'New York Life Group Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,534 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southwire Company & Affiliates', 'southwire company  affiliates', 'private', 'Zurich American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,514 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('L''oreal USA', 'loreal usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,485 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Boston Insurance Employee Benefit Trust - Dfe', 'boston insurance employee benefit trust  dfe', 'private', 'Voya Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,413 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lcmc Health', 'lcmc health', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,390 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Winn-dixie Stores', 'winndixie stores', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,281 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Topbuild', 'topbuild', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,240 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Odp International', 'odp international', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,223 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Indyne', 'indyne', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,190 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Blue Cross Blue Shield of Michigan', 'blue cross blue shield of michigan', 'private', 'Reliastar Life Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,187 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Conocophillips Company', 'conocophillips company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,106 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kaleida Health', 'kaleida health', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,105 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rich Products', 'rich products', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,091 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Automotive Components Group North America', 'international automotive components group north america', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,069 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amcor Flexibles North America', 'amcor flexibles north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,034 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees Local 804 Welfare Trust Fund', 'board of trustees local 804 welfare trust fund', 'private', 'Amalgamated Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,024 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bronson Healthcare Group', 'bronson healthcare group', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (24,015 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Werner Enterprises', 'werner enterprises', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,996 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lvmh Moet Hennessy Louis Vuitton', 'lvmh moet hennessy louis vuitton', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,964 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mosaic Health System', 'mosaic health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,890 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dartmouth-hitchcock Clinic', 'dartmouthhitchcock clinic', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,875 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thekey', 'thekey', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, General Employees Trust Fund', 'board of trustees general employees trust fund', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,861 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baylor College of Medicine', 'baylor college of medicine', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,827 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gannett Media', 'gannett media', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,779 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pacificorp', 'pacificorp', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,694 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dialysis Clinic', 'dialysis clinic', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,673 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Essity North America', 'essity north america', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,635 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Michael Baker International Holdco', 'michael baker international holdco', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,588 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Creative Solutions in Healthcare', 'creative solutions in healthcare', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,566 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lee Health System', 'lee health system', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,507 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schlage Lock Company', 'schlage lock company', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,506 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pacific Aviation', 'pacific aviation', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,483 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hospital Housekeeping Systems', 'hospital housekeeping systems', 'private', 'Nationwide Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,477 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Waste Industries', 'waste industries', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,458 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Children''s Mercy Hospital', 'the childrens mercy hospital', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,452 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Employee Benefits Committee Four Seasons Hotels Limited', 'the employee benefits committee four seasons hotels limited', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,446 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Teachers Insurance and Annuity Association of America', 'teachers insurance and annuity association of america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,427 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('U.s. Xpress Enterprises', 'us xpress enterprises', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,418 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Empower Retirement', 'empower retirement', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,414 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Industrial Technologies and', 'industrial technologies and', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,391 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Foot Locker', 'foot locker', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,378 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ukg', 'ukg', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,378 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wisconsin Manufactures & Commerce', 'wisconsin manufactures  commerce', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,327 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bytedance', 'bytedance', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,312 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bluecross Blueshield of South Carolina', 'bluecross blueshield of south carolina', 'private', 'Companion Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,280 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lululemon Athletica USA', 'lululemon athletica usa', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,202 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Usi Insurance', 'usi insurance', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,155 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prime Communications', 'prime communications', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,137 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nexstar Media Group', 'nexstar media group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,135 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Summa Health', 'summa health', 'private', 'Unum-Provident Life & Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,070 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Westinghouse Electric Company', 'westinghouse electric company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (23,046 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Recreational Equipment', 'recreational equipment', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,992 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Virtua Health', 'virtua health', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,856 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Veolia North America', 'veolia north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Westinghouse Air Brake Technologies', 'westinghouse air brake technologies', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,793 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Vision', 'national vision', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,790 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pyramid-bmc Holdings', 'pyramidbmc holdings', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,773 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Petco Animal Supplies', 'petco animal supplies', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,720 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Loomis', 'loomis', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,680 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The J.m. Smucker Company', 'the jm smucker company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,668 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hearthside Food Solutions', 'hearthside food solutions', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,653 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bway', 'bway', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,550 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Texas Roadhouse Management', 'texas roadhouse management', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,514 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Petco Animal Supplies Stores', 'petco animal supplies stores', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,501 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pitney Bowes', 'pitney bowes', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,468 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arvest Bank', 'arvest bank', 'private', 'Reliastar Life Insurnace Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,464 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arctic Slope Regional', 'arctic slope regional', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,443 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Skywest', 'skywest', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,412 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Acosta', 'acosta', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,407 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Xpo Logistics', 'xpo logistics', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,401 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quiktrip', 'quiktrip', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,390 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ace Hardware', 'ace hardware', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,380 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Moses H. Cone Memorial Hospital Operating', 'the moses h cone memorial hospital operating', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,364 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kerry', 'kerry', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,341 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saputo Cheese USA', 'saputo cheese usa', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,335 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Teledyne Technologies Incorporated', 'teledyne technologies incorporated', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,321 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Leggett & Platt, Incorporated', 'leggett  platt incorporated', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,282 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Adient US', 'adient us', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,227 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prime Therapeutics', 'prime therapeutics', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,192 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Enersys Delaware', 'enersys delaware', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,180 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Addison Group', 'addison group', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,168 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Atos IT Solutions and Services', 'atos it solutions and services', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,136 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Usr Parent', 'usr parent', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,122 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Williams Companies', 'the williams companies', 'private', 'Minnesota Life Insurance Company- Supplemental', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,078 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Menard', 'menard', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,072 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ctca Global', 'ctca global', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,026 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lancaster General Health', 'lancaster general health', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,005 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gainwell Technologies', 'gainwell technologies', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (22,001 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trinet HR Iv', 'trinet hr iv', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,994 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dart Container of Michigan', 'dart container of michigan', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,969 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Unite Here Local 5', 'unite here local 5', 'private', 'Pacific Guardian Life Insurance Company, Ltd.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,946 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('R.d. Offutt Company', 'rd offutt company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,925 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dole Food Company', 'dole food company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,916 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Milliken & Company', 'milliken  company', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,912 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Autokiniton US Holdings', 'autokiniton us holdings', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,894 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Children''s Hospital of Chicago Medical Center', 'childrens hospital of chicago medical center', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,875 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Boise Cascade Company', 'boise cascade company', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,792 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Iron Workers District Council of Southern Ohio & Vicinity', 'iron workers district council of southern ohio  vicinity', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,774 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transdigm', 'transdigm', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,676 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amphenol', 'amphenol', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,671 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Total Quality Logistics', 'total quality logistics', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,651 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Primoris Services', 'primoris services', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,646 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Microchip Technology Incorporated', 'microchip technology incorporated', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,627 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Boy Scouts of America', 'boy scouts of america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,617 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ferrell Companies', 'ferrell companies', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,558 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Heart Centered Counseling', 'heart centered counseling', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,556 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Union of Operating Engineers Local 302', 'international union of operating engineers local 302', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,515 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brd of Ttees Ufcw Local One Active Health Care Fund', 'brd of ttees ufcw local one active health care fund', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,513 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Firstcash', 'firstcash', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Choctaw Nation of Oklahoma', 'choctaw nation of oklahoma', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,482 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('G.m.p.-employers Retiree Trust', 'gmpemployers retiree trust', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,461 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Local 18, International Union of Operating Engineers', 'local 18 international union of operating engineers', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,447 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ciox Health', 'ciox health', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,421 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Valmont Industries', 'valmont industries', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,406 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oak Crest Village C/o Erickson Senior Living', 'oak crest village co erickson senior living', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,393 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Apex Service Partners', 'apex service partners', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,365 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lifestance Health', 'lifestance health', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,355 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carmel Psychological Associates', 'carmel psychological associates', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,355 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oneok', 'oneok', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,328 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Packers Holdings', 'packers holdings', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,292 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bwxt Investment Company', 'bwxt investment company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,276 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Swisher International', 'swisher international', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,257 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Samsung Electronics America', 'samsung electronics america', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,248 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sonic Healthcare USA', 'sonic healthcare usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,243 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Spotify USA', 'spotify usa', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,233 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Comerica Incorporated', 'comerica incorporated', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,208 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Consolidated Electrical Distributors', 'consolidated electrical distributors', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,198 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Anywhere Real Estate Group', 'anywhere real estate group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,195 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Weis Markets', 'weis markets', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,163 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Burns & Mcdonnell', 'burns  mcdonnell', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,157 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Johns Manville', 'johns manville', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,120 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pike Enterprises', 'pike enterprises', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,105 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Ibew Local 1 Health & Welfare Fund', 'board of trustees of ibew local 1 health  welfare fund', 'private', 'Mettropolitan Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,084 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Masco', 'masco', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,071 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Caledonia Haulers', 'caledonia haulers', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,053 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kyndryl', 'kyndryl', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (21,034 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Action Behavior Centers Therapy', 'action behavior centers therapy', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,995 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Avago Technologies U.s', 'avago technologies us', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,994 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Te Connectivity', 'te connectivity', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,983 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Biaw Health and Welfare Trust', 'biaw health and welfare trust', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,978 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Compassus Intermediate', 'compassus intermediate', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,931 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sanderson Farms', 'sanderson farms', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,929 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Westlake Management Services', 'westlake management services', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,923 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Reinalt-thomas', 'reinaltthomas', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,923 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gray Television', 'gray television', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,874 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Massachusetts Laborers Health and Welfare Fund', 'board of trustees of massachusetts laborers health and welfare fund', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,859 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Veralto', 'veralto', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,855 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cmfg Life Insurance Company', 'cmfg life insurance company', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,849 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lsc Communications', 'lsc communications', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,833 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bmw Manufacturing', 'bmw manufacturing', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,821 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Asurion', 'asurion', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,791 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Consolidated Natural Resources', 'american consolidated natural resources', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,787 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nfl Player Insurance Trust', 'nfl player insurance trust', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,741 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('At Home Stores', 'at home stores', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,707 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vitas Healthcare', 'vitas healthcare', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,703 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Steelcase', 'steelcase', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,660 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Case New Holland Industrial', 'case new holland industrial', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,622 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('South State Bank, National Association', 'south state bank national association', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,620 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lifespan', 'lifespan', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,615 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Guardian Independent Operator Association', 'guardian independent operator association', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,607 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Neiman Marcus Group', 'the neiman marcus group', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,597 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lakeland Regional Medical Center', 'lakeland regional medical center', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,569 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pathway Vet Alliance', 'pathway vet alliance', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,565 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Western Digital', 'western digital', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,548 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Station Casinos', 'station casinos', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,516 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Biomerieux', 'biomerieux', 'private', 'Reliastar Life Insurance Companies', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,510 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rolls-royce North America', 'rollsroyce north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,481 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Siemens Energy', 'siemens energy', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,468 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dana-farber Cancer Institute', 'danafarber cancer institute', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,447 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Discovery Sl Management', 'discovery sl management', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,441 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Samaritan Health Services', 'samaritan health services', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,399 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Allied Pilots Association', 'allied pilots association', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,328 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Campbell Soup Company', 'campbell soup company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,314 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('O-i Glass', 'oi glass', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,281 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dealer Tire', 'dealer tire', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,271 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('White Cap, L.p', 'white cap lp', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,247 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Polaris Industries', 'polaris industries', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,237 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thedacare', 'thedacare', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,229 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Blue Cross and Blue Shield of North Carolina', 'blue cross and blue shield of north carolina', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,208 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northern New England Benefit Trust Dba Allegiant Care', 'northern new england benefit trust dba allegiant care', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,208 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cementworks', 'cementworks', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,194 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Six Continents Hotels', 'six continents hotels', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,192 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Siteone Landscape Supply', 'siteone landscape supply', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,187 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Detroit Diesel', 'detroit diesel', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,142 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Big Y Foods', 'big y foods', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,132 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Aaron''s Company', 'the aarons company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,126 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Owens & Minor', 'owens  minor', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,112 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Blue Origin', 'blue origin', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,081 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Whataburger Restaurants', 'whataburger restaurants', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,049 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Constellis', 'constellis', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,026 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Springfield Clinic, Llp', 'springfield clinic llp', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (20,014 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hitachi Astemo Americas', 'hitachi astemo americas', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,937 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Altec Industries', 'altec industries', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,901 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('System One Holdings', 'system one holdings', 'private', 'The Paul Revere Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,901 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zachry Holdings', 'zachry holdings', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,885 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Academy', 'academy', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,873 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Topgolf Callaway Brands', 'topgolf callaway brands', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Uber Technologies', 'uber technologies', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Monro', 'monro', 'private', 'Lincoln Life And Annuity Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,833 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Breakthru Beverage Group', 'breakthru beverage group', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,783 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Healthcare Association of New York State Group Insurance Trust', 'healthcare association of new york state group insurance trust', 'private', 'Lincoln Life & Annuity Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,780 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Icf Consulting Group', 'icf consulting group', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,756 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Samsung Austin Semiconductor', 'samsung austin semiconductor', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,746 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Champion Home Builders', 'champion home builders', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,743 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees Teamsters Miscellaneous Security Fund', 'board of trustees teamsters miscellaneous security fund', 'private', 'United American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,730 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carefirst', 'carefirst', 'private', 'First Care, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,714 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tnc (us) Holdings', 'tnc us holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,703 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Campbell''s Company', 'the campbells company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,700 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Iron Mountain Incorporated', 'iron mountain incorporated', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,695 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Estee Lauder Companes', 'the estee lauder companes', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,687 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('E.e. Newcomer Enterprises', 'ee newcomer enterprises', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,687 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gate Gourmet', 'gate gourmet', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,685 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northeastern University', 'northeastern university', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,648 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fortune Brands Home & Security', 'fortune brands home  security', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,628 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('International Game Technology', 'international game technology', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,618 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wesco Distribution', 'wesco distribution', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,607 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Smart', 'smart', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,604 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Environmental Systems Research Institute', 'environmental systems research institute', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,604 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Pipe Fitters Welfare Fund', 'trustees of pipe fitters welfare fund', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,603 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Agua Caliente Band of Cahuilla Indians', 'agua caliente band of cahuilla indians', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,547 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tetra Tech', 'tetra tech', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,538 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Methodist Hospitals of Dallas', 'methodist hospitals of dallas', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,504 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Operating Engineers Local 139 Health Benefit Fund', 'operating engineers local 139 health benefit fund', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,469 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Helmerich & Payne Management', 'helmerich  payne management', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,469 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Samsonite', 'samsonite', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,467 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Millerknoll', 'millerknoll', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,459 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('H&e Equipment Services', 'he equipment services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,455 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dealer Computer Services', 'dealer computer services', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,449 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sp Plus', 'sp plus', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,441 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Totalenergies Finance USA', 'totalenergies finance usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,439 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amerihealth Caritas', 'amerihealth caritas', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,416 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zurich American Insurance Company', 'zurich american insurance company', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,413 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Valley Health', 'valley health', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,400 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Grocery Delivery E-services USA', 'grocery delivery eservices usa', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,400 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vectrus Systems', 'vectrus systems', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,385 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kenco Management', 'kenco management', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,375 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sparc Group', 'sparc group', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,370 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Newrez', 'newrez', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,336 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Health', 'national health', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,298 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Queen''s Health Systems', 'the queens health systems', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,296 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Brink''s Company', 'the brinks company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,245 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trihealth', 'trihealth', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,242 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Expedia', 'expedia', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,239 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Yardi Systems', 'yardi systems', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,193 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Molex', 'molex', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,183 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Western Governors University', 'western governors university', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,181 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vetcor Management Company', 'vetcor management company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,176 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eldercare Management Services', 'eldercare management services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,173 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Smith and Nephew', 'smith and nephew', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,169 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paypal Holdings', 'paypal holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,146 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stantec Consulting Services', 'stantec consulting services', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,140 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sally Beauty Holdings', 'sally beauty holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,029 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pension Committee of Mlb Players Benefit Plan', 'pension committee of mlb players benefit plan', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,023 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Republic Airways Holdings', 'republic airways holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (19,010 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Domtar', 'domtar', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,986 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rpm International', 'rpm international', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,986 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Under Armour', 'under armour', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,985 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Battelle Memorial Institute', 'battelle memorial institute', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,984 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Erie Indemnity Company', 'erie indemnity company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,979 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Mitre', 'the mitre', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,965 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Employbridge Holding Company', 'employbridge holding company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,964 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Christ Hospital', 'the christ hospital', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,956 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Honda Logistics North America', 'honda logistics north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,936 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Treehouse Foods', 'treehouse foods', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,913 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Water Works Company', 'american water works company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,908 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crete Carrier', 'crete carrier', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,898 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Deaconess Health System', 'deaconess health system', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,893 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ubs Ag', 'ubs ag', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,891 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Ufcw Local 555-employers Health', 'board of trustees ufcw local 555employers health', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,828 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Assuredpartners', 'assuredpartners', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,818 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cassia', 'cassia', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,805 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Boston Consulting Group', 'the boston consulting group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,758 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nexteer Automotive', 'nexteer automotive', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,736 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Floor and Decor Outlets of America', 'floor and decor outlets of america', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,730 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lbmc Employment Partners', 'lbmc employment partners', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,705 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transport Leasing/contract', 'transport leasingcontract', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,702 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('J.r. Simplot Company', 'jr simplot company', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,699 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ceva Logistics U.s. Holdings', 'ceva logistics us holdings', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,671 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Automotive Management Services', 'automotive management services', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,669 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shutterfly', 'shutterfly', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,668 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hydro Extrusion USA', 'hydro extrusion usa', 'private', 'Zurich American Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,639 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lester E Cox Medical Center', 'lester e cox medical center', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,598 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tsvc', 'tsvc', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,597 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Geo Group', 'the geo group', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,594 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Oregon Teamster Employers Trust', 'board of trustees of oregon teamster employers trust', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,571 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Radnet Management', 'radnet management', 'private', 'The Paul Revere Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,569 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saint Luke''s Health System', 'saint lukes health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,568 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aisin Holdings of America', 'aisin holdings of america', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,559 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Attc Manufacturing', 'attc manufacturing', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,559 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Intat Precision', 'intat precision', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,559 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Red Lobster Management', 'red lobster management', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,522 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prospect Medical Holdings', 'prospect medical holdings', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,503 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hanger', 'hanger', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,477 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('California Physicians Service & Subsidiaries', 'california physicians service  subsidiaries', 'private', 'Blue Shield Of California Life & Health Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,448 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Legrand Holding', 'legrand holding', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,439 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Association Master Trust', 'association master trust', 'private', 'Unicare Life And Health', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,433 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Greater Baltimore Medical Center', 'greater baltimore medical center', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,430 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Public Storage', 'public storage', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,427 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Greif Packaging', 'greif packaging', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,411 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seattle Children''s Hospital', 'seattle childrens hospital', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,395 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saint Francis Health System', 'saint francis health system', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,375 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Woodmark', 'american woodmark', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,371 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hallmark Cards', 'hallmark cards', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,363 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Atria Senior Living', 'atria senior living', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,336 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('C.r. England', 'cr england', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,306 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Catalent Pharma Solutions', 'catalent pharma solutions', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,304 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Syensqo USA', 'syensqo usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,303 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Green Bay Packaging', 'green bay packaging', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,300 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Team Tag', 'team tag', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,270 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nordson', 'nordson', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,233 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('48forty Intermediate Holdings', '48forty intermediate holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,228 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Flextronics International USA', 'flextronics international usa', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,226 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Wonderful Company', 'the wonderful company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,213 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('White Castle System', 'white castle system', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,210 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Hanover Insurance Company', 'the hanover insurance company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,199 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Unilever United States', 'unilever united states', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,191 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Cheesecake Factory Incorporated', 'the cheesecake factory incorporated', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,170 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Propel Peo', 'propel peo', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,154 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Old Republic National Title Holding Company', 'old republic national title holding company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,150 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Selectquote', 'selectquote', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,140 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zillow Group', 'zillow group', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,120 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gaf', 'gaf', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,104 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Project P Holdings', 'project p holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,094 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pella', 'pella', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,083 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Children''s Hospital of Alabama', 'the childrens hospital of alabama', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,077 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ingram Micro', 'ingram micro', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,069 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Russell Stover Chocolates', 'russell stover chocolates', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,066 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Patterson-uti Energy', 'pattersonuti energy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,060 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Intertek USA', 'intertek usa', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,048 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Onemain General Services', 'onemain general services', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,032 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nxp USA', 'nxp usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,029 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Faurecia USA Holdings', 'faurecia usa holdings', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (18,024 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ebsco Industries', 'ebsco industries', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,994 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Subaru of Indiana Automotive', 'subaru of indiana automotive', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,990 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schwan''s Shared', 'schwans shared', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,984 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seaworld Parks & Entertainment', 'seaworld parks  entertainment', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,972 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aspen Dental Management', 'aspen dental management', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,971 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Convergint Technologies', 'convergint technologies', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,959 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northeast Georgia Health System', 'northeast georgia health system', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,949 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Western Growers Assurance Trust', 'western growers assurance trust', 'private', 'Anthem', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,938 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Patterson Companies', 'patterson companies', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,936 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Charter HR', 'charter hr', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,929 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tailored Shared', 'tailored shared', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,918 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hf Management', 'hf management', 'private', 'Standard Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,911 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sunrun', 'sunrun', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,910 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Zoetis', 'zoetis', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,909 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, United Food & Commercial Workers Local 152 Health &', 'board of trustees united food  commercial workers local 152 health', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,900 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Spire Services', 'spire services', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,892 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Clorox Company', 'the clorox company', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,891 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern Veterinary Partners', 'southern veterinary partners', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,887 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Senior Communities, L.l.c', 'american senior communities llc', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,856 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Park Nicollet Health Services', 'park nicollet health services', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,833 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Portland General Electric Company', 'portland general electric company', 'private', 'Willis Towers Watson Us Llc', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,793 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Clubcorp USA', 'clubcorp usa', 'private', 'United Healthcare Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,792 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Commercial Metals Company', 'commercial metals company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,787 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Peco Foods', 'peco foods', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,777 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mckee Foods', 'mckee foods', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,741 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Glanbia', 'glanbia', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,740 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cadence Education', 'cadence education', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,663 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Memorial Health Services', 'memorial health services', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,660 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('W.l. Gore & Associates', 'wl gore  associates', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,631 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Life Time', 'life time', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,629 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Toyota Boshoku America', 'toyota boshoku america', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,600 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Home Express Delivery Service', 'home express delivery service', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,584 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Freudenberg North America, L.p', 'freudenberg north america lp', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,534 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cook Childrens Health Care System', 'cook childrens health care system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,517 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bayada Home Health Care', 'bayada home health care', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,509 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sage Hospitality Resources', 'sage hospitality resources', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,506 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Synovus Financial', 'synovus financial', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,505 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('One Gas', 'one gas', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,504 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Windstream', 'windstream', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,487 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eastern Maine Healthcare Systems D/b/a Northern Light Health', 'eastern maine healthcare systems dba northern light health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,477 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rev Group', 'rev group', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,453 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northgate Gonzalez Markets', 'northgate gonzalez markets', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,427 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('B. Braun Medical', 'b braun medical', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,421 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hilti', 'hilti', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,420 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Onin Staffing', 'onin staffing', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,407 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Franchise Group', 'franchise group', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,398 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Voestalpine Railway Systems Nortrak', 'voestalpine railway systems nortrak', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,397 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lindt & Sprungli North America', 'lindt  sprungli north america', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,396 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carlisle', 'carlisle', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,357 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lpl Financial', 'lpl financial', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,356 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Frankcrum 11', 'frankcrum 11', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,350 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bomgaars Supply', 'bomgaars supply', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,334 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jtekt North America', 'jtekt north america', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,333 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schenker', 'schenker', 'private', 'Mcs Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,318 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wr Berkley', 'wr berkley', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,305 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Colorado Permanente Medical Group, P.c', 'colorado permanente medical group pc', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,283 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Imperial Bag & Paper', 'imperial bag  paper', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,279 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Robert Half International', 'robert half international', 'private', 'Nationwide', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,263 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mountaire', 'mountaire', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,263 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nc Transaction', 'nc transaction', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,262 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tift Regional Health System', 'tift regional health system', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,252 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Torrance Health Association', 'torrance health association', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,224 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Winsupply', 'winsupply', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,218 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Joint Board of Trustees for the Rocky Mtn Employers Health Benefit Pla', 'joint board of trustees for the rocky mtn employers health benefit pla', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,205 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bryan Health', 'bryan health', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,192 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('K-va-t Food Stores', 'kvat food stores', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,184 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nextier Holding', 'nextier holding', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,170 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Health First Shared Services', 'health first shared services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,154 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stagwell Global', 'stagwell global', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,145 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Nys Teamsters Council Health & Hospital Fund', 'trustees of nys teamsters council health  hospital fund', 'private', 'Standard Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,125 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Associated Builders & Contractors Insurance Trust', 'trustees of associated builders  contractors insurance trust', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,113 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Continental Automotive', 'continental automotive', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,100 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Siemens Medical Solutions USA', 'siemens medical solutions usa', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,074 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bdo Usa, P.c', 'bdo usa pc', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,074 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Covenant Health System', 'covenant health system', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,065 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Reckitt Benckiser', 'reckitt benckiser', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,063 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Guidehouse', 'guidehouse', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (17,053 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Connect Holding Ii', 'connect holding ii', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,995 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Children''s Hospital Los Angeles', 'childrens hospital los angeles', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,991 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Citgo Petroleum', 'citgo petroleum', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,985 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Toro Company', 'the toro company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,963 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mcdermott Investments', 'mcdermott investments', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,961 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cherokee Nation Businesses', 'cherokee nation businesses', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,914 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Chickasaw Nation', 'the chickasaw nation', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,881 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aspirus', 'aspirus', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,871 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Watco Companies', 'watco companies', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,857 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crown Cork & Seal Company', 'crown cork  seal company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,841 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Marshfield Clinic Health System', 'marshfield clinic health system', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,809 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Nemours Foundation', 'the nemours foundation', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,774 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Administrators of the Tulane Educational Fund', 'administrators of the tulane educational fund', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,772 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Osram Sylvania', 'osram sylvania', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,760 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Platinum Home Health Care', 'platinum home health care', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,749 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Merakey USA', 'merakey usa', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,711 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Timber Products Manufacturers', 'timber products manufacturers', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,696 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gruma', 'gruma', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,694 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('A. O. Smith', 'a o smith', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,681 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ttm Technologies', 'ttm technologies', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,660 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Uline', 'uline', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,644 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kehe Distributors', 'kehe distributors', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,641 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Community Foundation of Northwest in', 'community foundation of northwest in', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,639 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Danfoss Power Solutions US Company', 'danfoss power solutions us company', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,616 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Officemax', 'officemax', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,593 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Everise', 'everise', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,567 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cliftonlarsonallen Llp', 'cliftonlarsonallen llp', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,552 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Regions Hospital', 'regions hospital', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,549 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alliance Coal', 'alliance coal', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,544 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bluecross Blueshield of Tennessee', 'bluecross blueshield of tennessee', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,541 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Agco', 'agco', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,536 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cardinal Glass Industries', 'cardinal glass industries', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,534 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Novolex Holdings', 'novolex holdings', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,527 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Samuel, Son &', 'samuel son', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,515 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cadence Bank', 'cadence bank', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,508 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Robert Half', 'robert half', 'private', 'Nationwide', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,505 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tegna', 'tegna', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,504 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alliant Energy Corporate Serv.inc', 'alliant energy corporate servinc', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,501 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thor Industries', 'thor industries', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,485 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Vacation Holiday Unemployment Plan', 'board of trustees of vacation holiday unemployment plan', 'private', 'Lincoln Life & Annuity Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,480 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Panda Restaurant Group', 'panda restaurant group', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,449 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Robert W. Baird &', 'robert w baird', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,416 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fairfield Medical Center', 'fairfield medical center', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,416 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shi International', 'shi international', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,411 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Daikin Comfort Technologies North America', 'daikin comfort technologies north america', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,370 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Automobile Dealers Insurance Tr', 'national automobile dealers insurance tr', 'private', 'New York Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,358 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Guardian Life Insurance Company of America', 'the guardian life insurance company of america', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,350 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Capital Group Companies', 'the capital group companies', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,350 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Air Line Pilots Association, International', 'air line pilots association international', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,342 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Asml US', 'asml us', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,282 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Primeflight Aviation Services', 'primeflight aviation services', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,269 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Surgery Partners', 'surgery partners', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,257 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aultman Health Foundation', 'aultman health foundation', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,232 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seagate US', 'seagate us', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,227 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University of Wisconsin Medical Foundation', 'university of wisconsin medical foundation', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,206 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Coca-cola Southwest Beverages', 'cocacola southwest beverages', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,205 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Morningstar', 'morningstar', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,203 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hawaii Pacific Health', 'hawaii pacific health', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,196 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('E. & J. Gallo Winery', 'e  j gallo winery', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,182 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hoag Memorial Hospital Presbyterian', 'hoag memorial hospital presbyterian', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,175 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cc Services', 'cc services', 'private', 'Country Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,171 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Central Transport', 'central transport', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,165 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Helena Agri-enterprises', 'helena agrienterprises', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,163 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('George''s', 'georges', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,156 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thrivent Financial for Lutherans', 'thrivent financial for lutherans', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,136 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Standardaero Aviation Holdings', 'standardaero aviation holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,130 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trinet HR Xi', 'trinet hr xi', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,130 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tufts Medicine', 'tufts medicine', 'private', 'Prudential Life Insurance Company Of America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,109 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Childrens Hospital of Orange County', 'childrens hospital of orange county', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,096 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shands Jacksonville Medical Center', 'shands jacksonville medical center', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,093 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Popular', 'popular', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,090 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sierra Nevada Company', 'sierra nevada company', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,085 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Triple Lift', 'triple lift', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,071 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aramark Uniform Services', 'aramark uniform services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,066 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rohm and Haas Company - Wholly Owned Subsidiary of Tdcc', 'rohm and haas company  wholly owned subsidiary of tdcc', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,047 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Food Ingredients Technology', 'food ingredients technology', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,037 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Archwell Health', 'archwell health', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,030 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amentum Technology', 'amentum technology', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,022 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pearson Education', 'pearson education', 'private', 'Lincoln Life & Annuity Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (16,013 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Firstday Foundation', 'firstday foundation', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,999 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Taylor', 'taylor', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,985 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Kenan Advantage Group', 'the kenan advantage group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,984 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ccfi Companies', 'ccfi companies', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,903 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vista Outdoor', 'vista outdoor', 'private', 'National Union Fire Ins Co Of Pittsburgh Pa', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,882 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gaughan South', 'gaughan south', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,877 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ul', 'ul', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,873 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Medamerica', 'medamerica', 'private', 'Hawaii Medical Service Association', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,859 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prysmian Cables and Sys. USA', 'prysmian cables and sys usa', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,854 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Baker Construction Enterprises', 'baker construction enterprises', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,826 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brand', 'brand', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Beacon Mobility', 'beacon mobility', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,782 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lenovo (united States)', 'lenovo united states', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,775 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nvr', 'nvr', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,741 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Albany Med Health System', 'albany med health system', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,734 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bread Financial Payments', 'bread financial payments', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,722 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brock Enterprises', 'brock enterprises', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,721 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Guaranteed Rate', 'guaranteed rate', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,705 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Inteplast Group', 'inteplast group', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,693 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lamb Weston', 'lamb weston', 'private', 'Unum-Provident Life & Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Post Acute Medical', 'post acute medical', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,685 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amplify HR Management', 'amplify hr management', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,660 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bristol Bay Native', 'bristol bay native', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,657 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Cultural Institutions Retirement System', 'the cultural institutions retirement system', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,648 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Legal Professions Benefits Trust', 'legal professions benefits trust', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,637 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Iowa Bankers Benefit Plan Board of Trustees', 'iowa bankers benefit plan board of trustees', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,620 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tiffany and Company', 'tiffany and company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,619 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Molnlycke Health Care US', 'molnlycke health care us', 'private', 'Qbe Insurance', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,568 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ardagh Glass', 'ardagh glass', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,566 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Absopure Company', 'absopure company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,544 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Houchens Food Group', 'houchens food group', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,542 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Moody''s', 'moodys', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,527 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Danone North America Public Benefit', 'danone north america public benefit', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,524 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wellpath Holdings', 'wellpath holdings', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,514 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kimley-horn and Associates', 'kimleyhorn and associates', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,491 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hsta Voluntary Employees'' Beneficiary Association Trust', 'hsta voluntary employees beneficiary association trust', 'private', 'Pacific Guardian Life Insurance Company, Ltd', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,474 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wex', 'wex', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,464 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Murphy USA', 'murphy usa', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,463 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Associated Employers of Montana', 'associated employers of montana', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,455 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('World Wide Technology Holding', 'world wide technology holding', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,441 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Northwest Carpenters Health and', 'board of trustees northwest carpenters health and', 'private', 'Lifemap Assurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,434 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Northwest Carpenters Health and Security Plan', 'board of trustees northwest carpenters health and security plan', 'private', 'Lifemap Assurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,434 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aspen HR Peo', 'aspen hr peo', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,426 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('West Fraser', 'west fraser', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,416 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The E.w. Scripps Company', 'the ew scripps company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,400 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Graham Packaging Company, L.p', 'graham packaging company lp', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,388 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ent Credit Union', 'ent credit union', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,387 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Belk Stores', 'belk stores', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,385 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vestis', 'vestis', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,368 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Riverside Health System', 'riverside health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,350 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tallahassee Memorial Healthcare', 'tallahassee memorial healthcare', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,288 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Protective Life', 'protective life', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,276 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Aes', 'the aes', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,275 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Koch Foods Incorporated', 'koch foods incorporated', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,265 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carrefour Associates', 'carrefour associates', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,246 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Td Synnex', 'td synnex', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,243 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Royal Caribbean Cruises', 'royal caribbean cruises', 'private', 'Prudential Life Insurance Company Of America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,242 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Encore Group USA', 'encore group usa', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,234 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Silgan Containers Manufacturing', 'silgan containers manufacturing', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,232 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Retail Services & Systems', 'retail services  systems', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,209 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('San Diego Gas & Electric Company', 'san diego gas  electric company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,204 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Boilermakers', 'board of trustees of boilermakers', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,197 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Advanced Homecare Management', 'advanced homecare management', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,193 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Salem Health Hospitals & Clinics', 'salem health hospitals  clinics', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,189 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mv Transportation', 'mv transportation', 'private', 'The Paul Revere Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,179 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Niagara Bottling', 'niagara bottling', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,175 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Holman Automotive Group', 'holman automotive group', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,174 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vallen Distribution', 'vallen distribution', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,171 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Petvet Care Centers Management', 'petvet care centers management', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,163 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Grady Memorial Hospital', 'grady memorial hospital', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,156 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Frontier Airlines', 'frontier airlines', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,152 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Capital Vision', 'capital vision', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,146 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Virtusa', 'virtusa', 'private', 'New York Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,106 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Greenheck Fan', 'greenheck fan', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,105 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alorica', 'alorica', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,101 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pro Mach', 'pro mach', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,071 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Red Hat', 'red hat', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,057 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Icon Clinical Research', 'icon clinical research', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,057 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Harley-davidson Motor Company Group', 'harleydavidson motor company group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,047 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Varsity Brands Holding', 'varsity brands holding', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,031 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Homeservices of America', 'homeservices of america', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,020 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Latham & Watkins', 'latham  watkins', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (15,007 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Formosa Plastics', 'formosa plastics', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,989 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mccormick & Company', 'mccormick  company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,980 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Navicent Health', 'navicent health', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,960 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Novelis', 'novelis', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,948 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Beacon Sales Acquisition', 'beacon sales acquisition', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,929 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Uofl Health', 'uofl health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,923 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Netapp', 'netapp', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,917 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quikrete International', 'quikrete international', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,886 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eduserve/csusa', 'eduservecsusa', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Allegiant Travel Company', 'allegiant travel company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fastenal Company', 'fastenal company', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,863 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The New York Times Company', 'the new york times company', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,850 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dentsu International Americas', 'dentsu international americas', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,846 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tecta America', 'tecta america', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,829 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sanmar', 'sanmar', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,827 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aoc Opco', 'aoc opco', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Regal Rexnord', 'regal rexnord', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,809 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Forcht Group of Kentucky', 'forcht group of kentucky', 'private', 'Kentucky Home Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,806 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thales USA', 'thales usa', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,802 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alsco', 'alsco', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,800 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fmc Technologies', 'fmc technologies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,793 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Worley Group', 'worley group', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,790 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trueblue', 'trueblue', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,785 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alliant Insurance Services', 'alliant insurance services', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,772 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Elbit Systems US', 'elbit systems us', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,751 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, United Food and Commercial', 'board of trustees united food and commercial', 'private', 'Unicare Life & Health Inc. (G0365)', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,737 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Herc Rentals', 'herc rentals', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,732 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Raising Cane''s USA', 'raising canes usa', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,708 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sinclair', 'sinclair', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,705 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Acm Human Resources', 'acm human resources', 'private', 'Colonial Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,698 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bain Capital', 'bain capital', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,686 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Haleon US Holdings', 'haleon us holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,684 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nationstar Mortgage', 'nationstar mortgage', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,681 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bluetriton Brands', 'bluetriton brands', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,674 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Summit Health Management', 'summit health management', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,674 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ameris Bank', 'ameris bank', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,666 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pruitthealth', 'pruitthealth', 'private', 'Sunlife Assurance Company Of Canada', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,664 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('G2 Secure Staff', 'g2 secure staff', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,626 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shamrock Foods Company', 'shamrock foods company', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,624 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('24 Hour Fitness USA', '24 hour fitness usa', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,619 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Psc Group', 'psc group', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,619 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Globalfoundries U.s', 'globalfoundries us', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,617 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tvi', 'tvi', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,610 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Monster Beverage', 'monster beverage', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,603 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mhm Services', 'mhm services', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,602 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lcm Investments Holding Ii', 'lcm investments holding ii', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,591 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Remington Hotels', 'remington hotels', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,585 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Emd Millipore', 'emd millipore', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,582 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Teleperformance USA', 'teleperformance usa', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,580 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Farmers Agent Group Benefits Program', 'farmers agent group benefits program', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,569 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Guthrie Clinic', 'the guthrie clinic', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,558 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Operating Engineers Local No. 825 Welfare Fund', 'operating engineers local no 825 welfare fund', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,554 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southern Illinois Healthcare', 'southern illinois healthcare', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,549 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('J.b. Poindexter and', 'jb poindexter and', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,548 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arkansas Childrens Hospital', 'arkansas childrens hospital', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,527 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Group Health Plan', 'group health plan', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,524 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Upstream Newco', 'upstream newco', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,522 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('La County Professional Peace Officers Association', 'la county professional peace officers association', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,512 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Solventum', 'solventum', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,490 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Puerto Rico Telephone Company', 'puerto rico telephone company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,480 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wk Kellogg', 'wk kellogg', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,472 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tanner Medical Center', 'tanner medical center', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,468 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Insight Enterprise', 'insight enterprise', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,462 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rush Enterprises', 'rush enterprises', 'private', 'Equitable', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,460 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Krispy Kreme Doughnut', 'krispy kreme doughnut', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,423 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Stephens Shared', 'stephens shared', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,399 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Inspira Health Network', 'inspira health network', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,392 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Atlas Copco North America', 'atlas copco north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,386 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Avangrid Service Company', 'avangrid service company', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,361 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Masonite', 'masonite', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,356 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Davidson Hotel Company D/b/a/ Davidson Hospitality Group', 'davidson hotel company dba davidson hospitality group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,342 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northshore University Healthsystem', 'northshore university healthsystem', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,333 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sony Interactive Entertainment', 'sony interactive entertainment', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,320 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rexel USA', 'rexel usa', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,309 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Copley Memorial Hospital', 'copley memorial hospital', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,308 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Srm Concrete', 'srm concrete', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,298 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tih Insurance Holdings', 'tih insurance holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,284 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Naphcare', 'naphcare', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,268 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mitsubishi Electric Trane Hvac US', 'mitsubishi electric trane hvac us', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,265 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nv Energy', 'nv energy', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,247 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pilkington North America', 'pilkington north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,246 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oakmont Management Group', 'oakmont management group', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,238 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paycom Payroll', 'paycom payroll', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,226 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lockton', 'lockton', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,225 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Thyssenkrupp North America', 'thyssenkrupp north america', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,208 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vail', 'vail', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,208 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Football League', 'national football league', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,207 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Wholesale Mortgage', 'united wholesale mortgage', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,205 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vba Benefits', 'vba benefits', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,192 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Flex-n-gate', 'flexngate', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,182 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Akima', 'akima', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,179 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Caresource Management', 'caresource management', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,176 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Adams Keegan', 'adams keegan', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,173 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sabic Innovative Plastics US', 'sabic innovative plastics us', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,172 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('M. A. Mortenson Company', 'm a mortenson company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,163 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seaboard', 'seaboard', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,157 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Greater St. Louis Construction Laborers Welfare F', 'board of trustees of greater st louis construction laborers welfare f', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,146 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Clarios', 'clarios', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,146 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Church & Dwight', 'church  dwight', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,137 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Horizon Healthcare Services', 'horizon healthcare services', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,128 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Salt River Community Gaming Enterprises', 'salt river community gaming enterprises', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,127 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Metalsa Structural Products', 'metalsa structural products', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,108 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('San Manuel Band of Mission Indians', 'san manuel band of mission indians', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,089 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hiland Dairy Foods Company', 'hiland dairy foods company', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,068 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Airbus Americas', 'airbus americas', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,061 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Menasha', 'menasha', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,052 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gpm Investments', 'gpm investments', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,028 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('General Motors Financial Company', 'general motors financial company', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,014 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ollie''s Bargain Outlet', 'ollies bargain outlet', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,011 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Maersk', 'maersk', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (14,004 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Marsh & Mclennan Agency', 'marsh  mclennan agency', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,991 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Foundation Building Materials', 'foundation building materials', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,986 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Appalachian Regional Healthcare', 'appalachian regional healthcare', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,978 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Heavy & General Laborers Welfare Fund of New Jersey', 'board of trustees heavy  general laborers welfare fund of new jersey', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,953 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ibew Local 98 Health & Welfare Plan Board of', 'ibew local 98 health  welfare plan board of', 'private', 'Amalgamated Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,952 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Factory Mutual Insurance Company', 'factory mutual insurance company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,944 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Legacy Healthcare Financial', 'legacy healthcare financial', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,915 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Northern California Pipe Trades Health & Wel', 'board of trustees of northern california pipe trades health  wel', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,915 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Golden State Foods', 'golden state foods', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,887 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of the Midwest Operating Engineers Pension Trust Fund', 'trustees of the midwest operating engineers pension trust fund', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,879 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prestige Employee Administrators', 'prestige employee administrators', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,878 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Carter-jones Companies', 'carterjones companies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,867 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The William Carter Company', 'the william carter company', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,866 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Childrens National Medical Center Human Resources Dept', 'childrens national medical center human resources dept', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,866 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Simplex Group', 'the simplex group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,853 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dpr Construction a General Partnership', 'dpr construction a general partnership', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,850 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Extra Space Management', 'extra space management', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,847 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tyler Technologies', 'tyler technologies', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,845 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Maersk Agency USA', 'maersk agency usa', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,845 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Day & Zimmermann Group', 'the day  zimmermann group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,845 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Syngenta Crop Protection', 'syngenta crop protection', 'private', 'United Healthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,841 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Uchicago Argonne', 'uchicago argonne', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,840 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Honorhealth', 'honorhealth', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,834 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arthrex', 'arthrex', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,811 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mainegeneral Health', 'mainegeneral health', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,795 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ufcw Comprehensive Benefits Trust', 'ufcw comprehensive benefits trust', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,788 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Middleby', 'the middleby', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,788 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bluepearl Veterinary Partners', 'bluepearl veterinary partners', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,786 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Apis Services', 'apis services', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,779 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rady Children''s Hospital-san Diego', 'rady childrens hospitalsan diego', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,774 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Molson Coors Beverage Company USA', 'molson coors beverage company usa', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,771 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Enbridge Employee Services', 'enbridge employee services', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,768 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cornerstone Credit Union League', 'cornerstone credit union league', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,759 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Guardian Industries Holdings', 'guardian industries holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,757 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Raymours Furniture Company', 'raymours furniture company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,729 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Murphy-hoffman Company', 'murphyhoffman company', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,728 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Graham Holdings Company', 'graham holdings company', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,711 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Les Schwab Warehouse Center', 'les schwab warehouse center', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,695 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Profrac Holdings Ii', 'profrac holdings ii', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,665 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Electrolux Home Products', 'electrolux home products', 'private', 'Mcs Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,649 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aveanna Healthcare', 'aveanna healthcare', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,638 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Phoenix Children''s Hospital', 'phoenix childrens hospital', 'private', 'Transamerica', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,631 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Techtronic Industries North America', 'techtronic industries north america', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,625 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Valiant Integrated Services', 'valiant integrated services', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,606 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Roper Technologies', 'roper technologies', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,596 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University of Notre Dame Du Lac', 'university of notre dame du lac', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,593 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Independence Health System', 'independence health system', 'private', 'Trustmark Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,591 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Infor (us)', 'infor us', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,591 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Perrigo Company', 'perrigo company', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,585 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Launch Alliance', 'united launch alliance', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,573 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cabinetworks Group', 'cabinetworks group', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,571 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lamar Media', 'lamar media', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,564 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Patrick Industries', 'patrick industries', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,527 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Christiana Care Health Systems', 'christiana care health systems', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,516 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jasper Holdings', 'jasper holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,516 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trinity Services', 'trinity services', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,512 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Webster Bank, N.a', 'webster bank na', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,507 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Blue Cross Blue Shield of North Dakota', 'blue cross blue shield of north dakota', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,470 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mcleod Health', 'mcleod health', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,469 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Butterball', 'butterball', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,443 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Idexx Laboratories', 'idexx laboratories', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,441 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees Chicago Painters and Decorators Welfare Fund', 'trustees chicago painters and decorators welfare fund', 'private', 'Amalgamated Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,436 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Monument Health', 'monument health', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,436 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alcott HR Group', 'alcott hr group', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,426 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Woods Services', 'woods services', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,413 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Drivetime Automotive', 'drivetime automotive', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,408 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Generac Power Systems', 'generac power systems', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,400 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Stationary Engineers Local 39', 'board of trustees of stationary engineers local 39', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,386 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Evonik', 'evonik', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,386 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Air Products and Chemicals', 'air products and chemicals', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,373 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Fresh Market', 'the fresh market', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,370 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Avi Foodsystems', 'avi foodsystems', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,350 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mcwane', 'mcwane', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,339 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Technology Services Group', 'technology services group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,330 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Suez Water Resources', 'suez water resources', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,329 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ryan Specialty', 'ryan specialty', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,300 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dot Holdings', 'dot holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,277 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Illinois Central School Bus', 'illinois central school bus', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,277 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tapestry', 'tapestry', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,273 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('University Health System', 'university health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,272 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('North Mississippi Health Services', 'north mississippi health services', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,267 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Laitram L.l.c', 'laitram llc', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,260 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The George Washington University', 'the george washington university', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,256 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Milwaukee Electric Tool', 'milwaukee electric tool', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,250 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fanatics Retail Group Fulfillment', 'fanatics retail group fulfillment', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,235 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees Local 1262 and Shoprite Welfare Fund', 'trustees local 1262 and shoprite welfare fund', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,235 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Great Lakes', 'great lakes', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,227 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Promedica Employment', 'promedica employment', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,214 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ltimindtree', 'ltimindtree', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,188 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mymichigan Health', 'mymichigan health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,186 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Old National Bancorp', 'old national bancorp', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,153 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tbc', 'tbc', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,136 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Prestige Administrative', 'prestige administrative', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,136 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Barry-wehmiller Companies', 'barrywehmiller companies', 'private', 'Transamerica', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,135 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Munson Healthcare', 'munson healthcare', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,125 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Qorvo US', 'qorvo us', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,110 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Careservices 173', 'careservices 173', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,061 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tk Elevator', 'tk elevator', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,049 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Astellas US', 'astellas us', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,046 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Intergraph', 'intergraph', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,020 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Siemens Medical Soluttons USA', 'siemens medical soluttons usa', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,015 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alaska Native Tribal Health Consortium', 'alaska native tribal health consortium', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,013 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ugi Utilities', 'ugi utilities', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (13,013 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pax8', 'pax8', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,999 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ben E. Keith Company', 'ben e keith company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,995 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Slm', 'slm', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,968 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Management Resources', 'national management resources', 'private', 'Standard Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,953 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bellin Memorial Hospital', 'bellin memorial hospital', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,949 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gerdau Ameristeel US', 'gerdau ameristeel us', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,945 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Associated Banc-corp', 'associated banccorp', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,937 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sony Pictures Entertainment', 'sony pictures entertainment', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,927 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Genuine Mccarthy Enterprises', 'genuine mccarthy enterprises', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,926 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dsv Air and Sea', 'dsv air and sea', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,925 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Aerospace', 'the aerospace', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,924 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wayne Farms', 'wayne farms', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,922 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Linetec', 'linetec', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,911 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sonesta International Hotels', 'sonesta international hotels', 'private', 'Triple-S Vida, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,911 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hawaiian Airlines', 'hawaiian airlines', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,904 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crowdstrike', 'crowdstrike', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,899 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Msc Industrial Direct', 'msc industrial direct', 'private', 'New York Life Group Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,879 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fiesta Mart', 'fiesta mart', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,875 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Yuma Regional Medical Center', 'yuma regional medical center', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rheem Manufacturing Company', 'rheem manufacturing company', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,868 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Freedom Mortgage', 'freedom mortgage', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,867 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Learn IT Systems', 'learn it systems', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,858 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('1-800-flowers Team Services', '1800flowers team services', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,855 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ntn USA', 'ntn usa', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,851 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('U.s. Renal Care', 'us renal care', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,846 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gypsum Management & Supply', 'gypsum management  supply', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,832 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cedarbridge Financial Services', 'cedarbridge financial services', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,810 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Select Water Solutions', 'select water solutions', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,808 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Nebraska Medical Center', 'the nebraska medical center', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,793 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('S&c Electric Company', 'sc electric company', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,787 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bausch + Lomb Americas', 'bausch  lomb americas', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,785 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Yahoo Holdings', 'yahoo holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,769 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Integra Lifesciences', 'integra lifesciences', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,759 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mufg Bank', 'mufg bank', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,758 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sun Life Financial U.s. Services Company', 'sun life financial us services company', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,749 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lifelong Learning Administration', 'lifelong learning administration', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,749 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Exact Sciences', 'exact sciences', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,746 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Garmin International', 'garmin international', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,732 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Examworks', 'examworks', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,732 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crowe Llp', 'crowe llp', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,730 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of the Isas Group Benefits Trust', 'trustees of the isas group benefits trust', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,718 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Woodward', 'woodward', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,715 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hersha Hospitality Management', 'hersha hospitality management', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,708 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seg', 'seg', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,703 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ascent Multifamily Accounting', 'ascent multifamily accounting', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,699 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Central Network Retail Group', 'central network retail group', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,696 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Watsco', 'watsco', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,690 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Devereux Advanced Behavioral Health', 'devereux advanced behavioral health', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,686 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hamilton Health Care System', 'hamilton health care system', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,683 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Eisenhower Medical Center', 'eisenhower medical center', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,670 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Roper St. Francis Healthcare', 'roper st francis healthcare', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,662 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the Felra and Ufcw Veba Fund', 'board of trustees of the felra and ufcw veba fund', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,660 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cwgs Group', 'cwgs group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,650 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tmc Healthcare', 'tmc healthcare', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,641 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Clyde Companies', 'clyde companies', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,639 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mutual of Omaha Insurance Company', 'mutual of omaha insurance company', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,636 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Retail Services Wis', 'retail services wis', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,632 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Schreiber Foods', 'schreiber foods', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,629 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brenntag North America', 'brenntag north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,624 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nrg Affiliate Services', 'nrg affiliate services', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,617 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Northwestern', 'northwestern', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,613 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('J & J Snack Foods', 'j  j snack foods', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,606 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Chg Companies', 'chg companies', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,599 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sms Infocomm', 'sms infocomm', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,599 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Quidelortho', 'quidelortho', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,596 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Autoliv Asp', 'autoliv asp', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,574 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Medical College of Wisconsin', 'the medical college of wisconsin', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,564 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wabash National', 'wabash national', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,562 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('North Carolina Bar Association', 'north carolina bar association', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,552 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Illinois Central Railroad Company', 'illinois central railroad company', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,547 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pultegroup', 'pultegroup', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,540 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kering Americas', 'kering americas', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,532 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Amwins Group', 'amwins group', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,529 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Independence Blue Cross', 'independence blue cross', 'private', 'Dearborn National Life Insurance Co.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,526 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Serco', 'serco', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,517 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Arcadis U.s', 'arcadis us', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,502 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hillco', 'hillco', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,500 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Experian Information Solutions', 'experian information solutions', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,482 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mercedes-benz U.s. International', 'mercedesbenz us international', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,481 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tandem HR', 'tandem hr', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,473 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Forefront Management', 'forefront management', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,464 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dave & Buster''s', 'dave  busters', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,460 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cambia Health Solutions', 'cambia health solutions', 'private', 'Lifemap Assurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,453 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Abel HR', 'abel hr', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,415 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Premier Health', 'premier health', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,410 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Veritiv', 'veritiv', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,407 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Digital Intelligence Systems', 'digital intelligence systems', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,405 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bd Holt', 'bd holt', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,403 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Healthbridge Management', 'healthbridge management', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,396 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('City National Bank', 'city national bank', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,381 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vision Service Plan', 'vision service plan', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,372 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vertex Aerospace', 'vertex aerospace', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,368 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pacific Dental', 'pacific dental', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,357 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Adtalem Global Education', 'adtalem global education', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,352 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Jones Day', 'jones day', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,345 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Excavators Union 731 Welfare', 'excavators union 731 welfare', 'private', 'Amalgamated Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,331 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Flying Food Group', 'flying food group', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,331 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bayhealth Medical Center', 'bayhealth medical center', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,314 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Guitar Center', 'guitar center', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,292 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mylan', 'mylan', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,267 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Girard Motors', 'girard motors', 'private', 'Anthem', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,245 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Snap-on Incorporated', 'snapon incorporated', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,244 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Southcoast Hospitals Group', 'southcoast hospitals group', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,229 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kinross Gold U.s.a', 'kinross gold usa', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,216 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Seneca Foods', 'seneca foods', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,191 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bain and Company', 'bain and company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,184 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Research Foundation for Suny', 'the research foundation for suny', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,180 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Crimson Oak Grove Resources', 'crimson oak grove resources', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,179 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ascensus', 'ascensus', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,177 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wynn Resorts, Limited', 'wynn resorts limited', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,171 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Xylem', 'xylem', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,163 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alera Group', 'alera group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,145 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tkc Holdings', 'tkc holdings', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,144 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Troon Golf', 'troon golf', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,139 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sfp Holdings', 'sfp holdings', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,137 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oge Energy', 'oge energy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,132 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hntb Holdings', 'hntb holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,130 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Diversified Service Options', 'diversified service options', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,127 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transform Midco', 'transform midco', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,120 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dassault Systemes Americas', 'dassault systemes americas', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,103 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Donaldson Company', 'donaldson company', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,100 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Deployed', 'deployed', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,100 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('City Brewing Company', 'city brewing company', 'private', 'Principal', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,098 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees Puget Sound Electrical Workers', 'board of trustees puget sound electrical workers', 'private', 'Usable Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,091 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Printpack', 'printpack', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,083 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Chanel', 'chanel', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,072 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Covenant Health', 'covenant health', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,071 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mount Sinai Medical Center of Florida', 'mount sinai medical center of florida', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,068 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Elanco US', 'elanco us', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,068 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alticor', 'alticor', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,063 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Joint Board of Trustees Ohio Carpenters'' Health Fund', 'joint board of trustees ohio carpenters health fund', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,059 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Celanese Americas', 'celanese americas', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,053 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Leidos Biomedical Research', 'leidos biomedical research', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,036 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Computershare US Services', 'computershare us services', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,030 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Caromont Health', 'caromont health', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,017 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Axle & Manufacturing', 'american axle  manufacturing', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,008 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mccoy Group', 'mccoy group', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (12,003 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hopebridge', 'hopebridge', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,978 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Children''s Hospital and Health System', 'childrens hospital and health system', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,972 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hes Facilities Management', 'hes facilities management', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,972 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Visionworks of America', 'visionworks of america', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,972 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Firstsource Group U.s.a', 'firstsource group usa', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,951 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Super Center Concepts', 'super center concepts', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,946 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Cooper Companies', 'the cooper companies', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,944 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sanmina', 'sanmina', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,933 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tms International', 'tms international', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,931 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nustar Services Company', 'nustar services company', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,924 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mary Washington Healthcare', 'mary washington healthcare', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,922 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Multi-cinema', 'american multicinema', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,911 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alerislife', 'alerislife', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,907 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ingredion Incorporated', 'ingredion incorporated', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,900 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('West Shore Home', 'west shore home', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,895 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sunstates Security', 'sunstates security', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,892 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Empower HR', 'empower hr', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,888 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lucid USA', 'lucid usa', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,887 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Parts Authority', 'parts authority', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,873 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Toll Bros', 'toll bros', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,872 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lidl US', 'lidl us', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,869 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Research Triangle Institute', 'research triangle institute', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,867 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Infirmary Health System', 'infirmary health system', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,864 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Centra Health', 'centra health', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,863 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cooperative Rabobank U.a. New York Branch', 'cooperative rabobank ua new york branch', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,857 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aflac Incorporated', 'aflac incorporated', 'private', 'Continental American Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,857 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sappi North America', 'sappi north america', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,853 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sig Sauer', 'sig sauer', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,836 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Veolia Wts USA', 'veolia wts usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,831 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Soliant Health', 'soliant health', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,824 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dr Horton', 'dr horton', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,824 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Adecco', 'adecco', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,823 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Firstbank Holding Company', 'firstbank holding company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,811 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Coca-cola Beverages Florida', 'cocacola beverages florida', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,802 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Boscov''s', 'boscovs', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,801 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Harps Food Stores', 'harps food stores', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,799 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lee Company', 'lee company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,798 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ingram Industries', 'ingram industries', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,796 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Interior Logic Group', 'interior logic group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,785 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Walsh Construction Group', 'walsh construction group', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,783 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brasfield & Gorrie', 'brasfield  gorrie', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,783 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trc Companies L.l.c', 'trc companies llc', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,775 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Watermark Retirement Communities', 'watermark retirement communities', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,772 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Continental Casualty Company', 'continental casualty company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,770 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Salem Contractors Exchange', 'salem contractors exchange', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,766 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bw Gas & Convenience Holdings', 'bw gas  convenience holdings', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,730 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Omni Hotels Management', 'omni hotels management', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,710 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sierra Pacific Industries', 'sierra pacific industries', 'private', 'Minnesota Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,705 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Itt Industries Holdings', 'itt industries holdings', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,696 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Transworld Systems', 'transworld systems', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Terex', 'terex', 'private', 'Reliance Insurance Company Of America', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,692 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Scp Distributors', 'scp distributors', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,678 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('National Veterinary Associates', 'national veterinary associates', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,677 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Galliano Marine Service, L.l.c', 'galliano marine service llc', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,674 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pechanga Development', 'pechanga development', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,673 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lego Systems', 'lego systems', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,673 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Swedishamerican Health System', 'swedishamerican health system', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,666 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nelnet', 'nelnet', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,661 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Maine Automobile Dealers Association', 'maine automobile dealers association', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,656 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Option Care Health', 'option care health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,649 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Michels', 'michels', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,641 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Rio Tinto America', 'rio tinto america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,636 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wood Group US Holdings', 'wood group us holdings', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,633 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Logan Health', 'logan health', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,627 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Reynolds Consumer Products', 'reynolds consumer products', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,625 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Paylocity', 'paylocity', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,623 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tidalhealth', 'tidalhealth', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,622 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Kodiak Building Partners', 'kodiak building partners', 'private', 'Standard Inusrance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,619 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Loma Linda University Health Care', 'loma linda university health care', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,595 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lexington Health', 'lexington health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,589 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Propetro Services', 'propetro services', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,589 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Excellus Health Plan', 'excellus health plan', 'private', 'Reliastar Life Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,579 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('The Depository Trust & Clearing', 'the depository trust  clearing', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,569 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Dot Foods', 'dot foods', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,567 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Coterra Energy', 'coterra energy', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,543 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Endeavor Air', 'endeavor air', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,540 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Meritus Health', 'meritus health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,539 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Shriners Hospitals for Children', 'shriners hospitals for children', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,534 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('H&m Fashion USA', 'hm fashion usa', 'private', 'Triple S Salud, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,533 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sentry Insurance Company', 'sentry insurance company', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,530 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Acrisure', 'acrisure', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,517 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hogan Services', 'hogan services', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,516 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Commerce Bancshares', 'commerce bancshares', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,514 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Document Technologies', 'document technologies', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,513 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('St. Charles Health System', 'st charles health system', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,503 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustes-new England Health Care Empl Welfare Fd', 'board of trustesnew england health care empl welfare fd', 'private', 'The Union Labor Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,497 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ks Management', 'ks management', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,495 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('American Greetings', 'american greetings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,493 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Springstone Health Opco', 'springstone health opco', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,491 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mahle Industries, Incorporated', 'mahle industries incorporated', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,488 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trustees of Operating Engineers #49 Health and Welfare Fund', 'trustees of operating engineers 49 health and welfare fund', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,487 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mb2 Dental', 'mb2 dental', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,483 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('H. Lee Moffitt Cancer Center and Research Institute', 'h lee moffitt cancer center and research institute', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,481 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pentagon Federal Credit Union', 'pentagon federal credit union', 'private', 'Transamerica Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,473 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Charter Foods', 'charter foods', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,470 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Procare HR', 'procare hr', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,464 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Agiliti Health', 'agiliti health', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,457 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Wells Enterprises', 'wells enterprises', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,456 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fortrea', 'fortrea', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,452 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Central Florida Investments', 'central florida investments', 'private', 'Mutual of Omaha', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,438 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Avi-spl', 'avispl', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,433 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('North Memorial Health Care', 'north memorial health care', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,425 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('John Muir Health', 'john muir health', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,422 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Nfp', 'nfp', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,421 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Covenant Transport Group', 'covenant transport group', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,411 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cascades USA', 'cascades usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,399 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Diversified Energy Company Plc', 'diversified energy company plc', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,396 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Western Veterinary Partners', 'western veterinary partners', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,392 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Yanfeng International Automotive Technology US I', 'yanfeng international automotive technology us i', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,373 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Fred Hutchinson Cancer Center', 'fred hutchinson cancer center', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,371 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bar-s Foods', 'bars foods', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,367 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Montage Hotels & Resorts', 'montage hotels  resorts', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,362 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Hah Holdings', 'hah holdings', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,362 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('City Electric Supply Company', 'city electric supply company', 'private', 'Reliastar Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,355 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pye-barker Fire & Safety', 'pyebarker fire  safety', 'private', 'UnitedHealthcare', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,348 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sto Building Group', 'sto building group', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,333 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Atrius Mso', 'atrius mso', 'private', 'Securian Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,315 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Genesee & Wyoming', 'genesee  wyoming', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,286 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Agi-cfi Holdings', 'agicfi holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,285 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Social Finance', 'social finance', 'private', 'Reliance Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,285 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pandora Jewelry', 'pandora jewelry', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,283 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Beacon Mobility Van Pool', 'beacon mobility van pool', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,278 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Oak Street Health', 'oak street health', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,244 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Winnebago Industries', 'winnebago industries', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,239 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Demoulas Super Markets', 'demoulas super markets', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,238 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Securitas Technology', 'securitas technology', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,235 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees, Entertainment Industry Flex Plan', 'board of trustees entertainment industry flex plan', 'private', 'Dearborn National Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,228 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cincinnati Bell', 'cincinnati bell', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,213 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Brookshire Grocery Company', 'brookshire grocery company', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,211 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('United Food and Commercial Workers Union', 'united food and commercial workers union', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,207 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Perkinelmer', 'perkinelmer', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,180 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Progress Rail Services', 'progress rail services', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,177 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('New Jersey Manufacturers Insurance Company', 'new jersey manufacturers insurance company', 'private', 'New York Life Group Insurance Company Of New York', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,162 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Mashantucket Pequot Tribe', 'mashantucket pequot tribe', 'private', 'Life Insurance Company Of N. America (Cigna Division)', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,151 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Konica Minolta Business Solutions U.s.a', 'konica minolta business solutions usa', 'private', 'Provident Life And Accident Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,150 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Solutionhealth', 'solutionhealth', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,136 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Aegis Therapies', 'aegis therapies', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,134 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ernest Health Holdings', 'ernest health holdings', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,134 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Employment Partners Benefits Fund Board of Trustees', 'employment partners benefits fund board of trustees', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,125 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pennsylvania Automotive Association', 'pennsylvania automotive association', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,124 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Multi-color', 'multicolor', 'private', 'Sun Life', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,121 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Qtc Management', 'qtc management', 'private', 'Guardian', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,120 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Cpc Logistics', 'cpc logistics', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,115 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Penn Highlands Healthcare', 'penn highlands healthcare', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,108 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Moss Adams Llp', 'moss adams llp', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,099 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Smg', 'smg', 'private', 'Triple-S Vida, Inc.', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,087 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('En Engineering', 'en engineering', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,083 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Alixpartners, Llp', 'alixpartners llp', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,074 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Bunge North America', 'bunge north america', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,072 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of Teamsters Benefit Trust', 'board of trustees of teamsters benefit trust', 'private', 'Prudential', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,072 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Motiva Enterprises', 'motiva enterprises', 'private', 'Cigna', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,071 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Menzies Aviation USA', 'menzies aviation usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,064 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Saddle Creek', 'saddle creek', 'private', 'The Standard', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,054 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Lhc Group', 'lhc group', 'private', 'Equitable', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,052 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Andersonbrecon', 'andersonbrecon', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,044 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Foundever Operating', 'foundever operating', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,014 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ars Acquisition Holdings', 'ars acquisition holdings', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (11,000 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Ds Services of America', 'ds services of america', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,998 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Willis-knighton Medical Center', 'willisknighton medical center', 'private', 'Lincoln Financial', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,985 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Berwind', 'berwind', 'private', 'Symetra', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,983 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Tri City Foods', 'tri city foods', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,975 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Pmg Services', 'pmg services', 'private', 'Unum', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,963 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Board of Trustees of the', 'board of trustees of the', 'private', 'Standard Life Insurance Company', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,959 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Trinet USA', 'trinet usa', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,958 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Sitel Operating', 'sitel operating', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,951 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Vzl Staffing', 'vzl staffing', 'private', 'Dearborn National', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,951 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Restaurant Brands International', 'restaurant brands international', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,944 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Texas Digestive Disease Consultants', 'texas digestive disease consultants', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,935 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Gi Alliance Management', 'gi alliance management', 'private', 'The Hartford', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,935 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed'),

  ('Proskauer Rose Llp', 'proskauer rose llp', 'private', 'MetLife', 'salary_multiple', NULL, 50000, 1.0, 'Form 5500 carrier match (10,929 covered lives). Formula is standard tax-free group term default.', true, NULL, 'https://www.dol.gov/agencies/ebsa', 'low', 'seed')
ON CONFLICT (employer_name_norm) DO NOTHING;
