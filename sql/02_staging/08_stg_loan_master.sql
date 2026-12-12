-- 1 row = 1 loan (sk_id_curr).
-- LEFT JOINs to pre-aggregated child views, so no fan-out is possible.
DROP MATERIALIZED VIEW IF EXISTS staging.stg_loan_master CASCADE;
CREATE MATERIALIZED VIEW staging.stg_loan_master AS
SELECT
    a.*,
    -- history flags: NULL child columns mean "no history", not zero risk
    (b.sk_id_curr  IS NOT NULL) AS has_bureau_history,
    (p.sk_id_curr  IS NOT NULL) AS has_prev_history,
    (i.sk_id_curr  IS NOT NULL) AS has_installment_history,
    (pos.sk_id_curr IS NOT NULL) AS has_pos_history,
    (cc.sk_id_curr IS NOT NULL) AS has_cc_history,
    -- bureau
    b.bureau_loan_count, b.bureau_active_count, b.bureau_credit_sum, b.bureau_debt_sum,
    b.bureau_debt_ratio, b.bureau_max_days_overdue, b.has_bureau_overdue,
    bb.bb_month_count, bb.bb_dpd_months,
    -- previous applications
    p.prev_app_count, p.prev_approved_count, p.prev_refused_count,
    p.prev_canceled_count, p.has_prev_refused,
    -- installments
    i.inst_count, i.inst_late_count, i.inst_late_rate_pct, i.inst_underpaid_count,
    i.inst_avg_payment_coverage, i.inst_max_dpd, i.inst_avg_positive_dpd,
    i.inst_paid_sum, i.inst_scheduled_sum,
    -- POS / cash
    pos.pos_month_count, pos.pos_loan_count, pos.pos_dpd_months, pos.pos_max_dpd,
    -- credit card
    cc.cc_month_count, cc.cc_card_count, cc.cc_dpd_months, cc.cc_avg_utilization
FROM staging.stg_application a
LEFT JOIN staging.stg_bureau_agg          b   ON b.sk_id_curr   = a.sk_id_curr
LEFT JOIN staging.stg_bureau_balance_agg  bb  ON bb.sk_id_curr  = a.sk_id_curr
LEFT JOIN staging.stg_previous_agg        p   ON p.sk_id_curr   = a.sk_id_curr
LEFT JOIN staging.stg_installments_agg    i   ON i.sk_id_curr   = a.sk_id_curr
LEFT JOIN staging.stg_pos_agg             pos ON pos.sk_id_curr = a.sk_id_curr
LEFT JOIN staging.stg_cc_agg              cc  ON cc.sk_id_curr  = a.sk_id_curr;

CREATE UNIQUE INDEX ix_loan_master_id ON staging.stg_loan_master (sk_id_curr);
ANALYZE staging.stg_loan_master;