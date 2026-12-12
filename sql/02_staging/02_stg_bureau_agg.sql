-- 1 row per borrower with bureau history.
CREATE OR REPLACE VIEW staging.stg_bureau_agg AS
SELECT
    b.sk_id_curr,
    COUNT(*)                                                   AS bureau_loan_count,
    COUNT(*) FILTER (WHERE b.credit_active = 'Active')         AS bureau_active_count,
    SUM(b.amt_credit_sum)                                      AS bureau_credit_sum,
    SUM(GREATEST(b.amt_credit_sum_debt, 0))                    AS bureau_debt_sum,
    -- BRD formula: SUM(debt) / SUM(credit)
    ROUND((SUM(GREATEST(b.amt_credit_sum_debt, 0))
           / NULLIF(SUM(b.amt_credit_sum), 0))::numeric, 4)    AS bureau_debt_ratio,
    MAX(b.credit_day_overdue)                                  AS bureau_max_days_overdue,
    (COUNT(*) FILTER (WHERE b.credit_day_overdue > 0
                         OR b.amt_credit_sum_overdue > 0) > 0) AS has_bureau_overdue
FROM raw.bureau b
WHERE b.sk_id_curr IN (SELECT sk_id_curr FROM raw.application_train)
GROUP BY b.sk_id_curr;