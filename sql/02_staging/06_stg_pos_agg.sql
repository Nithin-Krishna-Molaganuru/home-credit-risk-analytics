
CREATE OR REPLACE VIEW staging.stg_pos_agg AS
SELECT
    sk_id_curr,
    COUNT(*)                                  AS pos_month_count,
    COUNT(DISTINCT sk_id_prev)                AS pos_loan_count,
    COUNT(*) FILTER (WHERE sk_dpd > 0)        AS pos_dpd_months,
    MAX(sk_dpd)                               AS pos_max_dpd
FROM raw.pos_cash_balance
WHERE sk_id_curr IN (SELECT sk_id_curr FROM raw.application_train)
GROUP BY sk_id_curr;