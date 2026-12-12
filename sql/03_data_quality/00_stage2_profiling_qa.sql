-- =============================================================================
-- Stage 2: Data Discovery & Quality Audit Queries (PostgreSQL)
-- Run in psql OR DBeaver after sql/01_schema_and_load.sql completes.
-- =============================================================================

-- 1. Row Count Reconciliation (Loaded vs Expected CSV Row Counts)
SELECT 'raw.application_train'    AS table_name, COUNT(*) AS loaded_rows, 307511   AS expected_rows, COUNT(*) - 307511   AS diff FROM raw.application_train
UNION ALL
SELECT 'raw.bureau',               COUNT(*), 1716428,  COUNT(*) - 1716428  FROM raw.bureau
UNION ALL
SELECT 'raw.bureau_balance',       COUNT(*), 27299925, COUNT(*) - 27299925 FROM raw.bureau_balance
UNION ALL
SELECT 'raw.previous_application', COUNT(*), 1670214,  COUNT(*) - 1670214  FROM raw.previous_application
UNION ALL
SELECT 'raw.pos_cash_balance',     COUNT(*), 10001358, COUNT(*) - 10001358 FROM raw.pos_cash_balance
UNION ALL
SELECT 'raw.credit_card_balance',  COUNT(*), 3840312,  COUNT(*) - 3840312  FROM raw.credit_card_balance
UNION ALL
SELECT 'raw.installments_payments',COUNT(*), 13605401, COUNT(*) - 13605401 FROM raw.installments_payments
ORDER BY table_name;


-- 2. Portfolio Baseline: Target Distribution & Credit Exposure
SELECT
    target,
    CASE WHEN target = 1 THEN 'Default / Payment Difficulty' ELSE 'Repaid / No Difficulty' END AS target_label,
    COUNT(*)                                                                  AS loan_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)                        AS pct_of_loans,
    ROUND(SUM(amt_credit)::numeric, 2)                                        AS total_credit_exposure,
    ROUND((100.0 * SUM(amt_credit) / SUM(SUM(amt_credit)) OVER ())::numeric, 2) AS pct_of_exposure,
    ROUND(AVG(amt_credit)::numeric, 2)                                        AS avg_loan_amount
FROM raw.application_train
GROUP BY target
ORDER BY target;


-- 3. Referential Coverage Audit (In-Scope Train Borrowers vs Unlabeled Test Borrowers)
SELECT
    'bureau' AS child_table,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NOT NULL) AS matched_train_rows,
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NULL)     AS unlabeled_test_only_rows,
    COUNT(DISTINCT b.sk_id_curr)                     AS total_distinct_borrowers,
    COUNT(DISTINCT b.sk_id_curr) FILTER (WHERE a.sk_id_curr IS NOT NULL) AS matched_train_borrowers
FROM raw.bureau b
LEFT JOIN raw.application_train a ON b.sk_id_curr = a.sk_id_curr

UNION ALL
SELECT
    'previous_application',
    COUNT(*),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NOT NULL),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NULL),
    COUNT(DISTINCT p.sk_id_curr),
    COUNT(DISTINCT p.sk_id_curr) FILTER (WHERE a.sk_id_curr IS NOT NULL)
FROM raw.previous_application p
LEFT JOIN raw.application_train a ON p.sk_id_curr = a.sk_id_curr

UNION ALL
SELECT
    'installments_payments',
    COUNT(*),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NOT NULL),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NULL),
    COUNT(DISTINCT i.sk_id_curr),
    COUNT(DISTINCT i.sk_id_curr) FILTER (WHERE a.sk_id_curr IS NOT NULL)
FROM raw.installments_payments i
LEFT JOIN raw.application_train a ON i.sk_id_curr = a.sk_id_curr

UNION ALL
SELECT
    'pos_cash_balance',
    COUNT(*),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NOT NULL),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NULL),
    COUNT(DISTINCT pc.sk_id_curr),
    COUNT(DISTINCT pc.sk_id_curr) FILTER (WHERE a.sk_id_curr IS NOT NULL)
FROM raw.pos_cash_balance pc
LEFT JOIN raw.application_train a ON pc.sk_id_curr = a.sk_id_curr

UNION ALL
SELECT
    'credit_card_balance',
    COUNT(*),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NOT NULL),
    COUNT(*) FILTER (WHERE a.sk_id_curr IS NULL),
    COUNT(DISTINCT cc.sk_id_curr),
    COUNT(DISTINCT cc.sk_id_curr) FILTER (WHERE a.sk_id_curr IS NOT NULL)
FROM raw.credit_card_balance cc
LEFT JOIN raw.application_train a ON cc.sk_id_curr = a.sk_id_curr;


-- 4. Application Train Anomalies & Sentinel Value Audit
-- 4a. Sentinel days_employed = 365243 by income type
SELECT
    name_income_type,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE days_employed = 365243) AS sentinel_365243_rows,
    ROUND(100.0 * COUNT(*) FILTER (WHERE days_employed = 365243) / COUNT(*), 2) AS pct_sentinel
FROM raw.application_train
GROUP BY name_income_type
ORDER BY sentinel_365243_rows DESC;

-- 4b. Gender, Income outliers, Null annuities/goods_price, Age range
SELECT
    COUNT(*) FILTER (WHERE code_gender = 'XNA')                   AS gender_xna_count,
    COUNT(*) FILTER (WHERE amt_annuity IS NULL)                   AS null_annuity_count,
    COUNT(*) FILTER (WHERE amt_goods_price IS NULL)               AS null_goods_price_count,
    COUNT(*) FILTER (WHERE amt_income_total <= 0)                 AS non_positive_income_count,
    COUNT(*) FILTER (WHERE amt_income_total > 10000000)           AS extreme_income_over_10m_count,
    ROUND(MIN(amt_income_total)::numeric, 2)                      AS min_income,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amt_income_total)::numeric, 2) AS median_income,
    ROUND(MAX(amt_income_total)::numeric, 2)                      AS max_income,
    ROUND(MIN(-days_birth / 365.25)::numeric, 1)                  AS min_age_years,
    ROUND(MAX(-days_birth / 365.25)::numeric, 1)                  AS max_age_years
FROM raw.application_train;


-- 5. Previous Application Sentinel Audit (365243 in date fields)
SELECT
    COUNT(*) AS total_prev_apps,
    COUNT(*) FILTER (WHERE days_first_drawing = 365243)        AS sentinel_first_drawing,
    COUNT(*) FILTER (WHERE days_first_due = 365243)            AS sentinel_first_due,
    COUNT(*) FILTER (WHERE days_last_due_1st_version = 365243) AS sentinel_last_due_1st_ver,
    COUNT(*) FILTER (WHERE days_last_due = 365243)             AS sentinel_last_due,
    COUNT(*) FILTER (WHERE days_termination = 365243)          AS sentinel_termination
FROM raw.previous_application;


-- 6. Installments Payments Quality & DPD Audit
SELECT
    COUNT(*) AS total_installments,
    COUNT(*) FILTER (WHERE amt_payment IS NULL OR days_entry_payment IS NULL) AS missing_payment_rows,
    COUNT(*) FILTER (WHERE amt_instalment = 0)                                AS zero_scheduled_installment,
    COUNT(*) FILTER (WHERE amt_instalment > 0 AND amt_payment < amt_instalment) AS underpaid_installments,
    COUNT(*) FILTER (WHERE days_entry_payment > days_instalment)              AS late_installments_dpd_gt_0,
    ROUND(AVG(days_entry_payment - days_instalment)::numeric, 2)              AS avg_dpd,
    MAX(days_entry_payment - days_instalment)                                 AS max_dpd
FROM raw.installments_payments;


-- 7. Bureau & Credit Card Edge Cases (Negative Debt / Zero Limits)
SELECT
    COUNT(*) AS total_bureau_lines,
    COUNT(*) FILTER (WHERE amt_credit_sum_debt < 0)    AS negative_bureau_debt_rows,
    COUNT(*) FILTER (WHERE amt_credit_sum = 0)         AS zero_bureau_credit_sum_rows,
    COUNT(*) FILTER (WHERE amt_credit_sum_overdue > 0) AS lines_with_overdue_amt,
    COUNT(*) FILTER (WHERE credit_day_overdue > 0)     AS lines_with_overdue_days
FROM raw.bureau;

SELECT
    COUNT(*) AS total_cc_months,
    COUNT(*) FILTER (WHERE amt_credit_limit_actual = 0)             AS zero_credit_limit_rows,
    COUNT(*) FILTER (WHERE amt_balance > amt_credit_limit_actual)   AS over_limit_rows,
    COUNT(*) FILTER (WHERE amt_balance < 0)                         AS negative_balance_rows,
    COUNT(*) FILTER (WHERE sk_dpd > 0)                              AS dpd_gt_0_rows
FROM raw.credit_card_balance;
