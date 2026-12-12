-- Every row should say PASS.
SELECT 'row_count' AS check_name, COUNT(*)::text AS actual, '307511' AS expected,
       CASE WHEN COUNT(*) = 307511 THEN 'PASS' ELSE 'FAIL' END AS result
FROM staging.stg_application
UNION ALL
SELECT 'credit_total', SUM(amt_credit)::numeric(20,2)::text, '184207084195.50',
       CASE WHEN SUM(amt_credit)::numeric(20,2) = 184207084195.50 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_application
UNION ALL
SELECT 'null_days_employed', COUNT(*)::text, '55374',
       CASE WHEN COUNT(*) = 55374 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_application WHERE days_employed IS NULL
UNION ALL
SELECT 'null_gender', COUNT(*)::text, '4',
       CASE WHEN COUNT(*) = 4 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_application WHERE code_gender IS NULL
UNION ALL
SELECT 'income_outliers', COUNT(*)::text, '3',
       CASE WHEN COUNT(*) = 3 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_application WHERE is_extreme_income_outlier;

-- Distribution check: tiers/bands should have no NULLs and sum to 307,511
SELECT income_tier, COUNT(*) AS loans, ROUND(100.0 * SUM(target) / COUNT(*), 2) AS default_rate_pct
FROM staging.stg_application GROUP BY income_tier ORDER BY income_tier;

SELECT age_band, COUNT(*) AS loans, ROUND(100.0 * SUM(target) / COUNT(*), 2) AS default_rate_pct
FROM staging.stg_application GROUP BY age_band ORDER BY age_band;