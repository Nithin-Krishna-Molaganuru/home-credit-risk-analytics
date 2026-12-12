-- Every row should say PASS.
SELECT 'bureau' AS view_name, COUNT(*) AS borrowers, COUNT(DISTINCT sk_id_curr) AS distinct_borrowers,
       SUM(bureau_loan_count) AS source_rows,
       CASE WHEN COUNT(*) = COUNT(DISTINCT sk_id_curr) AND COUNT(*) = 263491
             AND SUM(bureau_loan_count) = 1465325 THEN 'PASS' ELSE 'FAIL' END AS result
FROM staging.stg_bureau_agg
UNION ALL
SELECT 'previous_application', COUNT(*), COUNT(DISTINCT sk_id_curr), SUM(prev_app_count),
       CASE WHEN COUNT(*) = COUNT(DISTINCT sk_id_curr) AND COUNT(*) = 291057
             AND SUM(prev_app_count) = 1413701 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_previous_agg
UNION ALL
SELECT 'installments', COUNT(*), COUNT(DISTINCT sk_id_curr), SUM(inst_count),
       CASE WHEN COUNT(*) = COUNT(DISTINCT sk_id_curr) AND COUNT(*) = 291643
             AND SUM(inst_count) = 11591592 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_installments_agg
UNION ALL
SELECT 'pos_cash', COUNT(*), COUNT(DISTINCT sk_id_curr), SUM(pos_month_count),
       CASE WHEN COUNT(*) = COUNT(DISTINCT sk_id_curr) AND COUNT(*) = 289444
             AND SUM(pos_month_count) = 8543375 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_pos_agg
UNION ALL
SELECT 'credit_card', COUNT(*), COUNT(DISTINCT sk_id_curr), SUM(cc_month_count),
       CASE WHEN COUNT(*) = COUNT(DISTINCT sk_id_curr) AND COUNT(*) = 86905
             AND SUM(cc_month_count) = 3227965 THEN 'PASS' ELSE 'FAIL' END
FROM staging.stg_cc_agg;

-- bureau_balance has no expected figure in your QA, so check only uniqueness
-- and that its borrowers are a subset of the 263,491 bureau borrowers.
SELECT COUNT(*) AS borrowers, COUNT(DISTINCT sk_id_curr) AS distinct_borrowers,
       (SELECT COUNT(*) FROM staging.stg_bureau_balance_agg bb
         WHERE bb.sk_id_curr NOT IN (SELECT sk_id_curr FROM staging.stg_bureau_agg)) AS not_in_bureau
FROM staging.stg_bureau_balance_agg;