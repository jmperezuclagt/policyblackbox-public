-- Seed child tiers for detailed classification nuances
INSERT INTO public.employer_benefit_tiers
  (fact_id, classification_label, match_hint, formula_type,
   flat_amount, salary_multiple, salary_cap, has_add, add_amount, sort_order, notes)
VALUES
  (304, 'Leadership (Levels 17-19)', 'leadership|level 17|level 18|level 19|manager|director|vp', 'salary_multiple', NULL, 2.0, NULL, false, 0, 1, NULL),

  (304, 'General Employees (Levels 7-14)', 'level 7|level 8|level 9|level 10|level 11|level 12|level 13|level 14|associate|analyst|staff|hourly|variable', 'flat', 35000, NULL, NULL, false, 0, 2, NULL),

  (422, 'Leadership/Providers', 'leadership|provider|manager|director|physician|vp', 'salary_multiple', NULL, 2.0, 1000000, false, 0, 1, NULL),

  (422, 'General Associates', 'associate|staff|nurse|technician|clerk|representative', 'salary_multiple', NULL, 1.0, 1000000, false, 0, 2, NULL),

  (399, 'Pilots', 'pilot|captain|first officer', 'flat', 150000, NULL, NULL, true, NULL, 1, NULL),

  (399, 'Technicians/Inspectors/Dispatchers', 'technician|inspector|dispatcher|mechanic', 'flat', 100000, NULL, NULL, true, NULL, 2, NULL),

  (399, 'Other Crewmembers', 'crewmember|flight attendant|clerk|representative|staff', 'salary_multiple', NULL, 1.0, NULL, true, NULL, 3, NULL),

  (367, 'Full-Time Team Members', 'full-time|ft', 'salary_multiple', NULL, 2.0, NULL, true, NULL, 1, NULL),

  (367, 'Part-Time Level 1 Team Members', 'part-time|pt|level 1', 'flat', 15000, NULL, NULL, true, NULL, 2, NULL),

  (427, 'Supervisory and Management', 'supervisory|management|manager|director|supervisor', 'salary_multiple', 2000, 1.0, 100000, true, NULL, 1, 'Plus flat $2,000'),

  (427, 'Blue and White Collar / Council', 'blue collar|white collar|mayor|council|clerk|general', 'flat', 30000, NULL, NULL, true, NULL, 2, NULL),

  (427, 'Police and Fire Officers', 'police officer|firefighter|engineer|cop|firemen', 'flat', 12000, NULL, NULL, true, NULL, 3, NULL),

  (430, 'Teamster Employees', 'teamster|local 14', 'flat', 75000, NULL, NULL, true, NULL, 1, '$50k City + $25k Union'),

  (430, 'Non-Teamster Employees', 'non-teamster|general|management', 'salary_multiple', 50000, 1.0, NULL, true, NULL, 2, NULL),

  (446, 'Most Employees', 'general|afscme|wsna|staff|clerk', 'flat', 60000, NULL, NULL, true, 40000, 1, NULL),

  (446, 'Corrections Sergeants & Lieutenants', 'corrections|sergeant|lieutenant|jail|guards', 'flat', 40000, NULL, NULL, true, 20000, 2, NULL),

  (455, 'Directors', 'director|chief|department head', 'salary_multiple', NULL, 2.0, NULL, true, NULL, 1, NULL),

  (455, 'General Employees', 'general|staff|clerk|representative', 'salary_multiple', NULL, 1.0, NULL, true, NULL, 2, NULL),

  (461, 'Full-Time Members', 'full-time|ft', 'flat', 30000, NULL, NULL, true, NULL, 1, NULL),

  (461, 'Part-Time Members', 'part-time|pt', 'flat', 7500, NULL, NULL, true, NULL, 2, NULL),

  (462, 'Full-Time Members', 'full-time|ft', 'flat', 30000, NULL, NULL, true, NULL, 1, NULL),

  (462, 'Part-Time Members', 'part-time|pt', 'flat', 7500, NULL, NULL, true, NULL, 2, NULL),

  (4593, 'Salary >= $50,000', 'salary_gte_50000', 'salary_multiple', NULL, 1.0, 100000, true, NULL, 1, NULL),

  (4593, 'Salary < $50,000', 'salary_lt_50000', 'salary_multiple', NULL, 1.5, 50000, true, NULL, 2, NULL),

  (4604, 'Non-Tobacco Users', 'non-tobacco|non-smoker', 'flat', 13000, NULL, NULL, true, NULL, 1, NULL),

  (4604, 'Tobacco Users', 'tobacco|smoker', 'flat', 10000, NULL, NULL, true, NULL, 2, NULL);
