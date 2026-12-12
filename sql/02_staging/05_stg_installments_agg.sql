-- DPD = days_entry_payment - days_instalment (BRD).
-- Positive-only DPD kept separately so early payments don't offset late ones.
CREATE OR REPLACE VIEW staging.stg_installments_agg AS
SELECT
    sk_id_curr,
    COUNT(*)                                                         AS inst_count,
    COUNT(*) FILTER (WHERE days_entry_payment - days_instalment > 0) AS inst_late_count,
    ROUND((100.0 * COUNT(*) FILTER (WHERE days_entry_payment - days_instalment > 0)
           / COUNT(*))::numeric, 2)                                  AS inst_late_rate_pct,
    COUNT(*) FILTER (WHERE amt_payment < amt_instalment)             AS inst_underpaid_count,
    ROUND(AVG(amt_payment / NULLIF(amt_instalment, 0))::numeric, 4)  AS inst_avg_payment_coverage,
    MAX(GREATEST(days_entry_payment - days_instalment, 0))           AS inst_max_dpd,
    ROUND(AVG(GREATEST(days_entry_payment - days_instalment, 0))::numeric, 2) AS inst_avg_positive_dpd,
    SUM(amt_payment)    AS inst_paid_sum,        -- for strict BRD Payment Coverage
    SUM(amt_instalment) AS inst_scheduled_sum
FROM raw.installments_payments
WHERE sk_id_curr IN (SELECT sk_id_curr FROM raw.application_train)
GROUP BY sk_id_curr;