-- Only ~28% of borrowers have card history:
-- missing history = "no history", not "no risk".
CREATE OR REPLACE VIEW staging.stg_cc_agg AS
SELECT
    sk_id_curr,
    COUNT(*)                                  AS cc_month_count,
    COUNT(DISTINCT sk_id_prev)                AS cc_card_count,
    COUNT(*) FILTER (WHERE sk_dpd > 0)        AS cc_dpd_months,
    ROUND(AVG(amt_balance / NULLIF(amt_credit_limit_actual, 0))::numeric, 4) AS cc_avg_utilization
FROM raw.credit_card_balance
WHERE sk_id_curr IN (SELECT sk_id_curr FROM raw.application_train)
GROUP BY sk_id_curr;