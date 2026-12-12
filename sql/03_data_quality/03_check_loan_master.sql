-- Every row should say PASS.
SELECT 'row_count' AS check_name, COUNT(*)::text AS actual, '307511' AS expected,
       CASE WHEN COUNT(*) = 307511 THEN 'PASS' ELSE 'FAIL' END AS result
FROM staging.stg_loan_master
UNION ALL
SELECT 'distinct_loans', COUNT(DISTINCT sk_id_curr)::text, '307511',
       CASE WHEN COUNT(DISTINCT sk_id_curr) = 307511 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master
UNION ALL
SELECT 'credit_exposure', SUM(amt_credit)::numeric(20,2)::text, '184207084195.50',
       CASE WHEN SUM(amt_credit)::numeric(20,2) = 184207084195.50 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master
UNION ALL
SELECT 'defaults', SUM(target)::text, '24825',
       CASE WHEN SUM(target) = 24825 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master
UNION ALL
SELECT 'capital_at_risk', SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)::numeric(20,2)::text,
       '13846851949.50',
       CASE WHEN SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)::numeric(20,2) = 13846851949.50
            THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master
UNION ALL
SELECT 'has_bureau', COUNT(*)::text, '263491',
       CASE WHEN COUNT(*) = 263491 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master WHERE has_bureau_history
UNION ALL
SELECT 'has_prev', COUNT(*)::text, '291057',
       CASE WHEN COUNT(*) = 291057 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master WHERE has_prev_history
UNION ALL
SELECT 'has_installments', COUNT(*)::text, '291643',
       CASE WHEN COUNT(*) = 291643 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master WHERE has_installment_history
UNION ALL
SELECT 'has_pos', COUNT(*)::text, '289444',
       CASE WHEN COUNT(*) = 289444 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master WHERE has_pos_history
UNION ALL
SELECT 'has_cc', COUNT(*)::text, '86905',
       CASE WHEN COUNT(*) = 86905 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master WHERE has_cc_history
UNION ALL
SELECT 'has_bureau_balance', COUNT(*)::text, '92231',
       CASE WHEN COUNT(*) = 92231 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_loan_master WHERE bb_month_count IS NOT NULL;