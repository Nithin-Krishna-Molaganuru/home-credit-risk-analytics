			-- Every row should say PASS.
SELECT 'fact_row_count' AS check_name, COUNT(*)::text AS actual, '307511' AS expected,
       CASE WHEN COUNT(*) = 307511 THEN 'PASS' ELSE 'FAIL' END AS result
FROM reporting.fact_loan
UNION ALL
SELECT 'credit_exposure', SUM(amt_credit)::numeric(20,2)::text, '184207084195.50',
       CASE WHEN SUM(amt_credit)::numeric(20,2) = 184207084195.50 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan
UNION ALL
SELECT 'capital_at_risk', SUM(capital_at_risk)::numeric(20,2)::text, '13846851949.50',
       CASE WHEN SUM(capital_at_risk)::numeric(20,2) = 13846851949.50 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan
UNION ALL
SELECT 'defaults', SUM(target)::text, '24825',
       CASE WHEN SUM(target) = 24825 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan
UNION ALL
SELECT 'flags_hit_2_matches_q06', COUNT(*)::text, '9070',
       CASE WHEN COUNT(*) = 9070 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan WHERE flags_hit = 2
UNION ALL
SELECT 'flags_hit_3_matches_q06', COUNT(*)::text, '107',
       CASE WHEN COUNT(*) = 107 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan WHERE flags_hit = 3
UNION ALL
SELECT 'orphan_contract_type', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_contract_type d ON d.name_contract_type = f.name_contract_type
WHERE d.name_contract_type IS NULL
UNION ALL
SELECT 'orphan_income_tier', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_income_tier d ON d.income_tier = f.income_tier
WHERE d.income_tier IS NULL
UNION ALL
SELECT 'orphan_age_band', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_age_band d ON d.age_band = f.age_band
WHERE d.age_band IS NULL
UNION ALL
SELECT 'orphan_tenure_band', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_tenure_band d ON d.tenure_band = f.tenure_band
WHERE d.tenure_band IS NULL
UNION ALL
SELECT 'orphan_occupation', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_occupation d ON d.occupation_type = f.occupation_type
WHERE d.occupation_type IS NULL
UNION ALL
SELECT 'orphan_income_type', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_income_type d ON d.name_income_type = f.name_income_type
WHERE d.name_income_type IS NULL
UNION ALL
SELECT 'orphan_education', COUNT(*)::text, '0', CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM reporting.fact_loan f LEFT JOIN reporting.dim_education d ON d.name_education_type = f.name_education_type
WHERE d.name_education_type IS NULL;

-- Reference numbers for the Power BI reconciliation (BR-05): the dashboard cards must match these
SELECT COUNT(*)                                   AS total_loans,
       SUM(amt_credit)::numeric(20,2)             AS total_credit_exposure,
       ROUND(100.0 * SUM(target) / COUNT(*), 2)   AS default_rate_pct,
       SUM(capital_at_risk)::numeric(20,2)        AS capital_at_risk,
       ROUND(AVG(amt_credit)::numeric, 2)         AS avg_loan_amount
FROM reporting.fact_loan;

