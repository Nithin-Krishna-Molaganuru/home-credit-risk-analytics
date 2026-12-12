-- Joins via bureau (PK sk_id_bureau), so no fan-out.
-- Status '1'-'5' = days-past-due buckets (data dictionary).
CREATE OR REPLACE VIEW staging.stg_bureau_balance_agg AS
SELECT
    b.sk_id_curr,
    COUNT(*)                                                    AS bb_month_count,
    COUNT(*) FILTER (WHERE bb.status IN ('1','2','3','4','5'))  AS bb_dpd_months
FROM raw.bureau_balance bb
JOIN raw.bureau b ON b.sk_id_bureau = bb.sk_id_bureau
WHERE b.sk_id_curr IN (SELECT sk_id_curr FROM raw.application_train)
GROUP BY b.sk_id_curr;